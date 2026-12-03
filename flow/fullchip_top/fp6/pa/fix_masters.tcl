# fix_masters.tcl (2026-11-17): carry the edited macro abstracts (pa/fix/<Macro>_pafix.lef, obstruction-only edits that
# clear the router's 12 refused pins) into a database. A frozen master's obstructions cannot be deleted in place
# (dbBox destroy returns silently for a master), so: load the edited abstract as a second library holding a master of
# the same name, move every instance onto it, and destroy the old master. Pins are matched by name by the swap.
# Environment: FIX_IN (database in), FIX_OUT (database out).
set P /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
read_db $::env(FIX_IN)
set db [ord::get_db]; set b [ord::get_db_block]
proc bb {i} { set x [$i getBBox]; return "[$x xMin] [$x yMin] [$x xMax] [$x yMax]" }
foreach m {Frontend PTW LoopMatmul AlwaysOutTransposer Scratchpad} {
  set old [$db findMaster $m]
  set oldlib [$old getLib]
  set nobs0 [llength [$old getObstructions]]
  read_lef $P/pa/fix/${m}_pafix.lef
  set new ""
  foreach lib [$db getLibs] { if {[$lib getName] eq "${m}_pafix"} { set new [$lib findMaster $m] } }
  if {$new eq "" || $new eq "NULL"} { error "FIX: no new master for $m" }
  set n 0
  foreach inst [$b getInsts] {
    if {[$inst getMaster] ne $old} { continue }
    set dt [$inst isDoNotTouch]; if {$dt} { $inst setDoNotTouch 0 }
    set bb0 [bb $inst]; set o0 [$inst getOrient]; set st0 [$inst getPlacementStatus]
    if {![$inst swapMaster $new]} { error "FIX: swap failed on [$inst getName]" }
    if {$dt} { $inst setDoNotTouch 1 }
    if {[bb $inst] ne $bb0 || [$inst getOrient] ne $o0 || [$inst getPlacementStatus] ne $st0} { error "FIX: [$inst getName] moved" }
    set nc 0; foreach it [$inst getITerms] { if {[$it getNet] ne "NULL"} { incr nc } }
    puts "FIX $m: [$inst getName] swapped, $nc connected pins, status $st0 orient $o0 dont_touch $dt"
    incr n
  }
  odb::dbMaster_destroy $old
  puts "FIX $m: $n instance(s); obstructions $nobs0 -> [llength [$new getObstructions]]; old library [$oldlib getName] now holds [llength [$oldlib getMasters]] master(s)"
}
write_db $::env(FIX_OUT)
puts "FIX DONE"
