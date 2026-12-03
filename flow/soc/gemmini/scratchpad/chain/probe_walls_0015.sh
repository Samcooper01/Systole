#!/bin/bash
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="/home/sam" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source '/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/env.sh' >/dev/null 2>&1 && timeout 3600 openroad -exit -no_init -no_splash /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/probe_walls_0015.tcl" > /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/probe_walls_0015_ss.log 2>&1
echo "rc=$?" >> /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/probe_walls_0015_ss.log
