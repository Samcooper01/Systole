read_lef /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lef/asap7_tech_1x_201209.lef
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp23_s2/results/asap7/Scratchpad/base/3_5_place_dp-failed.odb
set b [ord::get_db_block]
foreach n {_141031_ _137563_} {
  set i [$b findInst $n]
  if {$i eq "NULL"} { puts "PROBE $n not found"; continue }
  set loc [$i getLocation]; set m [[$i getMaster] getName]
  set nets {}; foreach it [$i getITerms] { set nt [$it getNet]; if {$nt ne "NULL"} { lappend nets "[[$it getMTerm] getName]=[$nt getName]" } }
  puts "PROBE $n master $m at [expr {[lindex $loc 0]/1000.0}] [expr {[lindex $loc 1]/1000.0}] um; [lrange $nets 0 5]"
}
set mac [$b findInst acc_subsystem]; if {$mac ne "NULL"} { set bb [$mac getBBox]; puts "PROBE macro bbox [expr {[$bb xMin]/1000.0}] [expr {[$bb yMin]/1000.0}] [expr {[$bb xMax]/1000.0}] [expr {[$bb yMax]/1000.0}]" }
foreach r [$b getRegions] { set bx [lindex [$r getBoundaries] 0]; puts "PROBE region [$r getName] [expr {[$bx xMin]/1000.0}] [expr {[$bx yMin]/1000.0}] [expr {[$bx xMax]/1000.0}] [expr {[$bx yMax]/1000.0}]" }
exit
