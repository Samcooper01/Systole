# 2026-10-29 (from swap_macro_v9.tcl): put a fake accumulator abstract under the macro instance of an existing placed
# database, so a placement can be reused across pin iterations that keep the pin centres close. SWAP_DB is the database
# to rewrite; SWAP_LEF is the abstract, whose file name (without .lef) becomes the library name and must be unique.
read_db $::env(SWAP_DB)
read_lef -library $::env(SWAP_LEF)
set libname [file rootname [file tail $::env(SWAP_LEF)]]
set db [ord::get_db]; set b [ord::get_db_block]; set u [expr {double([[ord::get_db_tech] getDbUnitsPerMicron])}]
set new ""; foreach lib [$db getLibs] { if {[$lib getName] eq $libname} { set new [$lib findMaster AccumulatorSubsystem] } }
if {$new eq "" || $new eq "NULL"} { puts "SWAP ERROR: master not loaded from $libname"; exit 1 }
set inst [$b findInst acc_subsystem]
if {![$inst swapMaster $new]} { puts "SWAP ERROR: swapMaster refused"; exit 1 }
set mb [$inst getBBox]; set lo 1e9; set rl 1e9; set wmax 0
foreach it [$inst getITerms] { if {[$it getSigType] ne "SIGNAL"} continue; set bb [$it getBBox]
  if {[$bb yMin] - [$mb yMin] < 1000} { if {[$bb xMin] < $lo} { set lo [$bb xMin] }; if {[$bb dx] > $wmax} { set wmax [$bb dx] } }
  if {[$mb xMax] - [$bb xMax] < 1000 && [$bb yMin] < $rl} { set rl [$bb yMin] } }
puts [format "SWAP DONE master lib %s; leftmost bottom pin x %.3f; widest bottom pin %.3f um; lowest right-edge pin y %.1f" [[[$inst getMaster] getLib] getName] [expr {$lo/$u}] [expr {$wmax/$u}] [expr {$rl/$u}]]
write_db $::env(SWAP_DB)
exit
