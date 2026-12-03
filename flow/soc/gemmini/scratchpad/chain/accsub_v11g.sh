#!/bin/bash
# 2026-10-31 6:25 PM: v11g = v11f plus 2 widened shell keep-outs for its one genuine conflict (chain/v11g_prep.tcl). v11f header follows.
# 2026-10-31 12:20 PM: v11f = v11e plus cut-layer obstructions over every pin's outer 0.4 um (chain/v11f_prep.tcl, applied
# to v11e's prepared global-route database), so the macro connects at each pin's deep end. Against the macro's real metal
# v11e left ~9 genuine conflicts with the shell, all from access vias in the pins' outer 0.3 um. Detailed route only,
# then as accsub_v11e.sh; the shell check is the zero-widening one (chain/exact_shell_check.sh).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; RUN=$C/accsub_v11_run.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
[ -f $R/5_1_grt.odb ] && [ ! -e $R/5_2_route.odb ] || { say "STOP: no global route to resume, or a route exists"; exit 1; }
say "ACCSUB V11G: detailed route (v11f + 2 widened keep-outs)"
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
bash $C/exact_shell_check.sh v11g
say "ACCSUB V11G DONE"
