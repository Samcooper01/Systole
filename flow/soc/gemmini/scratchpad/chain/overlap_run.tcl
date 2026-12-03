read_db /home/sam/Geetus2.0/Systole/flow/_probe/pin_loop/wp1/3_place.odb
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
foreach inst [$block getInsts] { if {[[$inst getMaster] isBlock]} { set b [$inst getBBox]; lappend boxes [list [$inst getName] [$b xMin] [$b yMin] [$b xMax] [$b yMax]] } }
foreach bx $boxes {
  lassign $bx nm x0 y0 x1 y1
  set rows 0; foreach r [$block getRows] { set rb [$r getBBox]; if {[$rb xMax] > $x0 && [$rb xMin] < $x1 && [$rb yMax] > $y0 && [$rb yMin] < $y1} { incr rows } }
  set cells 0; set bufs 0
  foreach inst [$block getInsts] {
    if {[[$inst getMaster] isBlock]} continue
    set b [$inst getBBox]; set cx [expr {([$b xMin]+[$b xMax])/2}]; set cy [expr {([$b yMin]+[$b yMax])/2}]
    if {$cx > $x0 && $cx < $x1 && $cy > $y0 && $cy < $y1} { incr cells; if {[regexp {^(place|wire|split|rebuffer)[0-9]+$} [lindex [split [$inst getName] "/"] end]]} { incr bufs } }
  }
  puts [format "OVL %-36s rows intersecting %5d  cells inside %6d (resizer buffers %6d)" $nm $rows $cells $bufs]
}
exit
