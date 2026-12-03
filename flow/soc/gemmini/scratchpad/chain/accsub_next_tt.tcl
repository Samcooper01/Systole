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
set regs [all_registers]
set from {}
foreach r $regs { if {![string match "*mem_0_ext*" [get_full_name $r]]} { lappend from $r } }
puts "NEXT WALLS (startpoints excluding the SRAM banks)"
foreach p [find_timing_paths -from $from -to $regs -sort_by_slack -group_path_count 60 -endpoint_path_count 1] {
  puts "R2R [format %.1f [expr {[get_property $p slack]*1e12}]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]"
}
puts "SRAM AS ENDPOINT"
foreach p [find_timing_paths -from $regs -to [get_cells -hierarchical *mem_0_ext*] -sort_by_slack -group_path_count 5 -endpoint_path_count 1] {
  puts "R2S [format %.1f [expr {[get_property $p slack]*1e12}]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]"
}
puts "NEXT DONE"
exit
