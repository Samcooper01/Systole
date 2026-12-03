#!/bin/bash
# 2026-10-24 night: the AccumulatorSubsystem_0025 typical-corner repair at the global-route stage. The build repairs
# only at its flow corner (slow, 900 ps), so at the typical corner it carried hold violations from the clock tree on
# (-43 ps over 9003 endpoints; routed: -62 ps) and setup on the adder operand path (-62 ps; routed: -3 ps); it was routed without the flow's
# incremental repair. This does the flow's own incremental sequence (global_route.tcl) at the typical corner, 1000 ps:
# global-route parasitics, repair_timing setup then hold, detailed placement inside start/end_incremental, and writes
# a new 5_1_grt.odb (the old one kept as 5_1_grt.pre_tt_repair.odb); the detailed route then runs again from it
# (accsub_0025_build.sh route), with the earlier route's outputs moved to _route_before_tt_repair/.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/macro_grt_repair.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
# 2026-10-25 noon (Sam: "make sure that the shell can close with the new pin position before running the macro"): the
# macro work starts only if the routed shell (SHELL_GATE_LOG, default wp26) closes at the typical corner, 1 GHz:
# every-endpoint setup >= 0 ps and hold >= -1 ps, from the extracted parasitics.
GL=${SHELL_GATE_LOG:-$C/wp26_chain.log}; GT=${SHELL_GATE_TAG:-wp26_routed}
sw=$(grep -h "HRSTA_ALL $GT TT setup" $GL | tail -1 | grep -oE 'worst -?[0-9]+' | awk '{print $2}')
hw=$(grep -h "HRSTA_ALL $GT TT hold" $GL | tail -1 | grep -oE 'worst -?[0-9]+' | awk '{print $2}')
if [ -z "$sw" ] || [ "$sw" -lt 0 ] || [ -z "$hw" ] || [ "$hw" -lt -1 ]; then
  say "STOP: the routed shell does not close yet (typical setup ${sw:-none} ps, hold ${hw:-none} ps); the macro waits"; exit 1; fi
say "shell gate passed: routed shell typical setup $sw ps, hold $hw ps"
# 2026-10-25 12:30 AM: the shell is routed FIRST (wp23 cleared its clock-tree gate at +37 ps typical; the shell route
# is the bigger unknown, so it goes before this repair). wp23_route.sh then skips the route when run again by the
# driver and only re-times the routed shell against the repaired macro's models (pins and outline unchanged).
if [ "${SHELL_ROUTE_FIRST:-1}" = 1 ]; then
  say "the shell route first (wp23_route.sh)"
  bash $C/wp23_route.sh > $C/wp23_route.out 2>&1 || { say "STOP: the shell route stopped"; exit 1; }
  grep -E 'HRSTA_ALL wp23_routed|Number of violations' $C/wp23_chain.log | tail -5 | tee -a $LOG
fi
pm(){ (cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$A/config.mk" print-$1 2>/dev/null | tail -1 | sed 's/^[^:]*: //'); }
libs=$(pm TT_LIB_FILES); dont=$(pm DONT_USE_CELLS); pad=$(pm CELL_PAD_IN_SITES_DETAIL_PLACEMENT)
[ -n "$libs" ] && [ -n "$dont" ] || { say "STOP: no library or dont-use list"; exit 1; }
[ -f $R/5_1_grt.pre_tt_repair.odb ] || cp -p $R/5_1_grt.odb $R/5_1_grt.pre_tt_repair.odb
T=$C/macro_grt_repair_run.tcl
{ echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"
  for lf in $libs /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib; do echo "read_liberty $lf"; done
  echo "read_db $R/5_1_grt.pre_tt_repair.odb"; echo "read_sdc $R/5_1_grt.sdc"
  echo "source $ORFS/flow/platforms/asap7/setRC.tcl"
  echo "create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; set_propagated_clock [all_clocks]"
  echo "set_dont_use {$dont}"
  echo "set_placement_padding -global -left ${pad:-0} -right ${pad:-0}"
  cat <<'TCL'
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
global_route -end_incremental -congestion_report_file [file dirname [info script]]/macro_grt_repair_congestion.rpt
estimate_parasitics -global_routing
state after
TCL
  echo "write_db $R/5_1_grt.odb"; echo "exit"; } > $T
say "MACRO TT REPAIR START (global-route stage, typical corner, 1000 ps)"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 28800 openroad -exit -no_init -no_splash -threads 16 $T" > $C/macro_grt_repair_run.log 2>&1
grep -E '^MACRO TT REPAIR|RSZ-00(32|46|60|62)|DPL-0036|GRT-|Error|ERROR' $C/macro_grt_repair_run.log | grep -v 'GRT-0246' | tail -12 | tee -a $LOG
grep -q '^MACRO TT REPAIR after' $C/macro_grt_repair_run.log && [ $R/5_1_grt.odb -nt $R/5_1_grt.pre_tt_repair.odb ] || { say "STOP: the repair did not finish"; exit 1; }
mkdir -p $A/_route_before_tt_repair
for f in $R/5_2_route.odb $R/5_3_fillcell.odb $R/5_route.odb $R/5_route.sdc $R/6_* $L/5_2_route.log $L/5_3_fillcell.log $L/6_*; do [ -e $f ] && mv $f $A/_route_before_tt_repair/; done
say "MACRO TT REPAIR DONE; the earlier route's outputs are in _route_before_tt_repair/"
