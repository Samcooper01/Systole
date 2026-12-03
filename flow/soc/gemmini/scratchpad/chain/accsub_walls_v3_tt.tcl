source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem/results/asap7/AccumulatorSubsystem/base/6_final.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem/results/asap7/AccumulatorSubsystem/base/6_final.sdc
read_spef /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem/results/asap7/AccumulatorSubsystem/base/6_final.spef
set_propagated_clock [all_clocks]
proc ps {s} { if {abs($s) < 1e-3} { return [format %.1f [expr {$s*1e12}]] } else { return [format %.1f $s] } }
set regs [all_registers]
set paths [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 300 -endpoint_path_count 1]
set i 0
foreach p $paths {
  set sp [get_full_name [get_property $p startpoint]]; set ep [get_full_name [get_property $p endpoint]]
  puts "R2R [format %.1f [ps [get_property $p slack]]] $sp -> $ep"
  incr i
}
puts "IN-PATHS"
foreach p [find_timing_paths -from [all_inputs] -sort_by_slack -group_path_count 30 -endpoint_path_count 1] {
  puts "IN [format %.1f [ps [get_property $p slack]]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]"
}
puts "OUT-PATHS"
foreach p [find_timing_paths -to [all_outputs] -sort_by_slack -group_path_count 10 -endpoint_path_count 1] {
  puts "OUT [format %.1f [ps [get_property $p slack]]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]"
}
puts "WALLS DONE"
exit
