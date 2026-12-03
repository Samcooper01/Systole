# PRE_GLOBAL_ROUTE hook: "bus planning" for a level of the systolic hierarchy.
#
# Almost every net at a tiled level is a straight point-to-point wire between two PIN-ALIGNED
# pads: block(r,c).out -> block(r+1,c).in across the 2um channel (the b / partial-sum / control /
# id / last / valid buses on Metal 5), block(r,c).out_a -> block(r,c+1).in_a (the a bus on
# Metal 4), and each level boundary pin -> its edge block's pad. The pin aligner put every pair
# on the same track by construction, so the router was spending DRC-aware search (and, at C1,
# leaving ~1000 rectangle-only notches where its 0.024um wire stepped into the 0.096um pad) on
# lines this script can draw exactly: ONE straight segment at PAD WIDTH, covering both pads,
# no step anywhere. Such nets are written as FIXED wires so global and detailed route leave
# them alone and only the clock tree and the few unaligned nets remain for the router.
#
# A net is pre-routed only if it has exactly two terminals, both on the same layer, and their
# pad centres coincide across the wire direction (within 1nm); everything else is left to the
# router and counted in the summary line so a change in alignment shows up immediately.
set block [ord::get_db_block]
set tech  [ord::get_db_tech]
set dbu   [$tech getDbUnitsPerMicron]

# pad-width rules (Metal 5 vertical pads are 0.096um wide; the Metal 4 a-pads are tall, the
# wire between them runs at 0.096um through their centre line)
set ndr [$block findNonDefaultRule ABUT_PAD]
if { $ndr eq "NULL" } {
  set ndr [odb::dbTechNonDefaultRule_create $block ABUT_PAD]
  foreach {lname w} {M4 0.096 M5 0.096} {
    set lr [odb::dbTechLayerRule_create $ndr [$tech findLayer $lname]]
    $lr setWidth [expr {int(round($w * $dbu))}]
  }
}

# geometry of one terminal: layer name + bbox (block coordinates), or "" if not a single-layer pad
proc term_geom {t kind} {
  if { $kind eq "iterm" } {
    set mterm [$t getMTerm]
    set layers {}
    foreach mpin [$mterm getMPins] { foreach g [$mpin getGeometry] { lappend layers [[$g getTechLayer] getName] } }
    set layers [lsort -unique $layers]
    if { [llength $layers] != 1 } { return "" }
    set bb [$t getBBox]
    return [list [lindex $layers 0] [$bb xMin] [$bb yMin] [$bb xMax] [$bb yMax]]
  } else {
    set layers {}; set x0 ""; set y0 ""; set x1 ""; set y1 ""
    foreach bp [$t getBPins] { foreach bx [$bp getBoxes] {
      lappend layers [[$bx getTechLayer] getName]
      if { $x0 eq "" || [$bx xMin] < $x0 } { set x0 [$bx xMin] }
      if { $y0 eq "" || [$bx yMin] < $y0 } { set y0 [$bx yMin] }
      if { $x1 eq "" || [$bx xMax] > $x1 } { set x1 [$bx xMax] }
      if { $y1 eq "" || [$bx yMax] > $y1 } { set y1 [$bx yMax] }
    } }
    set layers [lsort -unique $layers]
    if { [llength $layers] != 1 || $x0 eq "" } { return "" }
    return [list [lindex $layers 0] $x0 $y0 $x1 $y1]
  }
}

set tol [expr {int(round(0.001 * $dbu))}]
set n_pre 0; set n_skip_terms 0; set n_skip_align 0; set n_skip_layer 0
set enc [odb::new_dbWireEncoder]
foreach net [$block getNets] {
  if { [$net isSpecial] || [$net getSigType] eq "POWER" || [$net getSigType] eq "GROUND" } { continue }
  if { [$net getWire] ne "NULL" } { continue }
  set terms {}
  foreach it [$net getITerms] { lappend terms [list iterm $it] }
  foreach bt [$net getBTerms] { lappend terms [list bterm $bt] }
  if { [llength $terms] != 2 } { incr n_skip_terms; continue }
  set ga [term_geom [lindex $terms 0 1] [lindex $terms 0 0]]
  set gb [term_geom [lindex $terms 1 1] [lindex $terms 1 0]]
  if { $ga eq "" || $gb eq "" || [lindex $ga 0] ne [lindex $gb 0] } { incr n_skip_layer; continue }
  set lname [lindex $ga 0]
  set layer [$tech findLayer $lname]
  set rule  [$ndr getLayerRule $layer]
  if { $rule eq "NULL" } { incr n_skip_layer; continue }
  lassign $ga - ax0 ay0 ax1 ay1
  lassign $gb - bx0 by0 bx1 by1
  set acx [expr {($ax0 + $ax1) / 2}]; set acy [expr {($ay0 + $ay1) / 2}]
  set bcx [expr {($bx0 + $bx1) / 2}]; set bcy [expr {($by0 + $by1) / 2}]
  set wire [odb::dbWire_create $net]
  $enc begin $wire
  if { abs($acx - $bcx) <= $tol } {
    # vertical: one segment at the common x from the lower pad's bottom to the upper pad's top
    set y0 [expr {min($ay0, $by0)}]; set y1 [expr {max($ay1, $by1)}]
    $enc newPath $layer FIXED $rule
    $enc addPoint $acx $y0 0
    $enc addPoint $acx $y1 0
  } elseif { abs($acy - $bcy) <= $tol } {
    # horizontal: through the pads' common centre line, from the left pad's left to the right pad's right
    set x0 [expr {min($ax0, $bx0)}]; set x1 [expr {max($ax1, $bx1)}]
    $enc newPath $layer FIXED $rule
    $enc addPoint $x0 $acy 0
    $enc addPoint $x1 $acy 0
  } else {
    $enc end
    odb::dbWire_destroy $wire
    incr n_skip_align
    continue
  }
  $enc end
  $net setWireType FIXED
  incr n_pre
}
puts "preroute_abutment: $n_pre nets pre-routed as FIXED pad-width wires; left to the router: $n_skip_terms multi-terminal (clock etc.), $n_skip_align two-pin but not aligned, $n_skip_layer mixed/unsupported layer"
