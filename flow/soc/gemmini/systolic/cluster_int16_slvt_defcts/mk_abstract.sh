#!/bin/bash
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; C=/home/sam/Geetus2.0/Systole/flow/common
D=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int16_slvt_defcts
C1=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int4_slvt/results/asap7/PEClusterInt4/base
R=$D/results/asap7/PEClusterInt16/base; LOG=$D/abstract.log; : > $LOG
say(){ echo "[$(date '+%F %T')] $*" | tee -a $LOG; }
( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 generate_abstract" ) >> $D/run.log 2>&1
say "generate_abstract -> $?"
( env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 WORK="$D" \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && openroad -exit '$C/detailed_abstract.tcl'" ) >> $D/run.log 2>&1
say "detailed_abstract -> $?"
say "carve: $(python3 $C/carve_pin_obs.py $R/PEClusterInt16.lef 2>&1 | tail -1)"
say "corner models: $(VT=SLVT bash $C/write_corner_models.sh $R PEClusterInt16 $C1/PEClusterInt4 2>&1 | grep -E 'min period|Error' | tr '\n' ';')"
say "ABSTRACT READY"
