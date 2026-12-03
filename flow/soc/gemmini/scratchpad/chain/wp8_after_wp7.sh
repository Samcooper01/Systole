#!/bin/bash
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain
until grep -qE 'STOP|WP7 DONE' $C/wp7_result.log 2>/dev/null; do sleep 30; done
S=/home/sam/Geetus2.0/Systole; R=$S/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base; W7=$S/flow/_probe/pin_loop/wp7; mkdir -p $W7
[ -f $R/3_place.odb ] && ln -f $R/3_place.odb $W7/3_place.odb; cp $R/3_place.sdc $C/wp7_result.log $C/wp7_causes.log $W7/ 2>/dev/null
bash $C/wp8_run.sh > $C/wp8_run.out 2>&1
