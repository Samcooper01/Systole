# PRE_DETAIL_ROUTE_TCL (2026-11-18, chip top fp6): make the detailed router save the database after every repair
# iteration (results/.../drt_snap/drt_iter<N>.odb). Why: the route has no other checkpoint, takes many hours, and a
# kill or a stall in a late iteration would otherwise lose everything. A snapshot still has the rail via cuts hidden
# (route/pdn_v1.tcl); call pdn_v1_restore on it before using it. run_drt.sh keeps only the two newest snapshots.
file mkdir $::env(RESULTS_DIR)/drt_snap
set_debug_level DRT snapshot 1
detailed_route_debug -snapshot_dir $::env(RESULTS_DIR)/drt_snap
puts "TOP DRT: snapshots after every iteration in $::env(RESULTS_DIR)/drt_snap"
