read_liberty /home/sam/eda/asap7-libs/asap7sc7p5t_RVT_TT.lib
read_verilog PE_16.netlist.v
link_design PE_16
create_clock -name clk -period 2000 [get_ports clock]
puts "===== REG-TO-REG (the real array compute loop) ====="
report_checks -path_delay max -from [all_registers] -to [all_registers] -group_count 2 -digits 1
puts "===== INPUT-TO-REG (operand -> accumulator) ====="
report_checks -path_delay max -from [all_inputs] -to [all_registers] -group_count 1 -digits 1
puts "===== REG-TO-OUTPUT (drain path) ====="
report_checks -path_delay max -from [all_registers] -to [all_outputs] -group_count 1 -digits 1
exit
