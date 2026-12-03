#!/bin/bash
G=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/gds; OR=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad
ODB=/home/sam/Geetus2.0/Systole/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb DEF_OUT=$G/Scratchpad.def $OR -no_splash -exit $G/write_def.tcl > $G/write_def_scratchpad.log 2>&1; echo "scratchpad EXIT $?" >> $G/status.log
ODB=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/results/asap7/ChipTop/base/5_2_route.odb DEF_OUT=$G/ChipTop_signal.def STRIP_POWER=1 $OR -no_splash -exit $G/write_def.tcl > $G/write_def_top.log 2>&1; echo "top EXIT $?" >> $G/status.log
