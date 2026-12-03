# 2026-11-01 9:10 AM: v11j prep, on v11h's repaired global-route database (before the detailed route).
# v11h routed to 20 flags: 19 edge end-of-line flags beside absorbed slivers, and 1 via (Metal 4 to Metal 5) at the bottom
# edge inside the via blockage over _vsm_io_resp_bits_out_95_bits[2]. v11i dropped the slivers on their own pin but made the
# 480 off-pin slivers obstructions; its route held at 116, 91 of them end-of-line flags against those obstructions: a sliver
# is the shell's wire clipped at the macro outline, so its cut side reads as a wire end that the real wire does not have.
# v11j drops EVERY absorbed edge sliver (under 0.06 um deep at the edge), on or off its pin, and makes no obstructions.
# The shell's real metal there is still checked against the routed macro by chain/exact_shell_check.sh. As in v11i, the
# via blockage over _vsm_io_resp_bits_out_95_bits[2] is removed (that pin's track is blocked at 0.661 um by another shell
# net, and the real metal check found v11h's via there clean).
# Env: SLV_DB (global-route database, rewritten)
read_db $::env(SLV_DB)
set b [ord::get_db_block]; set t [ord::get_db_tech]; set u [[ord::get_db_tech] getDbUnitsPerMicron]
set S [[$b getDieArea] xMax]; set D [expr {int(round(0.06*$u))}]
set drop 0; set kept 0
foreach bt [$b getBTerms] {
  if {[$bt getSigType] ne "SIGNAL"} continue
  set bp [lindex [$bt getBPins] 0]
  # the pin's own edge rectangle (minimum width, touching the edge, longest)
  set main ""
  foreach bx [$bp getBoxes] {
    if {[[$bx getTechLayer] getName] ni {M4 M5} || min([$bx getDX], [$bx getDY]) != [[$bx getTechLayer] getWidth]} continue
    if {[$bx yMin] == 0 || [$bx xMin] == 0 || [$bx xMax] == $S || [$bx yMax] == $S} { if {$main eq "" || max([$bx getDX], [$bx getDY]) > max([$main getDX], [$main getDY])} { set main $bx } }
  }
  if {$main eq ""} { incr kept; continue }
  # (collect first: destroying boxes while iterating the pin's box set is not safe)
  set todo {}
  foreach bx [$bp getBoxes] {
    if {$bx eq $main} continue
    set x0 [$bx xMin]; set y0 [$bx yMin]; set x1 [$bx xMax]; set y1 [$bx yMax]
    if {$x0 == 0} { set d $x1 } elseif {$x1 == $S} { set d [expr {$S-$x0}] } elseif {$y0 == 0} { set d $y1 } elseif {$y1 == $S} { set d [expr {$S-$y0}] } else continue
    if {$d < $D} { lappend todo $bx }
  }
  foreach bx $todo { odb::dbBox_destroy $bx; incr drop }
}
puts "SLIVERS: $drop absorbed edge slivers dropped, none made obstructions ($kept pins with no edge rectangle left alone)"
set bt [$b findBTerm {_vsm_io_resp_bits_out_95_bits[2]}]; set nv 0
if {$bt ne "NULL"} {
  foreach bx [[lindex [$bt getBPins] 0] getBoxes] { if {[$bx yMin] == 0} { set px0 [$bx xMin]; set px1 [$bx xMax] } }
  foreach o [$b getObstructions] { set ob [$o getBBox]
    if {[[$ob getTechLayer] getName] in {V3 V4 V5} && [$ob yMin] == 0 && [$ob xMin] < $px1 && [$ob xMax] > $px0} { odb::dbObstruction_destroy $o; incr nv } }
}
puts "V11J: $nv via blockages removed over _vsm_io_resp_bits_out_95_bits\[2\]"
write_db $::env(SLV_DB)
exit
