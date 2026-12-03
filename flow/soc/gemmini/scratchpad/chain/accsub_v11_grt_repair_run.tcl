source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib.gz
read_liberty /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base/5_1_grt.pre_tt_repair.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base/5_1_grt.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; set_propagated_clock [all_clocks]
set_dont_use {*x1p*_ASAP7* *xp*_ASAP7* SDF* ICG*}
set_placement_padding -global -left 0 -right 0
proc ps {s} { return [format %.0f [expr {abs($s) < 1e-3 ? $s * 1e12 : $s}]] }
# (path objects from one find_timing_paths call are freed by the next: read each result before searching again)
proc state {tag} {
  set r [all_registers]
  set p [find_timing_paths -from $r -to $r -sort_by_slack -group_path_count 1]; set rr [expr {[llength $p] ? [ps [get_property [lindex $p 0] slack]] : "none"}]
  set p [find_timing_paths -sort_by_slack -group_path_count 1]; set sa [expr {[llength $p] ? [ps [get_property [lindex $p 0] slack]] : "none"}]
  set ns [llength [find_timing_paths -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]
  set p [find_timing_paths -path_delay min -sort_by_slack -group_path_count 1]; set ha [expr {[llength $p] ? [ps [get_property [lindex $p 0] slack]] : "none"}]
  set nh [llength [find_timing_paths -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]
  puts "MACRO TT REPAIR $tag: setup register-to-register $rr ps, every endpoint $sa ps over $ns endpoints; hold $ha ps over $nh endpoints"
}
# internal paths only (2026-10-24 9 PM): the routed macro was -3 ps register to register but -434 ps over 10,851
# endpoints on paths from its pins, which are timed against per-pin budgets, not real parent paths (the shell on the
# real macro, wp23, is that check, and the shell's own hold repair covers the pins' hold); chasing them would add
# buffers for budget numbers. The pins' paths are cut for this session only.
set_false_path -from [all_inputs -no_clocks]
set_false_path -to [all_outputs]
estimate_parasitics -global_routing
state before
repair_timing -setup -setup_margin 0 -skip_last_gasp -verbose
estimate_parasitics -global_routing
state after_setup
repair_timing -hold -hold_margin 0 -verbose
global_route -start_incremental
detailed_placement
check_placement -verbose
global_route -end_incremental -congestion_report_file [file dirname [info script]]/accsub_v11_grt_repair_congestion.rpt
estimate_parasitics -global_routing
state after
write_db /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base/5_1_grt.odb
exit
