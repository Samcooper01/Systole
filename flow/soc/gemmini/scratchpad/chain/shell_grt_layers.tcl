# 2026-10-25 6 AM: PRE_GLOBAL_ROUTE_TCL for the Scratchpad shell. The routing layers are set at floorplan time and kept
# in the database, so a MAX_ROUTING_LAYER change after the floorplan never reaches the global router. Signals: Metal 2
# to 9 (the Metal 8 route overflowed in the channel left of the accumulator macro; the macro leaves Metal 9 free).
# Clock: Metal 6 to 9, what the clock tree was built and timed for (chain/cts_pre.tcl, HR_CLK_RC_LAYER=M7; the
# floorplan had left the platform default, Metal 4).
# 2026-10-25 3:50 PM: adjustment 0.15 (was 0.25): wp26 stalled at ~9,000 overflow cells, two-thirds over by 1-2 tracks
set_global_routing_layer_adjustment M2-M9 0.15
set_routing_layers -signal M2-M9
set_routing_layers -clock M6-M9
puts "SHELL GRT LAYERS: signal M2-M9 (adjustment 0.15), clock M6-M9"
