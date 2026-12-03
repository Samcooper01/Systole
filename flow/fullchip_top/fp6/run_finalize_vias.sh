#!/bin/bash
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
$P/mk.sh vias run RUN_SCRIPT=$P/route/finalize_vias.tcl OPENROAD_EXE=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD_gcell/bin/openroad
if grep -q 'VIAS DONE' $P/run_vias.log && [ -s $R/5_2_route_pdn.odb ]; then
  mv $R/5_2_route_pdn.odb $R/5_2_route.odb; echo "vias OK: 5_2_route.odb has full rail via arrays $(date '+%I:%M %p')" >> $P/status.log
else echo "vias STOP: restore did not finish, 5_2_route.odb unchanged" >> $P/status.log; fi
