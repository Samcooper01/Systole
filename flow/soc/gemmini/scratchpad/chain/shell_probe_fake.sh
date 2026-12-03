#!/bin/bash
# Probe (Sam, 2026-10-06): the shell placed against a FAKE abstract of the macro whose pins sit on the
# edges the io constraints prescribe; floorplan, placement, placement timing gate. Answers "does this pin
# assignment let the shell close?" in ~2.5 h instead of 7. Own work folder, never the chain's.
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; C=$S/flow/soc/gemmini/scratchpad/chain; T=$S/flow/_probe/Scratchpad_fake
run() { env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER=sam TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG='$T/config.mk' WORK_HOME='$T' PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 $2" >> $T/run.log 2>&1; }
echo "PROBE START $(date)"
run 7200 floorplan; [ -f $T/results/asap7/Scratchpad/base/2_floorplan.odb ] || { echo "PROBE: floorplan failed"; exit 1; }
echo "PROBE floorplan done $(date)"
run 21600 place; [ -f $T/results/asap7/Scratchpad/base/3_place.odb ] || { echo "PROBE: placement failed"; exit 1; }
echo "PROBE placement done $(date)"
D=$T bash $C/place_check.sh 2>&1 | grep -E 'VERDICT|PLACE_R2R' | cut -c1-200
echo "PROBE END $(date)"
