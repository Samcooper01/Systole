#!/bin/bash
# 2026-11-15: export timing models + abstracts for every macro the flat top places, from the frozen routed databases.
# Gate per block: a make dry run must show ONLY do-generate_abstract (no flow stage would re-run), else skip it.
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; LOG=$S/flow/_probe/fullchip_survey/export_all.log
for p in core/rocket/Rocket core/fpu/FPU core/dcache/DCache core/frontend/Frontend core/ptw/PTW core/vector/VectorBackend \
         core/vector/VectorMemUnit gemmini/loop/LoopConv gemmini/loop/LoopMatmul gemmini/execute/AlwaysOutTransposer \
         gemmini/frontend/ReservationStation gemmini/tlb/DTLB_2 uncore/clint/CLINT uncore/debug/TLDebugModuleInner \
         uncore/plic/TLPLIC uncore/serial/DecoupledSerialPhy; do
  d=$S/flow/soc/$p; b=$(basename $p)
  steps=$(env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make -n DESIGN_CONFIG=$d/config.mk WORK_HOME=$d generate_abstract 2>&1" | grep -oE 'do-[a-z_0-9]+' | sort -u | tr '\n' ' ')
  if [ "$steps" != "do-generate_abstract " ]; then echo "$b SKIPPED: dry run would run: $steps" >> $LOG; continue; fi
  echo "$b START $(date '+%I:%M %p')" >> $LOG
  ABSTRACT_MIN_PIN_SIDE=0.024 ABSTRACT_GROW_PINS=__none__ bash $S/tools/export_macro.sh $d > $d/export_fullchip.log 2>&1; rc=$?
  echo "$b EXIT $rc: $(grep -E 'abstract check|exported:' $d/summary.log | tail -2 | tr '\n' ' ')" >> $LOG
done
echo "EXPORT ALL DONE" >> $LOG
