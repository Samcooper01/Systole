#!/bin/bash
# 2026-11-17: typical-corner timing on an fp6 database (default: the power-grid database; ODB_IN and SDC_IN name another stage), two-clock constraints. Copied from fp5/run_tt_sta.sh.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; NL=$ORFS/flow/platforms/asap7/lib/NLDM
TT="$(ls $NL/asap7sc7p5t_{AO,OA,SIMPLE}_SLVT_TT_nldm_211120.lib.gz $NL/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz $NL/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib | tr '\n' ' ') $(grep -E '^MACRO_TT' $P/macros.mk | awk '{print $3}' | tr '\n' ' ')"
# 2026-11-17: ideal-clock timing reads the "one clock tree delay" copies of the macro libraries (plan/onetree_libs.py:
# the engine otherwise credits each macro pin with slack equal to the macro's internal clock spread, 678 ps on the
# Scratchpad). ONETREE=0 restores the original libraries.
# OTDIR (default libs_onetree) names the directory of copies under plan/; libs_onetree_e3 holds the set whose Scratchpad
# model is the 2026-11-17 re-export (flow/_probe/scratchpad_export3: io_acc_write_0_valid timed as a mode signal).
if [ "${ONETREE:-1}" = 1 ]; then T2=""; for l in $TT; do o=$P/plan/${OTDIR:-libs_onetree}/$(basename $l); [ -f $o ] && l=$o; T2="$T2 $l"; done; TT="$T2"; fi
# 2026-11-17: minimum-analysis libraries. For every macro library in the list that has a sibling <name>_min.lib (written by
# flow/common/write_min_model.sh; in an OTDIR, its one-tree copy), read it with read_liberty -min after the normal ones.
# Without them every macro output is assumed to change as late as its latest path, which hides hold violations.
# MINLIBS=0 turns this off.
TMIN=""; if [ "${MINLIBS:-1}" = 1 ]; then for l in $TT; do m=${l%.lib}_min.lib; [ "$m" != "$l" ] && [ -f $m ] && TMIN="$TMIN $m"; done; fi
echo "run_tt_sta: $(echo $TMIN | wc -w) minimum libraries"
export TT_MINLIBS="$TMIN"
export PLAN=$P/plan ORFS TT_LIBS="$TT" ODB=${ODB_IN:-$P/results/asap7/ChipTop/base/2_4_floorplan_pdn.odb} SDC=${SDC_IN:-/home/sam/Geetus2.0/Systole/flow/fullchip_top/two_clock.sdc}
source $ORFS/env.sh >/dev/null 2>&1
openroad -exit -no_init -no_splash $P/${TCL:-tt_sta.tcl} > $P/${LOG:-tt_sta.log} 2>&1; echo "STA EXIT $?" >> $P/${LOG:-tt_sta.log}
