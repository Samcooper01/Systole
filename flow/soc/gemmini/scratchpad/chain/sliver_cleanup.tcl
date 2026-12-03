# 2026-11-01 12:40 AM: remove the absorbed edge slivers from the routed macro's pins, then check its routing.
# v11e+ pins carry the frozen shell's same-net wiring inside the footprint (chain/pin_absorb.py), clipped to the macro
# outline. 10,645 of those shapes are slivers under 0.06 um deep at the edge: the shell's wire just touching the outline.
# Clipped, each is a tiny separate shape whose ends read as line ends: all 19 edge end-of-line flags in v11g's route sit
# next to one (e.g. reader_resp_bits_data[720]: a 0.012 um sliver beside pin [36]). 10,118 overlap their own pin (redundant:
# dropped); 527 lie off it (the shell grazing another track or layer) and become obstructions, so they still keep the
# macro's own metal away. Routing is not changed. Then drt::check_drc over the whole macro.
# Env: SLV_DB (routed macro database, rewritten), SLV_RPT (check report)
read_db $::env(SLV_DB)
set b [ord::get_db_block]; set t [ord::get_db_tech]; set u [[ord::get_db_tech] getDbUnitsPerMicron]
set S [[$b getDieArea] xMax]; set D [expr {int(round(0.06*$u))}]
set drop 0; set moved 0
foreach bt [$b getBTerms] {
  if {[$bt getSigType] ne "SIGNAL"} continue
  set bp [lindex [$bt getBPins] 0]
  # the pin's own edge rectangle (minimum width, touching the edge, longest)
  set main ""
  foreach bx [$bp getBoxes] {
    if {[[$bx getTechLayer] getName] ni {M4 M5} || min([$bx getDX], [$bx getDY]) != [[$bx getTechLayer] getWidth]} continue
    if {[$bx yMin] == 0 || [$bx xMin] == 0 || [$bx xMax] == $S || [$bx yMax] == $S} { if {$main eq "" || max([$bx getDX], [$bx getDY]) > max([$main getDX], [$main getDY])} { set main $bx } }
  }
  # (collect first: destroying boxes while iterating the pin's box set is not safe)
  set todo {}
  foreach bx [$bp getBoxes] {
    if {$bx eq $main} continue
    set x0 [$bx xMin]; set y0 [$bx yMin]; set x1 [$bx xMax]; set y1 [$bx yMax]
    if {$x0 == 0} { set d $x1 } elseif {$x1 == $S} { set d [expr {$S-$x0}] } elseif {$y0 == 0} { set d $y1 } elseif {$y1 == $S} { set d [expr {$S-$y0}] } else continue
    if {$d >= $D} continue
    set L [$bx getTechLayer]
    set on [expr {$main ne "" && $L eq [$main getTechLayer] && $x0 < [$main xMax] && $x1 > [$main xMin] && $y0 < [$main yMax] && $y1 > [$main yMin]}]
    lappend todo [list $bx $on $L $x0 $y0 $x1 $y1]
  }
  foreach it $todo {
    lassign $it bx on L x0 y0 x1 y1
    odb::dbBox_destroy $bx
    if {$on} { incr drop } else { odb::dbObstruction_create $b $L $x0 $y0 $x1 $y1; incr moved }
  }
}
puts "SLIVERS: $drop on their own pin dropped, $moved off their pin made obstructions"
write_db $::env(SLV_DB)
set_thread_count 16
drt::check_drc -box [list 0 0 $S $S] -output_file $::env(SLV_RPT)
set n 0; set f [open $::env(SLV_RPT)]; while {[gets $f l] >= 0} { if {[string match "violation type:*" $l]} { incr n } }; close $f
puts "SLIVERS macro check: $n violations"
exit
