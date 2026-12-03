#!/bin/bash
# 2026-11-17: read-only probe of the processor clock arrivals under clock grouping version 2; log clock/probe_proc.log.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
CG_MODE=check ODB_IN=$R/3_place.odb SDC_IN=$R/3_place.sdc OTDIR=libs_onetree_e6 MINLIBS=0 TCL=clock/probe_proc.tcl LOG=clock/probe_proc.log bash $P/run_tt_sta.sh
