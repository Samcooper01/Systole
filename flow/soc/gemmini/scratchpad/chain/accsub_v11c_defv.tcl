# 2026-10-30 11:35 PM: rewrite the v11c macro's 6_final.def / 6_final.v from 6_final.odb after the clock-buffer setup
# fix (accsub_v11_clk_skew.tcl swapped one leaf clock buffer, so the netlist and DEF name a different master), as
# final_report.tcl writes them (no routing obstructions in the DEF, no physical-only cells in the netlist).
set R /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
set PL /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7
source $PL/liberty_suppressions.tcl
foreach vt {SLVT LVT RVT} {
  foreach f [list AO_${vt}_TT_nldm_211120.lib.gz INVBUF_${vt}_TT_nldm_220122.lib.gz OA_${vt}_TT_nldm_211120.lib.gz \
               SEQ_${vt}_TT_nldm_220123.lib SIMPLE_${vt}_TT_nldm_211120.lib.gz] { read_liberty $PL/lib/NLDM/asap7sc7p5t_$f }
}
read_liberty /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
read_db $R/6_final.odb
puts "DEFV master of the fixed clock buffer: [[[[ord::get_db_block] findInst clkbuf_leaf_2648_clock_regs] getMaster] getName]"
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/orfs_physical_only.tcl
source $PL/../../scripts/deleteRoutingObstructions.tcl
deleteRoutingObstructions
write_def $R/6_final.def
write_verilog $R/6_final.v -remove_cells [find_physical_only_masters]
puts "DEFV written"
exit
