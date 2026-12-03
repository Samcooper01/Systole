# PRE_CTS (2026-10-22, probe wp15 route): give the scratchpad SRAMs their own clock subtree.
#
# Clock-tree synthesis puts every macro clock pin on one macro tree (the accumulator macro and the four SRAMs) and
# balances that tree against the registers using the accumulator macro's own internal clock delay (its library's
# max_clock_tree_path, 660-891 ps, correct for a hardened block). The SRAMs have none, so they were clocked about
# 350 ps before the registers that feed them (typical worst -577 ps at 1 GHz after the clock tree, the bank queues
# into the SRAM enables; 11169 hold violations).
#
# A plain buffer in front of the SRAM clock pins makes them a separate (gated-clock style) subtree, which the
# latency balancer balances on its own (TritonCTS initOneClockTree: a non-sink cell on a clock net starts a child
# tree; LatencyBalancer balances per node). The accumulator macro stays on the macro tree with its insertion delay.
set block [ord::get_db_block]
set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set clk [$block findNet clock]
if {$clk eq "NULL"} { error "sram_clock_split: no net clock" }
set master [[ord::get_db] findMaster BUFx24_ASAP7_75t_SL]
if {$master eq "NULL"} { error "sram_clock_split: no BUFx24_ASAP7_75t_SL" }
set srams {}
foreach it [$clk getITerms] {
  set inst [$it getInst]
  if {[[$inst getMaster] getName] eq "mem_ext_phys" && [[$it getMTerm] getName] eq "clk"} { lappend srams $it }
}
if {[llength $srams] == 0} { error "sram_clock_split: no SRAM clock pins on net clock" }
set n2 [odb::dbNet_create $block clock_sram]
$n2 setSigType CLOCK
set buf [odb::dbInst_create $block $master sram_clk_split]
set xs 0; set ytop 0
foreach it $srams {
  set b [[$it getInst] getBBox]
  set xs [expr {$xs + ([$b xMin] + [$b xMax]) / 2}]
  if {[$b yMax] > $ytop} { set ytop [$b yMax] }
  $it disconnect; $it connect $n2
}
[$buf findITerm A] connect $clk
[$buf findITerm Y] connect $n2
# just above the SRAM row, at the SRAMs' mean x; the post-clock-tree legalization snaps it to a row
$buf setLocation [expr {$xs / [llength $srams]}] [expr {$ytop + int(2.0 * $dbu)}]
$buf setPlacementStatus PLACED
puts "SRAM CLOCK SPLIT: [llength $srams] SRAM clock pins moved to net clock_sram behind sram_clk_split at ([expr {$xs / [llength $srams] / double($dbu)}], [expr {$ytop / double($dbu) + 2.0}]) um"
