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
if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }
estimate_parasitics -placement
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; if {[llength [get_cells -quiet -hierarchical *clkbuf*]] > 0} { set_propagated_clock [all_clocks] }
set regs [all_registers]
foreach q [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 100 -endpoint_path_count 1 -slack_max 0] {
  puts [format "FAIL %5.0f %s -> %s" [get_property $q slack] [get_full_name [get_property $q startpoint]] [get_full_name [get_property $q endpoint]]] }
set fam {}
foreach q [find_timing_paths -path_delay min -sort_by_slack -group_path_count 20000 -endpoint_path_count 1 -slack_max 0] {
  set s [get_full_name [get_property $q startpoint]]; set e [get_full_name [get_property $q endpoint]]
  regsub -all {\[[0-9]+\]} $s {[*]} s; regsub {/[^/]*$} $s "" s; regsub -all {\[[0-9]+\]} $e {[*]} e; regsub {/[^/]*$} $e "" e
  dict incr fam "$s -> $e" }
set n 0; dict for {k v} $fam { incr n $v }; puts "HOLD total $n"
set l {}; dict for {k v} $fam { lappend l [list $k $v] }; foreach x [lrange [lsort -integer -decreasing -index 1 $l] 0 5] { puts "HOLDFAM [lindex $x 1] [lindex $x 0]" }
exit
