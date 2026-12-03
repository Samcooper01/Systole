source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
read_liberty /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_hr/results/asap7/AccumulatorSubsystem/base/4_cts.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_hr/results/asap7/AccumulatorSubsystem/base/4_cts.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
set_propagated_clock [all_clocks]
estimate_parasitics -placement
foreach p {n223 n220 n208 n219 n222 n221 norm_unit_passthru_q_io_enq_valid acc_scale_unit_io_in_valid n207 bank_ios_1_0_read_req_valid n402[8] n210[6]} {
  puts "=== FROM $p"
  report_checks -from [get_ports $p] -path_delay max -fields {fanout} -digits 0 -format full
}
foreach p {_acc_mems_0_io_read_resp_valid _norm_unit_passthru_q_io_enq_ready _acc_scale_unit_io_out_bits_fromDMA _acc_mems_0_io_read_req_ready _norm_unit_passthru_q_io_deq_valid _vsm_io_resp_valid _acc_scale_unit_io_in_ready _acc_scale_unit_io_out_bits_acc_bank_id[1] _vsm_1_io_resp_valid} {
  puts "=== TO $p"
  report_checks -to [get_ports $p] -path_delay max -fields {fanout} -digits 0 -format full
}
exit
