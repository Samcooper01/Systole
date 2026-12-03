source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_liberty /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_abs_v3/AccumulatorSubsystem_ss.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp13_s1phi/results/asap7/Scratchpad/base/3_place.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/wp13_s1phi/results/asap7/Scratchpad/base/3_place.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
estimate_parasitics -placement
foreach grp {writer_req_q/ram_*_data*/D writer/data_single_block*/D acc_subsystem/* buffer_1/*/D} {
  set starts {}
  foreach q [find_timing_paths -to [get_pins -quiet $grp] -sort_by_slack -group_path_count 5000 -endpoint_path_count 1 -slack_max -0.47e-9] {
    set s0 [get_full_name [get_property $q startpoint]]; regsub -all {\[[0-9]+\]} $s0 {[*]} s0; regsub {/[^/]*$} $s0 "" s0; dict incr starts $s0 }
  foreach {k v} $starts { puts "START $grp $v $k" }
}
set p [lindex [find_timing_paths -to [get_pins -quiet writer/data_single_block*/D] -sort_by_slack -group_path_count 1] 0]
if {$p ne ""} { report_checks -path_delay max -to [get_property $p endpoint] -format full -fields {fanout} -digits 0 }
exit
