source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
report_checks -from [get_cells {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.tagq.raddr[1]$_SDFFE_PN0P_}] -path_delay max -format full_clock_expanded -fields {fanout cap slew} -digits 1
report_checks -to [get_cells system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw] -path_delay max -group_path_count 3 -endpoint_path_count 1 -format end
exit
