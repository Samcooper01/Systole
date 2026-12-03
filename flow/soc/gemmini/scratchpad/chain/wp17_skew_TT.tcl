source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_tt.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp16_s2phi/results/asap7/Scratchpad/base/4_cts.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/wp16_s2phi/results/asap7/Scratchpad/base/4_cts.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
set_wire_rc -clock -layer M7
if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }
estimate_parasitics -placement
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; if {[llength [get_cells -quiet -hierarchical *clkbuf*]] > 0} { set_propagated_clock [all_clocks] }
proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set acc [get_cells acc_subsystem]
set in_pins [get_pins -of_objects $acc -filter "direction==input"]
set out_pins [get_pins -of_objects $acc -filter "direction==output"]
proc summ {tag paths} {
  set n 0; set w ""; set neg 0; set vals {}
  foreach p $paths { set s [get_property $p slack]; lappend vals $s; if {$w eq "" || $s < $w} { set w $s }; if {$s < 0} { incr neg } ; incr n }
  set vals [lsort -real $vals]
  set q {}; foreach f {0.0 0.01 0.05 0.5} { lappend q [ps [lindex $vals [expr {int($f * ($n-1))}]]] }
  puts "SKEW $tag: $n endpoints, $neg negative, worst/p1/p5/median [join $q /] ps"
}
summ "setup INTO macro" [find_timing_paths -to $in_pins -sort_by_slack -group_path_count 100000 -endpoint_path_count 1]
summ "setup FROM macro" [find_timing_paths -from $acc -sort_by_slack -group_path_count 100000 -endpoint_path_count 1]
summ "hold INTO macro" [find_timing_paths -to $in_pins -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1]
summ "hold FROM macro" [find_timing_paths -from $acc -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1]
summ "hold ALL" [find_timing_paths -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]
summ "setup ALL negative" [find_timing_paths -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]
set ne 0; foreach p [find_timing_paths -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0] { if {[string match acc_subsystem/* [get_full_name [get_property $p endpoint]]]} { incr ne } }
puts "SKEW negative setup endpoints on macro pins: $ne"
exit
