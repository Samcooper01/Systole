#!/bin/bash
# 2026-10-30 11:35 PM: re-export the v11c macro after the clock-buffer setup fix (accsub_v11_clk_skew.tcl:
# clkbuf_leaf_2648_clock_regs SL -> R, setup -4.6 -> +3.9 ps typical, hold unchanged), then re-time the frozen shell.
# The fix moves no shape, so the shell's routing check against the abstract (accsub_v11c_resume.sh) stands.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
MK="cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3"
while systemctl --user is-active -q systole-accsub-v11c; do sleep 30; done
[ -f $R/6_final_skew.odb ] || { say "STOP: no clock-fixed database"; exit 1; }
say "V11C RE-EXPORT with the clock-buffer setup fix"
mv $R/6_final.odb $R/6_final.odb.pre_skew && mv $R/6_final_skew.odb $R/6_final.odb
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/accsub_v11c_defv.tcl" > $C/accsub_v11c_defv.log 2>&1
grep -E '^DEFV|ERROR' $C/accsub_v11c_defv.log | tee -a $LOG
grep -q '^DEFV master of the fixed clock buffer: BUFx24_ASAP7_75t_R' $C/accsub_v11c_defv.log && grep -q '^DEFV written' $C/accsub_v11c_defv.log || { say "STOP: the clock-fixed DEF / netlist were not written"; exit 1; }
say "layout merge with SLVT, LVT and RVT cell layouts (settings rewritten; the block's own LEFs set aside)"
# do-gds rewrites the layout settings with every threshold voltage's LEF (do-gds-merged alone kept the SLVT-only
# settings: 27 size-less dummy cells), and KLayout's DEF reader also loads every LEF beside the DEF (the block's own
# abstract: "Duplicate MACRO name"), so those are set aside for the merge
T0=$C/.accsub_v11_gds_start; touch $T0; sleep 1
mkdir -p $R/_lef_aside; mv $R/*.lef $R/*.lef.precarve $R/*.lef.preedge $R/_lef_aside/ 2>/dev/null
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "$MK do-gds 'ASAP7_USE_VT=SLVT LVT RVT'" > $C/accsub_v11_vt_gds.log 2>&1
mv $R/_lef_aside/* $R/ 2>/dev/null; rmdir $R/_lef_aside 2>/dev/null
grep -q -E 'ERROR|Error [12]' $C/accsub_v11_vt_gds.log && { say "STOP: the merge reported an error"; grep -E 'ERROR' $C/accsub_v11_vt_gds.log | head -2 | tee -a $LOG; exit 1; }
d=$(grep -c 'creating dummy macro' $C/accsub_v11_vt_gds.log); [ "$d" -eq 0 ] || { say "STOP: $d dummy cells in the merge"; exit 1; }
[ $R/6_final.gds -nt $T0 ] || { say "STOP: 6_final.gds was not rewritten by this run"; exit 1; }
say "merged: $(ls -la $R/6_final.gds | awk '{print $5}') bytes"
n=$(env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" bash -c "$MK -n generate_abstract" 2>&1 | grep -oE 'do-[a-z_0-9]+' | sort -u | tr '\n' ' ')
[ "$n" = "do-generate_abstract " ] || { say "STOP: make would run more than the abstract step: $n"; exit 1; }
say "corner models (SLVT LVT RVT), abstract, rename, v11 pin shapes"
EXPORT_VT="SLVT LVT RVT" bash $C/prep_real_macro_v11.sh || { say "STOP: export / rename / v11 shape check failed"; exit 1; }
say "ACCSUB V11C (CLOCK-FIXED) EXPORTED; re-time the frozen shell against it"
bash $C/wp35e_retime_v11.sh
say "V11C RE-EXPORT DONE"
