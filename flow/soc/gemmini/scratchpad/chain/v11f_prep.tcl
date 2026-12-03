# 2026-10-31 12:15 PM: v11f = v11e (pins with the shell's same-net wiring absorbed; other-net keep-outs) plus no vias over
# each pin's outer 0.4 um. Against the macro's REAL metal (zero-widening abstract), v11e left ~9 genuine conflicts with the
# frozen shell, all at pins' outer ends: the macro reached its pin with a via inside the shell's wiring zone (0.1-0.3 um
# from the edge) and the via's landing metal, wider than the 0.024 um pin, crowds a shell wire beside it (corner spacing,
# end of line). A cut-layer obstruction over the outer 0.4 um of every pin (the cuts to the layers above and below the
# pin) makes the macro connect at the pin's deep end, past the shell's wiring.
set R /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
read_db $R/5_1_grt.odb
set b [ord::get_db_block]; set t [ord::get_db_tech]; set u [expr {double([$t getDbUnitsPerMicron])}]
set S [[$b getDieArea] xMax]; set D [expr {int(round(0.40*$u))}]; set W [expr {int(round(0.06*$u))}]
set below [dict create M4 V3 M5 V4]; set above [dict create M4 V4 M5 V5]
set n 0; set miss 0
foreach bt [$b getBTerms] {
  if {[$bt getSigType] ne "SIGNAL"} continue
  # the pin's own edge rectangle: on Metal 4 / 5, touching the die edge, minimum width (v11e pins also carry absorbed
  # shell shapes, so it need not be the first box)
  set bx ""
  foreach cand [[lindex [$bt getBPins] 0] getBoxes] {
    set cl [[$cand getTechLayer] getName]
    if {![dict exists $below $cl] || min([$cand getDX], [$cand getDY]) != [[$cand getTechLayer] getWidth]} continue
    if {[$cand yMin] == 0 || [$cand xMin] == 0 || [$cand xMax] == $S || [$cand yMax] == $S} { if {$bx eq "" || max([$cand getDX], [$cand getDY]) > max([$bx getDX], [$bx getDY])} { set bx $cand } }
  }
  if {$bx eq ""} { incr miss; continue }
  set ln [[$bx getTechLayer] getName]
  set x0 [$bx xMin]; set y0 [$bx yMin]; set x1 [$bx xMax]; set y1 [$bx yMax]
  # the pin's outer 0.4 um, widened 0.06 um sideways
  if {$y0 == 0} { set r [list [expr {$x0-$W}] 0 [expr {$x1+$W}] $D] } elseif {$x0 == 0} { set r [list 0 [expr {$y0-$W}] $D [expr {$y1+$W}]] } elseif {$x1 == $S} { set r [list [expr {$S-$D}] [expr {$y0-$W}] $S [expr {$y1+$W}]] } elseif {$y1 == $S} { set r [list [expr {$x0-$W}] [expr {$S-$D}] [expr {$x1+$W}] $S] } else continue
  foreach cl [list [dict get $below $ln] [dict get $above $ln]] {
    odb::dbObstruction_create $b [$t findLayer $cl] {*}$r; incr n
  }
}
puts "V11F: $n cut-layer obstructions over the pins' outer 0.4 um ($miss pins without an edge rectangle)"
write_db $R/5_1_grt.odb
exit
