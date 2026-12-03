read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_place.odb
# every top-level module of the shell: flop count, cell area, median and spread of its flops (wp2 placement)
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
array set n {}; array set a {}; array set xs {}; array set ys {}
foreach i [$block getInsts] {
  set m [$i getMaster]; if {[$m isBlock]} continue
  set nm [$i getName]
  if {![regexp {^([A-Za-z][A-Za-z0-9_]*)[./]} $nm -> top]} { set top "(top-level glue)" }
  set n($top) [expr {[info exists n($top)] ? $n($top)+1 : 1}]
  set a($top) [expr {([info exists a($top)] ? $a($top) : 0.0) + [$m getWidth]*[$m getHeight]/double($dbu*$dbu)}]
  if {[$m isSequential]} { lassign [$i getLocation] x y; lappend xs($top) [expr {$x/$dbu}]; lappend ys($top) [expr {$y/$dbu}] }
}
set l {}; foreach k [array names a] { lappend l [list $k $a($k)] }
foreach e [lsort -real -decreasing -index 1 $l] {
  set k [lindex $e 0]; set f 0; set loc ""
  if {[info exists ys($k)]} { set f [llength $ys($k)]; set yy [lsort -real $ys($k)]; set xx [lsort -real $xs($k)]
    set loc [format "x %4.0f/%4.0f/%4.0f  y %4.0f/%4.0f/%4.0f" [lindex $xx [expr {$f/20}]] [lindex $xx [expr {$f/2}]] [lindex $xx [expr {$f*19/20}]] [lindex $yy [expr {$f/20}]] [lindex $yy [expr {$f/2}]] [lindex $yy [expr {$f*19/20}]]] }
  puts [format "MOD %-34s cells %7d  area %7.0f um2  flops %6d  %s" $k $n($k) [lindex $e 1] $f $loc]
}
exit
