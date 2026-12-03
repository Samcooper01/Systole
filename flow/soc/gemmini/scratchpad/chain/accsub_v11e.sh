#!/bin/bash
# 2026-10-31 5:15 AM: v11e = v11d's repaired global-route database with the shell's same-net wiring inside the footprint
# absorbed into the macro's pins (chain/pin_absorb.py, chain/v11e_prep.tcl: 27,041 rectangles; keep-outs = the other
# nets' 4,241 shapes; landing zones removed). v11d stalled at ~388 route violations at the pins' outer 0.5 um (177
# against same-net shell metal, 212 against other nets). Pins-only check against the shell: 48 = baseline
# (chain/shell_pintest4_drc.log). Detailed route only (the repair is v11d's), then as accsub_v11d.sh.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; RUN=$C/accsub_v11_run.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
[ -f $R/5_1_grt.odb ] && [ ! -e $R/5_2_route.odb ] || { say "STOP: no global route to resume, or a route exists"; exit 1; }
say "ACCSUB V11E: detailed route with the shell's same-net wiring absorbed into the pins"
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
say "the shell's routing against the real v11e abstract"
DRC_BASELINE=0 bash $C/shell_realv11_drc.sh
(cd $S/tools && python3 $C/pin_end_samenet.py $C/shell_realv11_drc.rpt /dev/null $S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final.def $R/6_final.def $S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v $S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v) 2>&1 | tee -a $LOG
python3 $C/abstract_vs_metal.py $C/shell_realv11_drc.rpt $R/6_final.def 2>&1 | tee -a $LOG
say "ACCSUB V11E DONE"
