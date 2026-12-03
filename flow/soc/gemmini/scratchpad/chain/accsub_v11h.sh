#!/bin/bash
# 2026-10-31 10:40 PM: v11h = v11g minus the via blockages over the 583 unextended pins (chain/v11h_prep.tcl, prepared in
# AccumulatorSubsystem_v11/_v11h_prep/): those blockages were longer than the 0.244 um pins, so the macro had no via room on
# them and ran into the neighbouring bit's absorbed shell wiring (all 7 macro-internal M5 shorts in v11g). Starts when the
# v11g chain ends; v11g's outputs go to _v11g/. Then as accsub_v11g.sh (below).
A=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; RR=$A/results/asap7/AccumulatorSubsystem/base; LL=$A/logs/asap7/AccumulatorSubsystem/base; PP=/home/sam/Geetus2.0/Systole/flow/_probe
while systemctl --user is-active -q systole-accsub-v11g; do sleep 60; done
mkdir -p $A/_v11g/results $A/_v11g/logs $A/_v11g/reports
for f in $RR/5_* $RR/6_* $RR/AccumulatorSubsystem* $RR/route.guide; do [ -e "$f" ] && mv "$f" $A/_v11g/results/; done
for f in $LL/5_* $LL/6_* $LL/generate_abstract*; do [ -e "$f" ] && mv "$f" $A/_v11g/logs/; done
cp $A/reports/asap7/AccumulatorSubsystem/base/5_route_drc.rpt* $A/_v11g/reports/ 2>/dev/null
[ -d $PP/accsub_real_v11 ] && mv $PP/accsub_real_v11 $PP/accsub_real_v11g
cp -p $A/_v11h_prep/5_1_grt.odb $RR/5_1_grt.odb && cp -p $A/_v11g/results/5_1_grt.sdc $A/_v11g/results/5_1_grt.pre_tt_repair.odb $RR/
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; RUN=$C/accsub_v11_run.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
[ -f $R/5_1_grt.odb ] && [ ! -e $R/5_2_route.odb ] || { say "STOP: no global route to resume, or a route exists"; exit 1; }
say "ACCSUB V11H: detailed route (v11g without via blockages over unextended pins)"
RESUME_AFTER_REPAIR=1 STOP_AFTER_FINAL_STA=1 bash $C/accsub_v11_route.sh || { say "STOP: repair / route / finish stopped"; exit 1; }
[ -f $R/6_final.odb ] && [ -f $R/6_final.spef ] || { say "STOP: no routed final"; exit 1; }
bash $C/accsub_v11_vt_hold.sh
grep -q '^VT after swaps: hold worst .* 0 endpoints below -1 ps' $C/accsub_v11_vt_hold.log || { say "STOP: the macro's hold swap did not close"; exit 1; }
# clock-buffer setup fix when the swapped macro misses setup (v11c: one leaf buffer SL -> R, -4.6 -> +3.9 ps)
if grep -q '^VT after swaps: .* setup worst -' $C/accsub_v11_vt_hold.log; then
  ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
  env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME SKEW_IN_DB=$R/6_final_vt.odb SKEW_OUT_DB=$R/6_final_vt_skew.odb SKEW_SWAPS=$C/accsub_v11_skew_swaps.txt \
    SKEW_TARGET=2 SETUP_FLOOR=2 HOLD_FLOOR=0 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 7200 openroad -exit -no_init -no_splash $C/accsub_v11_clk_skew.tcl" > $C/accsub_v11_clk_skew.log 2>&1
  grep -E '^SKEW (before|after|swaps|SWAP)' $C/accsub_v11_clk_skew.log | cut -c1-200 | tee -a $LOG
  grep -q '^SKEW after: setup worst [0-9]' $C/accsub_v11_clk_skew.log && grep -q '0 endpoints below -1 ps' <(grep '^SKEW after' $C/accsub_v11_clk_skew.log) \
    && mv $R/6_final_vt_skew.odb $R/6_final_vt.odb && say "clock-buffer setup fix applied" || say "WARNING: the clock-buffer fix did not close setup; exporting the swapped macro as is"
fi
bash $C/accsub_v11_vt_export.sh || { say "STOP: export"; exit 1; }
grep -q 'REAL MACRO DIRECTORY READY' $C/prep_real_macro_v11.log || { say "STOP: no real macro directory"; exit 1; }
bash $C/exact_shell_check.sh v11h
say "ACCSUB V11H DONE"
