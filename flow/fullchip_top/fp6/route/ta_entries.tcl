# ta_entries.tcl (2026-11-18): estimate how many per-track cost entries one track assignment panel worker builds from
# macro obstructions and power shapes (FlexTAWorker::initFixedObjs adds one entry per track a fixed shape covers).
# Panels: horizontal strip y = 1900..(1900+W) um, vertical strip x = env V_X_UM..(3000+W) um, W from env PANEL_UM.
read_db $::env(TA_ODB)
set b [ord::get_db_block]; set dbu [$b getDbUnitsPerMicron]; set W [expr {int($::env(PANEL_UM) * $dbu)}]
set h0 [expr {1900 * $dbu}]; set h1 [expr {$h0 + $W}]; set v0 [expr {($::env(V_X_UM)) * $dbu}]; set v1 [expr {$v0 + $W}]
proc tally {layer x0 y0 x1 y1 who} {
  global h0 h1 v0 v1 cnt ent
  if {[$layer getType] ne "ROUTING"} return
  set ln [$layer getName]; set p [$layer getPitch]; if {$p <= 0} return
  if {[$layer getDirection] eq "HORIZONTAL"} { set a [expr {max($y0, $h0)}]; set z [expr {min($y1, $h1)}]; set k "H $ln $who" } \
  else { set a [expr {max($x0, $v0)}]; set z [expr {min($x1, $v1)}]; set k "V $ln $who" }
  if {$z < $a} return
  dict incr cnt $k; dict incr ent $k [expr {($z - $a) / $p + 1}]
}
set cnt {}; set ent {}
foreach i [$b getInsts] {
  set m [$i getMaster]; if {![$m isBlock]} continue
  # instance box and orientation (macros here are only unrotated or mirrored; master origin is 0 0)
  set bb [$i getBBox]; set X0 [$bb xMin]; set Y0 [$bb yMin]; set X1 [$bb xMax]; set Y1 [$bb yMax]; set o [$i getOrient]
  if {[lsearch {R0 MY MX R180} $o] < 0} { error "unhandled orientation $o on [$i getName]" }
  set fx [expr {$o eq "MY" || $o eq "R180"}]; set fy [expr {$o eq "MX" || $o eq "R180"}]
  foreach ob [$m getObstructions] {
    if {$fx} { set x0 [expr {$X1 - [$ob xMax]}]; set x1 [expr {$X1 - [$ob xMin]}] } else { set x0 [expr {$X0 + [$ob xMin]}]; set x1 [expr {$X0 + [$ob xMax]}] }
    if {$fy} { set y0 [expr {$Y1 - [$ob yMax]}]; set y1 [expr {$Y1 - [$ob yMin]}] } else { set y0 [expr {$Y0 + [$ob yMin]}]; set y1 [expr {$Y0 + [$ob yMax]}] }
    tally [$ob getTechLayer] $x0 $y0 $x1 $y1 macro_obs
  }
}
foreach n [$b getNets] {
  if {![$n isSpecial]} continue
  foreach sw [$n getSWires] { foreach s [$sw getWires] {
    if {[$s isVia]} continue
    tally [$s getTechLayer] [$s xMin] [$s yMin] [$s xMax] [$s yMax] power
  } }
}
set tot 0
foreach k [lsort [dict keys $cnt]] { puts [format "TA %-22s shapes %9d  entries %12d" $k [dict get $cnt $k] [dict get $ent $k]]; incr tot [dict get $ent $k] }
puts "TA total entries (both panels) at panel $::env(PANEL_UM) um: $tot"
