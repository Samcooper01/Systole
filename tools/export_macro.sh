#!/bin/bash
# Turn a finished block into the three things its PARENT needs: per-corner timing models, an
# abstract LEF with real obstructions and usable boundary pins, and a coarsened copy of that LEF.
#
# Why this is a script and not four commands: the chain has an order and two of the steps are
# corrections to the step before them, so running them out of order silently produces a macro the
# parent can neither time nor route.
#   1. generate_abstract       - ORFS's own abstract, which blankets every occupied layer. It also
#      writes all three corner libraries in ONE multi-corner session, which gives every corner the
#      SLOW corner's delays.
#   2. write_corner_models.sh  - rewrites the libraries one session per corner. It must run AFTER
#      step 1, or step 1 overwrites its output (see the 2026-11-17 note below).
#   3. detailed_abstract.tcl   - undoes the blanket by tracing real metal, and grows the boundary
#      pins from edge slivers into landing pads a parent router can actually hit (DRT-0255).
#   4. carve_pin_obs.py        - subtracts each pin's own bbox from the obstructions covering it.
#   5. coarsen_abstract.py     - the detailed LEF for the 64x64 is 2.82 MILLION rectangles in
#      138 MB; four of them killed the Mesh's global router at 44.5 GB. Keep the boundary band,
#      blanket the interior.
#
# Usage: export_macro.sh <block dir> <child lib stem> [coarsen strip um] [layers to keep verbatim]
set -uo pipefail
D=${1:?usage: export_macro.sh <block dir> <child lib stem> [strip] [keep layers]}
CHILD=${2:-}
STRIP=${3:-3.0}
KEEP=${4:-M8,M9}
S=/home/sam/Geetus2.0/Systole; C=$S/flow/common
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
DN=$(grep -oE '^export DESIGN_NAME *= *.*' "$D/config.mk" | sed 's/.*= *//')
R=$D/results/asap7/$DN/base
VT=SLVT; grep -qE '^export ASAP7_USE_VT *= *SLVT' "$D/config.mk" || VT=RVT
# EXPORT_VT (2026-10-30): the threshold-voltage list for the corner models when the routed block mixes them after
# threshold-voltage hold swaps (the v11 AccumulatorSubsystem: "SLVT LVT RVT")
[ -n "${EXPORT_VT:-}" ] && VT="$EXPORT_VT"
# which boundary pins detailed_abstract.tcl grows into landing pads (default io_out_* and clock);
# a block whose ports carry generated names sets `export ABSTRACT_GROW_PINS = *` in its config.mk
GROW=$(grep -oE '^export ABSTRACT_GROW_PINS *= *.*' "$D/config.mk" | sed 's/.*= *//'); [ -n "$GROW" ] && export ABSTRACT_GROW_PINS="$GROW"
PADLAT=$(grep -oE '^export ABSTRACT_PAD_LAT *= *.*' "$D/config.mk" | sed 's/.*= *//'); [ -n "$PADLAT" ] && export ABSTRACT_PAD_LAT="$PADLAT"
# the smallest pin side the self-check below accepts (default 0.05 um); a block whose parent has routed against its
# minimum-width pins sets `export ABSTRACT_MIN_PIN_SIDE = 0.024` (2026-10-29: the Scratchpad shell wp35e routed to 0
# violations on 0.024 um AccumulatorSubsystem pins, where 0.072 um landing pads had made illegal merged shapes)
# (2026-11-15: an ABSTRACT_MIN_PIN_SIDE already in the environment is honoured when the config sets none; the full-chip
# exports pass 0.024 with ABSTRACT_GROW_PINS=__none__ so every frozen block keeps its real minimum-width pins)
MINSIDE=$(grep -oE '^export ABSTRACT_MIN_PIN_SIDE *= *.*' "$D/config.mk" | sed 's/.*= *//'); export ABSTRACT_MIN_PIN_SIDE="${MINSIDE:-${ABSTRACT_MIN_PIN_SIDE:-0.05}}"
say(){ echo "[$(date '+%F %T')] $*" | tee -a "$D/summary.log"; }

# EXPORT_MAKE_TARGET=do-generate_abstract (2026-11-15) runs only the abstract step, for a block whose file timestamps make
# `make generate_abstract` want to re-run the whole flow (CLINT, TLPLIC); dry-run it first to prove nothing else runs.
# EXPORT_FROM=carve re-runs only the abstract's post-processing (carve, edge clear, coarsen, self-check)
# on the detailed abstract already written for this routed result, restored from its .precarve copy:
# minutes instead of the 30-plus of corner models and abstract generation. For a carve/coarsen fix.
if [ "${EXPORT_FROM:-}" = carve ]; then
  [ -f "$R/$DN.lef.precarve" ] || { say "no $R/$DN.lef.precarve to restart from"; exit 1; }
  cp "$R/$DN.lef.precarve" "$R/$DN.lef"; say "restarting from the uncarved detailed abstract"
else
say "abstract"
( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
  TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
  bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
           timeout 28800 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' PYTHON_EXE=/usr/bin/python3 ${EXPORT_MAKE_TARGET:-generate_abstract}" \
  ) >> "$D/run.log" 2>&1 || { say "generate_abstract FAILED"; exit 1; }

# (2026-11-17) The corner models are written AFTER the abstract. They used to be written before it, and whenever make
# decided to run generate_abstract again (a failed finish stage, changed timestamps) that step wrote its multi-scene
# libraries over the per-corner ones a few seconds later: the 64x64 cluster (09-21) and the Mesh (11-15) shipped
# typical models 200 and 380 ps late that way. The check below stops the export if the corners still look alike.
say "corner models for $DN (VT=$VT)"
VT=$VT bash $C/write_corner_models.sh "$R" "$DN" $CHILD 2>&1 | grep -E "min period|Error|error" | sed 's/^/    /'
python3 -s $C/check_corner_models.py "$R/$DN" || { say "corner models FAILED the per-corner check"; exit 1; }

say "detailed obstructions and landing pads"
WORK=$D $ORFS/tools/install/OpenROAD/bin/openroad -exit -no_init $C/detailed_abstract.tcl >> "$D/run.log" 2>&1 \
  || { say "detailed_abstract FAILED"; exit 1; }
fi

say "carve pin obstructions"
/usr/bin/python3 $C/carve_pin_obs.py "$R/$DN.lef" >> "$D/run.log" 2>&1 || { say "carve FAILED"; exit 1; }

# The block's own edge blockage comes back as an abstract obstruction over the very via-up zone
# it was protecting; drop it before coarsening, while the rectangles are still fine-grained.
say "clear the edge-strip Metal 6 obstruction"
/usr/bin/python3 $C/clear_edge_obs.py "$R/$DN.lef" 0.4 M6 2>&1 | sed 's/^/    /' | tee -a "$D/summary.log"

say "coarsen (strip ${STRIP}um, keeping $KEEP verbatim)"
/usr/bin/python3 $C/coarsen_abstract.py "$R/$DN.lef" "$R/${DN}_coarse.lef" "$STRIP" "$KEEP" 2>&1 | sed 's/^/    /' | tee -a "$D/summary.log"

# the abstract validates itself: no boundary pin may be a sliver (narrower than 0.05 um in either
# direction after growth). The accumulator subsystem shipped 17k such pins into its parent, which
# spent 2.5 hours of placement and clock tree before the router refused them (DRT-0073).
/usr/bin/python3 - "$R/${DN}_coarse.lef" <<'PYEOF' | tee -a "$D/summary.log"
import os,re,sys
s=open(sys.argv[1]).read()
bad=[]; n=0
for m in re.finditer(r'PIN (\S+)\n(.*?)END \1\n', s, re.S):
    if m.group(1) in ('VDD','VSS'): continue
    n+=1
    # a pin is landable if at least one of its rectangles is a real pad (ABSTRACT_MIN_PIN_SIDE, default 0.05 um, or
    # more each way)
    ok=False
    for x1,y1,x2,y2 in re.findall(r'RECT\s+([\d.]+) ([\d.]+) ([\d.]+) ([\d.]+)', m.group(2)):
        if min(float(x2)-float(x1), float(y2)-float(y1)) >= float(os.environ['ABSTRACT_MIN_PIN_SIDE']) - 1e-6: ok=True; break
    if not ok: bad.append(m.group(1))
# and no two pins may share metal: overlapping shapes of different pins on one layer refuse the export
shapes=[]
for m in re.finditer(r'PIN (\S+)\n(.*?)END \1\n', s, re.S):
    if m.group(1) in ('VDD','VSS'): continue
    for layer,body in re.findall(r'LAYER (M\d) ;\s+((?:RECT[^;]+;\s*)+)', m.group(2)):
        for r in re.findall(r'RECT\s+([\d.]+) ([\d.]+) ([\d.]+) ([\d.]+)', body): shapes.append((layer, m.group(1))+tuple(map(float,r)))
ov=0; touch=0
by={}
for sh in shapes: by.setdefault(sh[0],[]).append(sh)
for layer,ps in by.items():
    ps.sort(key=lambda q:(q[2],q[3]))
    for i in range(len(ps)):
        a=ps[i]
        for j in range(i+1,len(ps)):
            b=ps[j]
            if b[2]>=a[4]+0.001: break
            if a[1]!=b[1] and b[3]<a[5]-1e-6 and b[5]>a[3]+1e-6 and b[2]<a[4]-1e-6: ov+=1
            elif a[1]!=b[1] and (abs(b[3]-a[5])<1e-6 or abs(b[5]-a[3])<1e-6 or abs(b[2]-a[4])<1e-6) and b[3]<a[5]+1e-6 and b[5]>a[3]-1e-6: touch+=1
print("abstract check: %d signal pins, %d without a landable pad%s; %d overlapping and %d abutting pin-shape pairs" % (n, len(bad), (": " + " ".join(bad[:5]) + " ...") if bad else "", ov, touch))
sys.exit(1 if (bad or ov) else 0)
PYEOF
[ ${PIPESTATUS[0]} -eq 0 ] || { say "ABSTRACT REFUSED: sliver pins remain (set 'export ABSTRACT_GROW_PINS = *' in the block config)"; exit 1; }
say "exported: $(ls -la $R/${DN}_coarse.lef | awk '{print $5}') bytes coarse LEF, models $(ls $R/${DN}_??.lib 2>/dev/null | wc -l)/3"
