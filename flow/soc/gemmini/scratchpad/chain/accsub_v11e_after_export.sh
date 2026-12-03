#!/bin/bash
# 2026-10-31 10:15 AM: v11e resumed after the export (the models and abstract were written at 10:08 AM). The rename's
# pin-position check compared each pin's FIRST rectangle with the v11 reference; v11e pins also carry the shell's
# absorbed shapes, so 1,253 pins failed spuriously. tools/rename_lef_pins.py now accepts a pin if any of its rectangles
# is on the reference's layer and edge at the same place. Then the frozen shell is re-timed and its routing checked.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
R=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
say "V11E: rename and checks again (skip the export), then the shell"
bash $C/prep_real_macro_v11.sh skip-export || { say "STOP: rename / v11 shape check failed"; exit 1; }
say "ACCSUB V11E EXPORTED; re-time the frozen shell against it"
bash $C/wp35e_retime_v11.sh
say "the shell's routing against the real v11e abstract"
DRC_BASELINE=0 bash $C/shell_realv11_drc.sh
(cd $S/tools && python3 $C/pin_end_samenet.py $C/shell_realv11_drc.rpt /dev/null $S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final.def $R/6_final.def $S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v $S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v) 2>&1 | tee -a $LOG
python3 $C/abstract_vs_metal.py $C/shell_realv11_drc.rpt $R/6_final.def 2>&1 | tee -a $LOG
say "ACCSUB V11E DONE"
