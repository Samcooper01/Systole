#!/bin/bash
# 2026-11-15: export the frozen Scratchpad shell (wp35e_s2, threshold-voltage swapped, real v11j accumulator macro inside)
# as a macro for the flat top. Reads the frozen files through symlinks in results/ (nothing in wp35e_s2 is written).
# Steps = tools/export_macro.sh minus ORFS generate_abstract (the detailed pass rewrites the LEF from the database anyway).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/common; X=$S/flow/_probe/scratchpad_export; R=$X/results/asap7/Scratchpad/base
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
say(){ echo "[$(date '+%F %T')] $*" | tee -a $X/summary.log; }
say "corner models (VT=SLVT LVT RVT; children: accumulator v11j, FakeRAM mem_ext)"
VT="SLVT LVT RVT" bash $C/write_corner_models.sh $R Scratchpad $S/flow/_probe/accsub_real_v11/AccumulatorSubsystem $X/mem_ext 2>&1 | sed 's/^/    /' | tee -a $X/summary.log
say "detailed abstract (no pad growth: minimum-width pins)"
ABSTRACT_GROW_PINS=__none__ WORK=$X $ORFS/tools/install/OpenROAD/bin/openroad -exit -no_init $C/detailed_abstract.tcl > $X/detailed.log 2>&1 || { say "detailed_abstract FAILED"; exit 1; }
say "carve, edge clear, coarsen"
/usr/bin/python3 $C/carve_pin_obs.py $R/Scratchpad.lef >> $X/detailed.log 2>&1 || { say "carve FAILED"; exit 1; }
/usr/bin/python3 $C/clear_edge_obs.py $R/Scratchpad.lef 0.4 M6 2>&1 | sed 's/^/    /' | tee -a $X/summary.log
/usr/bin/python3 $C/coarsen_abstract.py $R/Scratchpad.lef $R/Scratchpad_coarse.lef 3.0 M8,M9 2>&1 | sed 's/^/    /' | tee -a $X/summary.log
say "SHELL EXPORT DONE"
