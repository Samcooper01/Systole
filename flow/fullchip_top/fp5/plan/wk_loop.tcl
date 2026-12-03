# 2026-11-17: the binding loop of what-if closure "wk": LoopMatmul (gemmini.mod_1) <-> one bit of unrolled_cmd_q. Latest and
# earliest paths between the two, and the same for the whole macro: which output pins launch the latest and earliest paths.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
if {[info exists ::env(TT_MINLIBS)]} { foreach l $::env(TT_MINLIBS) { read_liberty -min $l } }
read_db $::env(ODB)
if {[info exists ::env(PRE)]} { source $::env(PRE) }
read_sdc $::env(SDC)
if {[info exists ::env(CASE_SDC)]} { source $::env(CASE_SDC) }
set G system.tile_prci_domain.element_reset_domain_rockettile.gemmini
set m [get_cells $G.mod_1]
set d [get_pins "$G.unrolled_cmd_q.ram_ext.Memory\[0\]\[72\]\$_DFFE_PP_/D"]
puts "=== MAX mod_1 -> bit 72"
report_checks -from $m -to $d -path_delay max -format full -digits 1
puts "=== MIN mod_1 -> bit 72"
report_checks -from $m -to $d -path_delay min -format full -digits 1
puts "=== per output pin of mod_1: worst setup and hold slack of paths through it"
foreach p [get_pins -of_objects $m -filter "direction == output"] {
  puts [format "OUT %-60s %s %s" [get_property $p lib_pin_name] [get_property $p slack_max] [get_property $p slack_min]] }
puts "=== per input pin of mod_1"
foreach p [get_pins -of_objects $m -filter "direction == input"] {
  puts [format "IN %-60s %s %s" [get_property $p lib_pin_name] [get_property $p slack_max] [get_property $p slack_min]] }
puts "WK LOOP DONE"
exit
