# 2026-10-30: make the threshold-voltage-swapped v11 macro (6_final_vt.odb, accsub_v11_vt_hold.tcl) the block's final
# result, written the way ORFS's final_report.tcl writes it: 6_final.odb, 6_final.def without routing obstructions,
# and 6_final.v without physical-only cells. (The originals are kept as *.pre_vt by accsub_v11_vt_export.sh.)
set R /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
set ORFS /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow
set PL $ORFS/platforms/asap7
source $PL/liberty_suppressions.tcl
# every threshold voltage the block now uses, so physical-only detection sees a liberty cell for every logic master
foreach vt {SLVT LVT RVT} {
  foreach f [list AO_${vt}_TT_nldm_211120.lib.gz INVBUF_${vt}_TT_nldm_220122.lib.gz OA_${vt}_TT_nldm_211120.lib.gz \
               SEQ_${vt}_TT_nldm_220123.lib SIMPLE_${vt}_TT_nldm_211120.lib.gz] { read_liberty $PL/lib/NLDM/asap7sc7p5t_$f }
}
read_liberty /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
read_db $R/6_final_vt.odb
set n(SL) 0; set n(L) 0; set n(R) 0
foreach i [[ord::get_db_block] getInsts] { if {[regexp {_ASAP7_75t_(SL|L|R)$} [[$i getMaster] getName] -> v]} { incr n($v) } }
puts "FINALS masters: SL $n(SL), L $n(L), R $n(R); routed [design_is_routed]"
# v11b: remove exactly the shell keep-outs (chain/macro_keepouts.tcl wrote their rectangles) so they do not reach the
# abstract as macro obstructions; the block's own edge blockages stay, as in every earlier export
set kf /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/macro_keepouts_created.txt
if {[file exists $kf] && [file mtime $kf] < [file mtime $R/6_final_vt.odb]} {
  array set ko {}; set f [open $kf]; while {[gets $f l] >= 0} { set ko($l) 1 }; close $f
  set nd 0
  foreach o [[ord::get_db_block] getObstructions] { set bb [$o getBBox]
    set k "[[$bb getTechLayer] getName] [$bb xMin] [$bb yMin] [$bb xMax] [$bb yMax]"
    if {[info exists ko($k)]} { odb::dbObstruction_destroy $o; incr nd } }
  puts "FINALS removed $nd of [array size ko] shell keep-outs"
}
write_db $R/6_final.odb
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/orfs_physical_only.tcl
source $ORFS/scripts/deleteRoutingObstructions.tcl
deleteRoutingObstructions
write_def $R/6_final.def
write_verilog $R/6_final.v -remove_cells [find_physical_only_masters]
puts "FINALS written"
exit
