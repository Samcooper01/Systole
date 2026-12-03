#!/bin/bash
# Count movable standard cells whose centre is in the corner box x 870..1079, y 1100..1128 (floorplan v6, under the
# accumulator macro's bottom-right), the slot where wp27's detailed route stalled. Prints "CORNER COUNT <n> ...".
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; T=$(mktemp --suffix=.tcl)
cat > $T <<TCL
set db [odb::dbDatabase_create]; odb::read_db \$db $1
set b [[\$db getChip] getBlock]; set u [expr {double([[\$db getTech] getDbUnitsPerMicron])}]; set n 0; set f 0
foreach i [\$b getInsts] { set m [\$i getMaster]; if {[\$m isBlock]} continue
  set bb [\$i getBBox]; set x [expr {([\$bb xMin]+[\$bb xMax])/2/\$u}]; set y [expr {([\$bb yMin]+[\$bb yMax])/2/\$u}]
  if {\$x>=870 && \$x<1079 && \$y>=1100 && \$y<1128} { if {[\$i isFixed]} {incr f} else {incr n} } }
puts "CORNER COUNT \$n movable cells (and \$f fixed) in x 870..1079, y 1100..1128"
TCL
(source $ORFS/env.sh >/dev/null 2>&1; timeout 900 openroad -no_init -exit $T 2>&1 | grep '^CORNER COUNT'); rm -f $T
