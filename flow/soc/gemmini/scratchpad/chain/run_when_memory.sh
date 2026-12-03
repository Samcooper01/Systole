#!/bin/bash
# Start the resume chain only once the machine has NEED_MB of MemAvailable (the macro's detailed
# route peaks at 46 GB on this 62 GB machine; the kernel killed it at 39.6 GB on 2026-09-27).
# CHAIN=<script in this dir> selects what to run (default accsub_0011_resume.sh)
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain; NEED_MB=${NEED_MB:-50000}; LOG=$C/run_when_memory.log
echo "MEMWAIT START $(date) need ${NEED_MB} MB available" >> $LOG; n=0
while :; do
  avail=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo)
  [ "$avail" -ge "$NEED_MB" ] && { echo "MEM OK $(date) available ${avail} MB" >> $LOG; break; }
  n=$((n+1)); [ $((n % 30)) -eq 0 ] && echo "$(date +%H:%M) waiting: ${avail} MB available" >> $LOG; sleep 120
done
CHAIN=${CHAIN:-accsub_0011_resume.sh}; bash $C/$CHAIN >> $C/${CHAIN%.sh}.log 2>&1; echo "MEMWAIT END $CHAIN $(date) rc=$?" >> $LOG
