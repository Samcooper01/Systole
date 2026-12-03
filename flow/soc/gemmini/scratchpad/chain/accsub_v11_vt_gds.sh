#!/bin/bash
# 2026-10-30 5:55 AM: redo the swapped v11 macro's layout merge. accsub_v11_vt_export.sh ran only do-gds-merged with
# ASAP7_USE_VT="SLVT LVT RVT": it read the LVT / RVT cell layouts, but the layout tool's settings file
# (objects/.../klayout.lyt, written at the build's finish) lists only the SLVT LEF, so KLayout made a size-less dummy
# for every LVT / RVT master (27 "creating dummy macro" warnings), and a DEF placement in a flipped orientation needs
# the cell's size: those cells could sit a row height off. do-gds rewrites the settings file (do-klayout_tech,
# do-klayout) with every threshold voltage's LEF, then merges and copies 6_final.gds. Waits for the export unit first
# (its make generate_abstract checks 6_final.gds against klayout.lyt, and a newer settings file mid-export would make it
# re-merge with the SLVT-only config).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
while systemctl --user is-active -q systole-accsub-v11-vtexp; do sleep 30; done
# 6:20 AM fix: KLayout's DEF reader also loads every LEF beside the DEF, and since the export the block's own abstract
# LEFs sit in the results folder ("Duplicate MACRO name: AccumulatorSubsystem"; the finish-time merge ran before they
# existed). They are set aside for the merge and put back after. Success is judged against this run's start time
# (the 6:15 AM run passed a check against the netlist's time with the layout not rewritten).
T0=$C/.accsub_v11_gds_start; touch $T0; sleep 1
mkdir -p $R/_lef_aside; mv $R/*.lef $R/*.lef.precarve $R/*.lef.preedge $R/_lef_aside/ 2>/dev/null
trap 'mv $R/_lef_aside/* $R/ 2>/dev/null; rmdir $R/_lef_aside 2>/dev/null' EXIT
say "MACRO GDS REDO: layout settings with SLVT, LVT and RVT LEFs, then merge"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3 do-gds 'ASAP7_USE_VT=SLVT LVT RVT'" > $C/accsub_v11_vt_gds2.log 2>&1
lyt=$A/objects/asap7/AccumulatorSubsystem/base/klayout.lyt
grep -q '_28_L_1x_220121a.lef' $lyt && grep -q '_28_R_1x_220121a.lef' $lyt || { say "STOP: the layout settings still lack the LVT / RVT LEFs"; exit 1; }
d=$(grep -c 'creating dummy macro' $C/accsub_v11_vt_gds2.log)
[ "$d" -eq 0 ] || { say "STOP: $d dummy macros in the merge"; grep 'creating dummy macro' $C/accsub_v11_vt_gds2.log | head -3 | tee -a $LOG; exit 1; }
grep -q -E 'ERROR|Error [12]' $C/accsub_v11_vt_gds2.log && { say "STOP: the merge reported an error"; grep -E 'ERROR' $C/accsub_v11_vt_gds2.log | head -2 | tee -a $LOG; exit 1; }
[ $R/6_final.gds -nt $T0 ] && [ $R/6_1_merged.gds -nt $T0 ] || { say "STOP: 6_final.gds was not rewritten by this run"; exit 1; }
say "MACRO GDS REDO DONE: $(ls -la $R/6_final.gds | awk '{print $5}') bytes, 0 dummy macros, LVT / RVT LEFs in the settings"
