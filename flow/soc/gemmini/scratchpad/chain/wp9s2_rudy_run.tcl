read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_place.odb
set TAG wp9s2
set REGIONS {channel {0 734 936 1043} left_side {0 1053 110 1742} right_side {819 1053 936 1742}}
# RUDY (Rectangular Uniform wire DensitY) routing-demand estimate on a placed database (2026-10-21).
# Each signal net's wirelength (half-perimeter of its pin bounding box) is spread uniformly over that
# box and summed into BIN x BIN um bins; demand / supply per bin, where supply is the track density of
# Metal 2 to Metal 7 (sum of 1/pitch, um of track per um2). Bins mostly under a macro are left out of
# the statistics. A ratio near 1 means the bin's estimated wire fills every track; real routers need
# headroom for vias and pin access, so a region whose p90 is well above about 0.7 is a routing risk.
# Expects the database loaded; optional TAG names the report lines.
if {![info exists TAG]} { set TAG rudy }
set BIN 20.0
set block [ord::get_db_block]
set tech [ord::get_db_tech]
set dbu [$tech getDbUnitsPerMicron]
set supply 0.0
foreach L {M2 M3 M4 M5 M6 M7} {
  set lay [$tech findLayer $L]
  set supply [expr {$supply + double($dbu) / [$lay getPitch]}]
}
set die [$block getDieArea]
set W [expr {[$die xMax] / double($dbu)}]; set H [expr {[$die yMax] / double($dbu)}]
set NX [expr {int(ceil($W / $BIN))}]; set NY [expr {int(ceil($H / $BIN))}]
# macro coverage per bin
array set mac {}
foreach inst [$block getInsts] {
  if {![[$inst getMaster] isBlock]} continue
  set b [$inst getBBox]
  set x0 [expr {[$b xMin]/double($dbu)}]; set y0 [expr {[$b yMin]/double($dbu)}]; set x1 [expr {[$b xMax]/double($dbu)}]; set y1 [expr {[$b yMax]/double($dbu)}]
  for {set i [expr {int($x0/$BIN)}]} {$i <= int($x1/$BIN) && $i < $NX} {incr i} {
    for {set j [expr {int($y0/$BIN)}]} {$j <= int($y1/$BIN) && $j < $NY} {incr j} {
      set ox [expr {min($x1, ($i+1)*$BIN) - max($x0, $i*$BIN)}]; set oy [expr {min($y1, ($j+1)*$BIN) - max($y0, $j*$BIN)}]
      if {$ox > 0 && $oy > 0} { set k "$i,$j"; set mac($k) [expr {([info exists mac($k)] ? $mac($k) : 0.0) + $ox*$oy}] }
    }
  }
}
# demand
array set dem {}
set nn 0
foreach net [$block getNets] {
  set st [$net getSigType]
  if {$st eq "POWER" || $st eq "GROUND" || $st eq "CLOCK"} continue
  if {[llength [$net getITerms]] + [llength [$net getBTerms]] < 2} continue
  set r [$net getTermBBox]
  set x0 [expr {[$r xMin]/double($dbu)}]; set y0 [expr {[$r yMin]/double($dbu)}]; set x1 [expr {[$r xMax]/double($dbu)}]; set y1 [expr {[$r yMax]/double($dbu)}]
  set w [expr {$x1 - $x0}]; set h [expr {$y1 - $y0}]
  if {$w + $h <= 0} continue
  if {$w < 1.0} { set c [expr {($x0+$x1)/2.0}]; set x0 [expr {$c-0.5}]; set x1 [expr {$c+0.5}]; set w 1.0 }
  if {$h < 1.0} { set c [expr {($y0+$y1)/2.0}]; set y0 [expr {$c-0.5}]; set y1 [expr {$c+0.5}]; set h 1.0 }
  set d [expr {($w + $h) / ($w * $h)}]
  incr nn
  for {set i [expr {max(0,int($x0/$BIN))}]} {$i <= int($x1/$BIN) && $i < $NX} {incr i} {
    set ox [expr {min($x1, ($i+1)*$BIN) - max($x0, $i*$BIN)}]
    if {$ox <= 0} continue
    for {set j [expr {max(0,int($y0/$BIN))}]} {$j <= int($y1/$BIN) && $j < $NY} {incr j} {
      set oy [expr {min($y1, ($j+1)*$BIN) - max($y0, $j*$BIN)}]
      if {$oy <= 0} continue
      set k "$i,$j"; set dem($k) [expr {([info exists dem($k)] ? $dem($k) : 0.0) + $d*$ox*$oy}]
    }
  }
}
# regions (x0 y0 x1 y1 in um)
# REGIONS (name {x0 y0 x1 y1} ...) may be set by the caller for another floorplan; default: floorplan v3
if {[info exists REGIONS]} { set regions [concat $REGIONS [list die [list 0 0 $W $H]]] } else {
set regions [list \
  channel   [list 0 734 $W 870] \
  left_side [list 0 880 110 1569] \
  top_band  [list 0 1579 $W $H] \
  die       [list 0 0 $W $H]] }
puts [format "RUDY %s supply %.1f um/um2 (M2-M7), %d nets, %d um bins; ratio = demand / supply on bins less than half under a macro" $TAG $supply $nn [expr {int($BIN)}]]
foreach {name box} $regions {
  lassign $box rx0 ry0 rx1 ry1
  set v {}
  for {set i 0} {$i < $NX} {incr i} {
    for {set j 0} {$j < $NY} {incr j} {
      set cx [expr {($i+0.5)*$BIN}]; set cy [expr {($j+0.5)*$BIN}]
      if {$cx < $rx0 || $cx > $rx1 || $cy < $ry0 || $cy > $ry1} continue
      set k "$i,$j"
      if {[info exists mac($k)] && $mac($k) > 0.5*$BIN*$BIN} continue
      lappend v [expr {([info exists dem($k)] ? $dem($k) : 0.0) / ($BIN*$BIN) / $supply}]
    }
  }
  set n [llength $v]; if {!$n} { puts "RUDY $TAG $name: no bins"; continue }
  set v [lsort -real $v]; set s 0.0; foreach x $v { set s [expr {$s+$x}] }
  set over 0; foreach x $v { if {$x > 0.7} { incr over } }
  puts [format "RUDY %-4s %-9s bins %4d  mean %.2f  p50 %.2f  p90 %.2f  p99 %.2f  max %.2f  bins>0.7: %d" $TAG $name $n [expr {$s/$n}] [lindex $v [expr {$n/2}]] [lindex $v [expr {$n*9/10}]] [lindex $v [expr {$n*99/100}]] [lindex $v end] $over]
}
