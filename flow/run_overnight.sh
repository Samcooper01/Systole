#!/usr/bin/env bash
# ============================================================================
# flow/run_overnight.sh - climb the Systole hierarchy to GDSII, unattended.
#
# Robust by design: each block/stage runs under its own `timeout`, all output is
# logged, and one failure never aborts the whole run. A live summary is written
# to flow/overnight_summary.txt. Order: PE (already done) -> Tile (flat 1024 PEs)
# -> Mesh (16 Tile macros, best effort if the Tile abstract exists).
#
# Everything lands in the Systole repo (WORK_HOME per block); ORFS stays external
# and read-only. Run:  nohup ./flow/run_overnight.sh &   (or via a background job)
# ============================================================================
set -uo pipefail

ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
SYS=/home/sam/Geetus2.0/Systole
PY=/usr/bin/python3
SUM=$SYS/flow/overnight_summary.txt

stamp(){ date '+%F %T'; }
say(){ local m="[$(stamp)] $*"; echo "$m"; echo "$m" >> "$SUM"; }

# runt: run one ORFS target for a block under a timeout. Args: dir design variant target seconds
runt(){
  local d=$1 dn=$2 v=$3 t=$4 tmo=$5
  say ">> $dn: make $t (variant=$v, timeout=${tmo}s)"
  ( cd "$ORFS/flow" && source "$ORFS/env.sh" && \
    timeout --signal=TERM "$tmo" make \
      DESIGN_CONFIG="$d/config.mk" WORK_HOME="$d" PYTHON_EXE="$PY" FLOW_VARIANT="$v" "$t" "${@:6}" \
  ) >> "$d/logs_overnight_${v}.txt" 2>&1
  local rc=$?
  say "   $dn make $t -> exit $rc"
  return $rc
}

# ppa: extract and log final PPA for a finished (or partially finished) block.
ppa(){
  local d=$1 dn=$2 v=$3
  local R="$d/reports/asap7/$dn/$v/6_finish.rpt"
  local L="$d/logs/asap7/$dn/$v/6_report.log"
  if [[ -f "$R" ]]; then
    local area ws pmin gds
    area=$(grep -m1 'Design area' "$L" 2>/dev/null | awk '{print $3" um^2 "$5}')
    ws=$(grep -m1 'wns max' "$R" 2>/dev/null | awk '{print $3}')
    pmin=$(grep -m1 'period_min' "$R" 2>/dev/null | awk '{print "period_min="$4" fmax="$7}')
    gds=$([[ -f "$d/results/asap7/$dn/$v/6_final.gds" ]] && echo GDS:yes || echo GDS:NO)
    say "   PPA $dn: area=$area setup_wns=$ws $pmin $gds"
  else
    # how far did it get?
    local last
    last=$(ls -1 "$d/results/asap7/$dn/$v/"*.odb 2>/dev/null | sed 's#.*/##' | tail -1)
    say "   PPA $dn: no finish report (furthest stage: ${last:-none})"
  fi
}

say "================= OVERNIGHT HARDENING START ================="
say "host: cores=$(nproc) mem=$(free -g | awk '/Mem/{print $2}')GB free=$(free -g | awk '/Mem/{print $7}')GB"

# ---- 1. PE (already hardened as the 'mmmc' variant; just record it) ----
say "----- PE_16384 (leaf, already run) -----"
ppa "$SYS/flow/soc/gemmini/systolic/Mesh/Tile/PE" PE_16384 mmmc

# ---- 2. TILE : flat 1024 PEs ----
say "----- TILE: synthesis feasibility -----"
if runt "$SYS/flow/soc/gemmini/systolic/Mesh/Tile" Tile wc synth 10800; then
  cells=$(grep -h -iE "Number of cells" "$SYS"/flow/soc/gemmini/systolic/Mesh/Tile/logs/asap7/Tile/wc/1_*yosys*.log 2>/dev/null | tail -1)
  say "   Tile synth OK. ${cells:-cell count not parsed}"
  say "----- TILE: full flow to GDSII (this is the big one) -----"
  if runt "$SYS/flow/soc/gemmini/systolic/Mesh/Tile" Tile wc finish 36000; then
    ppa "$SYS/flow/soc/gemmini/systolic/Mesh/Tile" Tile wc
    say "----- TILE: generate macro abstract (LEF/LIB) for the Mesh -----"
    runt "$SYS/flow/soc/gemmini/systolic/Mesh/Tile" Tile wc generate_abstract 3600 || true
  else
    say "   Tile did not reach finish within budget; keeping partial results."
    ppa "$SYS/flow/soc/gemmini/systolic/Mesh/Tile" Tile wc
  fi
else
  say "   Tile synthesis failed/timed out; skipping Tile P&R and Mesh."
fi

# ---- 3. MESH : 16 Tile macros (best effort, only if the Tile abstract exists) ----
TLEF=$(ls "$SYS"/flow/soc/gemmini/systolic/Mesh/Tile/results/asap7/Tile/wc/Tile.lef 2>/dev/null | head -1)
TLIB=$(ls "$SYS"/flow/soc/gemmini/systolic/Mesh/Tile/results/asap7/Tile/wc/Tile*.lib 2>/dev/null | head -1)
if [[ -n "${TLEF:-}" && -n "${TLIB:-}" ]]; then
  say "----- MESH: Tile abstract found ($TLEF) - attempting Mesh -----"
  runt "$SYS/flow/soc/gemmini/systolic/Mesh" Mesh base finish 14400 \
       ADDITIONAL_LEFS="$TLEF" ADDITIONAL_LIBS="$TLIB" || true
  ppa "$SYS/flow/soc/gemmini/systolic/Mesh" Mesh base
else
  say "----- MESH: no Tile abstract (expected if the Tile did not finish); skipping -----"
fi

# ---- 4. Note on the levels above ----
say "----- Accelerator / SoC: out of scope tonight (need SRAM macros wired) -----"
say "================= OVERNIGHT HARDENING DONE ================="
