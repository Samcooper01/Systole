#!/bin/bash
# 2026-11-17: what-if closure: a register on every Scratchpad pin, inputs included (except the read responses and readies, which
# patch 0032's queues and replay ports already register), in memory (insert_spad_regs.tcl, ONLY_OUT=1). Extract the
# constraint graph on that netlist, then iterate the clock plan to closure in full timing, as closure.sh does.
F=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp5; P=$F/plan; cd $P
MC=/home/sam/Geetus2.0/Systole/flow/fullchip_top/clocktree/sched/mincycle
export PRE=$P/insert_spad_regs.tcl SKIP='^(io_srams_read_|io_acc_read_|reset$|io_srams_write_)' CASE_SDC=$P/case_no_exwrite.sdc
T=${T:-50}; HB=${HB:-50}; MAXIT=${MAXIT:-8}
say(){ echo "$(date '+%-I:%M %p') $*"; }
run(){ systemctl --user reset-failed $1 2>/dev/null; systemd-run --user --unit $1 -p MemoryMax=40G --setenv=PRE=$PRE --setenv=SKIP="$SKIP" --setenv=CASE_SDC=$CASE_SDC bash -c "cd $F && $2" >/dev/null; sleep 10; while systemctl --user is-active -q $1; do sleep 15; done; }
say "A. edges on the what-if netlist"
run systole-fp5wc-edges "SMAX=400 KPER=5 CHUNK=500 TAG=_wc TCL=plan/edges.tcl LOG=plan/edges_wc.log bash run_tt_sta.sh"
grep -E "WHATIF|EDGES DONE" edges_wc.log; [ -s edges_wc.tsv ] || { say "STOP: no edges"; exit 1; }
say "B. macro boundary edges"
run systole-fp5wc-edgesmac "KPER=5 TAG=_wc TCL=plan/edges_mac.tcl LOG=plan/edges_mac_wc.log bash run_tt_sta.sh"
grep -E "DONE" edges_mac_wc.log; [ -s edges_mac_wc_max.tsv ] || { say "STOP: no macro edges"; exit 1; }
SP='system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw'
awk -F'\t' -v S="$SP" 'BEGIN{OFS="\t"} $1==$2{next} ($1 ~ /resetSynchronizer/ && $2==S){$3=$3+2000} {print}' edges_wc.tsv edges_mac_wc_max.tsv > wc_setup.tsv
awk -F'\t' '$1!=$2' edges_mac_wc_min.tsv > wc_hold.tsv
awk -F'\t' -v k=$((HB+T)) '{printf "%s\t%s\t%.1f\n", $2, $1, $3+k}' wc_hold.tsv > wc_has.tsv; cat wc_setup.tsv wc_has.tsv > wc_comb.tsv
timeout 600 $MC wc_comb.tsv > wc_mc0.log 2>&1; say "bound before closure: $(grep 'T\*' wc_mc0.log)"; sed -n '3,9p' wc_mc0.log | sed 's/system.tile_prci_domain.element_reset_domain_rockettile./T./g' | cut -c1-170
for it in $(seq 1 $MAXIT); do
  python3 -s l1_sched.py wc_setup.tsv ../inst_master.txt $T wc_plan_$it.tsv empty.tsv wc_hold.tsv $HB 2>&1 | grep -E "^T=|INFEAS" | tee wc_solve_$it.log
  if grep -q INFEAS wc_solve_$it.log; then
    awk -F'\t' -v k=$((HB+T)) '{printf "%s\t%s\t%.1f\n", $2, $1, $3+k}' wc_hold.tsv > wc_has.tsv; cat wc_setup.tsv wc_has.tsv > wc_comb.tsv
    timeout 600 $MC wc_comb.tsv > wc_mc_$it.log 2>&1; say "STOP: round $it infeasible: $(grep 'T\*' wc_mc_$it.log)"
    sed -n '3,12p' wc_mc_$it.log | sed 's/system.tile_prci_domain.element_reset_domain_rockettile./T./g' | cut -c1-170; exit 1; fi
  run systole-fp5wc-closure "PLANFILE=$P/wc_plan_$it.tsv OUT=$P/wc_new_$it TSET=$T HB=$HB KPER=3 TCL=plan/closure_edges.tcl LOG=plan/wc_check_$it.log bash run_tt_sta.sh"
  grep -E "^worst slack|CLOSURE" wc_check_$it.log | sed "s/^/round $it: /"
  [ -f wc_new_${it}_max.tsv ] || { say "STOP: round $it check failed"; tail -5 wc_check_$it.log; exit 1; }
  nmax=$(grep -c . wc_new_${it}_max.tsv); nmin=$(grep -c . wc_new_${it}_min.tsv)
  if [ "$nmax" = 0 ] && [ "$nmin" = 0 ]; then say "CLOSED at round $it: wc_plan_$it.tsv"; cp wc_plan_$it.tsv wc_plan_closed.tsv; exit 0; fi
  awk -F'\t' '$1!=$2' wc_new_${it}_max.tsv >> wc_setup.tsv; awk -F'\t' '$1!=$2' wc_new_${it}_min.tsv >> wc_hold.tsv
  say "round $it: added $nmax setup and $nmin hold edges"
done
say "NOT CLOSED after $MAXIT rounds"
