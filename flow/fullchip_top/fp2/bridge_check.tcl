# 2026-11-16: geometric check of the macro power bridges (replaces check_power_grid, which ran out of memory at 40 GB on
# 1.5M instances). Recomputes every bridge rectangle exactly as macro_bridge.tcl made it, then for each one:
#   A. the bridge's far end overlaps a top power-grid shape of the SAME net on the SAME layer (it lands on a strap);
#   B. that strap carries at least one via of the same net to a neighboring layer (the strap is part of the grid,
#      not a floating stub between two halos);
#   C. no shape of the OTHER net on that layer overlaps the bridge (no short).
set BR {}
proc _mb_add {net lay ax x0 y0 x1 y1} { lappend ::BR [list $net $lay $ax $x0 $y0 $x1 $y1 $::_mb_iname] }
read_db $::env(ODB)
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
  foreach inst [$_mb_block getInsts] {
    set m [$inst getMaster]; if {![$m isBlock]} continue
    set ::_mb_iname [$inst getName]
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
        if {$x0 - $bx0 < $near} { _mb_add $_mb_net $lay $ax [expr {$bx0 - $_mb_ext}] $y0 $x0 $y1; incr _mb_total }
        if {$bx1 - $x1 < $near} { _mb_add $_mb_net $lay $ax $x1 $y0 [expr {$bx1 + $_mb_ext}] $y1; incr _mb_total }
        continue
      } else {
        if {($y1 - $y0) < ($x1 - $x0)} continue
        if {$y0 > $by0} { _mb_add $_mb_net $lay $ax $x0 [expr {$by0 - $_mb_ext}] $x1 $y0 } else {
          _mb_add $_mb_net $lay $ax $x0 [expr {$by0 - $_mb_ext}] $x1 $by0 }
        if {$y1 < $by1} { _mb_add $_mb_net $lay $ax $x0 $y1 $x1 [expr {$by1 + $_mb_ext}] } else {
          _mb_add $_mb_net $lay $ax $x0 $by1 $x1 [expr {$by1 + $_mb_ext}] }
      }
      incr _mb_total 2
    } }
  }
}
puts "bridge_check recomputed: $_mb_total bridge shapes, reaching [expr {double($_mb_ext) / $_mb_dbu}] um past each macro edge"

# index every power shape on M5..M9 (wires) and every via touching M6/M8/M9, in 20 um buckets
set B 20000
array set W {}; array set V {}
set want {M6 1 M8 1 M9 1}
set nw 0; set nv 0
foreach n {VDD VSS} {
  foreach sw [[$_mb_block findNet $n] getSWires] { foreach b [$sw getWires] {
    set bb [list [$b xMin] [$b yMin] [$b xMax] [$b yMax]]
    if {[$b isVia]} {
      set tv [$b getTechVia]
      if {$tv ne "NULL"} { set ls [list [[$tv getTopLayer] getName] [[$tv getBottomLayer] getName]] } else {
        set bv [$b getBlockVia]; set ls [list [[$bv getTopLayer] getName] [[$bv getBottomLayer] getName]] }
      foreach l $ls { if {![dict exists $want $l]} continue
        for {set i [expr {[lindex $bb 0]/$B}]} {$i <= [lindex $bb 2]/$B} {incr i} { for {set j [expr {[lindex $bb 1]/$B}]} {$j <= [lindex $bb 3]/$B} {incr j} {
          lappend V($n,$l,$i,$j) $bb } }; incr nv }
    } else {
      set l [[$b getTechLayer] getName]; if {![dict exists $want $l]} continue
      for {set i [expr {[lindex $bb 0]/$B}]} {$i <= [lindex $bb 2]/$B} {incr i} { for {set j [expr {[lindex $bb 1]/$B}]} {$j <= [lindex $bb 3]/$B} {incr j} {
        lappend W($n,$l,$i,$j) $bb } }; incr nw
    }
  } }
}
puts "indexed $nw wire shapes and $nv vias on M6/M8/M9"
proc ov {a b} { expr {[lindex $a 0] < [lindex $b 2] && [lindex $b 0] < [lindex $a 2] && [lindex $a 1] < [lindex $b 3] && [lindex $b 1] < [lindex $a 3]} }
proc ovt {a b} { expr {[lindex $a 0] <= [lindex $b 2] && [lindex $b 0] <= [lindex $a 2] && [lindex $a 1] <= [lindex $b 3] && [lindex $b 1] <= [lindex $a 3]} }
proc look {arr n l bb} { upvar #0 $arr A; set B $::B; set out {}
  for {set i [expr {[lindex $bb 0]/$B}]} {$i <= [lindex $bb 2]/$B} {incr i} { for {set j [expr {[lindex $bb 1]/$B}]} {$j <= [lindex $bb 3]/$B} {incr j} {
    if {[info exists A($n,$l,$i,$j)]} { foreach s $A($n,$l,$i,$j) { lappend out $s } } } }
  return [lsort -unique $out] }
set okA 0; set okB 0; set okC 0; set fail {}
array set perm {}
foreach br $BR {
  lassign $br n l ax x0 y0 x1 y1 inst; set bb [list $x0 $y0 $x1 $y1]; set o [expr {$n eq "VDD" ? "VSS" : "VDD"}]
  # the bridge itself is in the index (same net, same layer); a landing strap is a same-net shape that overlaps the bridge
  # and is NOT the bridge itself and is not inside the macro (the pin side abuts, it does not overlap)
  set land {}
  foreach s [look W $n $l $bb] { if {$s eq $bb} continue; if {[ov $s $bb]} { lappend land $s } }
  set a [expr {[llength $land] > 0}]
  set b 0
  foreach s $land { foreach v [look V $n $l $s] { if {[ovt $v $s]} { set b 1; break } }; if {$b} break }
  set c 1
  foreach s [look W $o $l $bb] { if {[ov $s $bb]} { set c 0; break } }
  incr okA $a; incr okB $b; incr okC $c
  if {!($a && $b && $c)} { lappend fail "$inst $n $l A=$a B=$b C=$c bridge=[format {(%.3f %.3f)-(%.3f %.3f)} [expr {$x0/1000.0}] [expr {$y0/1000.0}] [expr {$x1/1000.0}] [expr {$y1/1000.0}]]"
    set k "[[[$_mb_block findInst $inst] getMaster] getName] $n A=$a B=$b C=$c"; if {[info exists perm($k)]} { incr perm($k) } else { set perm($k) 1 } }
}
set N [llength $BR]
puts "BRIDGES $N  A(lands on same-net strap) $okA  B(strap has a via) $okB  C(no short) $okC  failing [llength $fail]"
foreach k [lsort [array names perm]] { puts "  FAILCLASS $k : $perm($k)" }
set f [open [file dirname [info script]]/bridge_check.rpt w]; foreach x $fail { puts $f $x }; close $f
puts BRIDGE_CHECK_DONE
