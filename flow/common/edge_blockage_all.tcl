# PRE_GLOBAL_ROUTE hook for a macro whose boundary pins the flow placed on Metal 4 (left and right
# edges) and Metal 5 (top and bottom): the AccumulatorSubsystem (patch 0010). The parent reaches a
# boundary pin by via-up from the layer above it, so that layer is kept clear over EACH pin's landing
# zone (the pin's box, extended 0.30 um inward and 0.05 um sideways) while this block routes.
# A first version blocked full 0.4 um strips along all four edges instead; with 17k pins escaping
# through those same edges the block then overflowed global routing (GRT-0116). Without any of this
# the block's own router laid Metal 5 over its left-edge Metal 4 pins and the parent found no access
# point (DRT-0073, 2026-09-26), even after the pins were grown into landing pads.
set block [ord::get_db_block]
set tech  [ord::get_db_tech]
set dbu   [$tech getDbUnitsPerMicron]
set die   [$block getDieArea]
set x0 [$die xMin] ; set y0 [$die yMin] ; set x1 [$die xMax] ; set y1 [$die yMax]
set IN  [expr {int(round(0.50 * $dbu))}]
set LAT [expr {int(round(0.10 * $dbu))}]
set above [dict create M1 M2 M2 M3 M3 M4 M4 M5 M5 M6 M6 M7 M7 M8]
set n 0
foreach bterm [$block getBTerms] {
  set name [$bterm getName]
  if {$name eq "VDD" || $name eq "VSS"} { continue }
  foreach bpin [$bterm getBPins] {
    foreach box [$bpin getBoxes] {
      set lname [[$box getTechLayer] getName]
      if {![dict exists $above $lname]} { continue }
      set L [$tech findLayer [dict get $above $lname]]
      set bx0 [$box xMin] ; set by0 [$box yMin] ; set bx1 [$box xMax] ; set by1 [$box yMax]
      # extend inward from the nearest die edge, and a little sideways
      if {$bx0 - $x0 < $x1 - $bx1} { set ox0 $bx0 ; set ox1 [expr {$bx1 + $IN}] } else { set ox0 [expr {$bx0 - $IN}] ; set ox1 $bx1 }
      if {$by0 - $y0 < $y1 - $by1} { set oy0 $by0 ; set oy1 [expr {$by1 + $IN}] } else { set oy0 [expr {$by0 - $IN}] ; set oy1 $by1 }
      set dx [expr {$bx1 - $bx0}] ; set dy [expr {$by1 - $by0}]
      if {$dx >= $dy} { set oy0 [expr {$oy0 - $LAT}] ; set oy1 [expr {$oy1 + $LAT}] ; if {$bx0 - $x0 < $x1 - $bx1} { set ox1 [expr {$bx1 + $IN}] ; set ox0 $bx0 } } else { set ox0 [expr {$ox0 - $LAT}] ; set ox1 [expr {$ox1 + $LAT}] }
      # a pin at the left/right edge escapes horizontally: the landing zone extends inward in x only;
      # at the top/bottom edge it extends inward in y only
      if {$bx0 - $x0 < 1 * $dbu || $x1 - $bx1 < 1 * $dbu} { set oy0 [expr {$by0 - $LAT}] ; set oy1 [expr {$by1 + $LAT}] }
      if {$by0 - $y0 < 1 * $dbu || $y1 - $by1 < 1 * $dbu} { set ox0 [expr {$bx0 - $LAT}] ; set ox1 [expr {$bx1 + $LAT}] }
      set ox0 [expr {max($ox0, $x0)}] ; set oy0 [expr {max($oy0, $y0)}] ; set ox1 [expr {min($ox1, $x1)}] ; set oy1 [expr {min($oy1, $y1)}]
      odb::dbObstruction_create $block $L $ox0 $oy0 $ox1 $oy1
      incr n
    }
  }
}
puts "edge_blockage_all: $n per-pin obstructions on the layer above each boundary pin (landing zone 0.50um inward, 0.10um sideways)"
