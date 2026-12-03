# PRE_DETAIL_ROUTE hook for a bus-planned level. With pre-routed FIXED wires in the database,
# reloading the post-global-route database leaves grt::have_routes false although every
# router-owned net has its guides stored (3862/3862 at C2), and detail_route.tcl then aborts
# with "Global routing failed". Reading the guide file back restores the router's view.
set guides [file join $::env(RESULTS_DIR) route.guide]
if { [file exists $guides] } {
  read_guides $guides
  puts "pre_detail_route_bus: guides re-read from $guides (have_routes = [grt::have_routes])"
}
