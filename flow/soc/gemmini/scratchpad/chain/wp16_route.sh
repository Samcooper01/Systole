#!/bin/bash
# 2026-10-22 overnight: route the best wp15 placement (seed 1: 2 endpoints short of 1 GHz typical after the census
# repair) on the fake accumulator macro. Clock tree WITH timing repair (the probe config skips it; the census
# modeled it), gated at each stage:
#   after the clock tree: typical worst register-to-register slack at a 1000 ps clock >= -150 ps (routing adds delay;
#     worse than that, routing will not close it, so stop and look);
#   global route must finish without a congestion error;
#   detailed route waits for 48 GB of available memory (a 1.3M-net block peaked at 46 GB).
# Then the final two-corner timing from the extracted parasitics. Times in 12-hour form.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D0=$S/flow/_probe/Scratchpad_fake
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; W=$S/flow/_probe/wp16_s2phi; R=$W/results/asap7/Scratchpad/base
LOG=$C/wp16_route.log; RUN=$C/wp16_route_run.log; : > $LOG; : > $RUN
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D0/config.mk WORK_HOME=$W PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 SKIP_CTS_REPAIR_TIMING=1 PRE_CTS_TCL=$C/cts_pre.tcl POST_CTS_TCL=$C/clock_balance.tcl CTS_ARGS='-sink_clustering_enable -repair_clock_nets -no_insertion_delay' $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
[ -f $R/3_place.odb ] || { say "STOP: no placement"; exit 1; }
# the first attempt (8:28 PM) stopped at the clock-tree gate: the SRAMs shared the accumulator macro's macro tree and
# were clocked ~350 ps early; cts_pre.tcl: clock input beside the macro clock pin, SRAM and register-pocket subtrees
rm -f $R/4_* $R/5_* $R/6_* $W/logs/asap7/Scratchpad/base/4_* $W/logs/asap7/Scratchpad/base/5_* $W/logs/asap7/Scratchpad/base/6_*
say "WP16 ROUTE START: seed 2 placement (wp16: 0 endpoints short in the census); clock tree with timing repair and the SRAM clock split"
mk 14400 $R/4_cts.odb; [ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; err; exit 1; }
grep -E 'CLOCK GROUPS|CLOCK BALANCE|CLOCK PORT|Path depth|hold buffers|repair_timing' $W/logs/asap7/Scratchpad/base/4_1_cts.log | tail -6 | tee -a $LOG
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp16r_cts | tee -a $LOG
tt=$(grep -h '^HRSTA_RESULT' $C/wp16r_cts_sta_TT.log | awk '{print $3}')
[ -n "$tt" ] || { say "STOP: no typical timing after the clock tree"; exit 1; }
# (2026-10-23 9:45 AM: the shell has never been routed; route it for routability and the routing timing delta even if
# the clock-tree result is short of 1 GHz typical, unless it is catastrophic)
if [ "$tt" -lt -500 ]; then say "STOP: typical worst $tt ps at 1000 ps after the clock tree"; exit 2; fi
say "clock tree done (typical worst $tt ps at 1000 ps); global route"
mk 10800 $R/5_1_grt.odb; [ -f $R/5_1_grt.odb ] || { say "STOP: global route failed"; err; exit 1; }
grep -E 'GRT-0096|overflow|Total wirelength' $W/logs/asap7/Scratchpad/base/5_1_grt.log | tail -4 | tee -a $LOG
until [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -ge 48 ]; do sleep 120; done
say "global route ok; detailed route ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB available)"
mk 43200 $R/5_route.odb; [ -f $R/5_route.odb ] || { say "STOP: detailed route failed"; err; exit 1; }
grep -E 'DRT-0198|violations|Total wire length' $W/logs/asap7/Scratchpad/base/5_2_route.log | tail -3 | tee -a $LOG
say "routed; finishing"
mk 10800 $R/6_final.odb; [ -f $R/6_final.odb ] || { say "STOP: finish failed"; err; exit 1; }
SP=$(ls $R/6_final.spef 2>/dev/null)
if [ -n "$SP" ]; then bash $C/hr_corner_sta.sh $W $R/6_final.odb $R/6_final.sdc spef:$SP wp16r_final | tee -a $LOG
else say "no 6_final.spef; placement-model parasitics"; bash $C/hr_corner_sta.sh $W $R/6_final.odb $R/6_final.sdc placement wp16r_final | tee -a $LOG; fi
say "WP16 ROUTE DONE"
