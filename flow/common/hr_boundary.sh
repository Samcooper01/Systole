#!/bin/bash
# 2026-11-17: run hr_boundary.tcl on a hardened half-rate block (read-only), typical corner.
#   hr_boundary.sh <block dir under flow/soc> <out dir>      env: VT (default SLVT), HB_BUS, HB_FR, HB_PHASE
# Uses the constraint file prepared by write_min_model.sh (flow/_probe/minmodels/<design>/min_model_tt/block.sdc).
# Launch inside a systemd unit with a memory cap.
set -u
F=/home/sam/Geetus2.0/Systole/flow; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; NL=$ORFS/flow/platforms/asap7/lib/NLDM
B=$1; OUT=$2; DES=$(grep -oE '^export DESIGN_NAME *= *.*' $B/config.mk | sed 's/.*= *//'); RES=$B/results/asap7/$DES/base
SDC=$F/_probe/minmodels/$DES/min_model_tt/block.sdc; mkdir -p $OUT
[ -f $SDC ] || { echo "HRB STOP: no $SDC (run write_min_model.sh first)"; exit 1; }
LIBS=""
for v in ${VT:-SLVT}; do
  for l in AO OA SIMPLE; do LIBS="$LIBS $NL/asap7sc7p5t_${l}_${v}_TT_nldm_211120.lib.gz"; done
  LIBS="$LIBS $NL/asap7sc7p5t_INVBUF_${v}_TT_nldm_220122.lib.gz $NL/asap7sc7p5t_SEQ_${v}_TT_nldm_220123.lib"
done
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 ORFS=$ORFS MM_RES=$RES MM_SDC=$SDC \
  MM_LIBS="$LIBS" MM_MINLIBS="" HB_OUT=$OUT/hr_boundary_tt.tsv HB_BUS="${HB_BUS:-}" HB_FR="${HB_FR:-}" HB_PHASE="${HB_PHASE:-}" \
  bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && openroad -exit -no_init -no_splash $F/common/hr_boundary.tcl" > $OUT/hr_boundary_tt.log 2>&1
echo "EXIT $?" >> $OUT/hr_boundary_tt.log
grep -E "^HRB|^EXIT|Error" $OUT/hr_boundary_tt.log | cut -c1-400
