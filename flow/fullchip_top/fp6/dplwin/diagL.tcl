# Read-only: where are the cells that failed in window L? 2D histogram (100 um bins), masters, and whether each sits on a macro.
read_db $::env(ODB_IN)
set block [ord::get_db_block]; set u [expr {double([$block getDbUnitsPerMicron])}]
set macs {}
foreach i [$block getInsts] { if {[[$i getMaster] isBlock]} { set bb [$i getBBox]; lappend macs [list [$bb xMin] [$bb yMin] [$bb xMax] [$bb yMax] [$i getName] [[$i getMaster] getName]] } }
puts "DIAG macros [llength $macs]"
set fh [open $::env(FAIL)]; set names [split [string trim [read $fh]] "\n"]; close $fh
array set h {}; array set ms {}; array set om {}; set onmac 0; set area 0.0
foreach nm $names { set i [$block findInst $nm]; if {$i eq "NULL"} { puts "DIAG missing $nm"; continue }
  set bb [$i getBBox]; set x [expr {([$bb xMin]+[$bb xMax])/2}]; set y [expr {([$bb yMin]+[$bb yMax])/2}]
  set area [expr {$area + ([$bb xMax]-[$bb xMin])/$u*([$bb yMax]-[$bb yMin])/$u}]
  set k [format "x %4d y %4d" [expr {int($x/$u/100)*100}] [expr {int($y/$u/100)*100}]]; if {![info exists h($k)]} {set h($k) 0}; incr h($k)
  set m [[$i getMaster] getName]; if {![info exists ms($m)]} {set ms($m) 0}; incr ms($m)
  foreach mc $macs { lassign $mc a b c d n mm; if {$x >= $a && $x <= $c && $y >= $b && $y <= $d} { incr onmac; if {![info exists om($mm)]} {set om($mm) 0}; incr om($mm); break } } }
puts [format "DIAG failing cells listed %d, area %.1f um2, centre on a macro %d" [llength $names] $area $onmac]
foreach k [array names om] { puts "DIAG on macro $k: $om($k)" }
set l {}; foreach k [array names h] { lappend l [list $h($k) $k] }; foreach e [lrange [lsort -integer -decreasing -index 0 $l] 0 24] { puts "DIAG bin $e" }
set l {}; foreach k [array names ms] { lappend l [list $ms($k) $k] }; foreach e [lrange [lsort -integer -decreasing -index 0 $l] 0 7] { puts "DIAG failing master $e" }
puts "DIAG DONE"; exit
