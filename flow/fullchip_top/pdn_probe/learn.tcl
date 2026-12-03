read_db $::env(ODB)
source [file dirname [info script]]/top_grid.tcl
pdngen
set b [ord::get_db_block]
foreach nn {VDD VSS} {
  set net [$b findNet $nn]
  foreach L {M5 M6 M7 M8 M9} {
    set lo {}
    foreach sw [$net getSWires] { foreach bx [$sw getWires] {
      if {[$bx isVia]} continue
      if {[[$bx getTechLayer] getName] ne $L} continue
      lappend lo [list [$bx xMin] [$bx yMin] [$bx xMax] [$bx yMax]] } }
    set lo [lsort -integer -index 1 [lsort -integer -index 0 $lo]]
    puts "STRAPS $nn $L n=[llength $lo] first: [lrange $lo 0 2]"
  }
}
puts LEARN_DONE
