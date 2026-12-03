# 2026-10-31 10:35 PM: v11h = v11g minus the via blockages over pins that were never extended. v11f/v11g's cut-layer
# obstructions cover each pin's outer 0.4 um; on the 583 pins kept at their original 0.244 um (another shell net just ahead)
# that is longer than the pin, so the macro cannot put a via anywhere on the pin, has to continue straight along the track,
# and runs into the neighbouring bit's absorbed shell wiring: all 7 macro-internal Metal 5 shorts in v11g (e.g.
# _vsm_io_resp_bits_out_27_bits[3] vs _26_bits[6] at (46.03, 0.48-0.56)). Extended pins keep their blockage.
set D $::env(V11H_DB)
read_db $D
set b [ord::get_db_block]; set u [[ord::get_db_tech] getDbUnitsPerMicron]
set S [[$b getDieArea] xMax]; set short [expr {int(round(0.5*$u))}]; set W [expr {int(round(0.06*$u))}]
# the outer-0.4 um windows of short pins (as v11f_prep.tcl drew them)
set wins {}
foreach bt [$b getBTerms] {
  if {[$bt getSigType] ne "SIGNAL"} continue
  set bx ""
  foreach cand [[lindex [$bt getBPins] 0] getBoxes] {
    set cl [[$cand getTechLayer] getName]
    if {$cl ni {M4 M5} || min([$cand getDX], [$cand getDY]) != [[$cand getTechLayer] getWidth]} continue
    if {[$cand yMin] == 0 || [$cand xMin] == 0 || [$cand xMax] == $S || [$cand yMax] == $S} { if {$bx eq "" || max([$cand getDX], [$cand getDY]) > max([$bx getDX], [$bx getDY])} { set bx $cand } }
  }
  if {$bx eq "" || max([$bx getDX], [$bx getDY]) >= $short} continue
  lappend wins [list [expr {[$bx xMin]-$W}] [expr {[$bx yMin]-$W}] [expr {[$bx xMax]+$W}] [expr {[$bx yMax]+$W}]]
}
set n 0
foreach o [$b getObstructions] {
  set ob [$o getBBox]; set ln [[$ob getTechLayer] getName]
  if {$ln ni {V3 V4 V5}} continue
  foreach w $wins { lassign $w a c d e
    if {[$ob xMin] < $d && [$ob xMax] > $a && [$ob yMin] < $e && [$ob yMax] > $c} { odb::dbObstruction_destroy $o; incr n; break } }
}
puts "V11H: [llength $wins] short pins; $n via blockages over them removed"
write_db $D
exit
