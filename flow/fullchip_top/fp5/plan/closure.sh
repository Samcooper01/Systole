#!/bin/bash
# 2026-11-17: iterate the clock plan to closure: solve (l1_sched.py) -> check in full timing (closure_edges.tcl) -> add the
# violated paths as edges -> solve again, until full timing has no setup path below TSET and no hold path below -HB.
F=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp5; P=$F/plan; cd $P
T=${T:-50}; HB=${HB:-50}; MAXIT=${MAXIT:-8}
say(){ echo "$(date '+%-I:%M %p') $*"; }
cp mc3_edges_all_noself.tsv cl_setup.tsv; cat mc3_edges_mac_max.tsv >> cl_setup.tsv
cp edges_mac_min.tsv cl_hold.tsv
for it in $(seq 1 $MAXIT); do
  awk -F'\t' '$1!=$2' cl_setup.tsv > cl_setup_ns.tsv
  python3 -s l1_sched.py cl_setup_ns.tsv ../inst_master.txt $T cl_plan_$it.tsv empty.tsv cl_hold.tsv $HB 2>&1 | grep -E "^T=|INFEAS" | tee cl_solve_$it.log
  grep -q INFEAS cl_solve_$it.log && { say "STOP: round $it infeasible"; exit 1; }
  systemctl --user reset-failed systole-fp5-closure 2>/dev/null
  systemd-run --user --unit systole-fp5-closure -p MemoryMax=40G bash -c "cd $F && PLANFILE=$P/cl_plan_$it.tsv OUT=$P/cl_new_$it TSET=$T HB=$HB KPER=3 TCL=plan/closure_edges.tcl LOG=plan/cl_check_$it.log bash run_tt_sta.sh" >/dev/null
  sleep 10; while systemctl --user is-active -q systole-fp5-closure; do sleep 15; done
  grep -E "^worst slack|CLOSURE" cl_check_$it.log | sed "s/^/round $it: /"
  nmax=$(grep -c . cl_new_${it}_max.tsv 2>/dev/null || echo 0); nmin=$(grep -c . cl_new_${it}_min.tsv 2>/dev/null || echo 0)
  [ -f cl_new_${it}_max.tsv ] || { say "STOP: round $it check failed"; tail -5 cl_check_$it.log; exit 1; }
  if [ "$nmax" = 0 ] && [ "$nmin" = 0 ]; then say "CLOSED at round $it: plan cl_plan_$it.tsv"; cp cl_plan_$it.tsv plan_closed.tsv; exit 0; fi
  cat cl_new_${it}_max.tsv >> cl_setup.tsv; cat cl_new_${it}_min.tsv >> cl_hold.tsv
  say "round $it: added $nmax setup and $nmin hold edges"
done
say "NOT CLOSED after $MAXIT rounds"
