#!/bin/bash
# 2026-11-01 2:50 PM: the Scratchpad's final layout: the frozen shell (wp35e, threshold-voltage swapped) merged with the
# real v11j accumulator macro's layout and every threshold voltage's cell layouts. The SRAM banks are FakeRAM black boxes
# (no layout: GDS_ALLOW_EMPTY). Fresh work directory flow/_probe/wp35e_final; the merge's sub-targets are run directly
# (do-gds would copy the merged layout a second time) and the result renamed to 6_final.gds.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
D=$S/flow/_probe/Scratchpad_fp6; W=$S/flow/_probe/wp35e_final; RD=$W/results/asap7/Scratchpad/base
IN=$S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb
LOG=$C/wp35e_final.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
[ -f $IN ] && [ -f $S/flow/_probe/accsub_real_v11/6_final.gds ] || { say "STOP: missing shell database or macro layout"; exit 1; }
grep -q 'ACCSUB V11J DONE' $C/accsub_v11.log || { say "STOP: v11j is not finished"; exit 1; }
mkdir -p $RD $W/logs/asap7/Scratchpad/base $W/objects/asap7/Scratchpad/base $W/reports/asap7/Scratchpad/base
say "SHELL FINAL: DEF and netlist from the swapped shell"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME FIN_IN=$IN FIN_OUT=$RD bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/wp35e_final_finals.tcl" > $C/wp35e_final_finals.log 2>&1
grep -E '^FINALS|ERROR' $C/wp35e_final_finals.log | tee -a $LOG
grep -q '^FINALS written' $C/wp35e_final_finals.log && [ -s $RD/6_final.def ] || { say "STOP: no final DEF"; exit 1; }
while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 45 ]; do sleep 120; done
say "layout merge: shell + real v11j macro + SLVT, LVT and RVT cells ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB available)"
T0=$C/.wp35e_final_gds_start; touch $T0; sleep 1
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG=$D/config_final.mk WORK_HOME=$W PYTHON_EXE=/usr/bin/python3 do-klayout_tech do-klayout do-klayout_wrap do-gds-merged 'ASAP7_USE_VT=SLVT LVT RVT'" > $C/wp35e_final_gds.log 2>&1
grep -q -E 'ERROR|Error [12]' $C/wp35e_final_gds.log && { say "STOP: the merge reported an error"; grep -E 'ERROR|Error' $C/wp35e_final_gds.log | head -3 | tee -a $LOG; exit 1; }
grep 'creating dummy macro' $C/wp35e_final_gds.log | sed 's/^/DUMMY /' | sort | uniq -c | tee -a $LOG
d=$(grep 'creating dummy macro' $C/wp35e_final_gds.log | grep -v -c '_ext_phys'); [ "$d" -eq 0 ] || { say "STOP: $d dummy cells that are not SRAM black boxes"; exit 1; }
[ $RD/6_1_merged.gds -nt $T0 ] || { say "STOP: no merged layout from this run"; exit 1; }
mv $RD/6_1_merged.gds $RD/6_final.gds
say "SHELL FINAL LAYOUT: $RD/6_final.gds ($(ls -la $RD/6_final.gds | awk '{print $5}') bytes)"
