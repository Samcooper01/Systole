#!/bin/bash
# STEP 1 - apply the trim and capture what changed (and the wall-clock).
# Templates use <ANGLE> placeholders; fill them per point.
set -euo pipefail
CY=/home/sam/chipyard
SYSTOLE=/home/sam/Geetus2.0/Systole
CFG="$CY/generators/chipyard/src/main/scala/config/SystoleConfigs.scala"   # the file you edit
RUN="$(cd "$(dirname "$0")/.." && pwd)"                                    # this point folder
START=$SECONDS

# 1. Edit $CFG to define this point's config class, then capture the diff:
( cd "$CY" && git diff -- "$CFG" ) > "$RUN/config/delta.diff" || true

# 2. Dump the elaborated config for reproducibility (flat one-screen view):
bash "$SYSTOLE/tools/config-view.sh" <ConfigName> "$CY" > "$RUN/config/elaborated.txt" || true

echo "config_sec=$((SECONDS - START))" | tee "$RUN/config/duration.txt"
echo "saved: config/delta.diff, config/elaborated.txt, config/duration.txt"
