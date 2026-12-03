#!/bin/bash
# 2026-10-29 11 PM: cut accsub_v11_build.sh (unit systole-accsub-v11) just before its detailed route, then run
# accsub_v11_route.sh (the typical-corner repair at the global-route stage, then the route and the rest).
# The build cannot be edited while it runs (bash reads its script as it goes), so this waits for the build's own
# "detailed route (" line, which it writes after the global route has finished and right before it starts the route,
# and stops the unit there (the route's first minutes only read the database). If the build ends any other way (a gate
# stops it), nothing is launched.
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain
R=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
LOG=$C/accsub_v11.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
n0=$(wc -l < $LOG)
while systemctl --user is-active -q systole-accsub-v11; do
  if tail -n +$((n0 + 1)) $LOG | grep -q 'detailed route ('; then
    systemctl --user stop systole-accsub-v11
    sleep 5
    [ -e $R/5_2_route.odb ] && { say "CUT STOP: a detailed route database already exists; nothing launched"; exit 1; }
    say "CUT: the build stopped at the start of its detailed route (global route done); typical repair next"
    exec bash $C/accsub_v11_route.sh
  fi
  sleep 1
done
say "CUT: the build ended before its detailed route; nothing launched"
