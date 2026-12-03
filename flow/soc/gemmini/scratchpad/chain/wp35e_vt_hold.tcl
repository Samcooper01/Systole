# 2026-10-29 10:20 PM (Sam: "yes"): typical-corner hold fix on the ROUTED wp35e shell by threshold-voltage swap only.
# wp35e's routed timing at 1 GHz typical: setup +22 ps, 0 failing; hold -22 ps over 65 endpoints (gate: -1 ps), all of
# them short register paths inside the shell (scratchpad memory read queues -> read pipes, write data -> memories).
# The shell is all super-low threshold voltage cells (_SL). The low (_L) and regular (_R) threshold voltage versions
# have the same size and the same pin shapes (only the implant layer differs, checked on all 212 cells), so swapping a
# cell's master leaves every wire legal and the extracted wire data (6_final.spef) valid: no placement, no routing.
# For each failing hold endpoint the cells on its worst hold path (launching register included, capturing register
# excluded) are slowed one threshold step at a time, the cell with the most setup slack first; a swap is kept only if
# that cell's worst setup slack stays at or above SETUP_GUARD. Writes the swap list and a new database.
# Env (set by wp35e_vt_hold.sh): VT_OUT_DB, VT_SWAPS, HOLD_TARGET (ps), SETUP_GUARD (ps)
set R /home/sam/Geetus2.0/Systole/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base
set PL /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7
source $PL/liberty_suppressions.tcl
foreach vt {SLVT LVT RVT} {
  foreach f [list AO_${vt}_TT_nldm_211120.lib.gz INVBUF_${vt}_TT_nldm_220122.lib.gz OA_${vt}_TT_nldm_211120.lib.gz \
               SEQ_${vt}_TT_nldm_220123.lib SIMPLE_${vt}_TT_nldm_211120.lib.gz] { read_liberty $PL/lib/NLDM/asap7sc7p5t_$f }
}
# the accumulator macro's typical model (VT_MACRO_LIB; default the 0025 build the shell first closed against)
read_liberty [expr {[info exists ::env(VT_MACRO_LIB)] ? $::env(VT_MACRO_LIB) : "/home/sam/Geetus2.0/Systole/flow/_probe/accsub_real_0025/AccumulatorSubsystem_tt.lib"}]
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
# VT_IN_DB: the database to start from (default 6_final.odb; a second round starts from 6_final_vt.odb)
read_db [expr {[info exists ::env(VT_IN_DB)] ? $::env(VT_IN_DB) : "$R/6_final.odb"}]
# the slower masters (the database carries only the _SL ones)
# (a database written by an earlier round already carries them)
if {[[ord::get_db] findMaster BUFx2_ASAP7_75t_L] eq "NULL"} { read_lef -library $PL/lef/asap7sc7p5t_28_L_1x_220121a.lef }
if {[[ord::get_db] findMaster BUFx2_ASAP7_75t_R] eq "NULL"} { read_lef -library $PL/lef/asap7sc7p5t_28_R_1x_220121a.lef }
set db [ord::get_db]
if {[$db findMaster BUFx2_ASAP7_75t_L] eq "NULL" || [$db findMaster BUFx2_ASAP7_75t_R] eq "NULL"} { puts "VT ERROR: slower masters not loaded"; exit 1 }
read_sdc $R/6_1_fill.sdc
source $PL/setRC.tcl
set_wire_rc -clock -layer M7
set_propagated_clock [all_clocks]
read_spef $R/6_final.spef
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]
set_clock_transition 15.0 [get_clocks core_clock]; set_propagated_clock [all_clocks]
set TGT $::env(HOLD_TARGET); set GUARD $::env(SETUP_GUARD)

proc tops {s} { if {abs($s) < 1e-3} { return [expr {$s * 1e12}] } else { return [expr {double($s)}] } }
proc state {tag} {
  set h [find_timing_paths -path_delay min -sort_by_slack -group_path_count 1]
  set hw [expr {[llength $h] ? [format %.1f [tops [get_property [lindex $h 0] slack]]] : "none"}]
  set hn [llength [find_timing_paths -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max -1]]
  set s [find_timing_paths -sort_by_slack -group_path_count 1]
  set sw [expr {[llength $s] ? [format %.1f [tops [get_property [lindex $s 0] slack]]] : "none"}]
  set sn [llength [find_timing_paths -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]
  puts "VT $tag: hold worst $hw ps, $hn endpoints below -1 ps; setup worst $sw ps, $sn endpoints below 0"
}
# worst setup slack through a cell = the lowest setup slack on its output pins
proc cell_setup {inst} {
  set w 1e9
  foreach p [get_pins -of_objects $inst -filter "direction == output"] {
    set s [tops [get_property $p slack_max]]; if {$s < $w} { set w $s }
  }
  return $w
}
proc slower {master} {
  if {[regexp {^(.*)_ASAP7_75t_SL$} $master -> b]} { return ${b}_ASAP7_75t_L }
  if {[regexp {^(.*)_ASAP7_75t_L$} $master -> b]} { return ${b}_ASAP7_75t_R }
  return ""
}
state "routed, before"
set swaps {}; set tried 0; set reverted 0
for {set pass 1} {$pass <= 4} {incr pass} {
  set paths [find_timing_paths -path_delay min -sort_by_slack -group_path_count 1000 -endpoint_path_count 1 -slack_max $TGT]
  if {[llength $paths] == 0} break
  # read everything out of the path objects first (the next timing query frees them)
  set work {}
  foreach p $paths {
    set ep [get_property $p endpoint]
    # (paths to or from a top-level port are left alone: no cell to read there)
    if {[catch {set epinst [get_full_name [get_cells -of_objects $ep]]}] ||
        [catch {set spinst [get_full_name [get_cells -of_objects [get_property $p startpoint]]]}]} continue
    set cands {}; set on 0
    foreach pt [get_property $p points] {
      if {[catch {set i [get_full_name [get_cells -of_objects [get_property $pt pin]]]}]} continue
      if {!$on && $i eq $spinst} { set on 1 }
      if {!$on || $i eq $epinst || [lsearch -exact $cands $i] >= 0} continue
      lappend cands $i
    }
    lappend work [list [get_full_name $ep] $cands]
  }
  set kept 0
  foreach w $work {
    lassign $w epn cands
    set ep [get_pins $epn]
    # most setup slack first
    set order {}
    foreach i $cands { lappend order [list [cell_setup [get_cells $i]] $i] }
    foreach c [lsort -real -decreasing -index 0 $order] {
      lassign $c s0 i
      if {[tops [get_property $ep slack_min]] >= $TGT} break
      if {$s0 < $GUARD} continue
      set inst [get_cells $i]; set m0 [get_property $inst ref_name]; set m1 [slower $m0]
      if {$m1 eq ""} continue
      set h0 [tops [get_property $ep slack_min]]
      incr tried
      if {![replace_cell $inst [lindex [get_lib_cells */$m1] 0]]} continue
      set s1 [cell_setup $inst]; set h1 [tops [get_property $ep slack_min]]
      if {$s1 < $GUARD || $h1 <= $h0} {
        replace_cell $inst [lindex [get_lib_cells */$m0] 0]; incr reverted; continue
      }
      lappend swaps [format "%s %s -> %s  hold %.1f -> %.1f  setup %.1f -> %.1f  (%s)" $i $m0 $m1 $h0 $h1 $s0 $s1 $epn]
      incr kept
    }
  }
  puts "VT pass $pass: [llength $work] endpoints below $TGT ps, $kept swaps kept"
  if {$kept == 0} break
}
set f [open $::env(VT_SWAPS) w]; foreach s $swaps { puts $f $s }; close $f
puts "VT swaps kept [llength $swaps], tried $tried, reverted $reverted"
state "after swaps"
set left [find_timing_paths -path_delay min -sort_by_slack -group_path_count 20 -endpoint_path_count 1 -slack_max -1]
foreach p $left { puts [format "VT LEFT %.1f %s <- %s" [tops [get_property $p slack]] [get_full_name [get_property $p endpoint]] [get_full_name [get_property $p startpoint]]] }
write_db $::env(VT_OUT_DB)
puts "VT DONE"
exit
