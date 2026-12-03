# 2026-11-17, chip top (fp6): dry check of clock grouping version 2 before the clock tree stage is spent on it.
# Typical corner, placement parasitics, clock wires on M7. Applies clock/pre_cts_v2.tcl to the placed database in
# memory (CG_MODE=check), measures the hand-built feed trees, writes nothing but clock/groups.tsv and the plan files.
# Passes when: every node buffer and every register and macro clock pin has a clock arrival, and the feed delays and
# slews are sane. The register groups have no tree yet (one buffer drives each whole group), so arrivals below a group
# buffer mean nothing here; only whether a clock reaches them does.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
source $::env(ORFS)/flow/platforms/asap7/setRC.tcl
set_wire_rc -clock -layer M7
set P /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
source $P/clock/pre_cts_v2.tcl
set_propagated_clock [all_clocks]
estimate_parasitics -placement
proc fin {a} { return [expr {$a ne "" && $a > -1e20 && $a < 1e20}] }
set rows {}; set bad 0
set fh [open $P/clock/groups.tsv]
foreach line [split [read $fh] "\n"] {
  set f [split $line "\t"]; if {[llength $f] != 6} continue
  lassign $f node parent kind buf probe lat
  set p [get_pins $buf/A]; set a [get_property $p arrival_max_rise]; set s [get_property $p slew_max_rise]
  if {![fin $a]} { incr bad; puts "CHECK: no clock arrival at $buf/A (node $node)"; continue }
  set pa ""
  if {$kind eq "macro"} { set pa [get_property [get_pins $probe] arrival_max_rise]; if {![fin $pa]} { incr bad; puts "CHECK: no clock arrival at macro pin $probe" } }
  lappend rows [list $a $s $node $parent $kind $pa $lat]
}
close $fh
puts "CHECK: [llength $rows] node buffers with a clock arrival, $bad without"
foreach kind {regs macro super} {
  set l {}; foreach r $rows { if {[lindex $r 4] eq $kind} { lappend l $r } }
  set l [lsort -real -index 0 $l]; set n [llength $l]; if {$n == 0} continue
  set sl [lsort -real -index 1 $l]
  puts [format "CHECK: %-5s %4d nodes: arrival at the node buffer input %.0f to %.0f ps (median %.0f); input slew %.0f to %.0f ps" $kind $n [lindex $l 0 0] [lindex $l end 0] [lindex $l [expr {$n / 2}] 0] [lindex $sl 0 1] [lindex $sl end 1]]
}
puts "CHECK: the 8 latest node buffers:"
foreach r [lrange [lsort -real -decreasing -index 0 $rows] 0 7] { puts [format "CHECK:   %-22s under %-6s %-5s arrival %7.0f ps, slew %5.0f ps" [lindex $r 2] [lindex $r 3] [lindex $r 4] [lindex $r 0] [lindex $r 1]] }
puts "CHECK: macro consumers (pin arrival plus the macro's internal clock delay):"
foreach r $rows { if {[lindex $r 4] eq "macro" && [fin [lindex $r 5]]} { puts [format "CHECK:   %-22s pin %7.0f + internal %6.0f = %7.0f ps" [lindex $r 2] [lindex $r 5] [lindex $r 6] [expr {[lindex $r 5] + [lindex $r 6]}]] } }
# the repeaters themselves
set worst 0; set wname ""; set n 0
foreach p [get_pins clk_feed_*/A] { incr n; set s [get_property $p slew_max_rise]; if {[fin $s] && $s > $worst} { set worst $s; set wname [get_full_name $p] } }
puts [format "CHECK: %d repeaters, worst input slew %.0f ps at %s" $n $worst $wname]
# every register: does a clock reach it
set tot 0; set none 0; set ex ""
foreach r [all_registers -edge_triggered] {
  set cp [get_pins -quiet -of_objects $r -filter "is_clock"]; if {$cp eq ""} continue
  incr tot; if {![fin [get_property [lindex $cp 0] arrival_max_rise]]} { incr none; if {$ex eq ""} { set ex [get_full_name [lindex $cp 0]] } }
}
puts "CHECK: $tot register clock pins, $none without a clock arrival $ex"
puts "CHECK DONE: [expr {$bad == 0 && $none == 0 ? "PASS" : "FAIL"}]"
exit
