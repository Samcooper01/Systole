#!/bin/bash
# 2026-11-17: fp6 detailed placement (the flow's own stage script) with the legalizer run window by window
# (dplwin/dpl_windows.tcl through the PRE_DETAIL_PLACE_TCL hook), then the flow's 3_place copies.
#
# The flow's "do-" targets are used on purpose: they run one step with no dependency check. The ordinary file targets
# rebuild this design from synthesis on EVERY make call, because the glue netlist is copied in with its old timestamp
# (cp -p), which leaves 1_2_yosys.v permanently older than clock_period.txt. That is what restarted the floorplan at
# 4:33 PM and again at 6:06 PM.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
[ -s $R/3_4_place_resized.odb ] || { echo "dp STOP: no 3_4_place_resized.odb" >> $P/status.log; exit 1; }
rm -f $R/3_5_place_dp.odb
$P/mk.sh dp do-3_5_place_dp PRE_DETAIL_PLACE_TCL=$P/dplwin/dpl_windows.tcl
[ -s $R/3_5_place_dp.odb ] || { echo "dp STOP: no legalized database" >> $P/status.log; exit 1; }
$P/mk.sh place3 do-3_place do-3_place.sdc
