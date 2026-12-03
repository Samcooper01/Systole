#!/bin/bash
# 2026-10-30 12 PM: v11c = v11b (below) with the pins extended inward along their tracks and the keep-outs without the
# pins' own signal (chain/pin_ext_plan.py, chain/macro_keepouts_v2.tcl). v11b stalled at 672 route violations: the
# shell's wiring for neighbouring pins hugs the inside of the macro edge in front of the pins' inner ends. v11b's
# outputs are in AccumulatorSubsystem_v11/_v11b/.
# 2026-10-30 7:10 AM: v11b, the AccumulatorSubsystem routed around the frozen shell's metal (Sam: the shell is frozen,
# iterate the macro until it closes). v11 (v11a, kept in AccumulatorSubsystem_v11/_v11a/) closed its own timing at
# 1 GHz typical (+12.4 / +0.3 ps) and the shell re-timed against it at +22 / +2 ps, but its own metal in the 3 um edge
# band conflicts with 12,393 shell wire shapes (chain/shell_realv11a_drc.rpt). Same placement and clock tree (4_cts.odb);
# the global route gets the shell's Metal 2..7 shapes inside the footprint as obstructions (chain/macro_keepouts.tcl),
# then: the typical-corner repair, detailed route, finish, routed timing (accsub_v11_route.sh), the threshold-voltage
# hold swap (accsub_v11_vt_hold.sh), finals without the keep-outs, layout merge, export, the shell re-timed
# (accsub_v11_vt_export.sh), and the shell's routing checked against the real abstract (shell_realv11_drc.sh,
# pin_end_samenet.py).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11; R=$A/results/asap7/AccumulatorSubsystem/base; L=$A/logs/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; RUN=$C/accsub_v11_run.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
# 2026-10-30 3:45 PM: v11c resumed at the detailed route. Its first route stalled at ~615 on the extended bottom pins
# against the block's own Metal 5 power straps; chain/pin_cap_bottom.tcl cut the 4,381 bottom pins back to 0.95 um in
# the repaired global-route database (long version kept as 5_1_grt.v11c_long.odb). The repair is not redone (pin
# length does not change it); the rest is as accsub_v11c.sh.
[ -f $R/5_1_grt.odb ] && [ ! -e $R/5_2_route.odb ] || { say "STOP: no global route to resume, or a route exists"; exit 1; }
say "ACCSUB V11C RESUME: detailed route with the bottom pins at 0.95 um (0.60 um next to a power strap)"
RESUME_AFTER_REPAIR=1 STOP_AFTER_FINAL_STA=1 bash $C/accsub_v11_route.sh || { say "STOP: repair / route / finish stopped"; exit 1; }
[ -f $R/6_final.odb ] && [ -f $R/6_final.spef ] || { say "STOP: no routed final"; exit 1; }
bash $C/accsub_v11_vt_hold.sh
grep -q '^VT after swaps: hold worst .* 0 endpoints below -1 ps' $C/accsub_v11_vt_hold.log || { say "STOP: the macro's hold swap did not close"; exit 1; }
bash $C/accsub_v11_vt_export.sh || { say "STOP: export"; exit 1; }
grep -q 'REAL MACRO DIRECTORY READY' $C/prep_real_macro_v11.log || { say "STOP: no real macro directory"; exit 1; }
say "the shell's routing against the real v11c abstract"
DRC_BASELINE=0 bash $C/shell_realv11_drc.sh
(cd $S/tools && python3 $C/pin_end_samenet.py $C/shell_realv11_drc.rpt $C/shell_keepouts_v2.txt $S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final.def $R/6_final.def $S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v $S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v) 2>&1 | tee -a $LOG
python3 $C/abstract_vs_metal.py $C/shell_realv11_drc.rpt $R/6_final.def 2>&1 | tee -a $LOG
say "ACCSUB V11C DONE"
