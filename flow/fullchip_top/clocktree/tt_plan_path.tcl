# 2026-11-16: fp2 typical-corner timing (ideal clocks, no wires), two clocks: failing endpoints by block pair AND by launch -> capture clock, so the processor self-loops (now 2 ns) and the crossings (1 ns) show separately
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
read_sdc $::env(PLAN_SDC)
set M system.tile_prci_domain.element_reset_domain_rockettile.gemmini.ex_controller.mesh.mesh.hw
report_checks -to [get_pins $M/io_in_b_79[0]] -path_delay max -fields {fanout}
report_checks -from [get_pins $M/clock] -path_delay min -fields {fanout}
exit
