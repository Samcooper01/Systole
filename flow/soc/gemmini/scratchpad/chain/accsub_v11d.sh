#!/bin/bash
# 2026-10-31 1 AM: v11d = v11c (below) with pin plan v3 (chain/pin_ext_plan_v3.py): pins extended only to 0.8 um (0.6 next
# to a power strap), stopping 0.15 um short of any other net ahead of the tip; keep-outs = every shell shape except the
# connections onto each pin. v11c routed (9 violations) and closed its own timing (+3.9 / 0.0 ps after the clock fix),
# but against the frozen shell its abstract gave 4,590 violations (its 3.2 um pins met shell wires head-on, and the v2
# keep-outs let other macro nets into the shell's own-signal space). The v3 pins alone against the shell: 48 = the fake
# outline's baseline (chain/shell_pintest3_drc.log). After the hold swap, the clock-buffer setup fix runs if setup < 0.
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
[ -f $R/4_cts.odb ] && [ ! -e $R/5_1_grt.odb ] || { say "STOP: v11b needs the clock-tree database and no global route yet"; exit 1; }
[ -s $C/shell_keepouts_v3.txt ] && [ -s $C/pin_ext_v3.txt ] || { say "STOP: no v3 keep-outs or pin extension plan"; exit 1; }
[ $(df --output=avail -BG $R | tail -1 | tr -dc 0-9) -ge 12 ] || { say "STOP: under 12 GB of disk free"; exit 1; }
say "ACCSUB V11D START: pin plan v3, global route with the frozen shell's metal (v3) as obstructions"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout 14400 make DESIGN_CONFIG=$A/config.mk WORK_HOME=$A PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 $R/5_1_grt.odb PRE_GLOBAL_ROUTE_TCL=$C/macro_keepouts_v3.tcl" >> $RUN 2>&1
grep -h -E 'SHELL KEEPOUTS|PIN EXTEND' $L/5_1_grt.log | tee -a $LOG
grep -q 'PIN EXTEND: [1-9][0-9]* pins extended .* 0 not found' $L/5_1_grt.log || { say "STOP: the pins were not extended"; exit 1; }
grep -q 'SHELL KEEPOUTS created [1-9]' $L/5_1_grt.log || { say "STOP: the keep-outs were not created"; exit 1; }
[ -f $R/5_1_grt.odb ] || { say "STOP: global route failed"; grep -E 'ERROR|GRT-0116' $RUN | tail -3 | tee -a $LOG; exit 1; }
STOP_AFTER_FINAL_STA=1 bash $C/accsub_v11_route.sh || { say "STOP: repair / route / finish stopped"; exit 1; }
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
say "the shell's routing against the real v11d abstract"
DRC_BASELINE=0 bash $C/shell_realv11_drc.sh
(cd $S/tools && python3 $C/pin_end_samenet.py $C/shell_realv11_drc.rpt /dev/null $S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final.def $R/6_final.def $S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v $S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v) 2>&1 | tee -a $LOG
python3 $C/abstract_vs_metal.py $C/shell_realv11_drc.rpt $R/6_final.def 2>&1 | tee -a $LOG
say "ACCSUB V11D DONE"
