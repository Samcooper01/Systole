# v7g = v7e with the v7f data cone move ahead of the reader spread (2026-10-29 8:30 AM).
source /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/evict_from_macros.tcl
set _b [ord::get_db_block]; set _u [expr {double([[ord::get_db_tech] getDbUnitsPerMicron])}]
proc _seq {inst} { return [regexp {^(DFF|DHL|DLL|ICG|SDF|ASYNC)} [[$inst getMaster] getName]] }
set _acc [$_b findInst acc_subsystem]
# ---- data cone (v7f 2026-10-29 4 AM, moved ahead of the reader spread in v7g 8:30 AM). In v7f this ran after the
# spread and mirrored the densest column (x 890..898) onto x 905..913: wp35c's corner column fell from 1,721 violations
# to about 100, but 1,115 appeared in the 25 um tile just east of it. Here the spread runs after the move, so the moved
# gates in y 1000..1500 are evened out over x 905..1077 with everything else in their 20 um band.
# wp34b and wp35b (wp34's placement; v8 and v9 pins) routed to ~3,100 violations at pass 6 with ~1,730 of them in the
# 5 um column beside the macro's bottom-right corner (897,1128), nearly all wire against wire on reader_resp_bits_data
# nets; wp33 (wp30's placement) had 151 there. All 2,048 reader_resp_bits_data pins are on the macro's right edge, and
# about 3,800 gates of their driving cone (multiplexers and buffers between the reader_resp_ram flops and the pins) sit
# below the corner at x 780..898, where the macro blocks Metal 1..8 to the west above y 1128: every one of those wires
# climbs the first tracks beside the macro's edge. Here every combinational cell of that cone with its centre at
# x 780..898, y < 1128 is mirrored across x 898 into x 905..1023 (same y), so its wires rise through the reader's box
# and reach the right-edge pins from the east. Detailed placement legalizes near the new spots.
set _front {}
foreach _it [$_acc getITerms] { if {[string match reader_resp_bits_data* [[$_it getMTerm] getName]] && [$_it getNet] ne "NULL"} { lappend _front [$_it getNet] } }
array set _dc {}; set _dcone {}
for {set _d 0} {$_d < 30 && [llength $_front]} {incr _d} { set _next {}
  foreach _net $_front { foreach _it [$_net getITerms] { if {![$_it isOutputSignal]} continue; set _i [$_it getInst]
    if {[[$_i getMaster] isBlock] || [_seq $_i] || [info exists _dc([$_i getName])]} continue; set _dc([$_i getName]) 1
    lappend _dcone $_i; foreach _in [$_i getITerms] { if {[$_in isInputSignal] && [$_in getNet] ne "NULL"} { lappend _next [$_in getNet] } } } }
  set _front $_next }
set _nm 0
foreach _i $_dcone {
  if {[$_i isFixed]} continue
  set _bb [$_i getBBox]; set _x [expr {([$_bb xMin]+[$_bb xMax])/2.0/$_u}]; set _y [expr {([$_bb yMin]+[$_bb yMax])/2.0/$_u}]
  if {$_x < 780.0 || $_x >= 898.0 || $_y >= 1128.0} continue
  set _w [expr {[[$_i getMaster] getWidth] / $_u}]
  set _nx [expr {905.0 + (898.0 - $_x)}]
  lassign [$_i getLocation] _ox _oy
  $_i setLocation [expr {int(round(($_nx - $_w / 2.0) * $_u))}] $_oy
  incr _nm
}
puts [format "DATA CONE moved %d of %d reader_resp_bits_data cone cells from below the macro's corner (x 780..898) to x 905..1023" $_nm [llength $_dcone]]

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
# ---- v7e (2026-10-28 8 AM): the rest of the response queue's control joins the cluster.
# wp32 (v7d) closed every path but 2 at the clock tree stage: reader_resp_deq_ptr_0 -> acc_subsystem/n83 and n77 (-57
# and -52 ps typical). The pins sit at (897,1433), beside the clustered read pointers, but the queue's empty/full gates
# (an XOR of the write and read pointers, an inverter, an AO21 (AND-OR) with maybe_full and the half-rate phase flop) and
# the write pointer, maybe_full and phase flops stayed near the macro's bottom-right corner (y 1105..1144): the path went
# 300 um down and back up, 11 buffers, about 540 of its 757 ps. Their own inputs have room (write pointer D slack
# 1,074 ps, maybe_full 120, phase flop 1,909).
# Added here: the flops reader_resp_(enq_ptr|maybe_full|y_hr_phase_reader_resp_deq), and every gate reachable forward
# from the queue control flops' outputs (or the ready nets) that also reaches backward from a queue control flop's D or a
# macro input pin within 60 um of the ready pins, keeping only gates whose inputs all come from inside the cluster (so
# the data multiplexers, which also read the queue's storage, stay where they are).
set _ctl {}
foreach _i [$_b getInsts] { if {[regexp {^reader_resp_(enq_ptr|maybe_full|y_hr_phase_reader_resp_deq)} [$_i getName]] && [_seq $_i]} { lappend _ctl $_i } }
set _allctl [concat $_flops $_ctl]
array set _src {}; foreach _net $_ready { set _src([$_net getName]) 1 }
set _front $_ready
foreach _i $_allctl { foreach _it [$_i getITerms] { if {[$_it isOutputSignal] && [$_it getNet] ne "NULL"} { set _src([[$_it getNet] getName]) 1; lappend _front [$_it getNet] } } }
array set _f2 {}
for {set _d 0} {$_d < 40 && [llength $_front]} {incr _d} {
  set _next {}
  foreach _net $_front { foreach _it [$_net getITerms] {
    if {![$_it isInputSignal]} continue
    set _i [$_it getInst]; if {[[$_i getMaster] isBlock] || [_seq $_i] || [info exists _f2([$_i getName])]} continue
    set _f2([$_i getName]) $_i
    foreach _o [$_i getITerms] { if {[$_o isOutputSignal] && [$_o getNet] ne "NULL"} { lappend _next [$_o getNet] } } } }
  set _front $_next
}
# backward from the control flops' D pins first: their next-state gates join with no purity filter (wp33: the filter
# dropped maybe_full's OAI22 and AND2, which read one signal from outside, and maybe_full's input fell to -203 ps)
set _front {}
foreach _i $_allctl { foreach _it [$_i getITerms] { if {[$_it isInputSignal] && [[$_it getMTerm] getName] eq "D" && [$_it getNet] ne "NULL"} { lappend _front [$_it getNet] } } }
array set _bD {}
for {set _d 0} {$_d < 40 && [llength $_front]} {incr _d} {
  set _next {}
  foreach _net $_front { foreach _it [$_net getITerms] {
    if {![$_it isOutputSignal]} continue
    set _i [$_it getInst]; if {[[$_i getMaster] isBlock] || [_seq $_i] || [info exists _bD([$_i getName])]} continue
    set _bD([$_i getName]) $_i
    foreach _in [$_i getITerms] { if {[$_in isInputSignal] && [$_in getNet] ne "NULL"} { lappend _next [$_in getNet] } } } }
  set _front $_next
}
set _front {}
set _npins 0
foreach _it [$_acc getITerms] {
  if {![$_it isInputSignal] || [$_it getNet] eq "NULL"} continue
  set _bb [$_it getBBox]; set _x [expr {([$_bb xMin]+[$_bb xMax])/2.0/$_u}]; set _y [expr {([$_bb yMin]+[$_bb yMax])/2.0/$_u}]
  if {$_x < 890 || abs($_y - $_py) > 60} continue
  lappend _front [$_it getNet]; incr _npins
}
array set _b2 {}
for {set _d 0} {$_d < 40 && [llength $_front]} {incr _d} {
  set _next {}
  foreach _net $_front { foreach _it [$_net getITerms] {
    if {![$_it isOutputSignal]} continue
    set _i [$_it getInst]; if {[[$_i getMaster] isBlock] || [_seq $_i] || [info exists _b2([$_i getName])]} continue
    set _b2([$_i getName]) $_i
    foreach _in [$_i getITerms] { if {[$_in isInputSignal] && [$_in getNet] ne "NULL"} { lappend _next [$_in getNet] } } } }
  set _front $_next
}
array set _in2 {}
foreach _i $_cone { set _in2([$_i getName]) 1 }
foreach _i $_ctl { set _in2([$_i getName]) 1 }
set _nd 0
foreach _n [array names _f2] { if {[info exists _bD($_n)] && ![info exists _in2($_n)]} { set _in2($_n) 1; lappend _ctl $_f2($_n); incr _nd } }
array set _cand {}
foreach _n [array names _f2] { if {[info exists _b2($_n)] && ![info exists _in2($_n)]} { set _cand($_n) $_f2($_n) } }
# keep only gates fed from the cluster (repeat until nothing more drops out)
set _drop 1
while {$_drop} {
  set _drop 0
  foreach _n [array names _cand] {
    set _ok 1
    foreach _in [$_cand($_n) getITerms] {
      if {![$_in isInputSignal] || [$_in getNet] eq "NULL"} continue
      set _net [$_in getNet]; if {[info exists _src([$_net getName])]} continue
      set _drv ""; foreach _x [$_net getITerms] { if {[$_x isOutputSignal]} { set _drv [$_x getInst] } }
      if {$_drv ne "" && ([info exists _cand([$_drv getName])] || [info exists _in2([$_drv getName])] || [string match TIE* [[$_drv getMaster] getName]])} continue
      set _ok 0; break
    }
    if {!$_ok} { unset _cand($_n); set _drop 1 }
  }
}
# drop buffers and inverters that feed nothing in the cluster or the macro: the read pointer's select tree out to the
# queue's data multiplexers (60 buffers on wp32) stays beside those multiplexers (repeat until nothing more drops out)
set _drop 1
while {$_drop} {
  set _drop 0
  foreach _n [array names _cand] {
    set _i $_cand($_n); if {![regexp {^(BUF|INV)} [[$_i getMaster] getName]]} continue
    set _keep 0
    foreach _o [$_i getITerms] { if {![$_o isOutputSignal] || [$_o getNet] eq "NULL"} continue
      foreach _x [[$_o getNet] getITerms] { if {$_x eq $_o} continue; set _xn [[$_x getInst] getName]
        if {[[[$_x getInst] getMaster] isBlock] || [info exists _cand($_xn)] || [info exists _in2($_xn)]} { set _keep 1 } } }
    if {!$_keep} { unset _cand($_n); set _drop 1 }
  }
}
set _add $_ctl
foreach _n [array names _cand] { lappend _add $_cand($_n) }
set _k2 0
foreach _i $_add {
  if {[$_i isFixed]} continue
  set _nx [expr {$_cx + ($_k % 12) * 2.0}]; set _ny [expr {$_py + int($_k / 12) * 0.27}]
  $_i setLocation [expr {int(round($_nx * $_u))}] [expr {int(round($_ny * $_u))}]
  incr _k; incr _k2
}
puts [format "QUEUE CONTROL moved %d cells (%d control flops and next-state gates, of them %d next-state gates; %d pin-side gates) into the cluster; %d macro input pins within 60 um" $_k2 [llength $_ctl] $_nd [array size _cand] $_npins]
foreach _n {_219718_ _223933_ _223942_ _224980_ _224984_ place580726 place580721 place487690 place487685 _223945_ _223946_ place484854} { puts "QUEUE CONTROL member $_n [expr {[info exists _cand($_n)] || [info exists _in2($_n)]}]" }
