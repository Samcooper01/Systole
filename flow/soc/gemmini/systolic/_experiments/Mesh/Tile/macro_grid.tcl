# Structured 16x16 grid placement for the 256 PE_16384 macros in the Tile.
# The PEs are instantiated in Tile.sv as tile_<row>_<col>, row/col in 0..15.
# We place each on a regular grid and mark it FIRM so the RTL macro placer (which
# ORFS runs right after sourcing this) leaves the grid intact. This matches the
# systolic array's physical nature: local, regular, neighbor-to-neighbor wiring.
#
# Sourced as MACRO_PLACEMENT_TCL during the macro-placement step.

set db    [ord::get_db]
set block [ord::get_db_block]
set dbu   [[$db getTech] getDbUnitsPerMicron]

set N     16
set pitch 50.0 ;# um; PE is 30.599 um, so ~19.4 um routing channel (widened from 40 to
               ;# ease detailed-route congestion into the PE b-operand pins - DRT-0255)
set x0    30.0
set y0    30.0

set placed 0
for {set i 0} {$i < $N} {incr i} {
  for {set j 0} {$j < $N} {incr j} {
    set inst [$block findInst "tile_${i}_${j}"]
    if {$inst eq "NULL" || $inst eq ""} { continue }
    set x [expr {int(($x0 + $j * $pitch) * $dbu)}]
    set y [expr {int(($y0 + $i * $pitch) * $dbu)}]
    $inst setLocation $x $y
    $inst setPlacementStatus FIRM
    incr placed
  }
}
puts "macro_grid.tcl: FIRM-placed $placed / [expr {$N*$N}] PE macros on a ${N}x${N} grid (pitch ${pitch} um)"
