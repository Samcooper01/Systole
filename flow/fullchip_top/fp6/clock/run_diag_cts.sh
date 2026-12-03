#!/bin/bash
# 2026-11-17: read-only clock delay diagnosis of the fp6 clock-tree database (clock/diag_cts.tcl); log clock/diag_cts.log.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
ODB_IN=${1:-$R/4_1_cts.odb} SDC_IN=$R/3_place.sdc OTDIR=libs_onetree_e6 MINLIBS=0 TCL=clock/diag_cts.tcl LOG=clock/diag_cts.log bash $P/run_tt_sta.sh
