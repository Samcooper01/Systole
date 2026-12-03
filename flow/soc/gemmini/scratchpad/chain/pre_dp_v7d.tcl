# 2026-10-27 9:45 PM (v7c, kept in v7d): PRE_DETAIL_PLACE for floorplan v7b. Spread the reader's response side across the whole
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
# ---- v7d (2026-10-27 11:40 PM): cluster the response read-pointer's next-state cone beside the macro's ready pins.
# wp31 (v7c) closed every path but 7 at the clock tree stage: acc_subsystem/_vsm_in_q_*_io_enq_ready (macro outputs on
# its right edge, y ~1130) -> reader_resp_deq_ptr_* (-78 ps typical). Global placement scattered the cone's gates up
# and down the response store's height (the path went y 1137 -> 1533 -> 1126 -> 1578 -> 1499), so three ~400 um trips.
# The cone = cells reachable forward from the ready nets (combinational, up to 40 levels) that also reach a
# reader_resp_deq_ptr flop's D pin backward; it and those flops move next to the ready pins; detailed placement legalizes.
proc _seq {inst} { return [regexp {^(DFF|DHL|DLL|ICG|SDF|ASYNC)} [[$inst getMaster] getName]] }
set _acc [$_b findInst acc_subsystem]
set _ready {}; set _px 0.0; set _py 0.0
foreach _it [$_acc getITerms] {
  if {![string match *io_enq_ready [[$_it getMTerm] getName]]} continue
  set _net [$_it getNet]; if {$_net eq "NULL"} continue
  set _bb [$_it getBBox]; set _x [expr {([$_bb xMin]+[$_bb xMax])/2.0/$_u}]; set _y [expr {([$_bb yMin]+[$_bb yMax])/2.0/$_u}]
  if {$_x < 890} continue
  lappend _ready $_net; set _px [expr {$_px + $_x}]; set _py [expr {$_py + $_y}]
}
if {[llength $_ready] == 0} { puts "CONE ERROR: no ready pins on the macro's right edge"; error "no ready pins" }
set _px [expr {$_px / [llength $_ready]}]; set _py [expr {$_py / [llength $_ready]}]
# forward from the ready nets
array set _fwd {}; set _front $_ready
for {set _d 0} {$_d < 40 && [llength $_front]} {incr _d} {
  set _next {}
  foreach _net $_front { foreach _it [$_net getITerms] {
    if {![$_it isInputSignal]} continue
    set _i [$_it getInst]; if {[[$_i getMaster] isBlock] || [_seq $_i] || [info exists _fwd([$_i getName])]} continue
    set _fwd([$_i getName]) $_i
    foreach _o [$_i getITerms] { if {[$_o isOutputSignal] && [$_o getNet] ne "NULL"} { lappend _next [$_o getNet] } } } }
  set _front $_next
}
# backward from the read-pointer flops' D pins
array set _bwd {}; set _flops {}; set _front {}
foreach _i [$_b getInsts] { if {[string match {reader_resp_deq_ptr*} [$_i getName]] && [_seq $_i]} {
  lappend _flops $_i; foreach _it [$_i getITerms] { if {[$_it isInputSignal] && [[$_it getMTerm] getName] eq "D" && [$_it getNet] ne "NULL"} { lappend _front [$_it getNet] } } } }
for {set _d 0} {$_d < 40 && [llength $_front]} {incr _d} {
  set _next {}
  foreach _net $_front { foreach _it [$_net getITerms] {
    if {![$_it isOutputSignal]} continue
    set _i [$_it getInst]; if {[[$_i getMaster] isBlock] || [_seq $_i] || [info exists _bwd([$_i getName])]} continue
    set _bwd([$_i getName]) $_i
    foreach _in [$_i getITerms] { if {[$_in isInputSignal] && [$_in getNet] ne "NULL"} { lappend _next [$_in getNet] } } } }
  set _front $_next
}
set _cone $_flops
foreach _n [array names _fwd] { if {[info exists _bwd($_n)]} { lappend _cone $_fwd($_n) } }
set _cx [expr {$_px + 14.0}]; set _k 0
foreach _i $_cone {
  if {[$_i isFixed]} continue
  set _w [expr {[[$_i getMaster] getWidth] / $_u}]
  # a compact block: 12 columns of 2 um, rows 0.27 um, starting at the ready pins' height
  set _nx [expr {$_cx + ($_k % 12) * 2.0}]; set _ny [expr {$_py + int($_k / 12) * 0.27}]
  $_i setLocation [expr {int(round($_nx * $_u))}] [expr {int(round($_ny * $_u))}]
  incr _k
}
puts [format "READY CONE moved %d cells (%d read-pointer flops) next to %d ready pins at (%.0f,%.0f)" $_k [llength $_flops] [llength $_ready] $_px $_py]
