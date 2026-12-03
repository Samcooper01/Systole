# 2026-10-30 11:25 PM: typical-corner SETUP fix on the routed, hold-swapped v11c macro by slowing a capture register's
# leaf clock buffer (threshold-voltage swap, same footprint: no placement or routing change).
# v11c's routed macro is -4.6 ps register to register at 1 GHz typical on 2 endpoints, both from one launch register
# (acc_mems_0/REG_1_3_1_bits[4]) into adder m_97's operand pipeline. Every data cell is already the fastest threshold
# voltage, so the data path cannot be sped up without a footprint change; a later capture clock gives those paths the
# time instead. For each endpoint below SKEW_TARGET: the buffer driving its register's clock pin is slowed one step
# (_SL -> _L -> _R); kept only if the endpoint improves, every path launched by that buffer's registers keeps setup
# >= SETUP_FLOOR, and every hold endpoint of those registers stays >= HOLD_FLOOR. Internal paths only (pins cut, as in
# the hold swap). Writes the swap list and SKEW_OUT_DB.
set R /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
set PL /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7
source $PL/liberty_suppressions.tcl
foreach vt {SLVT LVT RVT} {
  foreach f [list AO_${vt}_TT_nldm_211120.lib.gz INVBUF_${vt}_TT_nldm_220122.lib.gz OA_${vt}_TT_nldm_211120.lib.gz \
               SEQ_${vt}_TT_nldm_220123.lib SIMPLE_${vt}_TT_nldm_211120.lib.gz] { read_liberty $PL/lib/NLDM/asap7sc7p5t_$f }
}
read_liberty /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
read_db $::env(SKEW_IN_DB)
read_sdc $R/6_final.sdc
source $PL/setRC.tcl
set_propagated_clock [all_clocks]
read_spef $R/6_final.spef
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]
set_clock_transition 15.0 [get_clocks core_clock]; set_propagated_clock [all_clocks]
set_false_path -from [all_inputs -no_clocks]
set_false_path -to [all_outputs]
set TGT $::env(SKEW_TARGET); set SF $::env(SETUP_FLOOR); set HF $::env(HOLD_FLOOR)
# (slacks are in ps here: the libraries' time unit)
proc state {tag} {
  set s [find_timing_paths -sort_by_slack -group_path_count 1]; set sw [expr {[llength $s] ? [get_property [lindex $s 0] slack] : "none"}]
  set sn [llength [find_timing_paths -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]
  set h [find_timing_paths -path_delay min -sort_by_slack -group_path_count 1]; set hw [expr {[llength $h] ? [get_property [lindex $h 0] slack] : "none"}]
  set hn [llength [find_timing_paths -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max -1]]
  puts [format "SKEW %s: setup worst %.1f ps, %d endpoints below 0; hold worst %.1f ps, %d endpoints below -1 ps" $tag $sw $sn $hw $hn]
}
proc slower {m} {
  if {[regexp {^(.*)_ASAP7_75t_SL$} $m -> b]} { return ${b}_ASAP7_75t_L }
  if {[regexp {^(.*)_ASAP7_75t_L$} $m -> b]} { return ${b}_ASAP7_75t_R }
  return ""
}
# worst setup out of, and worst hold into, the registers a clock buffer drives
proc sink_slacks {buf} {
  set ws 1e9; set wh 1e9
  foreach op [get_pins -of_objects $buf -filter "direction == output"] {
    foreach ld [get_pins -quiet -of_objects [get_nets -of_objects $op] -filter "direction == input"] {
      set ci [get_cells -of_objects $ld]
      foreach q [get_pins -quiet -of_objects $ci -filter "direction == output"] { set s [get_property $q slack_max]; if {$s < $ws} { set ws $s } }
      foreach d [get_pins -quiet -of_objects $ci -filter "direction == input"] {
        if {[get_property $d is_clock]} continue
        set h [get_property $d slack_min]; if {$h < $wh} { set wh $h } }
    }
  }
  return [list $ws $wh]
}
state "before"
set swaps {}; set tried 0
for {set pass 1} {$pass <= 6} {incr pass} {
  set paths [find_timing_paths -sort_by_slack -group_path_count 200 -endpoint_path_count 1 -slack_max $TGT]
  if {[llength $paths] == 0} break
  set eps {}; foreach p $paths { lappend eps [get_full_name [get_property $p endpoint]] }
  set kept 0
  foreach epn $eps {
    set ep [get_pins $epn]; set s0 [get_property $ep slack_max]
    if {$s0 >= $TGT} continue
    set ck [get_pins -quiet -of_objects [get_cells -of_objects $ep] -filter "is_clock == 1"]
    if {[llength $ck] == 0} continue
    set drv [get_pins -quiet -of_objects [get_nets -of_objects [lindex $ck 0]] -filter "direction == output"]
    if {[llength $drv] == 0} continue
    set buf [get_cells -of_objects [lindex $drv 0]]; set m0 [get_property $buf ref_name]; set m1 [slower $m0]
    if {$m1 eq ""} continue
    incr tried
    if {![replace_cell $buf [lindex [get_lib_cells */$m1] 0]]} continue
    set s1 [get_property $ep slack_max]; lassign [sink_slacks $buf] ws wh
    if {$s1 <= $s0 || $ws < $SF || $wh < $HF} { replace_cell $buf [lindex [get_lib_cells */$m0] 0]; continue }
    lappend swaps [format "%s %s -> %s  endpoint %.1f -> %.1f  sinks setup %.1f hold %.1f  (%s)" [get_full_name $buf] $m0 $m1 $s0 $s1 $ws $wh $epn]
    incr kept
  }
  puts "SKEW pass $pass: [llength $eps] endpoints below $TGT ps, $kept clock-buffer swaps kept"
  if {$kept == 0} break
}
set f [open $::env(SKEW_SWAPS) w]; foreach s $swaps { puts $f $s }; close $f
puts "SKEW swaps kept [llength $swaps], tried $tried"
foreach s $swaps { puts "SKEW SWAP $s" }
state "after"
write_db $::env(SKEW_OUT_DB)
puts "SKEW DONE"
exit
