# 2026-11-17, chip top (fp6): clock balance after clock tree synthesis, typical corner. Run through run_tt_sta.sh
# (typical libraries only, so every arrival below is a typical-corner arrival; the flow's own session mixes corners).
# Inputs (environment): ODB (the clock-tree database), SDC (the flow's 3_place.sdc), OUT_ODB (result),
# BAL_STEP (first guess of one delay buffer's delay in ps, default 24), BAL_PASSES (default 5).
#
# Reads clock/groups.tsv (written by clock/pre_cts.tcl): a tree of branches, each behind one buffer.
# Arrival of a branch:
#   registers  the median clock arrival over the registers below its buffer
#   macro      the arrival at the macro's clock pin plus the macro's internal clock delay (clock/macro_latency.txt)
#   gate/trunk the latest of its children
# A child that is earlier than the latest child of the same parent gets a chain of BUFx24 delay buffers in front of its
# buffer. Summed down the tree, every consumer ends at the arrival of the latest one (the array macro, about 5.7 ns).
# Buffers cannot be taken back, so pass 1 inserts 90 percent of the need and later passes round down; the real delay
# per buffer is measured on the chains after each legalization and used by the next pass.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
# Legalization window by window (the site records of the whole die do not fit in memory; dplwin/dpl_windows.tcl).
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/dplwin/dpl_windows.tcl
read_sdc $::env(SDC)
# the clock gates' enable arcs are off (clock/pre_cts_v2.tcl explains why); without this the processor clock reads late
if {[file exists /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/gate_arcs.sdc]} { source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/gate_arcs.sdc; puts "BALANCE: clock/gate_arcs.sdc applied" }
source $::env(ORFS)/flow/platforms/asap7/setRC.tcl
set_wire_rc -clock -layer M7
set_propagated_clock [all_clocks]
set P /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
set ::bl_block [ord::get_db_block]
set ::bl_master [[ord::get_db] findMaster BUFx24_ASAP7_75t_SL]
set ::bl_step [expr {[info exists ::env(BAL_STEP)] ? $::env(BAL_STEP) : 24.0}]
set passes [expr {[info exists ::env(BAL_PASSES)] ? $::env(BAL_PASSES) : 5}]
# the tree
set ::bl_nodes {}; set ::bl_parent [dict create]; set ::bl_kind [dict create]; set ::bl_buf [dict create]; set ::bl_probe [dict create]; set ::bl_lat [dict create]; set ::bl_bufnode [dict create]
set fh [open $P/clock/groups.tsv]
foreach line [split [read $fh] "\n"] {
  set f [split $line "\t"]; if {[llength $f] != 6} continue
  lassign $f node parent kind buf probe lat
  lappend ::bl_nodes $node; dict set ::bl_parent $node $parent; dict set ::bl_kind $node $kind; dict set ::bl_buf $node $buf
  dict set ::bl_probe $node $probe; dict set ::bl_lat $node $lat; dict set ::bl_bufnode $buf $node
  if {[$::bl_block findInst $buf] eq "NULL"} { error "balance: buffer $buf of node $node is not in the database" }
}
close $fh
puts "BALANCE: [llength $::bl_nodes] nodes"
# the branch buffer above a net (climb through the tree's buffers), cached per net
proc bl_buf_above {net} {
  set path {}; set g ""
  while {1} {
    set n [$net getName]
    if {[info exists ::bl_netbuf($n)]} { set g $::bl_netbuf($n); break }
    lappend path $n
    set drv ""; foreach it [$net getITerms] { if {[$it isOutputSignal]} { set drv $it; break } }
    if {$drv eq ""} break
    set inst [$drv getInst]; set in [$inst getName]
    if {[string match clk_split_* $in]} { set g $in; break }
    set a [$inst findITerm A]; if {$a eq "NULL"} break
    set net [$a getNet]; if {$net eq "NULL"} break
  }
  foreach n $path { set ::bl_netbuf($n) $g }
  return $g
}
# measured arrival of every node (ps); also the spread of each register branch
proc bl_measure {} {
  array unset ::bl_netbuf
  set vals [dict create]
  foreach r [all_registers -edge_triggered] {
    set i [sta::sta_to_db_inst $r]; set it [$i findITerm CLK]; if {$it eq "NULL"} continue
    set net [$it getNet]; if {$net eq "NULL"} continue
    set b [bl_buf_above $net]; if {$b eq "" || ![dict exists $::bl_bufnode $b]} continue
    set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp eq ""} continue
    set a [get_property [lindex $cp 0] arrival_max_rise]; if {$a eq ""} continue
    dict lappend vals [dict get $::bl_bufnode $b] $a
  }
  set M [dict create]; set ::bl_spread [dict create]
  foreach node $::bl_nodes {
    switch [dict get $::bl_kind $node] {
      regs {
        if {![dict exists $vals $node]} { error "balance: no register arrivals under node $node" }
        set l [lsort -real [dict get $vals $node]]; set n [llength $l]
        dict set M $node [lindex $l [expr {$n / 2}]]
        dict set ::bl_spread $node [format "%d registers, 5%% %.0f, 95%% %.0f, earliest %.0f, latest %.0f" $n [lindex $l [expr {$n / 20}]] [lindex $l [expr {$n - 1 - $n / 20}]] [lindex $l 0] [lindex $l end]]
      }
      macro {
        set p [get_pins [dict get $::bl_probe $node]]; if {[llength $p] != 1} { error "balance: macro pin [dict get $::bl_probe $node] not found" }
        set a [get_property $p arrival_max_rise]; if {$a eq ""} { error "balance: no clock arrival at [dict get $::bl_probe $node]" }
        dict set M $node [expr {$a + [dict get $::bl_lat $node]}]
      }
    }
  }
  # gates and the trunk: the latest child (children are listed after their parent, so walk the list backwards)
  foreach node [lreverse $::bl_nodes] {
    set par [dict get $::bl_parent $node]; if {$par eq "root"} continue
    if {![dict exists $M $node]} { error "balance: node $node has no arrival (a gate without children?)" }
    if {![dict exists $M $par] || [dict get $M $node] > [dict get $M $par]} { dict set M $par [dict get $M $node] }
  }
  return $M
}
proc bl_print {tag M} {
  set T 0; foreach node $::bl_nodes { if {[dict get $::bl_parent $node] eq "root" && [dict get $M $node] > $T} { set T [dict get $M $node] } }
  puts [format "BALANCE %s: target %.0f ps" $tag $T]
  foreach node $::bl_nodes {
    puts [format "BALANCE %s:   %-24s under %-6s %-5s arrival %7.0f  (%+6.0f to its parent's latest)" $tag $node [dict get $::bl_parent $node] [dict get $::bl_kind $node] [dict get $M $node] \
      [expr {[dict get $M $node] - ([dict get $::bl_parent $node] eq "root" ? $T : [dict get $M [dict get $::bl_parent $node]])}]]
  }
  dict for {node s} $::bl_spread { puts "BALANCE $tag:   $node: $s" }
  return $T
}
# k delay buffers in front of a node's buffer, stacked at its location (legalized afterwards)
set ::bl_count 0; set ::bl_chains [dict create]
proc bl_insert {node k} {
  set b [$::bl_block findInst [dict get $::bl_buf $node]]
  set ait [$b findITerm A]; set prev [$ait getNet]; lassign [$b getLocation] bx by
  for {set j 0} {$j < $k} {incr j} {
    set idx [incr ::bl_count]
    set d [odb::dbInst_create $::bl_block $::bl_master "clk_bal_${node}_$idx"]
    set n [odb::dbNet_create $::bl_block "clk_bal_net_${node}_$idx"]; $n setSigType CLOCK
    [$d findITerm A] connect $prev; [$d findITerm Y] connect $n
    $d setLocation $bx $by; $d setPlacementStatus PLACED
    if {$j == 0} { dict lappend ::bl_chains $node [list "clk_bal_${node}_$idx" $k] }
    set prev $n
  }
  $ait disconnect; $ait connect $prev
}
# measured delay per inserted buffer: over every chain of 5 or more, (arrival at the node buffer minus arrival at the
# chain's first buffer) divided by the buffers from that first buffer on. Chains of one node sit one after another.
proc bl_calibrate {} {
  set per {}
  dict for {node chains} $::bl_chains {
    set tot 0; foreach c $chains { incr tot [lindex $c 1] }
    if {$tot < 5} continue
    # (the latest chain is nearest the node buffer; the first chain's first buffer is the furthest upstream)
    set first [lindex [lindex $chains 0] 0]
    set a0 [get_property [get_pins $first/A] arrival_max_rise]; set a1 [get_property [get_pins [dict get $::bl_buf $node]/A] arrival_max_rise]
    lappend per [expr {($a1 - $a0) / double($tot)}]
  }
  if {[llength $per] == 0} { return }
  set per [lsort -real $per]; set ::bl_step [lindex $per [expr {[llength $per] / 2}]]
  puts [format "BALANCE: measured delay per buffer %.1f ps (median of %d chains, range %.1f to %.1f)" $::bl_step [llength $per] [lindex $per 0] [lindex $per end]]
}
proc bl_legalize {} {
  # (BAL_NO_LEGALIZE=1 is for the dry test on an unplaced database only)
  if {[info exists ::env(BAL_NO_LEGALIZE)] && $::env(BAL_NO_LEGALIZE)} { puts "BALANCE: legalization skipped (dry test)"; return }
  set_placement_padding -global -left 0 -right 0
  if {[catch { detailed_placement } msg]} { error "balance: detailed placement failed: $msg" }
}
for {set pass 1} {$pass <= $passes} {incr pass} {
  estimate_parasitics -placement
  if {$pass > 1} { bl_calibrate }
  set M [bl_measure]
  # 2026-11-17 guard: a branch no clock reaches reads as minus infinity and would ask for an endless chain. Stop instead.
  foreach node $::bl_nodes { set a [dict get $M $node]; if {$a eq "" || $a < -1e20 || $a > 1e20} { error "balance: no clock arrival at branch $node (pass $pass); nothing was written" } }
  set T0 [bl_print "pass $pass before" $M]
  if {$T0 < 1.0} { error "balance: arrivals are not in ps (target $T0)" }
  set added 0
  foreach node $::bl_nodes {
    set par [dict get $::bl_parent $node]
    if {$par eq "root"} { set T 0; foreach n2 $::bl_nodes { if {[dict get $::bl_parent $n2] eq "root" && [dict get $M $n2] > $T} { set T [dict get $M $n2] } } } else { set T [dict get $M $par] }
    set need [expr {$T - [dict get $M $node]}]
    if {$need > 8000.0} { error [format "balance: branch %s needs %.0f ps of delay, which is not a balance problem; nothing was written" $node $need] }
    set k [expr {int(($pass == 1 ? 0.9 : 1.0) * $need / $::bl_step)}]
    if {$k >= 1} { bl_insert $node $k; incr added $k; puts [format "BALANCE pass %d: %d delay buffers in front of %s (need %.0f ps at %.1f ps each)" $pass $k $node $need $::bl_step] }
  }
  if {$added == 0} { puts "BALANCE pass $pass: nothing to add"; break }
  puts "BALANCE pass $pass: $added buffers added in total; legalizing"
  bl_legalize
}
estimate_parasitics -placement
set M [bl_measure]
set T [bl_print final $M]
if {![info exists ::env(BAL_NO_LEGALIZE)] || !$::env(BAL_NO_LEGALIZE)} { check_placement -verbose }
write_db $::env(OUT_ODB)
puts "BALANCE DONE: $::bl_count delay buffers, target [format %.0f $T] ps, database $::env(OUT_ODB)"
exit
