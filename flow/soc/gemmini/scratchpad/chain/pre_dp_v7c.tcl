# 2026-10-27 9:45 PM (v7c): PRE_DETAIL_PLACE for floorplan v7b. Spread the reader's response side across the whole
# width of its box before legalizing.
# wp30 (v7b) global placement packed the reader beat packer (about 73,000 cells of wide multiplexing, wiring heavy) and
# the response store into x 897..987, against the accumulator macro's right edge (its 2,394 pins pull them there), at
# 40 to 55% density, while x 987..1077 of the same box stayed at 0.2 to 0.8%. Its detailed route slowed at 40,106 with
# 85% of the violations in x 900..950, y 1100..1250, on beat packer nets.
# Here every movable cell with its centre in x 897..1077, y 1000..1500 is moved in x only: per 20 um band of y, the
# cells are ordered by x and placed by their cumulative area so the band's density is even over x 905..1077 (8 um next
# to the macro's pins left free of cells). Left-to-right order is kept, so the gates that drive the macro's pins stay
# nearest to it. Detailed placement then legalizes near the new spots.
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/evict_from_macros.tcl
set _b [ord::get_db_block]; set _u [expr {double([[ord::get_db_tech] getDbUnitsPerMicron])}]
set _x0 897.0; set _x1 1077.0; set _y0 1000.0; set _y1 1500.0; set _t0 905.0; set _band 20.0
array set _cells {}
foreach _i [$_b getInsts] {
  set _m [$_i getMaster]
  if {[$_m isBlock] || [$_i isFixed]} continue
  set _bb [$_i getBBox]
  set _cx [expr {([$_bb xMin] + [$_bb xMax]) / 2.0 / $_u}]; set _cy [expr {([$_bb yMin] + [$_bb yMax]) / 2.0 / $_u}]
  if {$_cx < $_x0 || $_cx >= $_x1 || $_cy < $_y0 || $_cy >= $_y1} continue
  lappend _cells([expr {int(($_cy - $_y0) / $_band)}]) [list $_cx $_i [expr {[$_m getWidth] / $_u}]]
}
set _n 0
foreach _k [array names _cells] {
  set _l [lsort -real -index 0 $_cells($_k)]
  set _tot 0.0; foreach _c $_l { set _tot [expr {$_tot + [lindex $_c 2]}] }
  set _cum 0.0
  foreach _c $_l {
    lassign $_c _cx _i _w
    set _nx [expr {$_t0 + ($_cum + $_w / 2.0) / $_tot * ($_x1 - $_t0)}]
    set _cum [expr {$_cum + $_w}]
    lassign [$_i getLocation] _ox _oy
    $_i setLocation [expr {int(round(($_nx - $_w / 2.0) * $_u))}] $_oy
    incr _n
  }
}
puts "READER SPREAD moved $_n cells: x 897..1077 -> even over 905..1077, y 1000..1500, per 20 um band"
