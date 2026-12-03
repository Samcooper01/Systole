# 2026-11-17: is the -1224.8 ps edge (Scratchpad -> register on io_dma_write_resp_valid) of the edges step real?
# The same endpoint asked three ways: the 5 worst unique paths (as edges.tcl asks), the worst path from the Scratchpad
# alone (as edges_mac.tcl asks), and the full report of the 5.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
if {[info exists ::env(PRE)]} { source $::env(PRE) }
read_sdc $::env(SDC)
if {[info exists ::env(CASE_SDC)]} { source $::env(CASE_SDC) }
set G system.tile_prci_domain.element_reset_domain_rockettile.gemmini
set d [get_pins whatif_spadreg_3167/D]
puts "=== A: 5 unique paths to the endpoint"
foreach p [find_timing_paths -to $d -path_delay max -slack_max 400 -group_path_count 1000000 -endpoint_path_count 5 -unique_paths_to_endpoint] {
  puts [format "A %-110s slack %.1f" [get_full_name [get_property $p startpoint]] [get_property $p slack]] }
puts "=== B: worst path from the Scratchpad"
foreach p [find_timing_paths -from [get_cells $G.spad.hw] -to $d -path_delay max -slack_max 100000 -group_path_count 1000000 -endpoint_path_count 1] {
  puts [format "B %-110s slack %.1f" [get_full_name [get_property $p startpoint]] [get_property $p slack]] }
puts "=== C: 5 unique paths from the Scratchpad"
foreach p [find_timing_paths -from [get_cells $G.spad.hw] -to $d -path_delay max -slack_max 100000 -group_path_count 1000000 -endpoint_path_count 5 -unique_paths_to_endpoint] {
  puts [format "C %-110s slack %.1f" [get_full_name [get_property $p startpoint]] [get_property $p slack]] }
puts "=== D: full report of the 5"
report_checks -to $d -path_delay max -format full -digits 1 -group_path_count 5 -endpoint_path_count 5 -unique_paths_to_endpoint
puts "WJ LOOP2 DONE"
exit
