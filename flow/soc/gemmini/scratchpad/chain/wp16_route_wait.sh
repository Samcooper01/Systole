#!/bin/bash
# 2026-10-23 10:00 AM: the 9:40 AM clock-tree run was killed by the kernel's out-of-memory killer at 9:59 AM, when
# another session's ChipBase evaluation (docker container step4eval, up to 34 GB, plus an equivalence check) filled
# memory. Wait until that container is gone and 40 GB has stayed available for 10 minutes, then rerun wp16_route.sh
# (it clears the stage 4-6 outputs itself).
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain
say(){ echo "$(date +'%I:%M %p') $*" >> $C/wp16_route_wait.log; }
say "waiting for the ChipBase evaluation to finish and 40 GB available"
ok=0
while [ $ok -lt 5 ]; do
  sleep 120
  if docker ps --format '{{.Names}}' 2>/dev/null | grep -q '^step4eval$' || [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 40 ]; then ok=0; else ok=$((ok + 1)); fi
done
say "memory free ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB); relaunching wp16_route.sh"
bash $C/wp16_route.sh > $C/wp16_route.out 2>&1
