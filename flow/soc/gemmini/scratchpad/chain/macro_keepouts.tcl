# 2026-10-30 7 AM: PRE_GLOBAL_ROUTE_TCL for the v11b AccumulatorSubsystem: the block's own edge blockage hook, then the
# frozen shell's metal inside the macro footprint as routing obstructions, so the macro's own wires avoid it.
# The shell (wp35e) was routed against the fake v11 abstract, whose 3 um edge band carried the 0025 macro's
# obstructions; it routed through the gaps, and the v11 macro's metal landed in some (13,615 violations, of which
# 12,393 sit on these shapes and 1,236 are same-net pin-end artifacts; chain/shell_realv11_drc.rpt,
# chain/pin_end_samenet.py). chain/shell_keepouts.txt (chain/shell_intrusions.py): Metal 2..7 shapes, macro-local um,
# without the shell's connections onto the macro's own pins. Each is used as drawn (clipped to the die): the router
# applies spacing and end-of-line rules to an obstruction as to metal, and widening by twice the spacing (the first
# draft) would have covered the next track, i.e. the macro's own pins beside a shell wire. The rectangles are written to
# chain/macro_keepouts_created.txt so the export can remove exactly these before the abstract is written (the shell
# metal must not come back to it as macro obstructions).
source /home/sam/Geetus2.0/Systole/flow/common/edge_blockage_all.tcl
set _b [ord::get_db_block]; set _t [ord::get_db_tech]; set _u [expr {double([$_t getDbUnitsPerMicron])}]
set _die [$_b getDieArea]
array set _bloat {M2 0 M3 0 M4 0 M5 0 M6 0 M7 0}
set _f [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/shell_keepouts.txt]
set _o [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/macro_keepouts_created.txt w]
set _n 0
while {[gets $_f _l] >= 0} {
  lassign $_l _ly _x0 _y0 _x1 _y1
  set _layer [$_t findLayer $_ly]; set _g $_bloat($_ly)
  set _a [expr {max([$_die xMin], int(round(($_x0 - $_g) * $_u)))}]; set _c [expr {min([$_die xMax], int(round(($_x1 + $_g) * $_u)))}]
  set _bb [expr {max([$_die yMin], int(round(($_y0 - $_g) * $_u)))}]; set _d [expr {min([$_die yMax], int(round(($_y1 + $_g) * $_u)))}]
  if {$_c <= $_a || $_d <= $_bb} continue
  odb::dbObstruction_create $_b $_layer $_a $_bb $_c $_d
  puts $_o "$_ly $_a $_bb $_c $_d"
  incr _n
}
close $_f; close $_o
puts "SHELL KEEPOUTS created $_n routing obstructions from the frozen shell's metal (Metal 2..7)"
