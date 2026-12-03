#!/bin/bash
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; NL=$ORFS/flow/platforms/asap7/lib/NLDM; D=/home/sam/Geetus2.0/Systole/flow/_probe/hr_boundary/LoopMatmul/open
LIBS=""; for l in AO OA SIMPLE; do LIBS="$LIBS $NL/asap7sc7p5t_${l}_SLVT_TT_nldm_211120.lib.gz"; done
LIBS="$LIBS $NL/asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib.gz $NL/asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 ORFS=$ORFS MM_RES=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/loop/LoopMatmul/results/asap7/LoopMatmul/base MM_LIBS="$LIBS" \
  bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && openroad -exit -no_init -no_splash $D/open.tcl" > $D/open.log 2>&1
echo "EXIT $?" >> $D/open.log
