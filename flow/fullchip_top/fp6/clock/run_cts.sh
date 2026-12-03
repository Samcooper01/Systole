#!/bin/bash
# 2026-11-17: fp6 clock tree stage, the flow's own cts.tcl through its unconditional step target (see dplwin/run_dp.sh
# for why). Hooks come from config.mk: PRE_CTS_TCL = clock/pre_cts.tcl (one branch per clock consumer, and the
# window-by-window legalizer), CTS_ARGS with -no_insertion_delay, SKIP_CTS_REPAIR_TIMING = 1.
# Writes results/.../4_1_cts.odb. The balance (clock/run_balance.sh) is a separate step.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
[ -s $R/3_place.odb ] && [ -s $R/3_place.sdc ] || { echo "cts STOP: no 3_place" >> $P/status.log; exit 1; }
rm -f $R/4_1_cts.odb
$P/mk.sh cts do-4_1_cts
[ -s $R/4_1_cts.odb ] || { echo "cts STOP: no clock tree database" >> $P/status.log; exit 1; }
