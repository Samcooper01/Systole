# 2026-11-29: picture of the routed chip top with signal routing only. The power and ground wires and the design
# rule markers are deleted from the copy in memory before drawing; the database is never written.
# Environment: SHOT_OUT (png), SHOT_AREA ("x0 y0 x1 y1" in um, empty = whole die), SHOT_WIDTH (pixels).
read_db /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/results/asap7/ChipTop/base/5_2_route.odb
set b [ord::get_db_block]
set nw 0
foreach n [$b getNets] { if {[$n isSpecial]} { foreach w [$n getSWires] { odb::dbSWire_destroy $w; incr nw } } }
set nm 0
foreach c [$b getMarkerCategories] { odb::dbMarkerCategory_destroy $c; incr nm }
puts "SHOT removed $nw power/ground wire groups and $nm marker categories"
set args [list -width $::env(SHOT_WIDTH)]
if {$::env(SHOT_AREA) ne ""} { lappend args -area $::env(SHOT_AREA) }
save_image {*}$args $::env(SHOT_OUT)
puts "SHOT done $::env(SHOT_OUT)"
