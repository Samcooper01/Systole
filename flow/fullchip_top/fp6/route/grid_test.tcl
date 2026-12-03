# grid_test.tcl: start the global router on the macros-only database (full die, full power grid, few nets) and print the
# peak memory: measures what the routing grid itself costs at the current cell size.
read_db $::env(PA_ODB)
puts "GRID tile size: [[ord::get_db_block] getGCellTileSize]"
set_global_routing_layer_adjustment M2-M9 0.15
set_routing_layers -signal M2-M9
set_routing_layers -clock M6-M9
catch { global_route -allow_congestion } msg
puts "GRID global_route: [string range $msg 0 200]"
set fh [open /proc/self/status]; set st [read $fh]; close $fh
regexp {VmHWM:\s+(\d+)} $st -> hwm
puts "GRID peak memory: [expr {$hwm / 1048576.0}] GB"
