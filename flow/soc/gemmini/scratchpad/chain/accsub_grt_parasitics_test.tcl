# 2026-10-29: can a fresh session estimate global-route parasitics from a saved 5_1_grt.odb (accsub_v11_route.sh needs it)?
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
foreach lf [glob /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_*_SLVT_TT_nldm_2*.lib*] { read_liberty $lf }
read_liberty /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025/results/asap7/AccumulatorSubsystem/base/5_1_grt.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025/results/asap7/AccumulatorSubsystem/base/5_1_grt.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
set g 0; foreach n [lrange [[ord::get_db_block] getNets] 0 2000] { incr g [llength [$n getGuides]] }; puts "GRTTEST guides on the first 2000 nets: $g"
if {[catch {estimate_parasitics -global_routing} e]} { puts "GRTTEST estimate failed: $e" } else { puts "GRTTEST estimate ok" }
set p [find_timing_paths -sort_by_slack -group_path_count 1]; puts "GRTTEST worst [get_property [lindex $p 0] slack]"
if {[catch {global_route -start_incremental} e]} { puts "GRTTEST start_incremental failed: $e" } else { puts "GRTTEST start_incremental ok" }
exit
