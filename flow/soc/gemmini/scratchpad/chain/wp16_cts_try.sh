#!/bin/bash
# clock tree only (no repair) with the SRAM clock split, then two-corner timing: does the split fix the skew?
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D0=$S/flow/_probe/Scratchpad_fake
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; W=$S/flow/_probe/wp16_s2phi; R=$W/results/asap7/Scratchpad/base
LOG=$C/wp16_cts_try.log; RUN=$C/wp16_cts_try_run.log; : > $LOG; : > $RUN
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
rm -f $R/4_* $W/logs/asap7/Scratchpad/base/4_*
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout 3600 make DESIGN_CONFIG=$D0/config.mk WORK_HOME=$W PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 SKIP_CTS_REPAIR_TIMING=1 HR_CB_NO_REPAIR=1 PRE_CTS_TCL=$C/cts_pre.tcl POST_CTS_TCL=$C/clock_balance.tcl CTS_ARGS='-sink_clustering_enable -repair_clock_nets -no_insertion_delay' $R/4_cts.odb" >> $RUN 2>&1
[ -f $R/4_cts.odb ] || { say "STOP: clock tree failed"; grep -E 'ERROR|Error' $RUN | tail -3 | tee -a $LOG; exit 1; }
grep -E 'CLOCK GROUPS|CLOCK BALANCE|CLOCK PORT|CTS-001[01]|Path depth|Error|ERROR' $W/logs/asap7/Scratchpad/base/4_1_cts.log | tee -a $LOG
bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp16try_cts | tee -a $LOG
say "TRY DONE"
