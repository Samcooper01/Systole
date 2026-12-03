#!/bin/bash
# 2026-11-01 9:15 AM: v11j = v11h's repaired global-route database with EVERY absorbed edge sliver dropped before routing
# (chain/v11j_prep.tcl, prepared in _v11j_prep/) and the via blockage over _vsm_io_resp_bits_out_95_bits[2] removed.
# v11i (off-pin slivers as obstructions) was stopped at 116 after three flat passes; its log and pass-5 report are in _v11i/.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
# (the logs the gates below grep are moved aside, so no line from an earlier run can pass a gate)
for g in accsub_v11_vt_hold accsub_v11_vt_finals accsub_v11_clk_skew prep_real_macro_v11; do [ -f $C/$g.log ] && mv $C/$g.log $C/$g.v11h.log; done
P=$A/_v11j_prep; mkdir -p $P && cp -p $A/_v11h/results/5_1_grt.odb $P/5_1_grt.odb || { say "STOP: no v11h global route"; exit 1; }
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME SLV_DB=$P/5_1_grt.odb \
  bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 3600 openroad -exit -no_init -no_splash $C/v11j_prep.tcl" > $C/v11j_prep.log 2>&1
grep -E '^(SLIVERS|V11J):' $C/v11j_prep.log | tee -a $LOG
grep -q '^V11J: [1-9][0-9]* via' $C/v11j_prep.log && [ $P/5_1_grt.odb -nt $A/_v11h/results/5_1_grt.odb ] || { say "STOP: v11j prep"; exit 1; }
cp -p $P/5_1_grt.odb $R/5_1_grt.odb && cp -p $A/_v11h/results/5_1_grt.sdc $A/_v11h/results/5_1_grt.pre_tt_repair.odb $R/
[ -f $R/5_1_grt.odb ] && [ ! -e $R/5_2_route.odb ] || { say "STOP: no global route to resume, or a route exists"; exit 1; }
say "ACCSUB V11J: detailed route (v11h with every edge sliver dropped before routing)"
RESUME_AFTER_REPAIR=1 STOP_AFTER_FINAL_STA=1 bash $C/accsub_v11_route.sh || { say "STOP: repair / route / finish stopped"; exit 1; }
[ -f $R/6_final.odb ] && [ -f $R/6_final.spef ] || { say "STOP: no routed final"; exit 1; }
bash $C/accsub_v11_vt_hold.sh
grep -q '^VT after swaps: hold worst .* 0 endpoints below -1 ps' $C/accsub_v11_vt_hold.log || { say "STOP: the macro's hold swap did not close"; exit 1; }
# clock-buffer setup fix when the swapped macro misses setup (v11c: one leaf buffer SL -> R, -4.6 -> +3.9 ps)
if grep -q '^VT after swaps: .* setup worst -' $C/accsub_v11_vt_hold.log; then
  env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME SKEW_IN_DB=$R/6_final_vt.odb SKEW_OUT_DB=$R/6_final_vt_skew.odb SKEW_SWAPS=$C/accsub_v11_skew_swaps.txt \
    SKEW_TARGET=2 SETUP_FLOOR=2 HOLD_FLOOR=0 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 7200 openroad -exit -no_init -no_splash $C/accsub_v11_clk_skew.tcl" > $C/accsub_v11_clk_skew.log 2>&1
  grep -E '^SKEW (before|after|swaps|SWAP)' $C/accsub_v11_clk_skew.log | cut -c1-200 | tee -a $LOG
  grep -q '^SKEW after: setup worst [0-9]' $C/accsub_v11_clk_skew.log && grep -q '0 endpoints below -1 ps' <(grep '^SKEW after' $C/accsub_v11_clk_skew.log) \
    && mv $R/6_final_vt_skew.odb $R/6_final_vt.odb && say "clock-buffer setup fix applied" || say "WARNING: the clock-buffer fix did not close setup; exporting the swapped macro as is"
fi
bash $C/accsub_v11_vt_export.sh || { say "STOP: export"; exit 1; }
grep -q 'REAL MACRO DIRECTORY READY' $C/prep_real_macro_v11.log || { say "STOP: no real macro directory"; exit 1; }
bash $C/exact_shell_check.sh v11j
say "ACCSUB V11J DONE"
