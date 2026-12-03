#!/bin/bash
# 2026-11-17: CHIP-MODE timing models of the frozen Scratchpad shell (read-only on the frozen database, no respin).
# The chip ties two kinds of Scratchpad pins to constants for good:
#   io_acc_write_0_valid = 1      (route A: execute owns the accumulator write port; fp5/plan/case_no_exwrite3.sdc)
#   io_srams_write_*_valid = 0    (ex_write_to_spad = false)
# scratchpad_export3 was measured without them, so its libraries (maximum and minimum) carry clock-to-output paths that
# cannot toggle in the chip: the 17 load-response outputs read a 1.43 ns earliest-to-latest spread (0.60 ns with the
# constants; flow/_probe/minmodels/Scratchpad/chipmode/outclass.tsv), which made the what-if closure "wi" infeasible.
# A library arc is one number, so the parent's case analysis cannot remove the dead part: the constants must be in the
# block constraint file when the model is written. Same database, parasitics and constraint file as export3, plus the
# two case lines at the end. A model from this directory is ONLY valid in a chip that ties those pins.
# Steps: 1. three corner models (write_corner_models.sh)  2. typical minimum-analysis library (write_min_model.sh)
set -u
S=/home/sam/Geetus2.0/Systole; F=$S/flow; X=$F/_probe/scratchpad_export4; E3=$F/_probe/scratchpad_export3/results/asap7/Scratchpad/base
R=$X/results/asap7/Scratchpad/base; mkdir -p $R
cp -P $E3/6_final.odb $E3/6_final.spef $R/
cp $E3/6_final.sdc $R/6_final.sdc
cat >> $R/6_final.sdc <<'EOT'
# 2026-11-17 chip mode (scratchpad_export4): pins the chip ties to constants
set_case_analysis 1 [get_ports {io_acc_write_0_valid}]
set_case_analysis 0 [get_ports {io_srams_write_*_valid}]
EOT
echo "$(date '+%I:%M %p') 1. corner models"
VT="SLVT LVT RVT" bash $F/common/write_corner_models.sh $R Scratchpad $F/_probe/accsub_real_v11/AccumulatorSubsystem $F/_probe/scratchpad_export/mem_ext > $X/export.log 2>&1
echo "EXPORT EXIT $?" >> $X/export.log; cat $X/export.log
grep -q "EXPORT EXIT 0" $X/export.log || { echo "CHAIN STOP: export"; exit 1; }
[ "$(grep -c 'MODEL WRITTEN' $X/export.log)" = 3 ] || { echo "CHAIN STOP: not three models"; exit 1; }
echo "$(date '+%I:%M %p') 2. typical minimum library"
mkdir -p $X/min
VT="SLVT LVT RVT" MM_OUT=$X/min bash $F/common/write_min_model.sh $R Scratchpad $F/_probe/accsub_real_v11/AccumulatorSubsystem $F/_probe/scratchpad_export/mem_ext > $X/min/run.log 2>&1
rc=$?; tail -12 $X/min/run.log | cut -c1-220
[ $rc = 0 ] || { echo "CHAIN STOP: minimum library (exit $rc)"; exit 1; }
ln -sf $X/min/Scratchpad_tt_min.lib $R/Scratchpad_tt_min.lib
echo "$(date '+%I:%M %p') CHAIN DONE"
