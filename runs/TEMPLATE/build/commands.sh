#!/bin/bash
# STEP 2 - build the Verilator simulator; save the log, a checksum, and the wall-clock.
# The binary itself is git-ignored (runs/.gitignore); the log + checksum + this
# command reproduce it exactly.
set -euo pipefail
CY=/home/sam/chipyard
CONFIG=<ConfigName>
RUN="$(cd "$(dirname "$0")/.." && pwd)"
START=$SECONDS

source /home/sam/miniforge3/etc/profile.d/conda.sh
cd "$CY" && source env.sh
cd "$CY/sims/verilator"

make CONFIG="$CONFIG" 2>&1 | tee "$RUN/build/build.log"

SIM=$(ls -t simulator-*"$CONFIG" 2>/dev/null | head -1)
sha256sum "$SIM" | tee "$RUN/build/checksums.txt"

echo "build_sec=$((SECONDS - START))" | tee "$RUN/build/duration.txt"
echo "saved: build/build.log, build/checksums.txt, build/duration.txt  (binary $SIM kept locally, not committed)"
