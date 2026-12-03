#!/bin/bash
# STEP 5 - synthesize this config (fast tier); save the reports, log, and wall-clock.
# Uses the Chipyard VLSI flow (Hammer driving OpenROAD / Yosys) with ASAP7.
set -euo pipefail
CY=/home/sam/chipyard
CONFIG=<ConfigName>
RUN="$(cd "$(dirname "$0")/.." && pwd)"
START=$SECONDS

source /home/sam/miniforge3/etc/profile.d/conda.sh
cd "$CY" && source env.sh
cd "$CY/vlsi"

# Exact target is confirmed when we stand up the vlsi flow. Example shape:
#   make syn CONFIG=$CONFIG tech_name=asap7
make syn CONFIG="$CONFIG" 2>&1 | tee "$RUN/synth/synth.log"

# Copy the reports the flow produced into this run folder (paths depend on the flow):
# cp <syn-rundir>/reports/*area*   "$RUN/synth/area.rpt"
# cp <syn-rundir>/reports/*power*  "$RUN/synth/power.rpt"
# cp <syn-rundir>/reports/*timing* "$RUN/synth/timing.rpt"

echo "synth_sec=$((SECONDS - START))" | tee "$RUN/synth/duration.txt"
# Then fill synth/derivation.md with the core-area / total-area arithmetic.
echo "saved: synth/synth.log, synth/duration.txt (+ area.rpt, power.rpt, timing.rpt once copied)"
