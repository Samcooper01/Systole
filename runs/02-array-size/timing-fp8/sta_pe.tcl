read_liberty /home/sam/eda/asap7-libs/asap7sc7p5t_RVT_TT.lib
read_verilog /home/sam/Geetus2.0/Systole/runs/02-array-size/timing-fp8/PE_16.netlist.v
link_design PE_16
set PERIOD 1000
create_clock -name clk -period $PERIOD [get_ports clock]
set_input_delay  0 -clock clk [all_inputs]
set_output_delay 0 -clock clk [all_outputs]
report_checks -path_delay max -group_count 1 -digits 4
set ws [sta::worst_slack -max]
set minp [expr {$PERIOD - $ws}]
puts "===================== SUMMARY ====================="
puts [format "WORST_SLACK_PS  %.2f" $ws]
puts [format "MIN_PERIOD_PS   %.2f" $minp]
puts [format "FMAX_GHZ        %.3f" [expr {1000.0/$minp}]]
puts "=================================================="
exit
