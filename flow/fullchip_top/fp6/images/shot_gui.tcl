# 2026-11-29: routed chip top, signal routing only, rendered with the interface on (offscreen) so display controls
# work. Power/ground wires and design rule markers are deleted from the in-memory copy (database never written).
# Metal 2 (default pure red) is drawn dark gray and Metal 5 (default crimson) gold, so nothing reads as an error.
# Environment: SHOT_OUT, SHOT_AREA ("x0 y0 x1 y1" um or empty = whole die), SHOT_WIDTH.
read_db /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/results/asap7/ChipTop/base/5_2_route.odb
set b [ord::get_db_block]
foreach n [$b getNets] { if {[$n isSpecial]} { foreach w [$n getSWires] { odb::dbSWire_destroy $w } } }
foreach c [$b getMarkerCategories] { odb::dbMarkerCategory_destroy $c }
gui::set_display_controls "*" visible false
gui::set_display_controls "Layers/*" visible true
gui::set_display_controls "Nets/*" visible true
gui::set_display_controls "Nets/Power" visible false
gui::set_display_controls "Nets/Ground" visible false
gui::set_display_controls "Instances/*" visible true
gui::set_display_controls "Shape Types/*" visible true
gui::set_display_controls "Misc/Instances/*" visible false
gui::set_display_controls "Misc/Instances/Names" visible true
gui::set_display_controls "Misc/Scale bar" visible true
gui::set_display_controls "Misc/Detailed view" visible true
gui::set_display_controls "Layers/M2" color "#505050"
gui::set_display_controls "Layers/M5" color "#e0b030"
set args [list -width $::env(SHOT_WIDTH)]
if {$::env(SHOT_AREA) ne ""} { lappend args -area $::env(SHOT_AREA) }
save_image {*}$args $::env(SHOT_OUT)
puts "SHOT done $::env(SHOT_OUT)"
exit
