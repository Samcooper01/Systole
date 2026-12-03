read_liberty /home/sam/eda/asap7-libs/asap7sc7p5t_RVT_TT.lib
read_verilog PE_16.netlist.v
link_design PE_16
create_clock -name clk -period 2000 [get_ports clock]
# No input/output delays: input->reg and reg->output paths are unconstrained and
# dropped, leaving ONLY register-to-register (the every-cycle accumulate loop).
puts "===== register-to-register paths (the real per-cycle compute loop) ====="
report_checks -path_delay max -group_count 3 -digits 1
exit
