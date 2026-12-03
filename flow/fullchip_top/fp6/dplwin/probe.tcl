# Read-only probe of dpl_windows.tcl: the window plan and a full remove-and-restore round trip with no command run.
read_db $::env(ODB_IN)
source [file dirname [info script]]/dpl_windows.tcl
proc rowsig {} { set l {}; foreach r [[ord::get_db_block] getRows] { set bb [$r getBBox]; lappend l "[$bb xMin] [$bb yMin] [$bb xMax] [$bb yMax] [$r getOrient] [$r getSiteCount] [[$r getSite] getName]" }; return [lsort $l] }
proc firm {} { set n 0; foreach i [[ord::get_db_block] getInsts] { if {[$i isFixed]} { incr n } }; return $n }
set s0 [rowsig]; set f0 [firm]
dw::each [list dw::noop]
set s1 [rowsig]; set f1 [firm]
puts "PROBE rows identical after round trip: [expr {$s0 eq $s1}] ([llength $s0] rows); fixed instances $f0 -> $f1"
puts "PROBE DONE"
exit
