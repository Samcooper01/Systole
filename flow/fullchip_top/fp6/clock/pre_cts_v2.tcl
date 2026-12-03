# 2026-11-17, chip top (fp6): clock grouping, version 2, run by the flow before clock tree synthesis
# (PRE_CTS_TCL=clock/pre_cts_v2.tcl on the make command line). Version 1 (clock/pre_cts.tcl) is kept for the record.
#
# Why version 2. Version 1 gave the synthesizer three nets that span the die (the port net, the trunk, and one net with
# all 371,184 port-clocked registers). The synthesizer builds one tree over the bounding box of a net's sinks, so its
# branch points and wire repeaters landed on the 128x128 array and on the Scratchpad; legalization pushed them to the
# macro edges and repeated 46 um segments became bare wires of 1.1 to 4.8 mm (measured: 4.8 mm = 14.9 ns). Arrivals
# spread over 50 ns. It also cloned the processor clock gate's AND cell, and the generated clock proc_clock is defined
# on the original's output only, so the seven processor macros had no clock.
#
# What version 2 does.
#   1. Registers are split into groups whose bounding box is at most 300 um and does not cover a macro. Each group is
#      one net behind its own buffer clk_split_<tree>_<k>; the synthesizer only ever builds these small local trees.
#   2. Every net above the groups is built here, by hand: chains of BUFx24 repeaters (clk_feed_<tree>_<id>) that
#      follow paths through free area only (never over a macro), with at most 200 um of wire per repeater.
#      The repeaters and every buffer whose net must not be touched are marked source type TIMING: the synthesizer
#      skips a net whose driver is such a buffer (messages CTS-0105 and CTS-0110).
#   3. Each clock gate's AND cell drives exactly one repeater right next to it and is marked FIRM, so the
#      synthesizer's clock gate cloning (cloneClockGaters returns at a fixed driver) leaves it alone.
# The geometry (groups, paths, repeater positions) is computed by clock/clock_plan.py from clock/plan_in.tsv, which
# this script writes; the answer comes back in clock/plan_out.tsv. clock/plan.png is the picture.
#
# The tree of branches written to clock/groups.tsv (same six columns as version 1, read by clock/balance.tcl):
#   clock_uncore port
#     MeshInt128                    the array macro alone: the latest consumer, it sets the target
#     trunk                         everything else; one shared delay chain goes in front of it
#       main_<k>                    one group of registers on the port's net
#       <macro>                     each other hardened macro or memory clocked from the port's net
#       proc                        the processor clock gate (its latch and its AND cell together)
#         pmain_<k>, <macro>        groups of the gated net's registers; each processor macro
#       dbg                         the debug clock gate (latch and AND cell)
#         dmain_<k>, <macro>        groups of the gated net's registers; the debug module's gated clock pin
#
# CG_MODE (environment): flow (default; inside the flow's clock tree stage), check (same edits, in a session that has
# already set up legalization and wire models itself), dump (write clock/plan_in.tsv and stop; no database edits).
set P /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
set ::cg_mode [expr {[info exists ::env(CG_MODE)] ? $::env(CG_MODE) : "flow"}]
if {$::cg_mode eq "flow"} {
  # Legalization (inside the flow's clock tree stage, after synthesis) must run window by window: the legalizer's site
  # records for this die do not fit this machine's memory (see dplwin/dpl_windows.tcl).
  source $P/dplwin/dpl_windows.tcl
  set_wire_rc -clock -layer M7
  puts "CLOCK GROUPS: clock wires modeled on M7"
}
set block [ord::get_db_block]; set ::cg_dbu [$block getDbUnitsPerMicron]; set ::cg_block $block
set ::cg_master [[ord::get_db] findMaster BUFx24_ASAP7_75t_SL]
if {$::cg_master eq "NULL"} { error "clock groups: no BUFx24_ASAP7_75t_SL master" }
set ::cg_lat [dict create]
set fh [open $P/clock/macro_latency.txt]; foreach line [split [read $fh] "\n"] { if {[llength $line] == 2} { dict set ::cg_lat [lindex $line 0] [lindex $line 1] } }; close $fh
set ::cg_rows {}; set ::cg_used [dict create]

# direct loads of a net by kind
proc cg_loads {net} {
  set r [dict create regs {} macs {} lats {} ands {} others {}]
  foreach it [$net getITerms] {
    if {![$it isInputSignal]} continue
    set m [[$it getInst] getMaster]; set mn [$m getName]; set pn [[$it getMTerm] getName]
    if {[$m isBlock]} { dict lappend r macs $it
    } elseif {[regexp {^(DFF|SDF|ASYNC_DFF)} $mn] && $pn eq "CLK"} { dict lappend r regs $it
    } elseif {[regexp {^(DHL|DLL)} $mn] && $pn eq "CLK"} { dict lappend r lats $it
    } elseif {[regexp {^AND2} $mn]} { dict lappend r ands $it
    } else { dict lappend r others $it }
  }
  return $r
}
# a point 3 um outside the macro edge nearest to this macro pin (inside the macro there are no rows)
proc cg_outside {it} {
  set b [$it getBBox]; set px [expr {([$b xMin] + [$b xMax]) / 2}]; set py [expr {([$b yMin] + [$b yMax]) / 2}]
  set ib [[$it getInst] getBBox]; set x0 [$ib xMin]; set y0 [$ib yMin]; set x1 [$ib xMax]; set y1 [$ib yMax]
  set d [expr {int(3.0 * $::cg_dbu)}]
  set best [list [expr {$px - $x0}] [list [expr {$x0 - $d}] $py]]
  foreach {dist pt} [list [expr {$x1 - $px}] [list [expr {$x1 + $d}] $py] [expr {$py - $y0}] [list $px [expr {$y0 - $d}]] [expr {$y1 - $py}] [list $px [expr {$y1 + $d}]]] {
    if {$dist < [lindex $best 0]} { set best [list $dist $pt] }
  }
  return [lindex $best 1]
}
# one planned node per macro clock pin, named by the macro's master (a second pin of the same master gets _2, _3, ...)
# A planned node is a list: node, logical parent, feed tree it hangs on, kind, sinks, location, probe pin, latency.
proc cg_macro_specs {parent ft macs} {
  set out {}
  foreach it $macs {
    set mn [[[$it getInst] getMaster] getName]
    dict incr ::cg_used $mn; set k [dict get $::cg_used $mn]
    set node [expr {$k == 1 ? $mn : "${mn}_$k"}]
    set lat [expr {[dict exists $::cg_lat $mn] ? [dict get $::cg_lat $mn] : 0.0}]
    lappend out [list $node $parent $ft macro [list $it] [cg_outside $it] "[[$it getInst] getName]/[[$it getMTerm] getName]" $lat]
  }
  return $out
}

# ---------------------------------------------------------------- part A: read the netlist, change nothing
set bt [$block findBTerm clock_uncore]; if {$bt eq "NULL"} { error "clock groups: no port clock_uncore" }
set root [$bt getNet]
set L [cg_loads $root]
puts [format "CLOCK GROUPS: port net %s has %d registers, %d macro pins, %d latches, %d AND cells, %d other loads" [$root getName] [llength [dict get $L regs]] [llength [dict get $L macs]] [llength [dict get $L lats]] [llength [dict get $L ands]] [llength [dict get $L others]]]
# gate: the shape found on the floorplan database (clock/discover_fp5.log). Anything else means the netlist changed
# under this script; stop instead of building a tree on a guess.
if {[llength [dict get $L regs]] < 300000 || [llength [dict get $L macs]] != 17 || [llength [dict get $L lats]] != 2 || [llength [dict get $L ands]] != 2} {
  error "clock groups: unexpected loads on the clock port net (expected over 300000 registers, 17 macro pins, 2 latches, 2 AND cells)"
}
set pb [$bt getBBox]; set port_xy [list [expr {([$pb xMin] + [$pb xMax]) / 2}] [expr {([$pb yMin] + [$pb yMax]) / 2}]]
set mesh {}; set macs {}
foreach it [dict get $L macs] { if {[[[$it getInst] getMaster] getName] eq "MeshInt128"} { lappend mesh $it } else { lappend macs $it } }
if {[llength $mesh] != 1} { error "clock groups: expected one MeshInt128 clock pin, found [llength $mesh]" }
# feed trees: name -> source point; register trees: name -> clock pins, and the feed tree their groups hang on
set ::cg_src [dict create mesh $port_xy trunk $port_xy]
set ::cg_regs [dict create main [dict get $L regs]]; set ::cg_regft [dict create main trunk]
set mesh_spec [lindex [cg_macro_specs root mesh $mesh] 0]
set trunk_specs [cg_macro_specs trunk trunk $macs]
set gates {}
foreach lit [dict get $L lats] {
  set linst [$lit getInst]; set ln [$linst getName]
  set node [expr {[string match *tile_clock_div* $ln] ? "proc" : ([string match *debug_clock_gate* $ln] ? "dbg" : "")}]
  if {$node eq ""} { error "clock groups: unknown clock gate latch $ln" }
  set q [$linst findITerm Q]; set and ""
  foreach it [[$q getNet] getITerms] { if {[$it isInputSignal] && [regexp {^AND2} [[[$it getInst] getMaster] getName]]} { set and [$it getInst] } }
  if {$and eq ""} { error "clock groups: latch $ln does not feed an AND cell" }
  set cpin ""
  foreach it [dict get $L ands] { if {[[$it getInst] getName] eq [$and getName]} { set cpin $it } }
  if {$cpin eq ""} { error "clock groups: the AND cell after $ln has no input on the clock port net" }
  set gated [[$and findITerm Y] getNet]
  set G [cg_loads $gated]
  puts [format "CLOCK GROUPS: gated net %s has %d registers, %d macro pins, %d other loads" [$gated getName] [llength [dict get $G regs]] [llength [dict get $G macs]] [expr {[llength [dict get $G lats]] + [llength [dict get $G ands]] + [llength [dict get $G others]]}]]
  if {$node eq "proc" && ([llength [dict get $G regs]] < 3000 || [llength [dict get $G macs]] != 7)} { error "clock groups: unexpected loads on the processor clock net (expected over 3000 registers and 7 macro pins)" }
  if {$node eq "dbg" && [llength [dict get $G macs]] != 1} { error "clock groups: unexpected loads on the debug clock net (expected 1 macro pin)" }
  if {[llength [dict get $G lats]] + [llength [dict get $G ands]] + [llength [dict get $G others]] != 0} { error "clock groups: the gated net $node has loads that are neither registers nor macro pins" }
  set sub [expr {$node eq "proc" ? "pmain" : "dmain"}]
  dict set ::cg_src $node [$and getLocation]
  dict set ::cg_regs $sub [dict get $G regs]; dict set ::cg_regft $sub $node
  lappend gates [list $node $sub $and $gated [list $node trunk trunk super [list $lit $cpin] [$and getLocation] - 0.0] [cg_macro_specs $node $node [dict get $G macs]]]
}
# plan input
set fh [open $P/clock/plan_in.tsv w]
puts $fh "dbu $::cg_dbu"
set ca [$block getCoreArea]; puts $fh "core [$ca xMin] [$ca yMin] [$ca xMax] [$ca yMax]"
foreach inst [$block getInsts] { if {[[$inst getMaster] isBlock]} { set b [$inst getBBox]; puts $fh "macro [[$inst getMaster] getName] [$b xMin] [$b yMin] [$b xMax] [$b yMax]" } }
dict for {ft xy} $::cg_src { puts $fh "src $ft [lindex $xy 0] [lindex $xy 1]" }
dict for {tr ft} $::cg_regft { puts $fh "tree $tr $ft" }
set fixed [concat [list $mesh_spec] $trunk_specs]
foreach g $gates { lappend fixed [lindex $g 4]; set fixed [concat $fixed [lindex $g 5]] }
foreach s $fixed { puts $fh "tgt [lindex $s 2] [lindex $s 0] [lindex [lindex $s 5] 0] [lindex [lindex $s 5] 1]" }
# whatever else hangs on the port's net (the buffers that drive clock output ports) rides on the trunk, unbalanced
set oi 0
foreach it [dict get $L others] { lassign [[$it getInst] getLocation] x y; puts $fh "tgt trunk @$oi $x $y"; incr oi }
dict for {tr its} $::cg_regs { foreach it $its { lassign [[$it getInst] getLocation] x y; puts $fh "reg $tr $x $y" } }
close $fh
puts "CLOCK GROUPS: clock/plan_in.tsv written ([llength $fixed] fixed nodes, $oi other loads)"
if {$::cg_mode eq "dump"} { puts "CLOCK GROUPS: dump mode, stopping before any database edit"; return }

# ---------------------------------------------------------------- part B: the geometry
if {[catch { exec /usr/bin/python3 $P/clock/clock_plan.py $P/clock/plan_in.tsv $P/clock/plan_out.tsv $P/clock/plan.png >@ stdout 2>@ stdout } msg]} { error "clock groups: clock_plan.py failed: $msg" }
set fh [open $P/clock/plan_out.tsv]
set ::cg_group [dict create]; set ::cg_assign [dict create]; set ::cg_feed [dict create]; array set ::cg_pin {}
foreach line [split [read $fh] "\n"] {
  switch [lindex $line 0] {
    group  { dict lappend ::cg_group [lindex $line 1] [lrange $line 2 4] }
    assign { dict set ::cg_assign [lindex $line 1] [lrange $line 2 end] }
    feed   { dict lappend ::cg_feed [lindex $line 1] [lrange $line 2 5] }
    pin    { set ::cg_pin([lindex $line 1],[lindex $line 2]) [lindex $line 3] }
  }
}
close $fh

# ---------------------------------------------------------------- part C: the database edits
# the repeaters of one feed tree; the first one's input goes on in_net. Parents are listed before their children.
proc cg_feed_build {ft in_net} {
  set n 0
  foreach r [dict get $::cg_feed $ft] {
    lassign $r id par x y
    set b [odb::dbInst_create $::cg_block $::cg_master "clk_feed_${ft}_$id"]
    set net [odb::dbNet_create $::cg_block "clk_feed_${ft}_n$id"]; $net setSigType CLOCK
    [$b findITerm A] connect [expr {$par < 0 ? $in_net : $::cg_fnet($ft,$par)}]; [$b findITerm Y] connect $net
    $b setLocation $x $y; $b setPlacementStatus PLACED; $b setSourceType TIMING
    set ::cg_fnet($ft,$id) $net; incr n
  }
  puts "CLOCK GROUPS: feed tree $ft: $n repeaters"
}
# the feed net a named pin of a feed tree hangs on
proc cg_at {ft name} {
  if {![info exists ::cg_pin($ft,$name)]} { error "clock groups: the plan has no pin $name on feed tree $ft" }
  return $::cg_fnet($ft,$::cg_pin($ft,$name))
}
# a node: its buffer on parent_net at loc (database units), its sinks moved to its own net; returns that net.
# timing 1 marks the buffer so that the synthesizer leaves the node's own net alone.
proc cg_node {node parent parent_net kind sinks loc probe lat timing} {
  set bname [expr {$node eq "trunk" ? "clk_trunk" : "clk_split_$node"}]
  set net [odb::dbNet_create $::cg_block "clock_$node"]; $net setSigType CLOCK
  set buf [odb::dbInst_create $::cg_block $::cg_master $bname]
  foreach it $sinks { $it disconnect; $it connect $net }
  [$buf findITerm A] connect $parent_net; [$buf findITerm Y] connect $net
  $buf setLocation [lindex $loc 0] [lindex $loc 1]; $buf setPlacementStatus PLACED
  if {$timing} { $buf setSourceType TIMING }
  lappend ::cg_rows [join [list $node $parent $kind $bname $probe $lat] "\t"]
  if {$kind ne "regs"} { puts [format "CLOCK GROUPS %-24s under %-6s %-5s %7d sinks, buffer at (%.1f, %.1f) um" $node $parent $kind [llength $sinks] [expr {[lindex $loc 0] / double($::cg_dbu)}] [expr {[lindex $loc 1] / double($::cg_dbu)}]] }
  return $net
}
proc cg_spec_build {s} { lassign $s node parent ft kind sinks loc probe lat; return [cg_node $node $parent [cg_at $ft $node] $kind $sinks $loc $probe $lat 1] }
# the register groups of one tree, each on the feed net the plan gives it
proc cg_groups_build {tr parent} {
  set ft [dict get $::cg_regft $tr]; set its [dict get $::cg_regs $tr]; set asg [dict get $::cg_assign $tr]
  if {[llength $its] != [llength $asg]} { error "clock groups: the plan assigns [llength $asg] registers of $tr, the netlist has [llength $its]" }
  array set members {}
  foreach it $its k $asg { lappend members($k) $it }
  set small 1000000; set big 0
  foreach g [dict get $::cg_group $tr] {
    lassign $g k x y
    if {![info exists members($k)]} { error "clock groups: group $k of $tr has no registers" }
    cg_node "${tr}_$k" $parent [cg_at $ft "${tr}_$k"] regs $members($k) [list $x $y] - 0.0 0
    set n [llength $members($k)]; if {$n < $small} { set small $n }; if {$n > $big} { set big $n }
    unset members($k)
  }
  if {[array size members] != 0} { error "clock groups: registers of $tr assigned to groups the plan does not list" }
  puts "CLOCK GROUPS: $tr: [llength [dict get $::cg_group $tr]] register groups under $parent ($small to $big registers each)"
}
dict incr ::cg_used _dummy 0
cg_feed_build mesh $root
cg_spec_build $mesh_spec
set trunk [cg_node trunk root $root super {} $port_xy - 0.0 1]
cg_feed_build trunk $trunk
cg_groups_build main trunk
foreach s $trunk_specs { cg_spec_build $s }
set ::cg_arcs {}
foreach g $gates {
  lassign $g node sub and gated spec mspecs
  cg_spec_build $spec
  # the AND cell keeps its place and is never cloned; it drives only the first repeater of its own feed tree
  $and setPlacementStatus FIRM
  # The enable input of the gate never makes a clock edge, but the timing engine carries the clock through every
  # arc on its way to a generated clock, the divider's registers and the enable latch included. Measured before this
  # line existed: the processor clock had two source delays, 631 ps (the real one, through the clock input) and
  # 2667 ps (through a divider register and the latch). So the enable-to-output arc is switched off. The line is also
  # kept in clock/gate_arcs.sdc for every later session that reads the placement constraints.
  set cpn [[[lindex [lindex $spec 4] 1] getMTerm] getName]
  set arc "set_disable_timing -from [expr {$cpn eq "A" ? "B" : "A"}] -to Y \[get_cells {[$and getName]}\]"
  eval $arc; lappend ::cg_arcs $arc
  cg_feed_build $node $gated
  if {[llength [dict get $::cg_regs $sub]] > 0} { cg_groups_build $sub $node }
  foreach s $mspecs { cg_spec_build $s }
  set ins {}; foreach it [$gated getITerms] { if {[$it isInputSignal]} { lappend ins "[[$it getInst] getName]/[[$it getMTerm] getName]" } }
  puts "CLOCK GROUPS: gated net [$gated getName] now drives [llength $ins] input: $ins"
  if {[llength $ins] != 1} { error "clock groups: the gated net of $node should drive only its first repeater" }
}
set oi 0
foreach it [dict get $L others] { $it disconnect; $it connect [cg_at trunk "@$oi"]; puts "CLOCK GROUPS: [[$it getInst] getName]/[[$it getMTerm] getName] moved to the trunk feed (not balanced)"; incr oi }
set left {}; foreach it [$root getITerms] { if {[$it isInputSignal]} { lappend left "[[$it getInst] getName]/[[$it getMTerm] getName]" } }
puts "CLOCK GROUPS: the clock port net now drives [llength $left] inputs: $left"
if {[llength $left] != 2} { error "clock groups: the clock port net should drive only the array macro's first repeater and the trunk buffer" }
set fh [open $P/clock/gate_arcs.sdc w]; puts $fh [join $::cg_arcs "\n"]; close $fh
set fh [open $P/clock/groups.tsv w]; puts $fh [join $::cg_rows "\n"]; close $fh
puts "CLOCK GROUPS DONE: [llength $::cg_rows] nodes written to clock/groups.tsv"
