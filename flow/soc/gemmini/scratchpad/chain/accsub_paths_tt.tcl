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
puts "=== PATH vsm reg2reg"
report_checks -from [get_pins {vsm/in_bits_scale_bits[5]$_DFFE_PP_/CLK}] -to [get_pins {vsm/pipe/stages_0_out_3_bits[0]$_DFFE_PP_/D}] -path_delay max -fields {fanout} -format full -group_path_count 1
puts "=== PATH in-port scaler"
report_checks -from [get_ports {_norm_unit_passthru_q_io_deq_bits_acc_read_resp_scale_bits[3]}] -to [get_pins {acc_scale_unit/pipe_out_p/stages_0_resp_data_3_31_bits[2]$_DFFE_PP_/D}] -path_delay max -fields {fanout} -format full -group_path_count 1
puts "=== PATH out-port read resp"
report_checks -to [get_ports {_acc_mems_0_io_read_resp_bits_data_0_28_bits[6]}] -path_delay max -fields {fanout} -format full -group_path_count 1
puts "=== PATH from SRAM bank"
report_checks -from [get_pins {acc_mems_0/mem.mem.mem_0_ext/bank_6/rd_out[251]}] -path_delay max -fields {fanout} -format full -group_path_count 1
puts "PATHS DONE"
exit
