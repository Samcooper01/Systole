# POST_CTS (2026-10-23): line the clock groups of clock_groups.tcl up by measurement, then legalize and repair timing
# (the flow runs with SKIP_CTS_REPAIR_TIMING=1 so that the repair sees the balanced tree; this hook does what the
# flow's repair step would: detailed_placement, repair_timing_helper, detailed_placement, check_placement).
# Target: the latest group's median register clock arrival. The accumulator macro counts its internal clock delay
# (its library's max_clock_tree_path, average of rise and fall: 851.7 ps for the fake abstract; HR_ACC_INSERTION_PS
# overrides it for the real macro). Each early group gets a chain of BUFx24 in front of its group buffer.
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set master [[ord::get_db] findMaster BUFx24_ASAP7_75t_SL]
set ins [expr {[info exists ::env(HR_ACC_INSERTION_PS)] ? $::env(HR_ACC_INSERTION_PS) : 851.7}]
set boxes {
  sram_gap01  {190 62 256 735}
  sram_gap12  {383 62 429 735}
  sram_gap23  {555 62 621 735}
  sram_right  {748 62 1016 735}
  sram_bottom {0 0 1016 62}
  left_strip  {0 1125 181 1824}
}
set ::hr_cb_block $block; set ::hr_cb_dbu $dbu; set ::hr_cb_boxes $boxes; set ::hr_cb_ins $ins; set ::hr_cb_master $master
proc hr_group_of {x y} {
  foreach {name box} $::hr_cb_boxes { lassign $box x0 y0 x1 y1; if {$x >= $x0 && $x <= $x1 && $y >= $y0 && $y <= $y1} { return $name } }
  return main
}
proc hr_medians {} {
  set vals [dict create]
  foreach r [all_registers -edge_triggered] {
    set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp eq ""} continue
    set i [sta::sta_to_db_inst $r]; lassign [$i getLocation] x y
    set g [hr_group_of [expr {$x / double($::hr_cb_dbu)}] [expr {$y / double($::hr_cb_dbu)}]]
    # only groups that exist (a box without registers was skipped by clock_groups.tcl)
    if {[$::hr_cb_block findInst "clk_split_$g"] eq "NULL"} { set g main }
    dict lappend vals $g [get_property [lindex $cp 0] arrival_max_rise]
  }
  set med [dict create]
  dict for {g l} $vals { set l [lsort -real $l]; dict set med $g [lindex $l [expr {[llength $l] / 2}]] }
  set a [get_pins acc_subsystem/clock]
  dict set med acc [expr {[get_property $a arrival_max_rise] + $::hr_cb_ins}]
  return $med
}
proc hr_insert_delay {g k} {
  set block $::hr_cb_block
  set b [$block findInst "clk_split_$g"]; if {$b eq "NULL"} { return 0 }
  set ait [$b findITerm A]; set nin [$ait getNet]; lassign [$b getLocation] bx by
  set prev $nin
  for {set j 0} {$j < $k} {incr j} {
    set idx [incr ::hr_cb_count]
    set d [odb::dbInst_create $block $::hr_cb_master "clk_bal_${g}_$idx"]
    set n [odb::dbNet_create $block "clk_bal_net_${g}_$idx"]; $n setSigType CLOCK
    [$d findITerm A] connect $prev; [$d findITerm Y] connect $n
    $d setLocation $bx $by; $d setPlacementStatus PLACED
    set prev $n
  }
  $ait disconnect; $ait connect $prev
  return $k
}
set ::hr_cb_count 0
set_propagated_clock [all_clocks]
for {set pass 1} {$pass <= 3} {incr pass} {
  estimate_parasitics -placement
  set med [hr_medians]
  set T 0; dict for {g m} $med { if {$m > $T} { set T $m } }
  set line "CLOCK BALANCE pass $pass target [format %.0f $T]:"; dict for {g m} $med { append line [format " %s %.0f" $g $m] }; puts $line
  set added 0
  dict for {g m} $med {
    # (a BUFx24 in a chain adds about 28 ps, not 18: wp17 at 11:55 AM overshot the target by 220 ps; buffers cannot be
    # taken back by a later pass, so round down and let passes 2-3 top up)
    set k [expr {int(($T - $m) / 28.0)}]
    if {$k >= 1} { incr added [hr_insert_delay $g $k]; puts "CLOCK BALANCE pass $pass: $k delay buffers in front of $g" }
  }
  if {$added == 0} break
}
estimate_parasitics -placement
set med [hr_medians]; set line "CLOCK BALANCE final:"; dict for {g m} $med { append line [format " %s %.0f" $g $m] }; puts $line
if {[info exists ::env(HR_CB_NO_REPAIR)] && $::env(HR_CB_NO_REPAIR)} {
  set result [catch { detailed_placement } msg]; if {$result != 0} { error "clock_balance: detailed placement failed: $msg" }
  puts "CLOCK BALANCE DONE (no repair)"; return
}
# what the flow's repair step does (cts.tcl with SKIP_CTS_REPAIR_TIMING=0)
set result [catch { detailed_placement } msg]
if {$result != 0} { error "clock_balance: detailed placement failed: $msg" }
estimate_parasitics -placement
repair_timing_helper
set result [catch { detailed_placement } msg]
if {$result != 0} { error "clock_balance: detailed placement after repair failed: $msg" }
check_placement -verbose
puts "CLOCK BALANCE DONE"
