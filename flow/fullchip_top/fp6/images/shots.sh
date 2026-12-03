#!/bin/bash
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
export QT_QPA_PLATFORM=offscreen
/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad -no_splash -exit $P/images/shots.tcl > $P/images/shots.log 2>&1
echo "EXIT $?" >> $P/images/shots.log
