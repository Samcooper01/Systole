#!/bin/bash
# Write a hardened block's abstract timing libraries ONE CORNER PER SESSION.
#
# Why: ORFS generate_abstract runs `write_timing_model -scene <corner>` for every corner inside one
# multi-corner session, and the resulting libraries carry the SLOW corner's delays at every scene
# (only the slew/load tables differ): the PE's clock->out_c arc read 1277/1275/1274 ps at ss/tt/ff,
# a typical clock-to-output longer than the PE's whole typical period. Every hierarchical typical
# number built on those libraries collapsed toward the slow corner (C2 "typical" 1465 ps vs slow
# 1562). Loading only one corner's libraries per session gives real per-corner models: the same
# PE arc becomes 853 ps at tt, and C1 re-times to 958 ps typical (its flat re-harden said 990).
#
# Usage: write_corner_models.sh <results_dir> <design> [child_lib_stem ...]
#   results_dir : the block's ORFS results dir (holds 6_final.odb/.sdc/.spef)
#   design      : the block's top module name
#   VT= env var selects the cell flavour(s): RVT default, or LVT / SLVT, or a list such as
#                    "RVT SLVT" for a multi-threshold block - it must cover what the block uses, or its SDC's driving cell is not found.
#   child_lib_stem : for each hardened child, the path stem of its libs (e.g. .../PE_256), from
#                    which <stem>_<corner>.lib is read; those must already be corner-correct
#                    (write them with this script first, bottom-up).
#   EXTRA_LIBS= env var: libraries read as they are at every corner, for memories that ship one library
#                    (the FakeRAM views of DCache and Frontend). (2026-11-17) Without them the memories are black
#                    boxes and the model lacks the checks of every input that feeds a memory; the session now stops
#                    when any instantiated master has no timing cell (check_resolved.tcl).
# Writes <results_dir>/<design>_<corner>.lib for corner in ss tt ff (overwriting the flow's), after
# saving the flow's originals as <design>_<corner>.lib.multiscene.
set -euo pipefail
RES=$1; DES=$2; shift 2
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; NL=$ORFS/flow/platforms/asap7/lib/NLDM
VT=${VT:-RVT}
TMP=$(mktemp -d)
for c in ss tt ff; do
  C=$(echo $c | tr a-z A-Z)
  [ -f $RES/${DES}_$c.lib ] && [ ! -f $RES/${DES}_$c.lib.multiscene ] && cp $RES/${DES}_$c.lib $RES/${DES}_$c.lib.multiscene
  {
    echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"
    for v in $VT; do      # VT may be a list for a multi-threshold block, e.g. VT="RVT SLVT"
      for l in AO OA SIMPLE; do echo "read_liberty $NL/asap7sc7p5t_${l}_${v}_${C}_nldm_211120.lib.gz"; done
      echo "read_liberty $NL/asap7sc7p5t_INVBUF_${v}_${C}_nldm_220122.lib.gz"
      echo "read_liberty $NL/asap7sc7p5t_SEQ_${v}_${C}_nldm_220123.lib"
    done
    for stem in "$@"; do echo "read_liberty ${stem}_$c.lib"; done
    for l in ${EXTRA_LIBS:-}; do echo "read_liberty $l"; done
    echo "read_db $RES/6_final.odb"
    # (2026-11-17) stop on a black box: an instantiated master without a timing cell would silently drop its arcs
    echo "source $(dirname "$(readlink -f "$0")")/check_resolved.tcl"
    echo "check_resolved"
    # (2026-11-15) a block whose finish stage wrote no 6_final.sdc (CLINT, TLPLIC) uses the last stage constraint file
    SDCF=$RES/6_final.sdc; for s in 6_1_fill 5_route; do [ -f $SDCF ] || SDCF=$RES/$s.sdc; done
    echo "read_sdc $SDCF"
    echo "read_spef $RES/6_final.spef"
    echo "set_propagated_clock [all_clocks]"
    echo "set_clock_latency -source 0 [all_clocks]"
    echo "puts \"$DES $c min period reg2reg: [expr {[sta::find_clk_min_period [lindex [all_clocks] 0] 0]*1e12}] ps\""
    echo "write_timing_model $RES/${DES}_$c.lib"
    echo "puts \"$DES $c MODEL WRITTEN\""
    echo "exit"
  } > $TMP/m_$c.tcl
  env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 \
    bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && openroad -exit -no_init $TMP/m_$c.tcl" 2>&1 | grep -E "min period|MODEL WRITTEN|Error" || true
done
rm -rf $TMP
