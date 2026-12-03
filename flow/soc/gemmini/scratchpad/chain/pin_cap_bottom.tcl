# 2026-10-30 3:45 PM: v11c's detailed route stalled at ~615 (pass 5: ~560 of 658 were the extended bottom Metal 5 pins
# against the block's own Metal 5 power straps, 1.0 to 1.5 um deep: a pin running beside a 0.12 um strap needs more
# side spacing than the 0.08 um the extension hook left). Every bottom-edge Metal 5 signal pin longer than 0.95 um is
# cut back to 0.95 um, before the straps begin (rows start ~1.08 um); still past most of the shell's wiring
# (0.1 to 0.5 um inside). Side pins (Metal 4, no straps) keep their extension. Rewrites the global-route database
# in place (the original kept as 5_1_grt.v11c_long.odb); the detailed route reruns from it.
set R /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
read_db $R/5_1_grt.odb
set b [ord::get_db_block]; set u [[ord::get_db_tech] getDbUnitsPerMicron]; set cap [expr {int(round(0.95 * $u))}]
set n 0
foreach bt [$b getBTerms] {
  if {[$bt getSigType] ne "SIGNAL"} continue
  foreach bp [$bt getBPins] { foreach bx [$bp getBoxes] {
    if {[[$bx getTechLayer] getName] ne "M5" || [$bx yMin] != 0 || [$bx yMax] <= $cap} continue
    set L [$bx getTechLayer]; set x0 [$bx xMin]; set x1 [$bx xMax]
    odb::dbBox_destroy $bx; odb::dbBox_create $bp $L $x0 0 $x1 $cap; incr n
  } }
}
puts "PIN CAP: $n bottom Metal 5 pins cut back to 0.95 um"
write_db $R/5_1_grt.odb
exit
