# 2026-10-30 6:25 AM: every routed shell wire / via shape inside the accumulator macro's footprint (wp35e 6_final_vt.odb),
# per layer, with depth from the nearest macro edge; writes them in the macro's own coordinates for a macro-side
# keep-out (chain/shell_intrusions.txt: layer x0 y0 x1 y1 in um, macro-local), and counts the macro's
# standard cells... (done in the macro database separately).
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb
set b [ord::get_db_block]; set u [expr {double([[ord::get_db_tech] getDbUnitsPerMicron])}]
set inst [$b findInst acc_subsystem]; set mb [$inst getBBox]; lassign [$inst getLocation] ox oy
puts "INTR macro origin [expr {$ox/$u}] [expr {$oy/$u}] orient [$inst getOrient] bbox [expr {[$mb xMin]/$u}] [expr {[$mb yMin]/$u}] [expr {[$mb xMax]/$u}] [expr {[$mb yMax]/$u}]"
set f [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/shell_intrusions.txt w]; array set n {}; array set dmax {}; set nets 0
foreach net [$b getNets] {
  set w [$net getWire]; if {$w eq "NULL"} continue
  # (dbWire getBBox returns an optional Tcl cannot use: filter on the net's saved route guides instead)
  set near 0
  foreach g [$net getGuides] { set gb [$g getBox]
    if {[$gb xMax] > [$mb xMin] && [$gb xMin] < [$mb xMax] && [$gb yMax] > [$mb yMin] && [$gb yMin] < [$mb yMax]} { set near 1; break } }
  if {!$near} continue
  set hit 0
  foreach s [odb::dbWire_getShapes $w] {
    if {[$s isVia]} { set boxes {}; foreach vb [$s getViaBoxes] { lappend boxes [list [[$vb getTechLayer] getName] [$vb xMin] [$vb yMin] [$vb xMax] [$vb yMax]] } } else { set boxes [list [list [[$s getTechLayer] getName] [$s xMin] [$s yMin] [$s xMax] [$s yMax]]] }
    foreach bx $boxes {
      lassign $bx ly x0 y0 x1 y1
      if {$x1 <= [$mb xMin] || $x0 >= [$mb xMax] || $y1 <= [$mb yMin] || $y0 >= [$mb yMax]} continue
      set d [expr {min($x0 - [$mb xMin], [$mb xMax] - $x1, $y0 - [$mb yMin], [$mb yMax] - $y1) / $u}]
      if {![info exists n($ly)]} { set n($ly) 0; set dmax($ly) -1e9 }
      incr n($ly); if {$d > $dmax($ly)} { set dmax($ly) $d }
      puts $f [format "%s %.4f %.4f %.4f %.4f %s" $ly [expr {($x0-$ox)/$u}] [expr {($y0-$oy)/$u}] [expr {($x1-$ox)/$u}] [expr {($y1-$oy)/$u}] [$net getName]]
      set hit 1
    }
  }
  incr nets $hit
}
close $f
foreach ly [lsort [array names n]] { puts [format "INTR %s %d shapes, deepest %.3f um inside" $ly $n($ly) $dmax($ly)] }
puts "INTR nets with shapes inside the footprint: $nets"
exit
