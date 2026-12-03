# 2026-11-17, chip top (fp6): routing layers for the global route (PRE_GLOBAL_ROUTE_TCL). The Scratchpad shell's proven
# settings (flow/soc/gemmini/scratchpad/chain/shell_grt_layers_nondr.tcl): signals on M2 to M9, the clock on M6 to M9
# (the clock tree was timed with its wires modeled on M7), and the clock nets' non-default spacing rules cleared
# (with them the router stopped on its internal error GRT-0183 twice on the shell).
set_global_routing_layer_adjustment M2-M9 0.15
set_routing_layers -signal M2-M9
set_routing_layers -clock M6-M9
set _c 0
foreach _net [[ord::get_db_block] getNets] { set _r [$_net getNonDefaultRule]; if {$_r ne "NULL" && $_r ne ""} { $_net setNonDefaultRule NULL; incr _c } }
puts "TOP GRT LAYERS: signal M2-M9 (adjustment 0.15), clock M6-M9; non-default rules cleared on $_c nets"
# 2026-11-17: the global routing cell size (database units). 570 = stock 15 pitches; with the patched binary and
# GCELL_PITCHES_IN_TILE=30 it is 1140 (route/openroad_gcell_pitches.patch).
puts "TOP GRT tile size: [[ord::get_db_block] getGCellTileSize]"
