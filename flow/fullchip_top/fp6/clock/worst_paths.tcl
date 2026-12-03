# 2026-11-17, chip top (fp6): read-only look at the worst setup paths of the balanced clock tree database, typical corner,
# placement parasitics. Same loading as clock/tt_prop.tcl. Full reports go to clock/worst_paths.rpt.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
if {[file exists /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/gate_arcs.sdc]} { source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/gate_arcs.sdc }
source $::env(ORFS)/flow/platforms/asap7/setRC.tcl
set_wire_rc -clock -layer M7
set_propagated_clock [all_clocks]
estimate_parasitics -placement
set R /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/worst_paths.rpt
report_checks -path_delay max -fields {fanout slew} -digits 0 -group_path_count 2 -unique_paths_to_endpoint > $R
report_checks -path_delay max -fields {fanout slew} -digits 0 -group_path_count 2 -unique_paths_to_endpoint -to [all_registers -data_pins] >> $R
puts "WORST slew violations:"; report_check_types -max_slew -violators > /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/clock/worst_slew.rpt
# nets by fanout: how many signal nets have a very large fanout
set block [ord::get_db_block]; array set F {}
foreach n [$block getNets] { if {[$n getSigType] ne "SIGNAL"} continue; set k [llength [$n getITerms]]; foreach t {100 1000 10000} { if {$k > $t} { if {![info exists F($t)]} { set F($t) 0 }; incr F($t) } }; if {$k > 5000} { puts "WORST big net [$n getName] fanout $k" } }
foreach t {100 1000 10000} { puts "WORST signal nets with more than $t pins: [expr {[info exists F($t)] ? $F($t) : 0}]" }
puts "WORST DONE"
exit
