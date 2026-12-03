#!/bin/bash
# one process per picture
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; export QT_QPA_PLATFORM=offscreen
OR=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad
shot() { SHOT_OUT=/home/sam/$1 SHOT_AREA="$2" SHOT_WIDTH=$3 $OR -no_splash -exit $P/images/shot_clean.tcl > $P/images/${1%.png}.log 2>&1; echo "$1 EXIT $?" >> $P/images/shots_clean.status; }
rm -f $P/images/shots_clean.status
shot top_signal_full.png "" 3000
shot top_signal_processor.png "0 1700 1650 3450" 2800
shot top_signal_scratchpad.png "0 0 1700 2150" 2800
