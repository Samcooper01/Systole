# 2026-11-15 night: same-layer power bridges from the chip top's power grid onto every hardened macro's power pins.
# Generalizes flow/common/mesh_m9_bridge.tcl (the proven Mesh technique) to three cases on the flat top:
#   - small hardened blocks: horizontal Metal 6 power pins inset about 1 to 12 um from the block's left and right edges,
#     under a Metal 7 obstruction covering about 95% of the block, so no via from above can reach them;
#   - the Scratchpad shell: Metal 8 power pins on its left and right edges (its own horizontal Metal 8 straps);
#   - the Mesh: full-height vertical Metal 9 power straps reaching its bottom and top edges.
# The top's straps on that layer are cut at each macro's halo. The macros are placed so the pins sit exactly on the top's
# strap lines (place_aligned.py), and each bridge is a copy of the pin's cross-section running from the pin's end out
# past the macro edge by BRIDGE_EXT um, through the halo, onto the cut end of the top strap. It ABUTS the pin rather
# than overlapping it (overlapping a macro power pin crashed the detailed router's pin access: mesh_m9_bridge.tcl).
# Same net by construction, so a bridge cannot short to its own strap; it is checked against everything else by DRC.
set _mb_block [ord::get_db_block]
set _mb_tech  [ord::get_db_tech]
set _mb_dbu   [$_mb_tech getDbUnitsPerMicron]
set _mb_ext   [expr {int([expr {[info exists ::env(BRIDGE_EXT)] ? $::env(BRIDGE_EXT) : 14.0}] * $_mb_dbu)}]
# master name pattern -> layer and the axis the pins run along (h: extend in x, v: extend in y)
set _mb_rules {
  {^(MeshInt128)$}           M9 v
  {^(Scratchpad)$}           M8 h
  {^(Rocket|FPU|DCache|Frontend|PTW|VectorBackend|VectorMemUnit|LoopConv|LoopMatmul|AlwaysOutTransposer|ReservationStation|DTLB_2|CLINT|TLDebugModuleInner|TLPLIC|DecoupledSerialPhy)$} M6 h
}
proc _mb_xform {inst x0 y0 x1 y1} {
  # macro coordinates -> chip coordinates for R0 and MY (the only orientations the bridged macros use)
  set o [$inst getOrient]; lassign [$inst getLocation] ox oy
  set w [[$inst getMaster] getWidth]
  switch $o {
    R0 { return [list [expr {$ox + $x0}] [expr {$oy + $y0}] [expr {$ox + $x1}] [expr {$oy + $y1}]] }
    MY { return [list [expr {$ox + $w - $x1}] [expr {$oy + $y0}] [expr {$ox + $w - $x0}] [expr {$oy + $y1}]] }
    default { error "macro_bridge: [$inst getName] orientation $o is not handled (use R0 or MY)" }
  }
}
set _mb_total 0
foreach _mb_net {VDD VSS} {
  set net [$_mb_block findNet $_mb_net]
  set sws [$net getSWires]
  set sw [expr {[llength $sws] ? [lindex $sws 0] : [odb::dbSWire_create $net ROUTED]}]
  foreach inst [$_mb_block getInsts] {
    set m [$inst getMaster]; if {![$m isBlock]} continue
    set rule {}
    foreach {pat lay ax} $_mb_rules { if {[regexp $pat [$m getName]]} { set rule [list $lay $ax] } }
    if {$rule eq {}} continue
    lassign $rule lay ax; set tl [$_mb_tech findLayer $lay]
    set mt [$m findMTerm $_mb_net]; if {$mt eq "NULL"} continue
    lassign [list [[$inst getBBox] xMin] [[$inst getBBox] yMin] [[$inst getBBox] xMax] [[$inst getBBox] yMax]] bx0 by0 bx1 by1
    foreach mp [$mt getMPins] { foreach g [$mp getGeometry] {
      if {[[$g getTechLayer] getName] ne $lay} continue
      lassign [_mb_xform $inst [$g xMin] [$g yMin] [$g xMax] [$g yMax]] x0 y0 x1 y1
      if {$ax eq "h"} {
        # a horizontal strap (small blocks: nearly the full width, inset 1 to 12 um) or an edge stub (the shell's Metal 8
        # pins: 0.04 um wide, 0.4 um tall, on the left and right edges): thin in y either way. Bridge from each end that
        # lies within 15 um of a macro edge out through that edge.
        if {($y1 - $y0) > int(0.5 * $_mb_dbu)} continue
        set near [expr {int(15 * $_mb_dbu)}]
        if {$x0 - $bx0 < $near} { odb::dbSBox_create $sw $tl [expr {$bx0 - $_mb_ext}] $y0 $x0 $y1 STRIPE; incr _mb_total }
        if {$bx1 - $x1 < $near} { odb::dbSBox_create $sw $tl $x1 $y0 [expr {$bx1 + $_mb_ext}] $y1 STRIPE; incr _mb_total }
        continue
      } else {
        if {($y1 - $y0) < ($x1 - $x0)} continue
        if {$y0 > $by0} { odb::dbSBox_create $sw $tl $x0 [expr {$by0 - $_mb_ext}] $x1 $y0 STRIPE } else {
          odb::dbSBox_create $sw $tl $x0 [expr {$by0 - $_mb_ext}] $x1 $by0 STRIPE }
        if {$y1 < $by1} { odb::dbSBox_create $sw $tl $x0 $y1 $x1 [expr {$by1 + $_mb_ext}] STRIPE } else {
          odb::dbSBox_create $sw $tl $x0 $by1 $x1 [expr {$by1 + $_mb_ext}] STRIPE }
      }
      incr _mb_total 2
    } }
  }
}
puts "macro_bridge: $_mb_total bridge shapes, reaching [expr {double($_mb_ext) / $_mb_dbu}] um past each macro edge"
