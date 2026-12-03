#!/bin/bash
# 2026-10-30 5:25 AM: export the threshold-voltage-swapped v11 macro (internal hold -26.1 -> +0.3 ps typical, setup
# +12.4 ps, 5,990 swaps, no routing change) and re-time the frozen shell against it.
#   1. keep the unswapped finals as *.pre_vt; write 6_final.odb / .def / .v from 6_final_vt.odb (accsub_v11_vt_finals.tcl)
#   2. merge the layout with every threshold voltage's cell layouts (ASAP7_USE_VT on the make command line, so the
#      config's mtime does not change), 6_final.gds from it
#   3. check make would run only the abstract step (a finish rerun would rewrite 6_final.odb from the unswapped fill)
#   4. prep_real_macro_v11.sh with EXPORT_VT="SLVT LVT RVT" (corner models, abstract, rename, v11 pin shapes)
#   5. wp35e_retime_v11.sh (the frozen shell against the real macro's models)
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
MK="cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3"
[ -f $R/6_final_vt.odb ] || { say "STOP: no swapped database"; exit 1; }
say "MACRO VT EXPORT: finals from the swapped database"
# (10-30: the disk is tight; the unswapped database is kept by renaming, the netlist, DEF and layout are rewritten)
[ -e $R/6_final.odb.pre_vt ] || mv $R/6_final.odb $R/6_final.odb.pre_vt
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/accsub_v11_vt_finals.tcl" > $C/accsub_v11_vt_finals.log 2>&1
grep -E '^FINALS|ERROR' $C/accsub_v11_vt_finals.log | tee -a $LOG
grep -q '^FINALS written' $C/accsub_v11_vt_finals.log || { say "STOP: the swapped finals were not written"; exit 1; }
rm -f $R/6_final_vt.odb   # now the same as 6_final.odb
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
say "ACCSUB V11 (SWAPPED) EXPORTED; re-time the frozen shell against it"
bash $C/wp35e_retime_v11.sh
