# 2026-10-28 11:15 PM: put the v9 fake abstract (accsub_fake_v9pins: bottom row x 14..651, right edge up 30 um) under the
# accumulator macro instance of an existing placed database, so a placement made with v8 pins (wp34: typical +80 ps)
# can be reused instead of a new global placement (wp35's put memory 2's read-enable gates and its write queue on
# opposite sides of the memory: -69 ps). Usage: openroad swap_macro_v9.tcl with SWAP_DB set to the database to rewrite.
read_db $::env(SWAP_DB)
read_lef -library /home/sam/Geetus2.0/Systole/flow/_probe/accsub_fake_v9pins/AccumulatorSubsystem_v9.lef
set db [ord::get_db]; set b [ord::get_db_block]; set u [expr {double([[ord::get_db_tech] getDbUnitsPerMicron])}]
set new ""; foreach lib [$db getLibs] { if {[$lib getName] eq "AccumulatorSubsystem_v9"} { set new [$lib findMaster AccumulatorSubsystem] } }
if {$new eq "" || $new eq "NULL"} { puts "SWAP ERROR: v9 master not loaded"; exit 1 }
set inst [$b findInst acc_subsystem]
if {![$inst swapMaster $new]} { puts "SWAP ERROR: swapMaster refused"; exit 1 }
set mb [$inst getBBox]; set lo 1e9; set rl 1e9
foreach it [$inst getITerms] { if {[$it getSigType] ne "SIGNAL"} continue; set bb [$it getBBox]
  if {[$bb yMin] - [$mb yMin] < 1000 && [$bb xMin] < $lo} { set lo [$bb xMin] }
  if {[$mb xMax] - [$bb xMax] < 1000 && [$bb yMin] < $rl} { set rl [$bb yMin] } }
puts [format "SWAP DONE master lib %s; leftmost bottom pin x %.1f; lowest right-edge pin y %.1f" [[[$inst getMaster] getLib] getName] [expr {$lo/$u}] [expr {$rl/$u}]]
write_db $::env(SWAP_DB)
exit
