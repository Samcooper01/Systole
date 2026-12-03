# Bridge the parent's Metal 9 power grid onto the macros' Metal 9 power pins.
#
# Why this exists: the top rung of the hierarchy is the one place where the parent's straps and the
# macro's power pins share a layer, because ASAP7 has no Metal 10 to go above them. Contact must
# therefore be by same-layer overlap, and pdngen will not produce it:
#   - its core-grid straps are cut at every macro boundary, stopping about 1.7um short of the pins;
#   - a macro grid with a Metal 8-to-9 connect is empty, because the macro has no Metal 8 pins;
#   - a macro grid carrying its own Metal 9 stripes is also empty (PDN-0232);
#   - removing the abstract's Metal 9 obstructions does not stop the cutting either.
# Measured on the build before this script existed: 0 of 642 macro power pin shapes per net were
# actually overlapped by the parent's grid, in either the misaligned or the aligned variant.
#
# So the bridge is drawn explicitly: for every Metal 9 power pin shape of every macro, add a
# parent-side special-net rectangle with the SAME x range, extended in y past both ends so it also
# meets the parent's strap segments in the channels and the edge strips. Same net by construction,
# so it cannot short: the shape is a copy of the pin it lands on.
set _br_block [ord::get_db_block]
set _br_tech  [ord::get_db_tech]
set _br_m9    [$_br_tech findLayer M9]
set _br_dbu   [$_br_tech getDbUnitsPerMicron]
set _br_ext   [expr {int(20 * $_br_dbu)}]   ;# reach past the macro edge to meet the cut straps
lassign [list [[$_br_block getDieArea] yMin] [[$_br_block getDieArea] yMax]] _br_ylo _br_yhi

proc _br_pin_boxes {inst net_name} {
  set out {}
  set mterm [[$inst getMaster] findMTerm $net_name]
  if { $mterm eq "NULL" } { return $out }
  # The macros are placed R0 with no flipping (grid.tcl), so the transform is a pure translation:
  # take the instance origin and add it to each pin rectangle.
  lassign [$inst getLocation] ox oy
  foreach mpin [$mterm getMPins] {
    foreach g [$mpin getGeometry] {
      if { [[$g getTechLayer] getName] ne "M9" } { continue }
      lappend out [list [expr {[$g xMin] + $ox}] [expr {[$g yMin] + $oy}] \
                        [expr {[$g xMax] + $ox}] [expr {[$g yMax] + $oy}]]
    }
  }
  return $out
}

set _br_total 0
foreach _br_net_name {VDD VSS} {
  set net [$_br_block findNet $_br_net_name]
  if { $net eq "NULL" } { continue }
  set swires [$net getSWires]
  if { [llength $swires] > 0 } { set sw [lindex $swires 0] } else { set sw [odb::dbSWire_create $net ROUTED] }
  foreach inst [$_br_block getInsts] {
    if { ![[$inst getMaster] isBlock] } { continue }
    foreach box [_br_pin_boxes $inst $_br_net_name] {
      lassign $box x0 y0 x1 y1
      # Only the GAP either side of the pin, plus a small overlap onto the pin itself. Copying the
      # whole pin electrically works (the connectivity check passes) but blankets it, and the
      # detailed router then crashes building access points for that macro pin
      # (drt::FlexPA::genInstAccessPoints). Two short shapes per pin leave its middle clear.
      # ABUT the pin, do not overlap it: the shape runs from outside the macro up to the pin's own
      # edge. Overlapping even 2um of a macro power pin crashes the detailed router while it builds
      # access points for that instance (drt::FlexPA::genInstAccessPoints, signal 11), whereas two
      # shapes that share an edge are still one piece of metal electrically.
      set b0 [expr {max($_br_ylo, $y0 - $_br_ext)}]
      if { $y0 > $b0 } { odb::dbSBox_create $sw $_br_m9 $x0 $b0 $x1 $y0 STRIPE ; incr _br_total }
      set t1 [expr {min($_br_yhi, $y1 + $_br_ext)}]
      if { $t1 > $y1 } { odb::dbSBox_create $sw $_br_m9 $x0 $y1 $x1 $t1 STRIPE ; incr _br_total }
    }
  }
}
puts "mesh_m9_bridge: $_br_total Metal 9 shapes added, copying each macro power pin and reaching\
 [expr {$_br_ext / $_br_dbu}]um past it to meet the parent's cut straps"
