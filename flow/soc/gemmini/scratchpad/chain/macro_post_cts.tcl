# POST_CTS for the AccumulatorSubsystem rebuild (2026-10-23 night): the flow runs with SKIP_CTS_REPAIR_TIMING=1 and
# this hook does, in order:
#   1. the per-pin boundary budgets re-anchored to the macro's own clock: they were written assuming its registers
#      clock 851.7 ps after its clock pin (the 10-06 macro); the median register clock arrival is measured here and every
#      input delay moves by (median - 851.7), every output delay by the opposite;
#   2. per-bank SRAM clock skew: the first clock tree put the eight accumulator SRAM banks at 636-871 ps (typical)
#      against a register median of 772 and the write-pipeline register that drives their enables at 900 (-182 ps into
#      the far banks), while every bank's output paths had 329-533 ps to spare. Each bank whose inputs fail gets a chain
#      of BUFx24 in front of its clock pin: delay = input deficit + 50 ps, capped at its output slack - 60 ps;
#   3. what the flow's repair step does: detailed placement, repair_timing_helper, detailed placement, check.
# Measured at the flow's corner (slow), as the flow's repair sees it.
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set ::mpc_block $block; set ::mpc_master [[ord::get_db] findMaster BUFx24_ASAP7_75t_SL]; set ::mpc_count 0
set_propagated_clock [all_clocks]
estimate_parasitics -placement
proc mpc_ps {s} { return [expr {abs($s) < 1e-3 ? $s * 1e12 : $s}] }

# ---- 1. budgets re-anchored
set lat {}; set n 0
foreach r [all_registers -edge_triggered] {
  incr n; if {$n % 20} continue
  set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp eq ""} continue
  set a [get_property [lindex $cp 0] arrival_max_rise]; if {$a ne ""} { lappend lat [mpc_ps $a] }
}
set lat [lsort -real $lat]; set med [lindex $lat [expr {[llength $lat] / 2}]]
set delta [expr {$med - 851.7}]
puts [format "MACRO POST CTS: register clock median %.0f ps (sample %d); budgets move by %+.0f ps" $med [llength $lat] $delta]
set fh [open $::env(MACRO_BUDGET_TXT)]; set nin 0; set nout 0
foreach line [split [read $fh] "\n"] {
  if {$line eq "" || [string index $line 0] eq "#"} continue
  lassign $line p d v
  set port [get_ports -quiet [list $p]]; if {$port eq ""} continue
  if {$d eq "input"} { set_input_delay -max [expr {$v + $delta}] -clock core_clock $port; incr nin } \
  else { set_output_delay -max [expr {$v - $delta}] -clock core_clock $port; incr nout }
}
close $fh
puts "MACRO POST CTS: budgets re-issued on $nin inputs and $nout outputs"

# ---- 2. per-bank SRAM clock skew
proc mpc_delay_clk {inst k} {
  set it [$inst findITerm clk]; set net [$it getNet]; set x [[$it getBBox] xMin]; set y [[$it getBBox] yMin]
  set prev $net
  for {set j 0} {$j < $k} {incr j} {
    set idx [incr ::mpc_count]
    set b [odb::dbInst_create $::mpc_block $::mpc_master "sram_clk_dly_$idx"]
    set nn [odb::dbNet_create $::mpc_block "sram_clk_dly_net_$idx"]; $nn setSigType CLOCK
    [$b findITerm A] connect $prev; [$b findITerm Y] connect $nn
    $b setLocation $x $y; $b setPlacementStatus PLACED
    set prev $nn
  }
  $it disconnect; $it connect $prev
}
for {set pass 1} {$pass <= 2} {incr pass} {
  estimate_parasitics -placement
  set added 0
  foreach inst [get_cells -hierarchical *bank_*] {
    set name [get_full_name $inst]; if {![string match *mem_0_ext/bank_* $name]} continue
    set ins [get_pins -of_objects $inst -filter "direction==input && name!=clk"]
    # (path objects from one find_timing_paths call are freed by the next: read each result first)
    set pi [find_timing_paths -to $ins -sort_by_slack -group_path_count 1]
    set si [expr {[llength $pi] ? [mpc_ps [get_property [lindex $pi 0] slack]] : 1e9}]
    set po [find_timing_paths -from $inst -sort_by_slack -group_path_count 1]
    set so [expr {[llength $po] ? [mpc_ps [get_property [lindex $po 0] slack]] : 1e9}]
    if {$si >= -10} { puts [format "MACRO POST CTS pass %d: %s in %.0f out %.0f, no change" $pass $name $si $so]; continue }
    set d [expr {min(-$si + 50.0, $so - 60.0)}]
    set k [expr {int($d / 38.0)}]
    if {$k < 1} { puts [format "MACRO POST CTS pass %d: %s in %.0f out %.0f, no room" $pass $name $si $so]; continue }
    mpc_delay_clk [sta::sta_to_db_inst $inst] $k; incr added $k
    puts [format "MACRO POST CTS pass %d: %s in %.0f out %.0f, %d delay buffers" $pass $name $si $so $k]
  }
  if {$added == 0} break
}
estimate_parasitics -placement

# ---- 3. the flow's repair step
set result [catch { detailed_placement } msg]
if {$result != 0} { error "macro_post_cts: detailed placement failed: $msg" }
estimate_parasitics -placement
repair_timing_helper
set result [catch { detailed_placement } msg]
if {$result != 0} { error "macro_post_cts: detailed placement after repair failed: $msg" }
check_placement -verbose
puts "MACRO POST CTS DONE"
