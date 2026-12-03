#!/usr/bin/env python3
"""Geometric pin-access check for macro pins at the PARENT level, without running the router.
Inputs: the parent's post-floorplan DEF (macros placed, power grid generated, parent pins placed)
and the child macro's abstract LEF. For every io_* pin of every instance of that macro it checks:
  UP   : some via window on the layer ABOVE the pin, sampled along the pin's escape axis into the
         macro, is free of the child's own obstructions, the parent's power-grid shapes and the
         parent's pins on that layer. The window is 0.11um along the axis but 0.30um ACROSS it:
         the router applies width-dependent spacing to the abstract's merged obstruction bands,
         so a landing hemmed in by 0.06um on each side (0.216um free) still yields DRT-0073,
         while +-0.35um cleared it (measured on the C1 clock pin inside C2).
  DOWN : the same on the layer BELOW, reported only (never a pass on its own; see the code).
  APPR : no parent power-grid metal ON the pin itself (a same-layer short); grid metal in the
         outward corridor is only reported, a via from above/below does not need that corridor.
A pin is ACCESSIBLE if UP is clear and nothing sits on the pin. A planar same-layer approach alone is NOT counted
as access: the first version did, and passed 7696/7696 on a floorplan the router then refused.
Calibrated: the narrow-carve C1 abstract flags clock + io_in_b_0[0] (the two pins the router
rejected); the wide-carve abstract passes all; a router-routed C1 floorplan passes all.
Usage: check_pin_access.py <parent.def> <child.lef> [child_master_name]   -> exit 1 if any pin fails"""
import re, sys
deff, lef = sys.argv[1], sys.argv[2]
master = sys.argv[3] if len(sys.argv) > 3 else re.search(r'^\s*MACRO\s+(\S+)', open(lef).read(), re.M).group(1)
LAT, INW, OUT_ = 0.06, 0.16, 1.0
order = ["M1","M2","M3","M4","M5","M6","M7","M8","M9"]
# ---- child LEF: size, pins (layer,bbox), OBS per layer ----
t = open(lef).read()
size = float(re.search(r'^\s*SIZE\s+([\d.]+)\s+BY', t, re.M).group(1))
pins = []
for pm in re.finditer(r'PIN\s+(\S+)(.*?)END\s+\1', t, re.S):
    if pm.group(1) in ('VDD','VSS','VDDPE','VSSE'): continue
    for L, rects in re.findall(r'LAYER (M\d) ;((?:\s*RECT[^;]+;)+)', pm.group(2)):
        rs = [tuple(map(float, r)) for r in re.findall(r'RECT\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)', rects)]
        pins.append((pm.group(1), L, (min(r[0] for r in rs), min(r[1] for r in rs), max(r[2] for r in rs), max(r[3] for r in rs))))
obs = {}
om = re.search(r'\n\s*OBS\n(.*?)\n\s*END\n', t, re.S)
if om:
    for L, rects in re.findall(r'LAYER (M\d) ;((?:\s*RECT[^;]+;)+)', om.group(1)):
        obs.setdefault(L, []).extend(tuple(map(float, r)) for r in re.findall(r'RECT\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)', rects))
# ---- parent DEF: instances of the master, PDN specialnets, parent pins ----
d = open(deff).read(); dbu = float(re.search(r'UNITS DISTANCE MICRONS (\d+)', d).group(1))
insts = [(n, int(x)/dbu, int(y)/dbu) for n, x, y in re.findall(r'-\s+(\S+)\s+' + re.escape(master) + r'\s+\+ (?:PLACED|FIXED) \(\s*(-?\d+)\s+(-?\d+)\s*\)', d)]
pdn = {}
sn = re.search(r'SPECIALNETS(.*?)END SPECIALNETS', d, re.S)
if sn:
    for body in re.findall(r'-\s+\S+(.*?);', sn.group(1), re.S):
        for L, w, x1, y1, x2, y2 in re.findall(r'(M\d)\s+(\d+)\s+(?:\+ SHAPE \w+\s+)?\(\s*(\S+)\s+(\S+)\s*\)\s*\(\s*(\S+)\s+(\S+)\s*\)', body):
            X1, Y1 = float(x1)/dbu, float(y1)/dbu
            X2 = X1 if x2 == '*' else float(x2)/dbu; Y2 = Y1 if y2 == '*' else float(y2)/dbu
            hw = float(w)/dbu/2
            pdn.setdefault(L, []).append((min(X1,X2)-(hw if X1==X2 else 0), min(Y1,Y2)-(hw if Y1==Y2 else 0), max(X1,X2)+(hw if X1==X2 else 0), max(Y1,Y2)+(hw if Y1==Y2 else 0)))
ppins = {}
ps = re.search(r'PINS(.*?)END PINS', d, re.S)
if ps:
    for body in re.findall(r'-\s+\S+(.*?);', ps.group(1), re.S):
        L = re.search(r'\+ LAYER (M\d) \(\s*(-?\d+)\s+(-?\d+)\s*\)\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)', body)
        P = re.search(r'\+ (?:PLACED|FIXED) \(\s*(-?\d+)\s+(-?\d+)\s*\)', body)
        if L and P:
            px, py = int(P.group(1))/dbu, int(P.group(2))/dbu
            ppins.setdefault(L.group(1), []).append((px+int(L.group(2))/dbu, py+int(L.group(3))/dbu, px+int(L.group(4))/dbu, py+int(L.group(5))/dbu))
def ov(a, b): return a[2] > b[0]+1e-6 and a[0] < b[2]-1e-6 and a[3] > b[1]+1e-6 and a[1] < b[3]-1e-6
def first_hit(box, rects): 
    for r in rects:
        if ov(box, r): return r
    return None
VIA = 0.11   # via-sized landing window (cut + enclosure) along the escape axis
VIA_ACROSS = 0.30   # across the axis: via + the wide-neighbour spacing the router demands
STEP = 0.024
def escape(b):  # which macro edge the pin sits on -> inward unit vector and long axis
    x0,y0,x1,y1 = b; e = 0.3
    if y0 < e:      return (0, 1)     # bottom edge: inward is +y
    if size-y1 < e: return (0,-1)     # top
    if x0 < e:      return (1, 0)     # left: inward is +x
    return (-1, 0)                    # right
def candidates(b):  # via centers along the pin's long (escape) axis, from the pin into the macro by INW
    x0,y0,x1,y1 = b; dx,dy = escape(b); cx,cy = (x0+x1)/2,(y0+y1)/2
    L = (y1-y0) if dy else (x1-x0)
    out = []; s = 0.0
    while s <= L + INW:
        if dy: out.append((cx, (y0 if dy>0 else y1) + dy*s))
        else:  out.append(((x0 if dx>0 else x1) + dx*s, cy))
        s += STEP
    return out
def free_window(c, blockers, axis):
    # escape axis along y (bottom/top pins): 0.11 along y, 0.30 across in x; and vice versa
    ax, ac = (VIA_ACROSS, VIA) if axis[1] else (VIA, VIA_ACROSS)   # (extent in x, extent in y)
    box = (c[0]-ax/2, c[1]-ac/2, c[0]+ax/2, c[1]+ac/2)
    return first_hit(box, blockers) is None
def sh(r, ox, oy): return (r[0]+ox, r[1]+oy, r[2]+ox, r[3]+oy)
sliv = []
for pname, L, b in pins:
    x0,y0,x1,y1 = b; dx,dy = escape(b)
    lat = (x1-x0) if dy else (y1-y0)
    if lat < 0.05: sliv.append((pname, L, round(lat,3)))
if sliv:
    print(f"  WARNING: {len(sliv)} sliver pin(s) < 0.05um wide per instance (fragile via landing; access depends on placement luck): " + ", ".join(f"{n}({L},{w}um)" for n,L,w in sliv[:8]))
def near(rects, box, pad):   # rectangles that can touch box (expanded by pad): the only ones worth testing
    X0,Y0,X1,Y1 = box[0]-pad, box[1]-pad, box[2]+pad, box[3]+pad
    return [r for r in rects if r[2] > X0 and r[0] < X1 and r[3] > Y0 and r[1] < Y1]
# Prefilter once per master pin: the child obstructions within reach of that pin's landing region
# (reused for every instance), so the per-window test scans a handful of rectangles, not the
# abstract's thousands. Without this the C3 gate (30,700 pins) ran for tens of minutes.
PAD = INW + VIA_ACROSS
pin_obs = {}
for pname, L, b in pins:
    for A in (order[order.index(L)+1] if order.index(L) < 8 else None, order[order.index(L)-1] if order.index(L) > 0 else None):
        if A: pin_obs[(pname, A)] = near(obs.get(A, []), b, PAD)
bad = []; total = 0
for iname, ox, oy in insts:
    # per-instance prefilter of the parent's grid shapes and pins to the instance's footprint
    ibox = (ox - PAD, oy - PAD, ox + size + PAD, oy + size + PAD)
    ipdn = {A: near(v, ibox, 0) for A, v in pdn.items()}
    ippins = {A: near(v, ibox, 0) for A, v in ppins.items()}
    for pname, L, b in pins:
        total += 1; i = order.index(L); why = {}
        dx,dy = escape(b); cands_l = candidates(b)
        for tag, j in (("UP", i+1), ("DOWN", i-1)):
            if not 0 <= j < 9: why[tag] = "no layer"; continue
            A = order[j]
            # blockers on the adjacent layer: child OBS (local coords), parent PDN + parent pins (absolute)
            okc = 0; reason = None
            for c in cands_l:
                if not free_window(c, pin_obs.get((pname, A), []), (dx,dy)): reason = reason or f"child OBS {A}"; continue
                ca = (c[0]+ox, c[1]+oy)
                if not free_window(ca, ipdn.get(A, []), (dx,dy)): reason = reason or f"parent PDN {A}"; continue
                if not free_window(ca, ippins.get(A, []), (dx,dy)): reason = reason or f"parent pin {A}"; continue
                okc += 1
            why[tag] = f"ok ({okc}/{len(cands_l)} windows)" if okc else (reason or "blocked")
        # same-layer approach: pin itself and a short outward corridor clear of parent PDN on L
        dx,dy = escape(b); x0,y0,x1,y1 = b
        corr = (x0, y0-0.3, x1, y0) if dy>0 else (x0, y1, x1, y1+0.3) if dy<0 else (x0-0.3, y0, x0, y1) if dx>0 else (x1, y0, x1+0.3, y1)
        pin_abs = sh(b, ox, oy); corr_abs = sh(corr, ox, oy)
        on_pin = first_hit(pin_abs, ipdn.get(L, []))                 # grid metal ON the pin: hard block
        in_corr = first_hit(corr_abs, ipdn.get(L, []))               # grid metal in the outward corridor: informational
        why["APPR"] = f"parent PDN {L} ON PIN" if on_pin else (f"ok (PDN {L} in corridor)" if in_corr else "ok")
        # Access = a clear via window on the layer ABOVE and nothing on the pin. The layer below is
        # reported only: the router never used it on this project (a from-below via passed this
        # check on the narrow-carve abstract that the router rejected on clock and io_in_b_0[0]).
        ok = why["UP"].startswith("ok") and not on_pin
        if not ok: bad.append((iname, pname, L, why))
print(f"check_pin_access: {master}: {len(insts)} instances x {len(pins)} pins = {total} checked; {len(bad)} NOT accessible")
for iname, pname, L, why in bad[:40]:
    print(f"  FAIL {iname}/{pname} ({L}): UP={why['UP']} | DOWN={why['DOWN']} | APPR={why['APPR']}")
if len(bad) > 40: print(f"  ... {len(bad)-40} more")
sys.exit(1 if bad else 0)
