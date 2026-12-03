#!/bin/bash
# 2026-10-30: routing design-rule check of the frozen shell against the real v11 macro abstract (see shell_realv11_drc.tcl).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R=$S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base; LOG=$C/wp35e_chain.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
OR(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME "$@" bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $T"; }
cp $S/flow/_probe/accsub_real_v11/AccumulatorSubsystem_coarse.lef $C/AccumulatorSubsystem_realv11.lef
say "routing design-rule check around the macro, real v11 abstract"
T=$C/shell_realv11_drc.tcl; OR DRC_DB=$R/6_final_vt.odb DRC_SWAP_LEF=$C/AccumulatorSubsystem_realv11.lef DRC_MARGIN=10 DRC_RPT=$C/shell_realv11_drc.rpt > $C/shell_realv11_drc.log 2>&1
grep -E '^DRC|ERROR' $C/shell_realv11_drc.log | tee -a $LOG
if ! grep -q '^DRC VIOLATIONS 0$' $C/shell_realv11_drc.log && [ "${DRC_BASELINE:-1}" = 1 ]; then
  say "baseline: the same check with the fake v11 abstract the shell was routed against"
  OR DRC_DB=$R/6_final_vt.odb DRC_MARGIN=10 DRC_RPT=$C/shell_fakev11_drc.rpt > $C/shell_fakev11_drc.log 2>&1
  grep -E '^DRC|ERROR' $C/shell_fakev11_drc.log | tee -a $LOG
fi
say "SHELL REAL-MACRO DRC DONE"
