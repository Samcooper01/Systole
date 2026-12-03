#!/bin/bash
# 2026-10-23 11:55 AM: clock tree only (no repair) on the wp16 seed 2 placement, with the clock modeled on M7
# (cts_pre.tcl HR_CLK_RC_LAYER) and without the trunk (HR_CG_NO_TRUNK: the macro's branch shares the input tree
# again, so the hold check's common-path credit comes back). Question: how far does the clock latency drop from
# 2.64 ns, and what are setup and hold at both corners before any repair?
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D0=$S/flow/_probe/Scratchpad_fake
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; W=$S/flow/_probe/wp16_s2phi; R=$W/results/asap7/Scratchpad/base
LOG=$C/wp17_cts_try.log; RUN=$C/wp17_cts_try_run.log; : > $LOG; : > $RUN
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
export HR_CLK_RC_LAYER=M7
rm -f $R/4_* $R/5_* $R/6_* $W/logs/asap7/Scratchpad/base/4_* $W/logs/asap7/Scratchpad/base/5_* $W/logs/asap7/Scratchpad/base/6_*
say "WP17 CTS TRY START: clock on M7 model, no trunk, no repair"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout 3600 make DESIGN_CONFIG=$D0/config.mk WORK_HOME=$W PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 SKIP_CTS_REPAIR_TIMING=1 HR_CB_NO_REPAIR=1 HR_CG_NO_TRUNK=1 HR_CLK_RC_LAYER=M7 MIN_CLK_ROUTING_LAYER=M6 PRE_CTS_TCL=$C/cts_pre.tcl POST_CTS_TCL=$C/clock_balance.tcl CTS_ARGS='-sink_clustering_enable -repair_clock_nets -no_insertion_delay' $R/4_cts.odb" >> $RUN 2>&1
[ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; grep -E 'ERROR|Error' $RUN | tail -3 | tee -a $LOG; exit 1; }
grep -E 'CLOCK RC|CLOCK BALANCE (pass 1|final)|CTS-0098|Path depth|Average sink wire' $RUN | tee -a $LOG
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp17try_cts | tee -a $LOG
say "TRY DONE"
