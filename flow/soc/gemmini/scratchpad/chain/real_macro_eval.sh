#!/bin/bash
# 2026-10-23: once the rebuilt AccumulatorSubsystem has its abstract and per-corner models, time the shell's wp16 seed-2
# clock tree against the REAL macro models (pins identical by construction: tools/lef_pins_to_place_pin.py).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_hr/results/asap7/AccumulatorSubsystem/base
RA=$S/flow/_probe/accsub_real_abs; W=$S/flow/_probe/wp16_s2phi; R=$W/results/asap7/Scratchpad/base
LOG=$C/real_macro_eval.log; : > $LOG; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
for c in ss tt ff; do [ -f $A/AccumulatorSubsystem_$c.lib ] || { say "STOP: no $c model yet"; exit 1; }; cp $A/AccumulatorSubsystem_$c.lib $RA/; done
cp $(ls $A/AccumulatorSubsystem*.lef | head -1) $RA/AccumulatorSubsystem_coarse.lef; ln -sf $A/6_final.gds $RA/6_final.gds
ins=$(awk '/pin\("clock"\)/{f=1} f && /max_clock_tree_path/{g=1} f && g && /values/{gsub(/[^0-9.]/," "); print; n++; if(n==2) exit}' $RA/AccumulatorSubsystem_ss.lib | awk '{s+=$1} END{printf "%.1f", s/NR}')
say "real macro models in $RA; clock insertion delay (slow model, rise/fall average) $ins ps"
HRSTA_CFG=$S/flow/_probe/Scratchpad_real bash $C/hr_corner_sta.sh $W $R/4_cts.odb $R/4_cts.sdc placement wp16r_cts_real | tee -a $LOG
say "REAL MACRO EVAL DONE"
