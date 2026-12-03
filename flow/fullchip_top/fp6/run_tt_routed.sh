#!/bin/bash
# 2026-11-20: routed typical-corner timing of the chip top; same libraries and constraints as the placed-top report
# (clock/run_balance.sh: 3_place.sdc, libs_onetree_e6, minimum-analysis models), parasitics extracted from the routing.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
# fillers have no connections and add no signal wiring, so timing runs on the routed database without them
# (16 million fewer instances)
ODB=$R/5_2_route.odb
export SPEF_OUT=$R/5_route_tt.spef
echo "tt_routed START on $(basename $ODB) $(date '+%I:%M %p')" >> $P/status.log
ODB_IN=$ODB SDC_IN=$R/3_place.sdc OTDIR=libs_onetree_e6 TCL=route/tt_routed.tcl LOG=route/tt_routed.log bash $P/run_tt_sta.sh
echo "tt_routed EXIT $(grep -c 'PROP DONE' $P/route/tt_routed.log) (1 = done) $(date '+%I:%M %p')" >> $P/status.log
