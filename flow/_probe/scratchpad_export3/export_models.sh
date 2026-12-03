#!/bin/bash
# 2026-11-17: re-export the Scratchpad shell's corner timing models with io_acc_write_0_valid timed as a mode signal
# (false paths at the end of 6_final.sdc; same frozen database and parasitics as scratchpad_export2)
S=/home/sam/Geetus2.0/Systole; X=$S/flow/_probe/scratchpad_export3; R=$X/results/asap7/Scratchpad/base
VT="SLVT LVT RVT" bash $S/flow/common/write_corner_models.sh $R Scratchpad $S/flow/_probe/accsub_real_v11/AccumulatorSubsystem $S/flow/_probe/scratchpad_export/mem_ext > $X/export.log 2>&1
echo "EXPORT EXIT $?" >> $X/export.log
