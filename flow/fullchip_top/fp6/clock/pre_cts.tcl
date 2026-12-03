# 2026-11-17, chip top (fp6): clock grouping, run by the flow before clock tree synthesis (PRE_CTS_TCL).
#
# Why. The synthesizer in this build cannot align hardened macros whose internal clock delays differ (the 128x128 array
# 5664 ps, the Scratchpad 878 ps, the rest 58 to 369 ps): it builds one tree for all macros on a net and balances it
# against the register tree by average arrival. So the tool is run with -no_insertion_delay and the alignment is done by
# us: every clock consumer gets its own branch behind its own buffer here, and clock/balance.tcl measures each branch
# after the trees exist and pads the early ones. This is the Scratchpad shell recipe
# (flow/soc/gemmini/scratchpad/chain/clock_groups_v6.tcl) scaled to the chip.
#
# The tree of branches (every node is one BUFx24 named clk_split_<node>, or clk_trunk):
#   clock_uncore port
#     MeshInt128                    the array macro alone: the latest consumer, it sets the target
#     trunk                         everything else; one shared delay chain goes in front of it
#       main                        every register on the port's net
#       <macro>                     each other hardened macro or memory clocked from the port's net
#       proc                        the processor clock gate (its latch and its AND cell together)
#         pmain, <macro>            the gated net's registers; each processor macro
#       dbg                         the debug clock gate (latch and AND cell)
#         dmain, <macro>            the gated net's registers; the debug module's gated clock pin
# A gate's latch and AND cell stay together behind one buffer so a delay chain in front of it moves both.
# Output: clock/groups.tsv (node, parent, kind, buffer instance, macro clock pin, macro internal clock delay in ps).
# Legalization (inside the flow's clock tree stage, after synthesis) must run window by window: the legalizer's site
# records for this die do not fit this machine's memory (see dplwin/dpl_windows.tcl).
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/dplwin/dpl_windows.tcl
set_wire_rc -clock -layer M7
puts "CLOCK GROUPS: clock wires modeled on M7"
set P /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
set block [ord::get_db_block]; set ::cg_dbu [[ord::get_db_tech] getDbUnitsPerMicron]; set ::cg_block $block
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
    } elseif {[string match clk_split_* [[$it getInst] getName]] || [[$it getInst] getName] eq "clk_trunk"} {
    } else { dict lappend r others $it }
  }
  return $r
}
# a node: its buffer on the parent net at loc (database units), its sinks moved to its own net; returns that net
proc cg_node {node parent parent_net kind sinks loc {probe -} {lat 0.0}} {
  set bname [expr {$node eq "trunk" ? "clk_trunk" : "clk_split_$node"}]
  set net [odb::dbNet_create $::cg_block "clock_$node"]; $net setSigType CLOCK
  set buf [odb::dbInst_create $::cg_block $::cg_master $bname]
  foreach it $sinks { $it disconnect; $it connect $net }
  [$buf findITerm A] connect $parent_net; [$buf findITerm Y] connect $net
  $buf setLocation [lindex $loc 0] [lindex $loc 1]; $buf setPlacementStatus PLACED
  lappend ::cg_rows [join [list $node $parent $kind $bname $probe $lat] "\t"]
  puts [format "CLOCK GROUPS %-24s under %-6s %-5s %7d sinks, buffer at (%.1f, %.1f) um" $node $parent $kind [llength $sinks] [expr {[lindex $loc 0] / double($::cg_dbu)}] [expr {[lindex $loc 1] / double($::cg_dbu)}]]
  return $net
}
proc cg_centroid {its} {
  set sx 0.0; set sy 0.0; set n 0
  foreach it $its { lassign [[$it getInst] getLocation] x y; set sx [expr {$sx + $x}]; set sy [expr {$sy + $y}]; incr n }
  return [list [expr {int($sx / $n)}] [expr {int($sy / $n)}]]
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
# one node per macro clock pin, named by the macro's master (a second pin of the same master gets _2, _3, ...)
proc cg_macro_nodes {parent parent_net macs} {
  foreach it $macs {
    set mn [[[$it getInst] getMaster] getName]
    dict incr ::cg_used $mn; set k [dict get $::cg_used $mn]
    set node [expr {$k == 1 ? $mn : "${mn}_$k"}]
    set lat [expr {[dict exists $::cg_lat $mn] ? [dict get $::cg_lat $mn] : 0.0}]
    cg_node $node $parent $parent_net macro [list $it] [cg_outside $it] "[[$it getInst] getName]/[[$it getMTerm] getName]" $lat
  }
}

set bt [$block findBTerm clock_uncore]; if {$bt eq "NULL"} { error "clock groups: no port clock_uncore" }
set root [$bt getNet]
set L [cg_loads $root]
puts [format "CLOCK GROUPS: port net %s has %d registers, %d macro pins, %d latches, %d AND cells, %d other loads" [$root getName] [llength [dict get $L regs]] [llength [dict get $L macs]] [llength [dict get $L lats]] [llength [dict get $L ands]] [llength [dict get $L others]]]
# gate: the shape found on the floorplan database (clock/discover_fp5.log). Anything else means the netlist changed
# under this script; stop instead of building a tree on a guess.
if {[llength [dict get $L regs]] < 300000 || [llength [dict get $L macs]] != 17 || [llength [dict get $L lats]] != 2 || [llength [dict get $L ands]] != 2} {
  error "clock groups: unexpected loads on the clock port net (expected over 300000 registers, 17 macro pins, 2 latches, 2 AND cells)"
}
# the array macro stays on the port's net; the trunk carries everything else
set mesh {}; set macs {}
foreach it [dict get $L macs] { if {[[[$it getInst] getMaster] getName] eq "MeshInt128"} { lappend mesh $it } else { lappend macs $it } }
if {[llength $mesh] != 1} { error "clock groups: expected one MeshInt128 clock pin, found [llength $mesh]" }
dict incr ::cg_used MeshInt128
cg_node MeshInt128 root $root macro $mesh [cg_outside [lindex $mesh 0]] "[[[lindex $mesh 0] getInst] getName]/[[[lindex $mesh 0] getMTerm] getName]" [dict get $::cg_lat MeshInt128]
# (the trunk buffer is created first so its net exists; it is placed after its children are known)
set trunk [cg_node trunk root $root super {} {0 0}]
cg_node main trunk $trunk regs [dict get $L regs] [cg_centroid [dict get $L regs]]
cg_macro_nodes trunk $trunk $macs
# the two clock gates: a latch on the port's net whose output feeds an AND cell that is also on the port's net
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
  lassign [$and getLocation] ax ay
  cg_node $node trunk $trunk super [list $lit $cpin] [list $ax $ay]
  set gated [[$and findITerm Y] getNet]
  set G [cg_loads $gated]
  puts [format "CLOCK GROUPS: gated net %s has %d registers, %d macro pins, %d other loads" [$gated getName] [llength [dict get $G regs]] [llength [dict get $G macs]] [expr {[llength [dict get $G lats]] + [llength [dict get $G ands]] + [llength [dict get $G others]]}]]
  if {$node eq "proc" && ([llength [dict get $G regs]] < 3000 || [llength [dict get $G macs]] != 7)} { error "clock groups: unexpected loads on the processor clock net (expected over 3000 registers and 7 macro pins)" }
  if {$node eq "dbg" && [llength [dict get $G macs]] != 1} { error "clock groups: unexpected loads on the debug clock net (expected 1 macro pin)" }
  set sub [expr {$node eq "proc" ? "pmain" : "dmain"}]
  if {[llength [dict get $G regs]] > 0} { cg_node $sub $node $gated regs [dict get $G regs] [cg_centroid [dict get $G regs]] }
  cg_macro_nodes $node $gated [dict get $G macs]
}
# whatever else hung on the port's net (the buffer that drives the memory clock output port) rides on the trunk
foreach it [dict get $L others] { $it disconnect; $it connect $trunk; puts "CLOCK GROUPS: [[$it getInst] getName]/[[$it getMTerm] getName] moved to the trunk (not balanced)" }
# the trunk buffer at the centre of its children
set tb [$block findInst clk_trunk]; set kids {}
foreach it [$trunk getITerms] { if {[$it isInputSignal] && [string match clk_split_* [[$it getInst] getName]]} { lappend kids $it } }
lassign [cg_centroid $kids] tx ty; $tb setLocation $tx $ty
puts [format "CLOCK GROUPS: trunk buffer at (%.1f, %.1f) um over %d branches" [expr {$tx / double($::cg_dbu)}] [expr {$ty / double($::cg_dbu)}] [llength $kids]]
set left {}; foreach it [$root getITerms] { if {[$it isInputSignal]} { lappend left "[[$it getInst] getName]/[[$it getMTerm] getName]" } }
puts "CLOCK GROUPS: the clock port net now drives [llength $left] inputs: $left"
if {[llength $left] != 2} { error "clock groups: the clock port net should drive only the array macro's buffer and the trunk buffer" }
set fh [open $P/clock/groups.tsv w]; puts $fh [join $::cg_rows "\n"]; close $fh
puts "CLOCK GROUPS DONE: [llength $::cg_rows] nodes written to clock/groups.tsv"
