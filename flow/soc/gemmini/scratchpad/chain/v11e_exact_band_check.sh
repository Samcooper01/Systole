#!/bin/bash
# 2026-10-31 11:55 AM: the frozen shell's routing against the v11e macro's real metal: zero-widening abstract
# (chain/v11e_exact_abstract.sh) cropped to 12 um from the edges (AccumulatorSubsystem_exactv11e_band.lef), then the
# same-net / real classification.
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain; S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME DRC_DB=$S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb DRC_SWAP_LEF=$C/AccumulatorSubsystem_exactv11e_band.lef DRC_MARGIN=10 DRC_RPT=$C/shell_exactv11e_drc.rpt bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/shell_realv11_drc.tcl" > $C/shell_exactv11e_drc.log 2>&1
grep -E '^DRC|ERROR' $C/shell_exactv11e_drc.log
grep '^violation type' $C/shell_exactv11e_drc.rpt | sort | uniq -c | sort -rn | head -6
echo "involving the macro: $(grep -c 'acc_subsystem' $C/shell_exactv11e_drc.rpt)"
cd $S/tools && python3 $C/pin_end_samenet.py $C/shell_exactv11e_drc.rpt /dev/null $S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final.def $R/6_final.def $S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v $S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v 2>&1
echo EXACT BAND CHECK DONE
