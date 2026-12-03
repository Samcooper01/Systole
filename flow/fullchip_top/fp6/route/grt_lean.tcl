# grt_lean.tcl (2026-11-17, chip top fp6): global route without any timing work. Replaces the flow's global_route.tcl
# for this top. Run with: mk.sh grt run RUN_SCRIPT=<this file> OPENROAD_EXE=<patched binary> GCELL_PITCHES_IN_TILE=40
# Why: the flow's script routes with -resistance_aware and then estimates parasitics and reports timing, all in the
# session that also holds the routing grid. Attempt 4 died at the 54 GB cap in the third congestion iteration. Timing
# driven routing buys nothing here (the top's timing misses are tens of nanoseconds on macro to macro paths), so this
# script routes for congestion only, allows leftover congestion (guides are still written), and reports no timing.
# Differences from the flow's script: no -resistance_aware, -critical_nets_percentage 0, -allow_congestion, no
# estimate_parasitics, no report_metrics, no repair steps (they were already off). The database is saved after the pin
# access check (4_cts_pa.odb) so a later attempt does not have to repeat those 18 minutes.
utl::set_metrics_stage "globalroute__{}"
source $::env(SCRIPTS_DIR)/load.tcl
erase_non_stage_variables grt
load_design 4_cts.odb 4_cts.sdc
proc mem {tag} {
  set fh [open /proc/self/status]; set st [read $fh]; close $fh
  regexp {VmRSS:\s+(\d+)} $st -> rss; regexp {VmHWM:\s+(\d+)} $st -> hwm
  puts [format "MEM %s: now %.1f GB, peak %.1f GB" $tag [expr {$rss / 1048576.0}] [expr {$hwm / 1048576.0}]]; flush stdout
}
mem loaded
source_step_tcl PRE GLOBAL_ROUTE
log_cmd pin_access
mem pin_access
write_db $::env(RESULTS_DIR)/4_cts_pa.odb
set rc [catch {
  log_cmd global_route -congestion_report_file $::env(REPORTS_DIR)/congestion.rpt -congestion_iterations 30 \
    -congestion_report_iter_step 5 -verbose -allow_congestion -critical_nets_percentage 0
} msg]
mem global_route
if {$rc} {
  puts "GRT LEAN FAILED: [string range $msg 0 400]"
  write_db $::env(RESULTS_DIR)/5_1_grt-failed.odb
  exit 1
}
write_db $::env(RESULTS_DIR)/5_1_grt.odb
file copy -force $::env(RESULTS_DIR)/4_cts.sdc $::env(RESULTS_DIR)/5_1_grt.sdc
puts "GRT LEAN DONE"
