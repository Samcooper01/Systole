#!/bin/bash
# Keep this session's own jobs under a memory budget while another job owns the machine
# (Sam, 2026-10-05: 50 GB for his process, 10 GB for this work). Sums the resident memory of the
# flagship regeneration (java, firtool), the partition (yosys) and the check simulators every 20 s,
# logs the peak, and if the sum passes LIMIT_MB kills the regeneration and partition (never the
# small simulators) and says so.
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain; LIMIT_MB=${LIMIT_MB:-9500}; LOG=$C/mem_budget_watch.log
echo "WATCH START $(date) limit ${LIMIT_MB} MB" >> $LOG; peak=0; idle=0
while :; do
  heavy=$(pgrep -f 'chipyard-saturn.*java|sbt-launch|firtool|yosys .*partition|verilator_bin|cc1plus' | tr '\n' ' ')
  sims=$(pgrep -f 'simulator-chipyard.harness-SystoleAccCheck' | tr '\n' ' ')
  sum=0; for p in $heavy $sims; do r=$(awk '/VmRSS/ {print int($2/1024)}' /proc/$p/status 2>/dev/null); sum=$((sum + ${r:-0})); done
  [ $sum -gt $peak ] && { peak=$sum; echo "$(date +%H:%M:%S) peak ${peak} MB" >> $LOG; }
  if [ $sum -gt $LIMIT_MB ] && [ -n "$heavy" ]; then echo "$(date +%H:%M:%S) OVER BUDGET ${sum} MB: killing regeneration/partition PIDs $heavy" >> $LOG; kill $heavy 2>/dev/null; fi
  if [ -z "$heavy$sims" ]; then idle=$((idle+1)); [ $idle -gt 30 ] && { echo "WATCH END $(date) peak ${peak} MB" >> $LOG; exit 0; }; else idle=0; fi
  sleep 20
done
