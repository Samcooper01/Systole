#!/bin/bash
# 2026-11-17: what-if closure: a register on every Scratchpad pin, inputs included (except the read responses and readies, which
# patch 0032's queues and replay ports already register), in memory (insert_spad_regs.tcl, ONLY_OUT=1). Extract the
# constraint graph on that netlist, then iterate the clock plan to closure in full timing, as closure.sh does.
# 2026-11-17 (wh): the same what-if on the corrected libraries: one clock tree delay per macro (plan/onetree_libs.py) and the
# Scratchpad model re-exported with io_acc_write_0_valid timed as a mode signal (flow/_probe/scratchpad_export3; OTDIR
# libs_onetree_e3, built from plan/macros_e3.mk). The wc results were computed in the optimistic two-arrival model.
# 2026-11-17 (wh): as we, on libs_onetree_e4: DCache and Frontend models re-exported WITH their memory libraries (the
# earlier exports treated the memories as black boxes: missing and too-small setup and hold arcs on the pins that feed them).
# 2026-11-17 (wh): as wd, plus no paths into the bank write address, data and mask pins (case_no_exwrite2.sdc).
# 2026-11-17 (wi): as wh, on libs_onetree_e5 and case_no_exwrite3.sdc (accumulator write valid constant 1). New in e5:
# (a) every macro has a minimum-analysis library (flow/_probe/minmodels/chain_all.sh), so hold edges out of a macro
#     use its earliest clock-to-output instead of its latest; (b) the Mesh model is a real typical model: the one
#     used until now carried slow-corner delays (clock-to-output 8058 ps, now 7480 ps), see
#     flow/_probe/minmodels/reexport_c64_mesh.sh.
# 2026-11-17 (wj): as wi, on libs_onetree_e6 (plan/macros_e6.mk): the Scratchpad models are the CHIP-MODE ones of
# flow/_probe/scratchpad_export4, written with the two pin constants of case_no_exwrite3.sdc in the block constraint file
# (accumulator write valid 1, bank write valids 0). wi was infeasible (T* -173.4 ps) because the export3 model carried
# dead paths to the 17 load-response outputs: earliest-to-latest spread 1.43 ns there, 0.60 ns with the constants.
# 2026-11-17 (wk): as the previous run (tag "wj", infeasible at T* -169.1 ps), with the enumeration fix in edges.tcl,
# edges_mac.tcl and closure_edges.tcl: that run's binding edge (Scratchpad -> the register on io_dma_write_resp_valid,
# -1224.8 ps) was a path-enumeration artifact; the true worst macro-launched slack of that pair is -347.1 ps.
F=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp5; P=$F/plan; cd $P
MC=/home/sam/Geetus2.0/Systole/flow/fullchip_top/clocktree/sched/mincycle
export PRE=$P/insert_spad_regs.tcl SKIP='^(io_srams_read_|io_acc_read_|reset$|io_srams_write_)' CASE_SDC=$P/case_no_exwrite3.sdc
T=${T:-50}; HB=${HB:-50}; MAXIT=${MAXIT:-8}
say(){ echo "$(date '+%-I:%M %p') $*"; }
run(){ systemctl --user reset-failed $1 2>/dev/null; systemd-run --user --unit $1 -p MemoryMax=40G --setenv=PRE=$PRE --setenv=SKIP="$SKIP" --setenv=CASE_SDC=$CASE_SDC --setenv=OTDIR=libs_onetree_e6 bash -c "cd $F && $2" >/dev/null; sleep 10; while systemctl --user is-active -q $1; do sleep 15; done; }
say "A. edges on the what-if netlist"
run systole-fp5wk-edges "SMAX=400 KPER=5 CHUNK=500 TAG=_wk TCL=plan/edges.tcl LOG=plan/edges_wk.log bash run_tt_sta.sh"
grep -E "WHATIF|EDGES DONE" edges_wk.log; [ -s edges_wk.tsv ] || { say "STOP: no edges"; exit 1; }
say "B. macro boundary edges"
run systole-fp5wk-edgesmac "KPER=5 TAG=_wk TCL=plan/edges_mac.tcl LOG=plan/edges_mac_wk.log bash run_tt_sta.sh"
grep -E "DONE" edges_mac_wk.log; [ -s edges_mac_wk_max.tsv ] || { say "STOP: no macro edges"; exit 1; }
SP='system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw'
awk -F'\t' -v S="$SP" 'BEGIN{OFS="\t"} $1==$2{next} ($1 ~ /resetSynchronizer/ && $2==S){$3=$3+2000} {print}' edges_wk.tsv edges_mac_wk_max.tsv > wk_setup.tsv
awk -F'\t' '$1!=$2' edges_mac_wk_min.tsv > wk_hold.tsv
awk -F'\t' -v k=$((HB+T)) '{printf "%s\t%s\t%.1f\n", $2, $1, $3+k}' wk_hold.tsv > wk_has.tsv; cat wk_setup.tsv wk_has.tsv > wk_comb.tsv
timeout 600 $MC wk_comb.tsv > wk_mc0.log 2>&1; say "bound before closure: $(grep 'T\*' wk_mc0.log)"; sed -n '3,9p' wk_mc0.log | sed 's/system.tile_prci_domain.element_reset_domain_rockettile./T./g' | cut -c1-170
for it in $(seq 1 $MAXIT); do
  python3 -s l1_sched.py wk_setup.tsv ../inst_master.txt $T wk_plan_$it.tsv empty.tsv wk_hold.tsv $HB 2>&1 | grep -E "^T=|INFEAS" | tee wk_solve_$it.log
  if grep -q INFEAS wk_solve_$it.log; then
    awk -F'\t' -v k=$((HB+T)) '{printf "%s\t%s\t%.1f\n", $2, $1, $3+k}' wk_hold.tsv > wk_has.tsv; cat wk_setup.tsv wk_has.tsv > wk_comb.tsv
    timeout 600 $MC wk_comb.tsv > wk_mc_$it.log 2>&1; say "STOP: round $it infeasible: $(grep 'T\*' wk_mc_$it.log)"
    sed -n '3,12p' wk_mc_$it.log | sed 's/system.tile_prci_domain.element_reset_domain_rockettile./T./g' | cut -c1-170; exit 1; fi
  run systole-fp5wk-closure "PLANFILE=$P/wk_plan_$it.tsv OUT=$P/wk_new_$it TSET=$T HB=$HB KPER=3 TCL=plan/closure_edges.tcl LOG=plan/wk_check_$it.log bash run_tt_sta.sh"
  grep -E "^worst slack|CLOSURE" wk_check_$it.log | sed "s/^/round $it: /"
  [ -f wk_new_${it}_max.tsv ] || { say "STOP: round $it check failed"; tail -5 wk_check_$it.log; exit 1; }
  nmax=$(grep -c . wk_new_${it}_max.tsv); nmin=$(grep -c . wk_new_${it}_min.tsv)
  if [ "$nmax" = 0 ] && [ "$nmin" = 0 ]; then say "CLOSED at round $it: wk_plan_$it.tsv"; cp wk_plan_$it.tsv wk_plan_closed.tsv; exit 0; fi
  awk -F'\t' '$1!=$2' wk_new_${it}_max.tsv >> wk_setup.tsv; awk -F'\t' '$1!=$2' wk_new_${it}_min.tsv >> wk_hold.tsv
  say "round $it: added $nmax setup and $nmin hold edges"
done
say "NOT CLOSED after $MAXIT rounds"
