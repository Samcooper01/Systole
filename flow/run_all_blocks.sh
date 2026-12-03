#!/usr/bin/env bash
# ============================================================================
# run_all_blocks.sh - harden a batch of SoC leaf blocks unattended, overnight.
#
# Failure-tolerant: each block runs under its own timeout, logs to its folder,
# and one block failing never stops the others. Bounded concurrency so it does
# not starve the machine (or the pipelined meshes still routing). A live summary
# is appended to flow/overnight_blocks_summary.txt.
#
#   nohup ./flow/run_all_blocks.sh &
#
# Only pure-logic (no-SRAM) blocks are here. The 3 SRAM blocks (DCache, Frontend,
# Scratchpad) are deferred until FakeRAM macros are regenerated from the flagship
# mems.conf (the on-disk /home/sam/eda/srams have mismatched names AND dims).
# ============================================================================
set -uo pipefail
SYS=/home/sam/Geetus2.0/Systole
SUM=$SYS/flow/overnight_blocks_summary.txt
CONC=${CONC:-3}                 # blocks in flight at once
TIMEOUT=${TIMEOUT:-10800}       # 3 h per block

# dir-under-flow/soc : DESIGN_NAME
BLOCKS=(
  "core/rocket/CSRFile:CSRFile"
  "core/ptw/PTW:PTW"
  "core/frontend/ITLB:ITLB"
  "core/vector/Compactor_4:Compactor_4"
  "core/vector/VectorMemUnit:VectorMemUnit"
  "core/vector/VectorBackend:VectorBackend"
  "gemmini/frontend/ReservationStation:ReservationStation"
  "gemmini/dma/BeatMerger:BeatMerger"
  "gemmini/loop/LoopConv:LoopConv"
  "gemmini/loop/LoopMatmul:LoopMatmul"
  "gemmini/tlb/DTLB_2:DTLB_2"
  "gemmini/accumulator/AccumulatorScale:AccumulatorScale"
  "gemmini/execute/AlwaysOutTransposer:AlwaysOutTransposer"
  "uncore/debug/TLDebugModuleInner:TLDebugModuleInner"
  "uncore/serial/DecoupledSerialPhy:DecoupledSerialPhy"
)

stamp(){ date '+%F %T'; }
say(){ echo "[$(stamp)] $*" | tee -a "$SUM"; }

run_one(){
  local spec=$1 dir=${spec%:*} dn=${spec#*:}
  if [ -z "$spec" ] || [ -z "$dir" ] || [ -z "$dn" ]; then say "!! empty spec '$spec' - skipped"; return; fi
  local d=$SYS/flow/soc/$dir b
  b=$d/results/asap7/$dn/base
  if [ ! -f "$d/config.mk" ]; then say "!! $dn: no config.mk at $d - skipped"; return; fi
  rm -rf "$d/results" "$d/reports" "$d/logs" "$d/objects" 2>/dev/null
  say ">> $dn: start (timeout ${TIMEOUT}s)"
  timeout --signal=TERM "$TIMEOUT" bash -c "cd '$d' && make finish" > "$d/overnight.log" 2>&1
  local rc=$?
  local stage wns area
  stage=$(ls "$b"/*.odb 2>/dev/null | sed 's#.*/##' | tail -1)
  wns=$(grep -iE "wns max" "$d/logs/asap7/$dn/base/6_report.log" 2>/dev/null | tail -1 | grep -oE "\-?[0-9.]+" | head -1)
  area=$(grep -iE "Design area" "$d"/logs/asap7/$dn/base/*.log 2>/dev/null | tail -1 | grep -oE "[0-9]+ um\^2" | head -1)
  local routed="no"; [ -f "$b/6_final.odb" ] && routed="YES"
  say "   $dn: exit=$rc routed=$routed stage=${stage:-none} wns=${wns:-?} area=${area:-?}"
}
say "=== run_all_blocks: ${#BLOCKS[@]} blocks, concurrency $CONC ==="
# Robust concurrency gate: keep at most $CONC run_one jobs in flight.
for spec in "${BLOCKS[@]}"; do
  while [ "$(jobs -rp | wc -l)" -ge "$CONC" ]; do sleep 5; done
  run_one "$spec" &
done
wait
say "=== run_all_blocks: DONE ==="

# final table
say "----- FINAL SUMMARY -----"
for spec in "${BLOCKS[@]}"; do
  dir=${spec%:*}; dn=${spec#*:}; b=$SYS/flow/soc/$dir/results/asap7/$dn/base
  routed="no"; [ -f "$b/6_final.odb" ] && routed="YES"
  stage=$(ls "$b"/*.odb 2>/dev/null | sed 's#.*/##' | tail -1)
  say "  $(printf '%-22s' "$dn") routed=$routed stage=${stage:-none}"
done
