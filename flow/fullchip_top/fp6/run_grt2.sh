#!/bin/bash
# 2026-11-17, chip top (fp6): global route of the balanced clock tree database with the five pin-access abstract fixes (pa/fix_masters.tcl). The balanced database is copied straight
# to 4_cts.odb (do-4_cts would copy the unbalanced one). Antenna repair is skipped; routing layers come from clock/pre_grt.tcl.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
[ -s $R/4_1_cts_bal_pafix.odb ] && [ -s $R/4_cts.sdc ] || { echo "grt STOP: no balanced database or constraints" >> $P/status.log; exit 1; }
cp $R/4_1_cts_bal_pafix.odb $R/4_cts.odb
rm -f $R/5_1_grt.odb $R/5_1_grt-failed.odb
$P/mk.sh grt do-5_1_grt SKIP_ANTENNA_REPAIR=1
[ -s $R/5_1_grt.odb ] || { echo "grt STOP: no global route database" >> $P/status.log; exit 1; }
