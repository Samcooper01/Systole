read_liberty /home/sam/eda/asap7-libs/asap7sc7p5t_RVT_TT.lib
read_verilog /home/sam/Geetus2.0/Systole/runs/02-array-size/tile/Tile.netlist.v
link_design Tile
create_clock -name clk -period 1000 [get_ports clock]
set_input_delay 0 -clock clk [all_inputs]
set_output_delay 0 -clock clk [all_outputs]
set ws [sta::worst_slack -max]
puts "===== TILE TIMING ====="
puts [format "WORST_SLACK_PS %.1f  MIN_PERIOD_PS %.1f  FMAX_GHZ %.3f" $ws [expr 1000-$ws] [expr 1000.0/(1000-$ws)]]
exit
