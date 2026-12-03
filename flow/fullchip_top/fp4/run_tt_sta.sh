#!/bin/bash
# 2026-11-16: typical-corner timing on fp4 power-grid database, with the two-clock constraints (ideal clocks, no wires)
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp4; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; NL=$ORFS/flow/platforms/asap7/lib/NLDM
TT="$(ls $NL/asap7sc7p5t_{AO,OA,SIMPLE}_SLVT_TT_nldm_211120.lib.gz $NL/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz $NL/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib | tr '\n' ' ') $(grep -E '^MACRO_TT' $P/macros.mk | awk '{print $3}' | tr '\n' ' ')"
export PLAN=$P/plan ORFS TT_LIBS="$TT" ODB=$P/results/asap7/ChipTop/base/2_4_floorplan_pdn.odb SDC=/home/sam/Geetus2.0/Systole/flow/fullchip_top/two_clock.sdc
source $ORFS/env.sh >/dev/null 2>&1
openroad -exit -no_init -no_splash $P/${TCL:-tt_sta.tcl} > $P/${LOG:-tt_sta.log} 2>&1; echo "STA EXIT $?" >> $P/${LOG:-tt_sta.log}
