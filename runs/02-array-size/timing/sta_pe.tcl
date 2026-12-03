# Static timing on the synthesized PE_256 to get the processing element's
# maximum frequency (the systolic array's clock period). Method: set a slack
# reference period, read the worst slack, min period = period - worst_slack.
read_liberty /home/sam/eda/asap7-libs/asap7sc7p5t_RVT_TT.lib
read_verilog /home/sam/Geetus2.0/Systole/runs/02-array-size/timing/PE_256.netlist.v
link_design PE_256

set PERIOD 1000
create_clock -name clk -period $PERIOD [get_ports clock]
# Model the systolic tiling: every data input is launched by a neighbor PE's
# register and every data output is captured by one, so constrain all data
# ports to the clock (ideal, zero external delay = pure cell + net delay).
set_input_delay  0 -clock clk [all_inputs]
set_output_delay 0 -clock clk [all_outputs]

puts "==== worst max-delay paths (reg-to-reg / in-to-reg / reg-to-out) ===="
report_checks -path_delay max -group_count 3 -digits 4

set ws [sta::worst_slack -max]
set minp [expr {$PERIOD - $ws}]
set fmax [expr {1000.0 / $minp}]
puts "===================== SUMMARY ====================="
puts [format "REF_PERIOD_PS   %.2f" $PERIOD]
puts [format "WORST_SLACK_PS  %.2f" $ws]
puts [format "MIN_PERIOD_PS   %.2f" $minp]
puts [format "FMAX_GHZ        %.3f" $fmax]
puts "=================================================="
exit
