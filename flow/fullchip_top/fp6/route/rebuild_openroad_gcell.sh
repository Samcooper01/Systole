#!/bin/bash
# 2026-11-18: incremental rebuild of the second OpenROAD binary (tools/install/OpenROAD_gcell) after a source change.
# Same compilers and dependencies as build_openroad_gcell.sh; no reconfigure, only the changed files and the link.
D=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
source $D/dependencies/env.sh
PATH=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/route/cc11:$PATH
export PATH LD_LIBRARY_PATH
cmake --build $D/tools/OpenROAD/build_gcell --target install -j 26 || { echo "INSTALL FAILED"; exit 1; }
echo "BUILD DONE"
