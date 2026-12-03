#!/bin/bash
# The whole flow tree carries ABSOLUTE paths (hundreds of config.mk, files.f, chain scripts, tools):
# the repository at /home/sam/Geetus2.0/Systole, the OpenROAD flow at
# /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts, chipyard at /home/sam/chipyard-saturn, the SRAM
# (Static Random Access Memory) collateral at /home/sam/eda/srams_systole (a copy is in
# flow/asap7/srams_systole), conda at /home/sam/miniforge3.
# Two ways to run on another machine:
#   A. recreate those paths (symlinks are fine): the simplest and what the recorded logs assume
#   B. rewrite them in place:  tools/handoff/relocate.sh OLD NEW   (one pair per call, e.g.
#      tools/handoff/relocate.sh /home/sam/Geetus2.0/Systole /work/Systole)
# Rewrites text sources only (config.mk, files.f, *.sh, *.py, *.tcl, *.mk, *.f, *.ys, *.sdc, *.txt).
set -e
OLD=$1; NEW=$2; [ -n "$OLD" ] && [ -n "$NEW" ] || { echo "usage: $0 OLD_PREFIX NEW_PREFIX"; exit 1; }
R=$(cd "$(dirname "$0")/../.." && pwd)
files=$(grep -rlF "$OLD" "$R/flow" "$R/tools" "$R/rtl/patches" --include=config.mk --include=files.f --include='*.sh' --include='*.py' --include='*.tcl' --include='*.mk' --include='*.f' --include='*.ys' --include='*.sdc' --include='*.txt' 2>/dev/null || true)
n=0; for f in $files; do sed -i "s#$OLD#$NEW#g" "$f"; n=$((n+1)); done
echo "rewrote $OLD -> $NEW in $n files"
