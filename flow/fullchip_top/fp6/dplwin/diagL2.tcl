# Read-only: macro boxes left of x 1700 um, and for the failing cells on the Scratchpad: nearest edge and distance.
read_db $::env(ODB_IN)
set block [ord::get_db_block]; set u [expr {double([$block getDbUnitsPerMicron])}]
foreach i [$block getInsts] { if {[[$i getMaster] isBlock]} { set bb [$i getBBox]
  puts [format "DIAG macro %-22s %9.3f %9.3f %9.3f %9.3f %s" [[$i getMaster] getName] [expr {[$bb xMin]/$u}] [expr {[$bb yMin]/$u}] [expr {[$bb xMax]/$u}] [expr {[$bb yMax]/$u}] [$i getOrient]]
  if {[[$i getMaster] getName] eq "Scratchpad"} { set sp [list [$bb xMin] [$bb yMin] [$bb xMax] [$bb yMax]] } } }
lassign $sp a b c d
set fh [open $::env(FAIL)]; set names [split [string trim [read $fh]] "\n"]; close $fh
array set e {}; array set dist {}
foreach nm $names { set i [$block findInst $nm]; if {$i eq "NULL"} continue
  set bb [$i getBBox]; set x [expr {([$bb xMin]+[$bb xMax])/2}]; set y [expr {([$bb yMin]+[$bb yMax])/2}]
  if {$x < $a || $x > $c || $y < $b || $y > $d} { set k "off the Scratchpad"; set dd 0 } else {
    set k left; set dd [expr {$x-$a}]; if {$c-$x < $dd} {set k right; set dd [expr {$c-$x}]}; if {$y-$b < $dd} {set k bottom; set dd [expr {$y-$b}]}; if {$d-$y < $dd} {set k top; set dd [expr {$d-$y}]} }
  if {![info exists e($k)]} {set e($k) 0; set dist($k) 0}; incr e($k); if {$dd > $dist($k)} {set dist($k) $dd} }
foreach k [array names e] { puts [format "DIAG failing, nearest Scratchpad edge %s: %d cells, farthest %.1f um inside" $k $e($k) [expr {$dist($k)/$u}]] }
# every movable cell on the Scratchpad box
set n 0; set ar 0.0
foreach i [$block getInsts] { if {[$i isFixed]} continue; set bb [$i getBBox]; set x [expr {([$bb xMin]+[$bb xMax])/2}]; set y [expr {([$bb yMin]+[$bb yMax])/2}]
  if {$x >= $a && $x <= $c && $y >= $b && $y <= $d} { incr n; set ar [expr {$ar + ([$bb xMax]-[$bb xMin])/$u*([$bb yMax]-[$bb yMin])/$u}] } }
puts [format "DIAG movable cells with centre on the Scratchpad box: %d, area %.1f um2" $n $ar]
puts "DIAG DONE"; exit
