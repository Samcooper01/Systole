#!/bin/bash
# CLINT and PLIC: DEF linked from a folder of its own (KLayout reads every LEF next to the DEF, following links, so the DEF is copied; their result folders
# hold their own abstracts, which collided as "Duplicate MACRO name").
G=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/gds; F=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow; PL=$F/platforms/asap7/gds
STD="$PL/asap7sc7p5t_28_SL_220121a.gds $PL/asap7sc7p5t_28_L_220121a.gds $PL/asap7sc7p5t_28_R_220121a.gds"
for n in CLINT TLPLIC; do
  klayout -zz -rd design_name=$n -rd in_def=$G/def_$n/$n.def -rd in_files="$STD" -rd seal_file="" -rd out_file=$G/$n.gds \
    -rd tech_file=$G/klayout_blocks.lyt -rd layer_map="" -r $F/util/def2stream.py > $G/merge_$n.log 2>&1
  echo "$n (rerun) EXIT $? errors $(grep -c '^\[ERROR\]\|^ERROR' $G/merge_$n.log) $(date '+%I:%M %p')" >> $G/status.log
done
