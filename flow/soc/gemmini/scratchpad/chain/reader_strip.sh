#!/bin/bash
# Cell density per 10 um column of the reader's response box beside the accumulator macro's right edge (floorplan
# v7b: x 897..1077, y 1100..1300). wp30 had 40 to 55% in x 897..987 and under 1% beyond. Prints "READER STRIP MAX <pct>".
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; T=$(mktemp --suffix=.tcl)
cat > $T <<TCL
set db [odb::dbDatabase_create]; odb::read_db \$db $1
set b [[\$db getChip] getBlock]; set u [expr {double([[\$db getTech] getDbUnitsPerMicron])}]; array set a {}
foreach i [\$b getInsts] { set m [\$i getMaster]; if {[\$m isBlock] || [\$i isFixed]} continue
  set bb [\$i getBBox]; set x [expr {([\$bb xMin]+[\$bb xMax])/2/\$u}]; set y [expr {([\$bb yMin]+[\$bb yMax])/2/\$u}]
  if {\$x < 897 || \$x >= 1077 || \$y < 1100 || \$y >= 1300} continue
  set k [expr {int((\$x-897)/10)}]; set ar [expr {[\$m getWidth]*[\$m getHeight]/\$u/\$u}]; set a(\$k) [expr {[info exists a(\$k)]?\$a(\$k)+\$ar:\$ar}] }
set mx 0; set l {}
for {set k 0} {\$k < 18} {incr k} { set v [expr {[info exists a(\$k)] ? 100*\$a(\$k)/2000.0 : 0}]; lappend l [format %.0f \$v]; if {\$v > \$mx} { set mx \$v } }
puts "READER STRIP columns (%, 10 um from x 897): \$l"
puts [format "READER STRIP MAX %.0f" \$mx]
TCL
(source $ORFS/env.sh >/dev/null 2>&1; timeout 900 openroad -no_init -exit $T 2>&1 | grep '^READER STRIP'); rm -f $T
