#!/bin/bash
# 2026-11-29: picture layouts of the chip top with every block's real layout (flow/util/def2stream.py, the flow's merge).
# (11-29 fix: the blocks get klayout_blocks.lyt; the top list holds a MACRO of the same name -> "Duplicate MACRO name")
# Blocks without a layout file first (CLINT, PLIC, Scratchpad shell with the v11 accumulator inside), then the top.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; G=$P/gds; S=/home/sam/Geetus2.0/Systole/flow
F=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow; PL=$F/platforms/asap7/gds
STD="$PL/asap7sc7p5t_28_SL_220121a.gds $PL/asap7sc7p5t_28_L_220121a.gds $PL/asap7sc7p5t_28_R_220121a.gds"
export GDS_ALLOW_EMPTY='.*_ext.*'
merge() { # name def in_files out tech
  echo "$1 START $(date '+%I:%M %p')" >> $G/status.log
  /usr/bin/time -v klayout -zz -rd design_name=$1 -rd in_def=$2 -rd in_files="$3" -rd seal_file="" -rd out_file=$4 \
    -rd tech_file=$5 -rd layer_map="" -r $F/util/def2stream.py > $G/merge_$1.log 2>&1
  echo "$1 EXIT $? errors $(grep -c '^\[ERROR\]' $G/merge_$1.log) peak $(grep 'Maximum resident' $G/merge_$1.log | awk '{printf "%.1f GB", $NF/1048576}') $(date '+%I:%M %p')" >> $G/status.log
}
merge CLINT $S/soc/uncore/clint/CLINT/results/asap7/CLINT/base/6_final.def "$STD" $G/CLINT.gds $G/klayout_blocks.lyt
merge TLPLIC $S/soc/uncore/plic/TLPLIC/results/asap7/TLPLIC/base/6_final.def "$STD" $G/TLPLIC.gds $G/klayout_blocks.lyt
merge Scratchpad $G/Scratchpad.def "$STD $S/_probe/accsub_real_v11/6_final.gds" $G/Scratchpad.gds $G/klayout_blocks.lyt
MAC=""; for l in $(grep -E '^MACRO_LEFS' $P/macros.mk | awk '{print $3}'); do g=$(dirname $l)/6_final.gds; [ -f $g ] && MAC="$MAC $g"; done
merge ChipTop $G/ChipTop_signal.def "$STD $MAC $G/CLINT.gds $G/TLPLIC.gds $G/Scratchpad.gds" $G/ChipTop_signal.oas $G/klayout.lyt
echo "CHAIN DONE $(date '+%I:%M %p')" >> $G/status.log
