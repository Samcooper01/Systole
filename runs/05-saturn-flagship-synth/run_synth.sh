#!/bin/bash
set -o pipefail
source /home/sam/miniforge3/etc/profile.d/conda.sh
export YOSYS_DATDIR=/home/sam/miniforge3/envs/eda/share/yosys
D=/home/sam/Geetus2.0/Systole/runs/05-saturn-flagship-synth
echo "=== sv2v the flagship collateral (69M) ==="
/home/sam/eda/sv2v-Linux/sv2v -DSYNTHESIS /home/sam/chipyard-saturn/sims/verilator/generated-src/chipyard.harness.TestHarness.SystoleFP8SaturnHierConfig/gen-collateral/*.sv > /home/sam/eda/build/SystoleFP8SaturnHier.v 2>$D/sv2v.err
echo "sv2v rc=$?, size=$(ls -la /home/sam/eda/build/SystoleFP8SaturnHier.v|awk '{print $5}')"
echo "=== synth PE_16384 ==="
mamba run -n eda bash -c "YOSYS_DATDIR=$YOSYS_DATDIR yosys -s $D/synth_pe.ys" > $D/synth_pe.log 2>&1
grep -iE "Chip area|Number of cells" $D/PE_16384.rpt
echo "SYNTH_PE_DONE"
