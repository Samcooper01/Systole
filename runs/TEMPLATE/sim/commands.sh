#!/bin/bash
# STEP 3-4 - run the Gemmini matmul test; save the output, the full log, the utilization, and the wall-clock.
set -euo pipefail
CY=/home/sam/chipyard
CONFIG=<ConfigName>
BINARY=<abs path to the gemmini matmul test .riscv elf>
RUN="$(cd "$(dirname "$0")/.." && pwd)"
START=$SECONDS

source /home/sam/miniforge3/etc/profile.d/conda.sh
cd "$CY" && source env.sh
cd "$CY/sims/verilator"

make run-binary CONFIG="$CONFIG" BINARY="$BINARY" 2>&1 | tee "$RUN/sim/matmul.log"

# Extract the result + cycle count (gate 1) and the array utilization (gate 2) from the log:
grep -iE 'cycle|pass|fail|result|mismatch' "$RUN/sim/matmul.log" > "$RUN/sim/matmul.out" || true
grep -iE 'util|active|stall|cycles' "$RUN/sim/matmul.log" > "$RUN/sim/utilization.txt" || true

echo "sim_sec=$((SECONDS - START))" | tee "$RUN/sim/duration.txt"
echo "saved: sim/matmul.log, sim/matmul.out, sim/utilization.txt, sim/duration.txt"
