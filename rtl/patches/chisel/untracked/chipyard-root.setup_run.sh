#!/bin/bash
# Lean Chipyard 1.14.0 setup: conda + submodules (incl Saturn) + toolchain + CIRCT.
# Skips FireSim/FireMarshal (FPGA sim, not needed for elaboration).
set -o pipefail
source /home/sam/miniforge3/etc/profile.d/conda.sh
cd /home/sam/chipyard-saturn
export MAKEFLAGS="-j8"
./build-setup.sh --use-lean-conda 2>&1
echo "BUILD_SETUP_EXIT=$?"
