# 2026-10-27 9 AM (v6d): PRE_DETAIL_PLACE for floorplan v6. Clear the corner under the macro's bottom-right of standard
# cells before detailed placement (wp27's route stalled there: the DMA reader's beat packer and response data packed into
# the slot just below the macro (y 1128), where their wires turn up into the macro's right-edge pins).
# v6c tried a placement blockage here, but evict_from_macros.tcl destroys every placement blockage before legalizing
# (it has to: the floorplan's endcaps and tap cells sit under any area blockage, DPL-0033), so v6c placed exactly like
# wp27 (0 blockages, the same 23,031 cells in the box, detailed route pass 1 423,229 to the digit).
# v6d moves the cells instead: every movable standard cell with its centre in the column x 870..1079, y 940..1128 is
# squeezed down so the band maps onto y 940..1100 (scale 160/188), keeping its x and its order. The column is light
# below y 1024 (4 to 25% movable area, measured on wp28's 3_4_place_resized.odb), so the top bands go from about 50% to
# about 58%. Detailed placement then legalizes them near their new spots; the 28 um under the corner keeps only wires
# and the fixed tap cells.
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/evict_from_macros.tcl
set _b [ord::get_db_block]; set _u [expr {double([[ord::get_db_tech] getDbUnitsPerMicron])}]
set _x0 870.0; set _x1 1079.0; set _y0 940.0; set _y1 1128.0; set _yt 1100.0
set _s [expr {($_yt - $_y0) / ($_y1 - $_y0)}]
set _n 0
foreach _i [$_b getInsts] {
  set _m [$_i getMaster]
  if {[$_m isBlock] || [$_i isFixed]} continue
  set _bb [$_i getBBox]
  set _cx [expr {([$_bb xMin] + [$_bb xMax]) / 2.0 / $_u}]; set _cy [expr {([$_bb yMin] + [$_bb yMax]) / 2.0 / $_u}]
  if {$_cx < $_x0 || $_cx >= $_x1 || $_cy < $_y0 || $_cy >= $_y1} continue
  set _ny [expr {$_y0 + ($_cy - $_y0) * $_s}]
  $_i setLocation [$_bb xMin] [expr {int(round($_ny * $_u - [$_m getHeight] / 2.0))}]
  incr _n
}
puts "CORNER SQUEEZE moved $_n cells: column x 870..1079, y 940..1128 -> 940..1100"
