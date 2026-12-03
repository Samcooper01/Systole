#!/bin/bash
# 2026-11-16: after the fp4 floorplan: bridge check, then the exact loop check on the real patch 0032 netlist.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp4; MC=/home/sam/Geetus2.0/Systole/flow/fullchip_top/clocktree/sched/mincycle
say(){ echo "$(date '+%-I:%M %p') $*"; }
while systemctl --user is-active -q systole-fp4; do sleep 20; done
grep -q "FP4 EXIT 0" $P/status.log || { say "STOP: floorplan failed"; cat $P/status.log; tail -5 $P/run.log; exit 1; }
say "floorplan done: $(cat $P/status.log | tr '\n' ' ')"
systemctl --user reset-failed systole-fp4-bridge systole-fp4-edges 2>/dev/null
systemd-run --user --unit systole-fp4-bridge -p MemoryMax=40G bash -c "cd $P && TCL=bridge_check.tcl LOG=bridge_check.log bash run_tt_sta.sh"
sleep 10; while systemctl --user is-active -q systole-fp4-bridge; do sleep 20; done
grep -E "^BRIDGES|STA EXIT" $P/bridge_check.log
grep -q "failing 0" $P/bridge_check.log || { say "STOP: bridge check failed"; exit 1; }
systemd-run --user --unit systole-fp4-edges -p MemoryMax=40G bash -c "cd $P && SMAX=400 KPER=5 CHUNK=500 TCL=plan/edges.tcl LOG=plan/edges.log bash run_tt_sta.sh"
sleep 10; while systemctl --user is-active -q systole-fp4-edges; do sleep 20; done
say "edges unit result: $(systemctl --user show -p Result --value systole-fp4-edges)"
grep -E "EDGES (endpoints|DONE)|STA EXIT" $P/plan/edges.log
[ -s $P/plan/edges.tsv ] || { say "STOP: no edges"; exit 1; }
$MC $P/plan/edges.tsv $P/plan/sched.tsv > $P/plan/mincycle.log 2>&1; head -12 $P/plan/mincycle.log
say "AFTER_FP DONE"
