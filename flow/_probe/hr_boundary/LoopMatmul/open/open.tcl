# 2026-11-17: the six LoopMatmul half-rate registers whose data pin stays structurally open while the phase bit is 0.
# Read-only on the frozen database. Question: at a 1000 ps clock, do the open paths meet a ONE-cycle setup check?
set RES $::env(MM_RES)
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(MM_LIBS) { read_liberty $l }
read_db $RES/6_final.odb
create_clock -name core_clock -period 1000 [get_ports clock]
read_spef $RES/6_final.spef
set_propagated_clock [all_clocks]
set_input_delay -clock core_clock -max -100000 [all_inputs -no_clocks]
foreach c [get_cells hr_phase*] { foreach p [get_pins -of_objects $c -filter "direction == output"] {
  set_case_analysis [expr {[string match */QN [get_full_name $p]] ? 1 : 0}] $p } }
set_case_analysis 0 [get_ports reset]
foreach r {_72560_ cmd_q.maybe_full$_SDFFCE_PP0P_ ex.k[3]$_SDFFCE_PP0P_ ldA.state$_SDFFCE_PP0P_ ldB.state$_SDFFCE_PP0P_ ldD.state$_SDFFCE_PP0P_} {
  set d [get_pins [string map {[ \\[ ] \\]} $r]/D]
  puts "OPEN $r setup slack at 1000 ps, no margin: [get_property $d slack_max]"
}
puts "=== ldD.state worst open path"
report_checks -to [get_pins {ldD.state$_SDFFCE_PP0P_/D}] -path_delay max -format full -digits 1 -fields {fanout}
puts "=== count of endpoints with negative single-cycle slack under phase = 0"
set n 0; foreach p [find_timing_paths -path_delay max -slack_max 0 -group_path_count 100000 -endpoint_path_count 1] { incr n; puts "NEG [get_full_name [get_property $p endpoint]] [format %.1f [expr {[get_property $p slack]}]]" }
puts "NEG total $n"
puts "OPEN DONE"
exit
