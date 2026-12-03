#!/bin/bash
# pin access on the macros-only database with the five replaced masters, power grid removed (about 5 minutes)
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/env.sh >/dev/null 2>&1
PA_ODB=$P/pa/macros_only_fix.odb PA_NOPDN=1 openroad -exit -no_init -no_splash -threads 16 $P/pa/pa.tcl > $P/pa/pa_fix.log 2>&1
