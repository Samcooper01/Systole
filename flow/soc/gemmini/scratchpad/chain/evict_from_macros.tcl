# 2026-10-22, third form: only the RESIZER'S BUFFERS (place*, wire*, split*, rebuffer*, by leaf name) whose centre
# is inside the accumulator macro move. Moving every unfixed instance also moved the floorplan's endcaps
# (DPL-0033); with the sliver above the macro blocked (chain/fences_v4.tcl) 2 such buffers were still left on
# the macro near its left-edge pins (DPL-0036).
# PRE_DETAIL_PLACE (2026-10-22): move any standard cell whose centre is inside the accumulator macro's footprint
# (only that macro: cells over the SRAM macros legalize fine in this flow, every probe had them; a version
# covering every macro, with a 10 um halo, moved 75865 legitimately placed cells, and without the halo 48759) to
# the nearest point just outside it. Timing-driven placement's resizer can drop a buffer on a long net
# where the net passes over a macro; the detailed placer then searches only about 27 um and fails
# (DPL-0036, floorplan v4: 3 buffers, one 100 um inside the accumulator macro). Widening the detailed
# placer's window for every cell instead ran over an hour. Only the stranded cells move.
set HALO 0.0
set block [ord::get_db_block]
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set boxes {}
foreach inst [$block getInsts] {
  if {[[$inst getMaster] isBlock] && [[$inst getMaster] getName] eq "AccumulatorSubsystem"} {
    set b [$inst getBBox]
    lappend boxes [list [expr {[$b xMin]/double($dbu) - $HALO}] [expr {[$b yMin]/double($dbu) - $HALO}] \
                        [expr {[$b xMax]/double($dbu) + $HALO}] [expr {[$b yMax]/double($dbu) + $HALO}]]
  }
}
set die [$block getCoreArea]
set cx0 [expr {[$die xMin]/double($dbu)}]; set cy0 [expr {[$die yMin]/double($dbu)}]
set cx1 [expr {[$die xMax]/double($dbu)}]; set cy1 [expr {[$die yMax]/double($dbu)}]
set moved 0
foreach inst [$block getInsts] {
  set m [$inst getMaster]
  if {[$m isBlock] || [$inst isFixed]} continue
  if {![regexp {^(place|wire|split|rebuffer)[0-9]+$} [lindex [split [$inst getName] "/"] end]]} continue
  set b [$inst getBBox]
  set x [expr {([$b xMin]+[$b xMax])/2.0/$dbu}]; set y [expr {([$b yMin]+[$b yMax])/2.0/$dbu}]
  foreach bx $boxes {
    lassign $bx x0 y0 x1 y1
    if {$x <= $x0 || $x >= $x1 || $y <= $y0 || $y >= $y1} continue
    # nearest edge that lies inside the core
    set best ""; set bestd 1e18
    foreach {nx ny} [list [expr {$x0 - 1.0}] $y [expr {$x1 + 1.0}] $y $x [expr {$y0 - 1.0}] $x [expr {$y1 + 1.0}]] {
      if {$nx < $cx0 || $nx > $cx1 || $ny < $cy0 || $ny > $cy1} continue
      set d [expr {abs($nx-$x) + abs($ny-$y)}]
      if {$d < $bestd} { set bestd $d; set best [list $nx $ny] }
    }
    if {$best ne ""} {
      lassign $best nx ny
      $inst setLocation [expr {int(round($nx*$dbu - [$m getWidth]/2.0))}] [expr {int(round($ny*$dbu - [$m getHeight]/2.0))}]
      incr moved
      if {$moved <= 20} { puts [format "EVICT %s from (%.0f,%.0f) to (%.0f,%.0f), %.0f um" [$inst getName] $x $y $nx $ny $bestd] }
    }
    break
  }
}
puts "EVICT moved $moved standard cells off macros"
# The placement blockages (chain/fences_v4.tcl: the sliver above the macro) only steer global placement; the
# endcaps the floorplan put at the macro's sides sit under the first version of that blockage and fail the
# detailed placer's placed-in-rows check (DPL-0033), so remove the blockages before legalizing.
set nb 0
foreach blk [$block getBlockages] { if {![catch {odb::dbBlockage_destroy $blk}]} { incr nb } }
puts "EVICT removed $nb placement blockages before detailed placement"

