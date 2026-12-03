source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
set R [get_cells {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.cmd_q.raddr[0]$_SDFFE_PN0P_}]
set S [get_cells system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw]
report_checks -from $R -to $S -path_delay max -format full_clock_expanded -digits 1
report_checks -from $S -to $R -path_delay max -format full_clock_expanded -digits 1
exit
