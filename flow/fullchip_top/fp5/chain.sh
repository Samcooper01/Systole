#!/bin/bash
# 2026-11-16 11:20 PM: patch 0032 revision 2 netlist to the exact loop check. Each step gates the next; one heavy job at a time.
R=/home/sam/Geetus2.0/Systole/flow/fullchip_top; G=$R/glue_synth5; P=$R/fp5; MC=$R/clocktree/sched/mincycle
say(){ echo "$(date '+%-I:%M %p') $*"; }
w(){ sleep 10; while systemctl --user is-active -q $1; do sleep 20; done; }
say "1. glue synthesis"; systemd-run --user --unit systole-glue5 -p MemoryMax=16G $G/run.sh; w systole-glue5
[ $G/results/asap7/ChipTop/base/1_2_yosys.v -nt $G/files.f ] || { say "STOP: no new glue netlist"; tail -5 $G/run.log; exit 1; }
grep -q "ORD-2013" $G/run.log || say "note: synthesis ended without the expected pad-cell error"
say "2. netlist prep"; systemd-run --user --unit systole-fp5-prep -p MemoryMax=16G bash -c "cd $P && bash prep_netlist.sh > $P/prep.out 2>&1; echo PREP_EXIT \$? >> $P/prep.out"; w systole-fp5-prep
grep -q "PREP_EXIT 0" $P/prep.out || { say "STOP: prep failed"; tail -5 $P/prep.out; exit 1; }
head -1 $P/prep.out
say "3. floorplan and power grid"; systemd-run --user --unit systole-fp5 -p MemoryMax=40G $P/run.sh; w systole-fp5
grep -q "FP5 EXIT 0" $P/status.log || { say "STOP: floorplan failed"; tail -5 $P/run.log; exit 1; }
say "4. bridge check"; systemd-run --user --unit systole-fp5-bridge -p MemoryMax=40G bash -c "cd $P && TCL=bridge_check.tcl LOG=bridge_check.log bash run_tt_sta.sh"; w systole-fp5-bridge
grep -E "^BRIDGES" $P/bridge_check.log; grep -q "failing 0" $P/bridge_check.log || { say "STOP: bridges"; exit 1; }
say "5. edges (setup, slack <= 400 ps)"; systemd-run --user --unit systole-fp5-edges -p MemoryMax=40G bash -c "cd $P && SMAX=400 KPER=5 CHUNK=500 TCL=plan/edges.tcl LOG=plan/edges.log bash run_tt_sta.sh"; w systole-fp5-edges
grep -E "EDGES DONE|STA EXIT" $P/plan/edges.log; [ -s $P/plan/edges.tsv ] || { say "STOP: no edges"; exit 1; }
say "6. macro boundary edges at any slack (setup and hold)"; systemd-run --user --unit systole-fp5-edgesmac -p MemoryMax=40G bash -c "cd $P && KPER=5 TCL=plan/edges_mac.tcl LOG=plan/edges_mac.log bash run_tt_sta.sh"; w systole-fp5-edgesmac
grep -E "DONE|STA EXIT" $P/plan/edges_mac.log; [ -s $P/plan/edges_mac_max.tsv ] || { say "STOP: no macro edges"; exit 1; }
say "7. exact loop check on the combined graph (minimum per pair)"
cd $P/plan
awk -F'\t' '{k=$1"\t"$2; if(!(k in m) || $3<m[k]) m[k]=$3} END{for(k in m) print k"\t"m[k]}' edges.tsv edges_mac_max.tsv > edges_all.tsv
awk -F'\t' '$1!=$2' edges_all.tsv > edges_all_noself.tsv
echo "-- all edges"; $MC edges_all.tsv sched_all.tsv > mc_all.log 2>&1; sed -n '1,12p' mc_all.log | sed 's/system.tile_prci_domain.element_reset_domain_rockettile.//g'
echo "-- self-loops set aside"; $MC edges_all_noself.tsv sched_all_noself.tsv > mc_all_noself.log 2>&1; sed -n '1,12p' mc_all_noself.log | sed 's/system.tile_prci_domain.element_reset_domain_rockettile.//g'
echo "-- negative self-loops:"; awk -F'\t' '$1==$2 && $3<0' edges_all.tsv | sed 's/system.tile_prci_domain.element_reset_domain_rockettile.//g' | head
say "FP5 CHAIN DONE"
