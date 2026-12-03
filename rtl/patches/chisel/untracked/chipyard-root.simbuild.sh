#!/bin/bash
set -o pipefail
CFG="${1:-SystoleFP8SaturnConfig}"
source /home/sam/miniforge3/etc/profile.d/conda.sh
conda activate /home/sam/chipyard-saturn/.conda-env
cd /home/sam/chipyard-saturn && source env.sh
cd sims/verilator
make CONFIG="$CFG"
echo "SIMBUILD_EXIT=$? for $CFG"
