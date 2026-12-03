# 2026-11-17: fp5 clock plan check in full static timing. Typical corner, ideal clocks, no wires. Applies the plan's
# clock latency (PLANFILE: node, latency_ps, macro) to every clock pin of every node off zero, adds the plan's
# exceptions, and reports worst setup and hold over ALL paths (not only the extracted edges).
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
# (2026-11-17) minimum-analysis macro libraries (flow/common/write_min_model.sh): earliest clock-to-output and feedthrough delays, for honest hold
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
read_sdc $::env(SDC)
source $::env(PLAN)/plan_exceptions.sdc
set n 0; set skipped 0
set f [open $::env(PLANFILE)]; gets $f
while {[gets $f line] >= 0} {
  lassign [split $line \t] node lat mac
  if {abs($lat) < 0.5} { continue }
  if {[catch {set c [get_cells $node]}] || [llength $c] == 0} { incr skipped; continue }
  set cps [get_pins -of_objects $c -filter "is_register_clock"]
  if {[llength $cps] == 0} { incr skipped; continue }
  set_clock_latency [expr {$lat}] $cps
  incr n
}
close $f
puts "PLAN latencies applied: $n nodes; skipped $skipped"; flush stdout
report_worst_slack -max -digits 1
report_worst_slack -min -digits 1
report_tns -digits 1
report_checks -path_delay max -group_path_count 8 -endpoint_path_count 1 -format end
report_checks -path_delay min -group_path_count 8 -endpoint_path_count 1 -format end
puts "PLAN failing setup endpoints: [llength [find_timing_paths -path_delay max -slack_max 0 -group_path_count 1000000 -endpoint_path_count 1]]"
puts "PLAN failing hold endpoints (below -50 ps): [llength [find_timing_paths -path_delay min -slack_max -50 -group_path_count 1000000 -endpoint_path_count 1]]"
puts "PLAN failing hold endpoints (below 0): [llength [find_timing_paths -path_delay min -slack_max 0 -group_path_count 1000000 -endpoint_path_count 1]]"
exit
