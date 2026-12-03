# PRE_CTS (2026-10-22, probe wp15 route): give the registers in hard-to-reach pockets their own clock subtrees.
#
# The register tree's late tail (4227 registers more than 200 ps after the median, p95 2076 vs p50 1743 ps) sat in
# two pockets the H-tree reaches only by long wires around macros: the gap between SRAM banks 2 and 3 and the strip
# under them (the bank-side logic), and the strip left of the accumulator macro. A plain buffer in front of each
# pocket's register clock pins makes a separate subtree, which the latency balancer aligns to the main tree (the
# same mechanism as sram_clock_split.tcl, which brought the SRAMs to the register median).
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set clk [$block findNet clock]
set master [[ord::get_db] findMaster BUFx24_ASAP7_75t_SL]
# name {x0 y0 x1 y1} in um
# the SRAM row (banks at x 60-193, 253-386, 426-558, 618-751; y 60-724): the bank-side logic lives in the gaps between
# banks, the margins beside the outer banks and the strip under them; the first try (one box at banks 2-3) only moved
# the tail to the next gap (11:00 PM), so every pocket gets its own subtree
set regions {
  sram_left   {0 62 62 735}
  sram_gap01  {190 62 256 735}
  sram_gap12  {383 62 429 735}
  sram_gap23  {555 62 621 735}
  sram_right  {748 62 936 735}
  sram_bottom {0 0 936 62}
  left_strip  {0 1050 125 1744}
}
# SRAMs that join a pocket's subtree, with the bank logic beside them (12:15 AM: a separate SRAM subtree came out
# 250-300 ps later than the banks' write registers, 4096 hold violations on the write data straight into the SRAMs)
set region_srams {
  sram_gap01 {spad_mems_0.mem.mem_ext/phys spad_mems_1.mem.mem_ext/phys}
  sram_gap23 {spad_mems_2.mem.mem_ext/phys spad_mems_3.mem.mem_ext/phys}
}
foreach {name box} $regions {
  lassign $box x0 y0 x1 y1
  set sinks {}
  if {[dict exists $region_srams $name]} {
    foreach sn [dict get $region_srams $name] {
      set si [$block findInst $sn]; if {$si eq "NULL"} { error "clock_region_split: no $sn" }
      set it [$si findITerm clk]
      if {[$it getNet] ne $clk} { error "clock_region_split: $sn clock pin is not on net clock" }
      lappend sinks $it
    }
  }
  foreach it [$clk getITerms] {
    if {![$it isInputSignal]} continue
    set inst [$it getInst]; set m [$inst getMaster]
    if {[$m isBlock]} continue
    if {[$inst getName] eq "sram_clk_split"} continue
    # register clock pins only: ASAP7 flip-flops' clock pin is CLK (the clock net's buffers use A)
    if {[[$it getMTerm] getName] ne "CLK"} continue
    lassign [$inst getLocation] x y
    set x [expr {$x / double($dbu)}]; set y [expr {$y / double($dbu)}]
    if {$x >= $x0 && $x <= $x1 && $y >= $y0 && $y <= $y1} { lappend sinks $it }
  }
  if {[llength $sinks] < 2} { puts "CLOCK REGION SPLIT $name: [llength $sinks] register clock pins, skipped"; continue }
  set net [odb::dbNet_create $block "clock_$name"]; $net setSigType CLOCK
  set buf [odb::dbInst_create $block $master "clk_split_$name"]
  set sx 0.0; set sy 0.0
  foreach it $sinks { lassign [[$it getInst] getLocation] x y; set sx [expr {$sx + $x}]; set sy [expr {$sy + $y}]; $it disconnect; $it connect $net }
  [$buf findITerm A] connect $clk; [$buf findITerm Y] connect $net
  $buf setLocation [expr {int($sx / [llength $sinks])}] [expr {int($sy / [llength $sinks])}]
  $buf setPlacementStatus PLACED
  puts [format "CLOCK REGION SPLIT %s: %d register clock pins behind clk_split_%s at (%.0f,%.0f) um" $name [llength $sinks] $name [expr {$sx / [llength $sinks] / $dbu}] [expr {$sy / [llength $sinks] / $dbu}]]
}
