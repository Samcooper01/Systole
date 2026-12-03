# drt_lean.tcl (2026-11-18, chip top fp6): detailed route without the flow's "grt::have_routes" check. Replaces the
# flow's detail_route.tcl for this top. Run with: mk.sh drt run RUN_SCRIPT=<this file> OPENROAD_EXE=<patched binary>
#   GCELL_PITCHES_IN_TILE=40 TA_PANEL_GCELLS=5 NUM_CORES=<threads> DRT_END_ITER=<n>
# Why: that check makes the global router rebuild its whole routing grid and every net's route in memory (about 12 GB
# on this die) only to answer yes, and the memory stays for the entire detailed route. Attempt 2 died at the 56 GB cap
# in the first routing pass with 43 GB already held before routing began. The detailed router reads its guides from
# the database itself and needs nothing from the global router.
# Otherwise the same detailed_route arguments as the flow. Order at the end: restore the rail via cuts, save the
# database, and only then run the checks that can fail (unrouted nets, antennas).
utl::set_metrics_stage "detailedroute__{}"
source $::env(SCRIPTS_DIR)/load.tcl
# Attempt 4: the database only. No timing libraries and no constraints: the detailed router uses neither, and loading
# them costs 6.3 GB that stays for the whole run (measured: 3.7 GB with read_db alone, 10.0 GB with load_design).
read_db $::env(RESULTS_DIR)/5_1_grt.odb
proc mem {tag} {
  set fh [open /proc/self/status]; set st [read $fh]; close $fh
  regexp {VmRSS:\s+(\d+)} $st -> rss; regexp {VmHWM:\s+(\d+)} $st -> hwm
  puts [format "MEM %s: now %.1f GB, peak %.1f GB" $tag [expr {$rss / 1048576.0}] [expr {$hwm / 1048576.0}]]; flush stdout
}
set ng 0; foreach n [[ord::get_db_block] getNets] { if {[llength [$n getGuides]] > 0} { incr ng } }
if {$ng == 0} { error "no route guides in the database" }
puts "TOP DRT: $ng nets carry guides"
mem loaded
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/route/pre_drt.tcl
set end_iter [expr {[info exists ::env(DRT_END_ITER)] ? $::env(DRT_END_ITER) : 64}]
log_cmd detailed_route -output_drc $::env(REPORTS_DIR)/5_route_drc.rpt -output_maze $::env(RESULTS_DIR)/maze.log \
  -droute_end_iter $end_iter -verbose 1 -drc_report_iter_step 5
mem detailed_route
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/route/post_drt.tcl
file copy -force $::env(RESULTS_DIR)/5_2_route_raw.odb $::env(RESULTS_DIR)/5_2_route.odb
file copy -force $::env(RESULTS_DIR)/5_1_grt.sdc $::env(RESULTS_DIR)/5_2_route.sdc
puts "TOP DRT: design_is_routed = [design_is_routed]"
catch { check_antennas -report_file $::env(REPORTS_DIR)/drt_antennas.log } amsg
puts "TOP DRT: antenna check: [string range $amsg 0 200]"
puts "DRT LEAN DONE"
