source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem/results/asap7/AccumulatorSubsystem/base/AccumulatorSubsystem_ss.lib
read_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/Scratchpad/results/asap7/Scratchpad/base/3_place.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/Scratchpad/results/asap7/Scratchpad/base/3_place.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
estimate_parasitics -placement
puts "=== worst path to io_dma_write_resp_valid"
report_checks -to [get_ports io_dma_write_resp_valid] -path_delay max -format full_clock_expanded -fields {fanout} -group_path_count 1
puts "=== worst reg-to-reg (ports excluded)"
set regs [all_registers]
foreach p [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 5 -endpoint_path_count 1] { puts "R2R [format %.1f [expr {[get_property $p slack]*1e12}]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]" }
puts "=== worst from input ports"
foreach p [find_timing_paths -from [all_inputs] -sort_by_slack -group_path_count 3 -endpoint_path_count 1] { puts "IN [format %.1f [expr {[get_property $p slack]*1e12}]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]" }
puts "SHELL PATHS DONE"
exit
