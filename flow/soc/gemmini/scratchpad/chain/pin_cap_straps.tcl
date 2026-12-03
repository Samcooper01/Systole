# 2026-10-30 7:10 PM: v11c's resumed route (bottom pins at 0.95 um) fell to 265 by pass 6, but ~226 were the block's own
# wires for pins whose track lines up with a Metal 5 power strap's edge (straps start at 1.057 um): with the pin
# ending at 0.95 um the macro has only ~0.1 um to turn off the track and it shorts / crowds the strap. v11a (0.244 um
# pins) routed those fine with 0.8 um of room. Every bottom Metal 5 signal pin within 0.2 um (laterally) of a Metal 5
# power shape is cut back to 0.60 um (still past most of the shell's wiring, 0.1-0.5 um inside); the others keep
# 0.95 um. Rewrites the global-route database in place (the 0.95 um version kept as 5_1_grt.v11c_095.odb).
set R /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
read_db $R/5_1_grt.odb
set b [ord::get_db_block]; set u [[ord::get_db_tech] getDbUnitsPerMicron]
set cap [expr {int(round(0.60 * $u))}]; set near [expr {int(round(0.20 * $u))}]
set straps {}
foreach n {VDD VSS} { foreach sw [[$b findNet $n] getSWires] { foreach sb [$sw getWires] {
  if {![$sb isVia] && [[$sb getTechLayer] getName] eq "M5"} { lappend straps [list [$sb xMin] [$sb xMax]] } } } }
set n 0
foreach bt [$b getBTerms] {
  if {[$bt getSigType] ne "SIGNAL"} continue
  foreach bp [$bt getBPins] { foreach bx [$bp getBoxes] {
    if {[[$bx getTechLayer] getName] ne "M5" || [$bx yMin] != 0 || [$bx yMax] <= $cap} continue
    set x0 [$bx xMin]; set x1 [$bx xMax]; set hit 0
    foreach s $straps { lassign $s a c; if {$x1 > $a - $near && $x0 < $c + $near} { set hit 1; break } }
    if {!$hit} continue
    set L [$bx getTechLayer]
    odb::dbBox_destroy $bx; odb::dbBox_create $bp $L $x0 0 $x1 $cap; incr n
  } }
}
puts "PIN CAP STRAPS: $n bottom Metal 5 pins near a power strap cut back to 0.60 um ([llength $straps] strap shapes)"
write_db $R/5_1_grt.odb
exit
