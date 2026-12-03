#!/bin/bash
set -o pipefail
source /home/sam/miniforge3/etc/profile.d/conda.sh
conda activate /home/sam/chipyard-saturn/.conda-env
cd /home/sam/chipyard-saturn && source env.sh
export JAVA_TOOL_OPTIONS="-Xmx48g -Xss32m"
cd sims/verilator
make CONFIG=SystoleFP8SaturnFlagshipConfig verilog
echo "ELAB_EXIT=$? for flagship"
