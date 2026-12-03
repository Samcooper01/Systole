read_liberty /home/sam/eda/asap7-libs/asap7sc7p5t_RVT_TT.lib
read_verilog PE_16.netlist.v
link_design PE_16
create_clock -name clk -period 2000 [get_ports clock]
set_false_path -from [all_inputs]
set_false_path -to [all_outputs]
puts "===== register-to-register ONLY (accumulate loop) ====="
report_checks -path_delay max -group_count 3 -digits 1 -unconstrained
exit
