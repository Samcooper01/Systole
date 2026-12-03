# 2026-10-31 1 AM: v11d (pin plan v3: chain/pin_ext_plan_v3.py; copied from the v11c hook, 2026-10-30 11:50 AM). PRE_GLOBAL_ROUTE_TCL for the v11d AccumulatorSubsystem (see chain/pin_ext_plan_v3.py).
#   1. the block's own edge blockage hook (landing zones from the ORIGINAL pins, as in every build)
#   2. every pin in chain/pin_ext_v3.txt extended straight inward along its track to the planned depth, clipped to stop
#      0.08 um short of the block's own power metal on the same layer and of any hard macro (the SRAM banks)
#   3. the frozen shell's metal inside the footprint as routing obstructions (chain/shell_keepouts_v3.txt), logged to
#      chain/macro_keepouts_created.txt for removal before the abstract is written
source /home/sam/Geetus2.0/Systole/flow/common/edge_blockage_all.tcl
set _b [ord::get_db_block]; set _t [ord::get_db_tech]; set _u [expr {double([$_t getDbUnitsPerMicron])}]
set _die [$_b getDieArea]; set _S [$_die xMax]
set _gap [expr {int(round(0.08 * $_u))}]
# obstacles: power shapes per layer, and hard macro outlines (all layers)
array set _obs {}
foreach _n [$_b getNets] {
  if {![$_n isSpecial]} continue
  foreach _sw [$_n getSWires] { foreach _sb [$_sw getWires] {
    if {[$_sb isVia]} continue
    set _ln [[$_sb getTechLayer] getName]
    if {$_ln ni {M4 M5}} continue
    lappend _obs($_ln) [list [$_sb xMin] [$_sb yMin] [$_sb xMax] [$_sb yMax]]
  } }
}
set _blocks {}
foreach _i [$_b getInsts] { if {[[$_i getMaster] isBlock]} { set _bb [$_i getBBox]; lappend _blocks [list [$_bb xMin] [$_bb yMin] [$_bb xMax] [$_bb yMax]] } }
set _f [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/pin_ext_v3.txt]
set _ne 0; set _nc 0; set _miss 0
while {[gets $_f _l] >= 0} {
  lassign $_l _pin _edge _ly _dep
  set _bt [$_b findBTerm $_pin]; if {$_bt eq "NULL"} { incr _miss; continue }
  set _bp [lindex [$_bt getBPins] 0]; set _box [lindex [$_bp getBoxes] 0]
  set _L [$_box getTechLayer]
  set x0 [$_box xMin]; set y0 [$_box yMin]; set x1 [$_box xMax]; set y1 [$_box yMax]
  set _d [expr {int(round($_dep * $_u))}]
  # the extended box, and the lateral band that must stay clear of obstacles
  switch $_edge {
    bottom { set n [list $x0 $y0 $x1 $_d] }
    left   { set n [list $x0 $y0 $_d $y1] }
    right  { set n [list [expr {$_S - $_d}] $y0 $x1 $y1] }
    top    { set n [list $x0 [expr {$_S - $_d}] $x1 $y1] }
  }
  set _clip 0
  set _cands [concat [expr {[info exists _obs($_ly)] ? $_obs($_ly) : {}}] $_blocks]
  foreach o $_cands {
    lassign $o a b c d
    lassign $n nx0 ny0 nx1 ny1
    # lateral overlap with the pin's band (pin width plus the gap on each side)
    if {$_edge in {bottom top}} { if {$c <= $nx0 - $_gap || $a >= $nx1 + $_gap} continue } else { if {$d <= $ny0 - $_gap || $b >= $ny1 + $_gap} continue }
    switch $_edge {
      bottom { if {$b < $ny1 + $_gap} { set n [list $nx0 $ny0 $nx1 [expr {max($y1, $b - $_gap)}]]; set _clip 1 } }
      top    { if {$d > $ny0 - $_gap} { set n [list $nx0 [expr {min($y0, $d + $_gap)}] $nx1 $ny1]; set _clip 1 } }
      left   { if {$a < $nx1 + $_gap} { set n [list $nx0 $ny0 [expr {max($x1, $a - $_gap)}] $ny1]; set _clip 1 } }
      right  { if {$c > $nx0 - $_gap} { set n [list [expr {min($x0, $c + $_gap)}] $ny0 $nx1 $ny1]; set _clip 1 } }
    }
  }
  lassign $n nx0 ny0 nx1 ny1
  if {$nx0 == $x0 && $ny0 == $y0 && $nx1 == $x1 && $ny1 == $y1} continue
  odb::dbBox_destroy $_box
  odb::dbBox_create $_bp $_L $nx0 $ny0 $nx1 $ny1
  incr _ne; incr _nc $_clip
}
close $_f
puts "PIN EXTEND: $_ne pins extended inward along their tracks ($_nc clipped at power metal or a bank), $_miss not found"
set _f [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/shell_keepouts_v3.txt]
set _o [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/macro_keepouts_created.txt w]
set _n 0
while {[gets $_f _l] >= 0} {
  lassign $_l _ly _x0 _y0 _x1 _y1
  set _a [expr {max([$_die xMin], int(round($_x0 * $_u)))}]; set _c [expr {min([$_die xMax], int(round($_x1 * $_u)))}]
  set _bb [expr {max([$_die yMin], int(round($_y0 * $_u)))}]; set _d [expr {min([$_die yMax], int(round($_y1 * $_u)))}]
  if {$_c <= $_a || $_d <= $_bb} continue
  odb::dbObstruction_create $_b [$_t findLayer $_ly] $_a $_bb $_c $_d
  puts $_o "$_ly $_a $_bb $_c $_d"
  incr _n
}
close $_f; close $_o
puts "SHELL KEEPOUTS created $_n routing obstructions from the frozen shell's metal (Metal 2..7, v3)"
