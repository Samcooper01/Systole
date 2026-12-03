#!/bin/bash
# 2026-10-23 7:15 AM: the mirrored-bank macro's detailed route was killed out of memory at 52.8 GB (12 threads; the
# 10-06 build fit). Rerun detailed route with 6 threads (the router's memory grows with threads), then finish,
# two-corner timing, abstract, per-corner models, and the shell evaluation against the real models.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_hr; R=$A/results/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_hr.log; RUN=$C/accsub_hr_run.log
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3 NUM_CORES=$2 $3" >> $RUN 2>&1; }
sta(){ HRSTA_CFG=$A HRSTA_EXTRA_LIBS=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib bash $C/hr_corner_sta.sh $A "$@"; }
rm -f $R/5_2_* $R/5_3_* $R/5_route.* $A/logs/asap7/AccumulatorSubsystem/base/5_2_*
say "detailed route again, 6 threads ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB available)"
mk 50400 6 $R/5_route.odb; [ -f $R/5_route.odb ] || { say "STOP: detailed route failed"; grep -E 'ERROR|Error|Killed' $RUN | tail -3 | tee -a $LOG; exit 1; }
grep -E 'Number of violations|Peak memory' $A/logs/asap7/AccumulatorSubsystem/base/5_2_route.log | tail -2 | tee -a $LOG
say "routed; finishing"
mk 10800 12 $R/6_final.odb; [ -f $R/6_final.odb ] || { say "STOP: finish failed"; exit 1; }
if [ -f $R/6_final.spef ]; then sta $R/6_final.odb $R/6_final.sdc spef:$R/6_final.spef accsub_hr_final | tee -a $LOG
else sta $R/6_final.odb $R/6_final.sdc placement accsub_hr_final | tee -a $LOG; fi
say "abstract and per-corner timing models"
mk 7200 12 generate_abstract; VT=SLVT bash $S/flow/common/write_corner_models.sh $R AccumulatorSubsystem >> $RUN 2>&1 && say "corner models written" || say "WARNING: corner models failed"
ls $R/AccumulatorSubsystem*.lib $R/AccumulatorSubsystem*.lef 2>/dev/null | tee -a $LOG
say "ACCSUB HR BUILD DONE"
bash $C/real_macro_eval.sh > $C/real_macro_eval.out 2>&1
