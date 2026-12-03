#!/bin/bash
# 2026-11-01: run chain/shell_pg_check.tcl after the final layout merge (memory), log to chain/shell_pg_check.log
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
while systemctl --user is-active -q systole-scratchpad-final-gds; do sleep 60; done
while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 40 ]; do sleep 120; done
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME PG_DB=$S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb \
  bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/shell_pg_check.tcl" > $C/shell_pg_check.log 2>&1
grep -E '^PG |PSM-|ERROR' $C/shell_pg_check.log | sort | uniq -c | head -20
echo "PG CHECK DONE"
