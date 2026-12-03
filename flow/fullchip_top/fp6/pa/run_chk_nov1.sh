#!/bin/bash
# pin access on the macros-only database WITH the power grid, rail via definitions shrunk to one cut (route/pdn_v1.tcl):
# measures what the shrink saves in router memory (45 GB with the full arrays)
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/env.sh >/dev/null 2>&1
PA_ODB=$P/pa/macros_only_fix_nov1.odb openroad -exit -no_init -no_splash -threads 6 $P/pa/pa.tcl > $P/pa/pa_fix_nov1.log 2>&1
