#!/bin/bash
# 2026-10-29 10:55 PM: the v11 macro's typical-corner repair at the global-route stage, then the rest of the build.
# accsub_v11_build.sh placed v11 at -65 ps typical register to register (10-24's 0025 build: -13) on the same
# accumulator-memory-register -> adder-operand paths, and the flow repairs only at its slow corner (skipped at the clock
# tree and after the global route for this block). Rather than route 3.5 hours on -65 ps, the build is cut just before
# its detailed route (chain/accsub_v11_cut.sh) and this runs chain/macro_grt_repair.sh's never-run repair (10-24
# night: internal paths only, the pin paths are budgets; setup then hold at 1000 ps typical, inside
# global_route -start/-end_incremental), gates on the result, then detailed route, finish, timing, abstract, export.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; RUN=$C/accsub_v11_run.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3 NUM_CORES=${3:-16} $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|No rule' $RUN | tail -4 | tee -a $LOG; }
sta(){ HRSTA_CFG=$A HRSTA_EXTRA_LIBS=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib bash $C/hr_corner_sta.sh $A "$@"; }
memgate(){ while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
[ -f $R/5_1_grt.odb ] && [ ! -e $R/5_2_route.odb ] || { say "STOP: no global route to repair, or a detailed route already exists"; exit 1; }
# RESUME_AFTER_REPAIR=1: the repair already wrote 5_1_grt.odb (newer than its backup); go straight to the gate and route
if [ "${RESUME_AFTER_REPAIR:-0}" != 1 ]; then
pm(){ (cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$A/config.mk" print-$1 2>/dev/null | tail -1 | sed 's/^[^:]*: //'); }
libs=$(pm TT_LIB_FILES); dont=$(pm DONT_USE_CELLS); pad=$(pm CELL_PAD_IN_SITES_DETAIL_PLACEMENT)
[ -n "$libs" ] && [ -n "$dont" ] || { say "STOP: no library or dont-use list"; exit 1; }
[ -f $R/5_1_grt.pre_tt_repair.odb ] || cp -p $R/5_1_grt.odb $R/5_1_grt.pre_tt_repair.odb
T=$C/accsub_v11_grt_repair_run.tcl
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
global_route -end_incremental -congestion_report_file [file dirname [info script]]/accsub_v11_grt_repair_congestion.rpt
estimate_parasitics -global_routing
state after
TCL
  echo "write_db $R/5_1_grt.odb"; echo "exit"; } > $T
say "MACRO TT REPAIR START (global-route stage, typical corner, 1000 ps)"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 28800 openroad -exit -no_init -no_splash -threads 16 $T" > $C/accsub_v11_grt_repair_run.log 2>&1
grep -E '^MACRO TT REPAIR|RSZ-00(32|46|60|62)|DPL-0036|GRT-|Error|ERROR' $C/accsub_v11_grt_repair_run.log | grep -v 'GRT-0246' | tail -12 | tee -a $LOG
fi
grep -q '^MACRO TT REPAIR after' $C/accsub_v11_grt_repair_run.log && [ $R/5_1_grt.odb -nt $R/5_1_grt.pre_tt_repair.odb ] || { say "STOP: the repair did not finish"; exit 1; }
# ('after:' only: 'after_setup' matched too on 10-30 12:36 AM, two numbers, and the gate stopped a passing repair)
rr=$(grep '^MACRO TT REPAIR after:' $C/accsub_v11_grt_repair_run.log | grep -oE 'register-to-register -?[0-9]+' | awk '{print $2}')
[ -n "$rr" ] && [ "$rr" -ge -10 ] || { say "STOP: after the repair the typical register-to-register worst is ${rr:-none} ps (gate: at least -10 ps before the 3.5 hour route)"; exit 2; }
memgate 52; say "repair ok (register to register $rr ps); detailed route ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB available)"
mk 43200 $R/5_route.odb 8; [ -f $R/5_route.odb ] || { say "STOP: detailed route failed"; err; exit 1; }
grep -E 'violations' $L/5_2_route.log | tail -1 | tee -a $LOG
# disk (10-30 6:16 AM the volume filled): finish writes ~10 GB
while [ $(df --output=avail -BG $R | tail -1 | tr -dc 0-9) -lt 14 ]; do say "waiting for disk: $(df -h $R | tail -1 | awk '{print $4}') free, finish needs ~14 GB"; sleep 600; done
mk 28800 finish; [ -f $R/6_final.odb ] && [ -f $R/6_final.gds ] || { say "STOP: finish failed"; err; exit 1; }
if [ -f $R/6_final.spef ]; then sta $R/6_final.odb $R/6_final.sdc spef:$R/6_final.spef accv11_final | tee -a $LOG
else sta $R/6_final.odb $R/6_final.sdc placement accv11_final | tee -a $LOG; fi
# STOP_AFTER_FINAL_STA=1 (v11b): the threshold-voltage swap and the export follow in accsub_v11_vt_hold.sh / _vt_export.sh
[ "${STOP_AFTER_FINAL_STA:-0}" = 1 ] && { say "routed and timed; stopping before the abstract (swap and export follow)"; exit 0; }
say "abstract and per-corner timing models"
mk 28800 generate_abstract; VT=SLVT bash $S/flow/common/write_corner_models.sh $R AccumulatorSubsystem >> $RUN 2>&1 && say "corner models written" || say "WARNING: corner models failed"
say "ACCSUB V11 BUILD DONE; export for the shell"
bash $C/prep_real_macro_v11.sh || { say "STOP: export / rename / v11 shape check failed"; exit 1; }
say "ACCSUB V11 EXPORTED"
