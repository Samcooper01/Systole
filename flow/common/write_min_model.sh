#!/bin/bash
# 2026-11-17: write the minimum-analysis library of a hardened block, next to its maximum library.
#   write_min_model.sh <results_dir> <design> [child_lib_stem ...]
# OpenSTA's write_timing_model exports only the latest delay to each output, so hold analysis in the parent sees every
# macro output change later than it really can. This measures the earliest arrivals on the block's frozen database
# (read-only, min_model.tcl) and writes <design>_<corner>_min.lib (min_model.py): the maximum library with each
# clock-to-output and input-to-output table lowered by the measured latest - earliest.
# Use in the parent:  read_liberty <design>_<corner>.lib ; read_liberty -min <design>_<corner>_min.lib
# Children: <stem>_<corner>.lib, plus <stem>_<corner>_min.lib when it exists (build bottom-up).
#   env: VT (cell libraries, default RVT; may be a list), CORNERS (default tt), EXTRA_LIBS (plain library paths, for
#        example SRAM models), MM_LIB (the maximum library, default <results_dir>/<design>_<corner>.lib),
#        MM_OUT (output directory, default <results_dir>), MM_TOL (ps, default 10)
#        MM_EXTRA (a Tcl file of block-specific measurements, sourced by min_model.tcl after its two passes)
#        MM_ALLOW_MISSING (inputs whose unmeasured input-to-output arcs are accepted: false paths the writer exported anyway)
#        MM_LOADPINS, MM_LOADS (for MM_EXTRA=common/load_check.tcl: a file of outputs and a list of loads in fF)
# One heavy session per corner; the caller sets the memory cap (systemd-run -p MemoryMax).
set -u
RES=$1; DES=$2; shift 2
C=$(cd $(dirname $0) && pwd); ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; NL=$ORFS/flow/platforms/asap7/lib/NLDM
VT=${VT:-RVT}; OUT=${MM_OUT:-$RES}; rc=0
for c in ${CORNERS:-tt}; do
  U=$(echo $c | tr a-z A-Z); LIB=${MM_LIB:-$RES/${DES}_$c.lib}; W=$OUT/min_model_$c; mkdir -p $W
  [ -f $LIB ] || { echo "MINMODEL STOP: no maximum library $LIB"; exit 1; }
  LIBS=""; MINLIBS=""
  for v in $VT; do
    for l in AO OA SIMPLE; do LIBS="$LIBS $NL/asap7sc7p5t_${l}_${v}_${U}_nldm_211120.lib.gz"; done
    LIBS="$LIBS $NL/asap7sc7p5t_INVBUF_${v}_${U}_nldm_220122.lib.gz $NL/asap7sc7p5t_SEQ_${v}_${U}_nldm_220123.lib"
  done
  for stem in "$@"; do
    LIBS="$LIBS ${stem}_$c.lib"
    if [ -f ${stem}_${c}_min.lib ]; then MINLIBS="$MINLIBS ${stem}_${c}_min.lib"; else echo "MINMODEL NOTE: child $(basename $stem) has no minimum library; arrivals through it stay optimistic"; fi
  done
  LIBS="$LIBS ${EXTRA_LIBS:-}"
  # a block whose finish stage wrote no 6_final.sdc (CLINT, TLPLIC) uses the last stage constraint file, as the export does
  SDCF=$RES/6_final.sdc; for s in 6_1_fill 5_route; do [ -f $SDCF ] || SDCF=$RES/$s.sdc; done
  python3 $C/min_model.py sdc $SDCF $W/block.sdc
  python3 $C/min_model.py ftin $LIB > $W/ftin.txt
  env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 \
    ORFS=$ORFS MM_RES=$RES MM_SDC=$W/block.sdc MM_LIBS="$LIBS" MM_MINLIBS="$MINLIBS" MM_FTIN=$W/ftin.txt MM_TSV=$W/arrivals.tsv MM_EXTRA="${MM_EXTRA:-}" MM_LOADPINS="${MM_LOADPINS:-}" MM_LOADS="${MM_LOADS:-}" \
    bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/min_model.tcl" > $W/sta.log 2>&1
  grep -E "MINMODEL|Error" $W/sta.log
  grep -q "MINMODEL DONE" $W/sta.log || { echo "MINMODEL STOP: $DES $c measurement did not finish, see $W/sta.log"; rc=1; continue; }
  python3 $C/min_model.py gen $LIB $W/arrivals.tsv $OUT/${DES}_${c}_min.lib ${MM_TOL:-10} || rc=1
done
exit $rc
