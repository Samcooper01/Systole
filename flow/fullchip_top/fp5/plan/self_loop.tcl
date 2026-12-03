# 2026-11-16: the binding self-loop on the patch 0032 netlist: cmd_q.raddr[0] to itself
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
# (2026-11-17) minimum-analysis macro libraries (flow/common/write_min_model.sh): earliest clock-to-output and feedthrough delays, for honest hold
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
read_sdc $::env(SDC)
set r {system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.cmd_q.raddr[0]$_SDFFE_PN0P_}
report_checks -from [get_cells $r] -to [get_pins $r/D] -path_delay max -format full -fields {fanout cap slew} -digits 1
exit
