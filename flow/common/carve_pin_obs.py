#!/usr/bin/env python3
"""Carve abstract-LEF obstructions so a parent router can land a VIA on each boundary pin.
Two carves per signal pin (every non-power pin, clock included):
  1. SAME layer: subtract the pin's own bbox (that region IS the pin metal; always safe).
  2. ADJACENT layers (above and below): subtract a via-landing box (pin bbox widened laterally
     0.35um and extended 0.40um inward, the edge strip the block keeps clear of Metal 6) MINUS
     the block's REAL metal on that layer (read from its own routed 6_final.def next to the LEF,
     expanded by 0.05um spacing). So it undoes write_abstract_lef's over-merged bands without
     ever exposing real metal. The lateral margin is large on purpose: the merged band counts as
     a WIDE neighbour, and the router's width-dependent spacing then needs far more clearance
     than the real narrow stubs would (a 0.06um carve passed the geometric check but the router
     still found no access point on the C1 clock pin; +-0.35um cleared it).
Why: write_abstract_lef merges a dense edge row of stubs into bounding bands; C1's Metal 6 band
reached down over its Metal 5 boundary pins although its real Metal 6 straps sit >1.3um away, so
the parent found no via-up and no access point (DRT-0073). Macro pins need VIA access.
Usage: carve_pin_obs.py <abstract.lef>   (rewrites in place, keeps .precarve backup)"""
import re, sys, os, shutil
p = sys.argv[1]; t = open(p).read(); shutil.copy(p, p + ".precarve")
LAT, INW, HALO = 0.35, 0.40, 0.05
order = ["M1","M2","M3","M4","M5","M6","M7","M8","M9"]
size = float(re.search(r'^\s*SIZE\s+([\d.]+)\s+BY', t, re.M).group(1))
# --- real metal from the block's own DEF (specialnets + nets + vias), per layer ---
real = {}
deff = os.path.join(os.path.dirname(p), "6_final.def")
if os.path.exists(deff):
    d = open(deff).read(); dbu = float(re.search(r'UNITS DISTANCE MICRONS (\d+)', d).group(1))
    for sec in ("SPECIALNETS", "NETS"):
        m = re.search(sec + r'(.*?)END ' + sec, d, re.S)
        if not m: continue
        for body in re.findall(r'-\s+\S+(.*?);', m.group(1), re.S):
            cur = None; last = None
            for tok in re.finditer(r'(M\d)(?:\s+(\d+))?|\(\s*(\S+)\s+(\S+)(?:\s+\S+)?\s*\)|(VIA\w*|V\d\w*)', body):
                if tok.group(1):
                    # a wire with no width token has the layer's default width (ASAP7 tech LEF); the 0.20 um
                    # assumed before drew a Metal 5 wire eight times too wide and 0.1 um too long at each end,
                    # which with the halo closed pin n70[13]'s landing window (2026-10-06)
                    DEFW = {"M1":0.018,"M2":0.018,"M3":0.018,"M4":0.024,"M5":0.024,"M6":0.032,"M7":0.032,"M8":0.048,"M9":0.048}
                    cur = tok.group(1); last = None; w = float(tok.group(2))/dbu if tok.group(2) else DEFW.get(cur, 0.048)
                elif tok.group(3) and cur:
                    x = last[0] if tok.group(3) == '*' else float(tok.group(3))/dbu
                    y = last[1] if tok.group(4) == '*' else float(tok.group(4))/dbu
                    if last is not None:
                        hw = w/2
                        real.setdefault(cur, []).append((min(last[0],x)-hw, min(last[1],y)-hw, max(last[0],x)+hw, max(last[1],y)+hw))
                    last = (x, y)
                elif tok.group(5) and cur and last is not None:
                    # via: metal on the two layers the via's name says it joins (VIA67 = M6 and M7). The
                    # earlier rule marked cur and BOTH neighbours, so a VIA67 on a Metal 6 wire counted as
                    # Metal 5 and kept a landing window from being carved (AccumulatorSubsystem pin
                    # _acc_mems_0_io_write_ready, refused by the shell's router 2026-10-06).
                    vm = re.match(r'VIA(\d)(\d)', tok.group(5))
                    layers = ['M'+vm.group(1), 'M'+vm.group(2)] if vm else [cur, order[max(0,order.index(cur)-1)], order[min(8,order.index(cur)+1)]]
                    # the via's metal: ASAP7's signal vias enclose the cut by at most 0.027 um (VIA56 M5
                    # rect is 0.024 x 0.054), so a 0.06 um square covers it; the 0.30 um square used before
                    # reached 0.2 um beyond the real metal and, with the halo, closed the landing window of
                    # pin n70[13] four nanometres from its pad (2026-10-06)
                    for L in layers:
                        real.setdefault(L, []).append((last[0]-0.03, last[1]-0.03, last[0]+0.03, last[1]+0.03))
# spatial index of the real metal: per layer, 1um x-bins, so a landing box only meets the rects that
# can touch it (the unindexed scan took 6 min at C2 and projected to hours at C3's 7681 pins)
BIN = 1.0
real_idx = {}
for L, rs in real.items():
    idx = real_idx.setdefault(L, {})
    for r in rs:
        for k in range(int(r[0] // BIN), int(r[2] // BIN) + 1):
            idx.setdefault(k, []).append(r)
def real_near(L, b):
    idx = real_idx.get(L, {}); seen = set(); out = []
    for k in range(int(b[0] // BIN), int(b[2] // BIN) + 1):
        for r in idx.get(k, []):
            if id(r) not in seen and r[2] > b[0] and r[0] < b[2] and r[3] > b[1] and r[1] < b[3]:
                seen.add(id(r)); out.append(r)
    return out
def hits_real(L, b):
    return bool(real_near(L, b))
# --- pins ---
pins = []
# EVERY signal pin, including `clock`: an io_*-only match once left the clock pin's Metal 6
# landing uncarved, and C2 route died with DRT-0073 on blk_0_0/clock while all 480 io_* passed.
for pm in re.finditer(r'PIN\s+(\S+)(.*?)END\s+\1', t, re.S):
    if pm.group(1) in ("VDD", "VSS"):
        continue
    for L, rects in re.findall(r'LAYER (M\d) ;((?:\s*RECT[^;]+;)+)', pm.group(2)):
        rs = [tuple(map(float, r)) for r in re.findall(r'RECT\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)', rects)]
        pins.append((L, (min(r[0] for r in rs), min(r[1] for r in rs), max(r[2] for r in rs), max(r[3] for r in rs))))
def landing(b):  # widen laterally, extend inward from the nearest macro edge
    x0,y0,x1,y1 = b; e = 0.3
    if y0 < e:          return (x0-LAT, y0, x1+LAT, y1+INW)      # bottom edge
    if size-y1 < e:     return (x0-LAT, y0-INW, x1+LAT, y1)      # top edge
    if x0 < e:          return (x0, y0-LAT, x1+INW, y1+LAT)      # left edge
    return (x0-INW, y0-LAT, x1, y1+LAT)                         # right edge
def sub(r, c):
    x0,y0,x1,y1 = r; cx0,cy0,cx1,cy1 = c
    if cx1 <= x0 or cx0 >= x1 or cy1 <= y0 or cy0 >= y1: return [r]
    out = []
    if y1 > cy1: out.append((x0, cy1, x1, y1))
    if y0 < cy0: out.append((x0, y0, x1, cy0))
    ym0, ym1 = max(y0,cy0), min(y1,cy1)
    if x0 < cx0: out.append((x0, ym0, cx0, ym1))
    if x1 > cx1: out.append((cx1, ym0, x1, ym1))
    return [o for o in out if o[2]-o[0] > 1e-6 and o[3]-o[1] > 1e-6]
# carve list per layer: (box) ; same-layer = pin bbox ; adjacent = landing box if no real metal
carves = {}; skipped = 0; adj = 0
for L, b in pins:
    carves.setdefault(L, []).append(b)
    i = order.index(L)
    for A in [order[j] for j in (i+1, i-1) if 0 <= j < 9]:
        pieces = [landing(b)]
        lb = landing(b)
        for r in real_near(A, (lb[0]-HALO, lb[1]-HALO, lb[2]+HALO, lb[3]+HALO)):   # landing minus (real metal + halo)
            rr = (r[0]-HALO, r[1]-HALO, r[2]+HALO, r[3]+HALO)
            pieces = [q for pc in pieces for q in sub(pc, rr)]
        if pieces: carves.setdefault(A, []).extend(pieces); adj += 1
        else: skipped += 1
om = re.search(r'(\n\s*OBS\n)(.*?)(\n\s*END\n)', t, re.S)
new = []; carved = 0
for Lhdr, rects in re.findall(r'(\s*LAYER (?:M\d) ;)((?:\s*RECT[^;]+;)+)', om.group(2)):
    layer = re.search(r'LAYER (M\d)', Lhdr).group(1)
    rs = [tuple(map(float, r)) for r in re.findall(r'RECT\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)', rects)]
    # index the carve boxes by 1um x-bin so each obstruction rect meets only the carves near it
    cidx = {}
    for c in carves.get(layer, []):
        for k in range(int(c[0] // BIN), int(c[2] // BIN) + 1):
            cidx.setdefault(k, []).append(c)
    out_rs = []
    for r in rs:
        pieces = [r]; seen = set()
        for k in range(int(r[0] // BIN), int(r[2] // BIN) + 1):
            for c in cidx.get(k, []):
                if id(c) in seen or c[2] <= r[0] or c[0] >= r[2] or c[3] <= r[1] or c[1] >= r[3]: continue
                seen.add(id(c))
                pieces = [q for pc in pieces for q in sub(pc, c)]
        carved += (pieces != [r]); out_rs.extend(pieces)
    rs = out_rs
    new.append(Lhdr + "".join(f"\n        RECT {r[0]:.3f} {r[1]:.3f} {r[2]:.3f} {r[3]:.3f} ;" for r in rs))
t = t[:om.start(2)] + "".join(new) + t[om.end(2):]
open(p, "w").write(t)
print(f"carve_pin_obs: {os.path.basename(p)}: {len(pins)} pins; same-layer carves + {adj} adjacent-layer via landings ({skipped} fully covered by real metal); {carved} OBS rects modified; real-metal DEF {'read' if real else 'NOT found'}")
