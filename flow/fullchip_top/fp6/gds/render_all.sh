#!/bin/bash
G=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/gds
cd /home/sam/systole_top_images && /usr/bin/time -v klayout -zz -rd layout_file=$G/ChipTop_signal.oas -rd views=$G/views.json -r $G/render.py > $G/render_all.log 2>&1
echo "RENDER EXIT $? peak $(grep 'Maximum resident' $G/render_all.log | awk '{printf "%.1f GB", $NF/1048576}') $(date '+%I:%M %p')" >> $G/status.log
