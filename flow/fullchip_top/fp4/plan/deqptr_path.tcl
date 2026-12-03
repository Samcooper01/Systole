# 2026-11-16: the Scratchpad -> srams_read_3 request queue read pointer edge: -1455.8 ps (edges.tsv) vs -265.8 ps (edges_mac_max.tsv)
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
set r {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad_io_srams_read_3_req_deq_ptrs_0$_SDFF_PN0_}
puts "=== worst paths to the pointer's D, any start"
report_checks -to [get_pins $r/D] -path_delay max -group_path_count 4 -endpoint_path_count 4 -unique_paths_to_endpoint -format full_clock_expanded -digits 1
puts "=== worst path from the Scratchpad to it"
report_checks -from [get_cells system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw] -to [get_pins $r/D] -path_delay max -format full_clock_expanded -digits 1
exit
