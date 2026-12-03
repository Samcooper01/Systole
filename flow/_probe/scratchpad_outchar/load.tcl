set ORFS /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; set NL $ORFS/flow/platforms/asap7/lib/NLDM
set S /home/sam/Geetus2.0/Systole; set R $S/flow/_probe/scratchpad_export3/results/asap7/Scratchpad/base
source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl
foreach v {SLVT LVT RVT} {
  foreach l {AO OA SIMPLE} { read_liberty $NL/asap7sc7p5t_${l}_${v}_TT_nldm_211120.lib.gz }
  read_liberty $NL/asap7sc7p5t_INVBUF_${v}_TT_nldm_220122.lib.gz
  read_liberty $NL/asap7sc7p5t_SEQ_${v}_TT_nldm_220123.lib
}
read_liberty $S/flow/_probe/accsub_real_v11/AccumulatorSubsystem_tt.lib
read_liberty $S/flow/_probe/scratchpad_export/mem_ext_tt.lib
read_db $R/6_final.odb
read_sdc $R/6_final.sdc
read_spef $R/6_final.spef
set_propagated_clock [all_clocks]
set_clock_latency -source 0 [all_clocks]
set_clock_uncertainty 0 [all_clocks]
