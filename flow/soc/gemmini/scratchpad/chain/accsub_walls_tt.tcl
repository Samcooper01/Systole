source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem/results/asap7/AccumulatorSubsystem/base/6_final.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem/results/asap7/AccumulatorSubsystem/base/6_final.sdc
read_spef /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem/results/asap7/AccumulatorSubsystem/base/6_final.spef
set_propagated_clock [all_clocks]
set regs [all_registers]
set paths [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 400 -endpoint_path_count 1]
set i 0
foreach p $paths {
  set sp [get_full_name [get_property $p startpoint]]; set ep [get_full_name [get_property $p endpoint]]
  puts "R2R [format %.1f [expr {[get_property $p slack]*1e12}]] $sp -> $ep"
  incr i
}
puts "IN-PATHS"
foreach p [find_timing_paths -from [all_inputs] -sort_by_slack -group_path_count 30 -endpoint_path_count 1] {
  puts "IN [format %.1f [expr {[get_property $p slack]*1e12}]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]"
}
puts "OUT-PATHS"
foreach p [find_timing_paths -to [all_outputs] -sort_by_slack -group_path_count 10 -endpoint_path_count 1] {
  puts "OUT [format %.1f [expr {[get_property $p slack]*1e12}]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]"
}
puts "WALLS DONE"
exit
