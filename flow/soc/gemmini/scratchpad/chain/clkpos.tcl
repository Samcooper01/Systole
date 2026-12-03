read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp15_try/4_cts.odb
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
foreach bt [$block getBTerms] { if {[$bt getName] eq "clock"} { set b [$bt getBBox]; puts [format "CLOCKPORT %.1f %.1f" [expr {[$b xMin]/double($dbu)}] [expr {[$b yMin]/double($dbu)}]] } }
set die [$block getDieArea]; puts [format "DIE %.1f %.1f" [expr {[$die xMax]/double($dbu)}] [expr {[$die yMax]/double($dbu)}]]
foreach i [$block getInsts] { if {[[$i getMaster] isBlock]} { set b [$i getBBox]; puts [format "MACRO %s %s (%.0f,%.0f)-(%.0f,%.0f)" [$i getName] [[$i getMaster] getName] [expr {[$b xMin]/double($dbu)}] [expr {[$b yMin]/double($dbu)}] [expr {[$b xMax]/double($dbu)}] [expr {[$b yMax]/double($dbu)}]]
  set it [$i findITerm clock]; if {$it eq "NULL"} { set it [$i findITerm clk] }
  if {$it ne "NULL"} { set bb [$it getBBox]; puts [format "   clock pin at (%.1f,%.1f)" [expr {[$bb xMin]/double($dbu)}] [expr {[$bb yMin]/double($dbu)}]] } } }
foreach n {clkbuf_regs_0_core_clock clkbuf_0_clock clkbuf_0_clock_regs sram_clk_split} { set i [$block findInst $n]; if {$i ne "NULL"} { lassign [$i getLocation] x y; puts [format "CELL %s (%.0f,%.0f)" $n [expr {$x/double($dbu)}] [expr {$y/double($dbu)}]] } }
exit
