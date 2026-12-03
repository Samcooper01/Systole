read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp35_s2/results/asap7/Scratchpad/base/3_2_place_iop.odb
set b [ord::get_db_block]; set u [expr {double([[ord::get_db_tech] getDbUnitsPerMicron])}]; set m [$b findInst acc_subsystem]; set mb [$m getBBox]; set lo 1e9; set n 0
foreach it [$m getITerms] { if {[$it getSigType] ne "SIGNAL"} continue; set bb [$it getBBox]; if {[$bb yMin] - [$mb yMin] < 1000} { incr n; if {[$bb xMin] < $lo} { set lo [$bb xMin] } } }
set rl 1e9; foreach it [$m getITerms] { if {[$it getSigType] ne "SIGNAL"} continue; set bb [$it getBBox]; if {[$mb xMax] - [$bb xMax] < 1000 && [$bb yMin] < $rl} { set rl [$bb yMin] } }
puts [format "MACRO BOTTOM PINS %d leftmost x %.1f; lowest right-edge pin y %.1f" $n [expr {$lo/$u}] [expr {$rl/$u}]]
exit
