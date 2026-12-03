# PRE_CTS (2026-10-23): every clock sink group behind its own buffer, so clock_balance.tcl (POST_CTS) can line the
# groups up by measurement. Runs after clock_port_move.tcl. The clock-tree command runs with -no_insertion_delay, so
# it builds each group's subtree without its own latency balancing; the balancer's pre-repair estimates had left the
# subtrees 150-300 ps apart (wp15, 11:19 PM and 12:16 AM runs), and it can only add delay.
#   1. bypass the resizer's buffers on the clock input net (placement left a ~700 ps repeater chain along the input's
#      old route; every clock path paid it);
#   2. groups: the SRAM-row pockets (each SRAM pair with the bank logic beside it), the strip left of the accumulator
#      macro, the accumulator macro alone (near the clock input), and the main register body;
#   3. record each group's sinks in ::hr_clock_groups for clock_balance.tcl (same session).
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set master [[ord::get_db] findMaster BUFx24_ASAP7_75t_SL]
set bt [$block findBTerm clock]; set clk [$bt getNet]
# (hooks are sourced inside a proc: the helper below reads these through explicit globals)
set ::hr_block $block; set ::hr_master $master; set ::hr_clk $clk

# ---- 1. bypass buffers on the clock input chain
set nbyp 0
while {1} {
  set hit ""
  foreach it [$clk getITerms] {
    if {![$it isInputSignal]} continue
    set inst [$it getInst]; set mn [[$inst getMaster] getName]
    if {[string match BUF* $mn] && [[$it getMTerm] getName] eq "A"} { set hit $inst; break }
  }
  if {$hit eq ""} break
  set y [$hit findITerm Y]; set nout [$y getNet]
  foreach it [$nout getITerms] { if {$it ne $y} { $it disconnect; $it connect $clk } }
  [$hit findITerm A] disconnect; $y disconnect
  odb::dbInst_destroy $hit; odb::dbNet_destroy $nout; incr nbyp
}
puts "CLOCK GROUPS: bypassed $nbyp buffers on the clock input net"

# ---- 2. groups: name -> box (um) or special
set boxes {
  sram_gap01  {190 62 256 735}
  sram_gap12  {383 62 429 735}
  sram_gap23  {555 62 621 735}
  sram_right  {748 62 1016 735}
  sram_bottom {0 0 1016 62}
  left_strip  {0 1125 181 1824}
}
set group_srams {
  sram_gap01 {spad_mems_0.mem.mem_ext/phys spad_mems_1.mem.mem_ext/phys}
  sram_gap23 {spad_mems_2.mem.mem_ext/phys spad_mems_3.mem.mem_ext/phys}
}
set ::hr_clock_groups [dict create]
proc hr_move_group {name sinks loc} {
  set block $::hr_block; set master $::hr_master; set clk $::hr_clk
  if {[llength $sinks] < 1} { return }
  set net [odb::dbNet_create $block "clock_$name"]; $net setSigType CLOCK
  set buf [odb::dbInst_create $block $master "clk_split_$name"]
  foreach it $sinks { $it disconnect; $it connect $net }
  [$buf findITerm A] connect $clk; [$buf findITerm Y] connect $net
  $buf setLocation [lindex $loc 0] [lindex $loc 1]; $buf setPlacementStatus PLACED
  set names {}; foreach it [lrange $sinks 0 2999] { lappend names "[[$it getInst] getName] [[$it getMTerm] getName]" }
  dict set ::hr_clock_groups $name $names
  puts [format "CLOCK GROUPS %s: %d sinks behind clk_split_%s" $name [llength $sinks] $name]
}
# register clock pins on the clock net, with locations
set regs {}
foreach it [$clk getITerms] {
  if {![$it isInputSignal]} continue
  set inst [$it getInst]; if {[[$inst getMaster] isBlock]} continue
  if {[[$it getMTerm] getName] ne "CLK"} continue
  lassign [$inst getLocation] x y
  lappend regs [list $it [expr {$x / double($dbu)}] [expr {$y / double($dbu)}]]
}
set taken [dict create]
foreach {name box} $boxes {
  lassign $box x0 y0 x1 y1
  set sinks {}; set sx 0.0; set sy 0.0
  foreach r $regs {
    lassign $r it x y
    if {[dict exists $taken $it]} continue
    if {$x >= $x0 && $x <= $x1 && $y >= $y0 && $y <= $y1} { lappend sinks $it; dict set taken $it 1; set sx [expr {$sx + $x}]; set sy [expr {$sy + $y}] }
  }
  set n [llength $sinks]
  if {[dict exists $group_srams $name]} {
    foreach sn [dict get $group_srams $name] { lappend sinks [[$block findInst $sn] findITerm clk] }
  }
  if {$n == 0} { puts "CLOCK GROUPS $name: no registers, skipped"; continue }
  hr_move_group $name $sinks [list [expr {int($sx / $n * $dbu)}] [expr {int($sy / $n * $dbu)}]]
}
# the accumulator macro alone, its buffer beside its clock pin (the clock input is there, clock_port_move.tcl)
set acc [$block findInst acc_subsystem]; set accit [$acc findITerm clock]; set b [$accit getBBox]
hr_move_group acc [list $accit] [list [expr {[$b xMin] - int(4.0 * $dbu)}] [expr {([$b yMin] + [$b yMax]) / 2}]]
# the main register body: every register clock pin still on the clock net
set sinks {}; set sx 0.0; set sy 0.0
foreach r $regs { lassign $r it x y; if {![dict exists $taken $it]} { lappend sinks $it; set sx [expr {$sx + $x}]; set sy [expr {$sy + $y}] } }
set n [llength $sinks]
hr_move_group main $sinks [list [expr {int($sx / $n * $dbu)}] [expr {int($sy / $n * $dbu)}]]
# ---- 4. a trunk (2026-10-23 9:20 AM): the clock input drives only the accumulator macro's group buffer (beside it) and
# one trunk buffer at the centre of the other groups. Before, the tool built a 9-level tree on the input net over all
# eight group buffers, the macro's branch paid it, and the macro's internal delay (851 ps) set the balance target for
# everyone at 2.8 ns; the derate on that latency cost 150-200 ps between groups and broke hold. Now the macro's branch
# is short and the target is the slowest register group (about 2.2 ns in the 1:41 AM measurement).
if {![info exists ::env(HR_CG_NO_TRUNK)] || !$::env(HR_CG_NO_TRUNK)} {
  set trunk_net [odb::dbNet_create $block clock_trunk]; $trunk_net setSigType CLOCK
  set trunk [odb::dbInst_create $block $master clk_trunk]
  set sx 0; set sy 0; set n 0
  foreach it [$clk getITerms] {
    if {![$it isInputSignal]} continue
    set inst [$it getInst]; if {[$inst getName] eq "clk_split_acc"} continue
    lassign [$inst getLocation] x y; set sx [expr {$sx + $x}]; set sy [expr {$sy + $y}]; incr n
    $it disconnect; $it connect $trunk_net
  }
  [$trunk findITerm A] connect $clk; [$trunk findITerm Y] connect $trunk_net
  $trunk setLocation [expr {$sx / $n}] [expr {$sy / $n}]; $trunk setPlacementStatus PLACED
  puts [format "CLOCK GROUPS: trunk buffer at (%.0f,%.0f) um drives %d group buffers; the accumulator macro's stays on the input" [expr {$sx / $n / double($dbu)}] [expr {$sy / $n / double($dbu)}] $n]
}
set left {}; foreach it [$clk getITerms] { if {[$it isInputSignal]} { lappend left "[[$it getInst] getName]/[[$it getMTerm] getName]" } }
puts "CLOCK GROUPS: the clock input net now drives [llength $left] inputs: [lrange $left 0 12]"
