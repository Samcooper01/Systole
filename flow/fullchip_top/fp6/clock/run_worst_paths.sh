#!/bin/bash
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
ODB_IN=${1:-$R/4_1_cts_bal.odb} SDC_IN=$R/3_place.sdc OTDIR=libs_onetree_e6 MINLIBS=0 TCL=clock/worst_paths.tcl LOG=clock/worst_paths.log bash $P/run_tt_sta.sh
