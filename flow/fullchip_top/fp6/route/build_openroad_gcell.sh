#!/bin/bash
# 2026-11-17: build a second OpenROAD binary from the pinned source plus route/openroad_gcell_pitches.patch (global
# routing cell size settable through GCELL_PITCHES_IN_TILE). Installs to tools/install/OpenROAD_gcell; the stock binary in
# tools/install/OpenROAD is not touched.
D=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
source $D/dependencies/env.sh
# The machine's gcc is version 12 and its g++ is version 11; mixing them fails at the link (link-time optimization
# bytecode versions differ). route/cc11 holds links that make both the C and the C++ compiler version 11.
PATH=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/route/cc11:$PATH
export PATH LD_LIBRARY_PATH
cd $D || exit 1
./tools/OpenROAD/etc/Build.sh -dir=$D/tools/OpenROAD/build_gcell -threads=26 -cmake="-D CMAKE_INSTALL_PREFIX=$D/tools/install/OpenROAD_gcell -D CMAKE_INSTALL_RPATH=$D/dependencies/lib:$D/dependencies/lib64 -D CMAKE_INSTALL_RPATH_USE_LINK_PATH=TRUE -D CMAKE_PREFIX_PATH=$D/dependencies;$D/dependencies/or-tools -D OPENROAD_VERSION=26Q3-173-gf5df0085c2-gcell" || { echo "BUILD FAILED"; exit 1; }
cmake --build $D/tools/OpenROAD/build_gcell --target install -j 26 || { echo "INSTALL FAILED"; exit 1; }
echo "BUILD DONE"
