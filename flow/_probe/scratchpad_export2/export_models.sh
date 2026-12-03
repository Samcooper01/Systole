#!/bin/bash
# 2026-11-16: re-export the Scratchpad shell's corner timing models with its boundary false paths removed (see 6_final.sdc)
S=/home/sam/Geetus2.0/Systole; X=$S/flow/_probe/scratchpad_export2; R=$X/results/asap7/Scratchpad/base
VT="SLVT LVT RVT" bash $S/flow/common/write_corner_models.sh $R Scratchpad $S/flow/_probe/accsub_real_v11/AccumulatorSubsystem $S/flow/_probe/scratchpad_export/mem_ext > $X/export.log 2>&1
echo "EXPORT EXIT $?" >> $X/export.log
