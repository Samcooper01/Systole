read_db $::env(ODB)
set b [ord::get_db_block]; set u [[ord::get_db_tech] getDbUnitsPerMicron]
set nstd 0; set area 0.0; set nmac 0
foreach i [$b getInsts] {
  set m [$i getMaster]
  if {[$m isBlock]} {
    set bb [$i getBBox]; incr nmac
    puts [format "MACRO %s %s %s %.3f %.3f %.3f %.3f" [$m getName] [$i getName] [$i getOrient] [expr {[$bb xMin]/double($u)}] [expr {[$bb yMin]/double($u)}] [expr {[$bb xMax]/double($u)}] [expr {[$bb yMax]/double($u)}]]
  } else { incr nstd; set area [expr {$area + [$m getWidth]*[$m getHeight]/double($u*$u)}] }
}
set d [$b getDieArea]
puts [format "DIE %.1f %.1f STD %d STDAREA %.0f MACROS %d ROWS %d NETS %d BTERMS %d" [expr {[$d dx]/double($u)}] [expr {[$d dy]/double($u)}] $nstd $area $nmac [llength [$b getRows]] [llength [$b getNets]] [llength [$b getBTerms]]]
exit
