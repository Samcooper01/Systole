# PRE_GLOBAL_ROUTE hook: routing blockage on Metal 6 in a 0.4um strip along the top and bottom
# die edges. Every level's vertical boundary pins are Metal 5 on those edges, and the PARENT
# accesses them by via-up to Metal 6. Without this, the block's own router put its clock and pin
# nets on Metal 6 right over its boundary pins and the parent found no access point (DRT-0073).
# The block still routes freely on Metal 6 everywhere else (it needs Metal 6 to via-up onto ITS
# children's Metal 5 pins); its boundary-pin-to-child-pin links are short same-layer Metal 5
# wires, so the strip never blocks a needed connection.
set block [ord::get_db_block]
set tech  [ord::get_db_tech]
set dbu   [$tech getDbUnitsPerMicron]
set die   [$block getDieArea]
set x0 [$die xMin] ; set y0 [$die yMin] ; set x1 [$die xMax] ; set y1 [$die yMax]
set D  [expr {int(round(0.4 * $dbu))}]
set M6 [$tech findLayer M6]
odb::dbObstruction_create $block $M6 $x0 $y0 $x1 [expr {$y0 + $D}]
odb::dbObstruction_create $block $M6 $x0 [expr {$y1 - $D}] $x1 $y1
puts "edge_blockage: Metal 6 kept clear in a 0.4um strip along the top and bottom edges (parent via-up zone)"
