source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
set I system.tile_prci_domain.element_reset_domain_rockettile
foreach {a b} [list $I.frontend $I.fpuOpt $I.fpuOpt $I.vector_unit.vu $I.dcache $I.dcache $I.dcache $I.core] {
  puts "=== $a -> $b"
  report_checks -through [get_pins $a/*] -through [get_pins $b/*] -fields {slew cap fanout} -digits 1 -format full_clock_expanded
}
exit
