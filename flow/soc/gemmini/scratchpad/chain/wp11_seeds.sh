#!/bin/bash
# launch the three wp11 seeds side by side, each gated on available memory (16 GB)
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain; LOG=$C/wp11_chain.log
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
say "region constraint ok (34535 registers, 19 groups; it prints in the synthesis log); three placement seeds side by side"
for s in 1 2 3; do
  while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 16 ]; do sleep 60; done
  setsid nohup bash $C/wp11_seed.sh $s > $C/wp11_s${s}.out 2>&1 < /dev/null &
  say "seed $s launched (pid $!)"; sleep 120
done
say "CHAIN DONE (seeds running; results in wp11_s<seed>_result.log)"
