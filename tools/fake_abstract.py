#!/usr/bin/env python3
"""A fake abstract of a macro with its pins moved to prescribed edges (2026-10-06, Sam's idea): test a
pin assignment in the parent's placement before spending a macro build on it. The timing model is
unchanged (pin arcs do not depend on pin position), so the existing .lib files serve as they are.

Reads the macro's coarse LEF, assigns every signal pin an edge from the same patterns as
flow/common/accsub_io_constraints.tcl, lays the pins of each edge out evenly in bus order as landable
pads (left/right: Metal 4, 0.164 x 0.072; top/bottom: Metal 5, 0.072 x 0.164), and replaces the
obstruction with one blanket per layer that stops BAND um short of every edge.
Usage: fake_abstract.py <in coarse.lef> <out.lef> [band um] [blackbox.v]
With a blackbox verilog (the partition's AccumulatorSubsystem_bb.v) the pin list comes from its ports
instead of the LEF, so a repartitioned netlist whose boundary names moved still gets a matching
abstract (2026-10-07); the LEF supplies the size and the Metal 8/9 obstruction only.
Edge map lines may carry "pos=<um>" (tools/derive_macro_pins.py, 2026-10-19): the port's first bit sits
at that coordinate along its edge (x on T/B, y on L/R) and the other bits follow at PITCH in bit order;
pins without a position share the remaining slots of their edge. Edge "C" puts the pin at the macro's
centre: the NEUTRAL round of the pin derivation, where the parent is placed with no pin plan at all so
its logic settles where its other partners pull it (placement only; such an abstract cannot be routed)."""
import re, sys, fnmatch
src, dst = sys.argv[1], sys.argv[2]; BAND = float(sys.argv[3]) if len(sys.argv) > 3 else 1.0
BB = sys.argv[4] if len(sys.argv) > 4 else None
EDGES = sys.argv[5] if len(sys.argv) > 5 else None   # tools/gen_accsub_io_constraints.py's "<port> <edge> [hs]" map
t = open(src).read()
W, H = map(float, re.search(r"^\s*SIZE\s+([\d.]+)\s+BY\s+([\d.]+)", t, re.M).groups())
EDGE_PATS = [  # same assignment as accsub_io_constraints.tcl, first match wins
    ('B', ['_vsm_io_resp*', '_reader_io_resp*', '_mvin_scale_pixel_repeater_io_req_ready', '_vsm_in_q_io_enq_ready', '_vsm_in_q_1_io_enq_ready', '_vsm_io_resp_valid']),
    ('T', ['_acc_scale_unit_io_out*', '_write_norm_q_io_deq*', '_acc_mems_0_io_read_req_ready', '_acc_mems_0_io_read_resp_valid', '_acc_scale_unit_io_in_ready', '_acc_scale_unit_io_out_valid', '_norm_unit_passthru_q_io_deq_valid', '_norm_unit_passthru_q_io_enq_ready',
           'norm_unit_passthru_q_io_enq_valid', 'n17', 'n10[[]*']),   # v3: the read request / accept cluster joins the read-out
    ('R', ['_vsm_1_io_resp*', 'n*', '_acc_mems_0_io_write_ready']),
]
HANDSHAKE = ['_acc_mems_0_io_read_req_ready', '_acc_mems_0_io_read_resp_valid', 'norm_unit_passthru_q_io_enq_valid', 'n17', 'n10[[]*',
             '_norm_unit_passthru_q_io_deq_valid', '_norm_unit_passthru_q_io_enq_ready', '_acc_scale_unit_io_in_ready']
EMAP = {}
if EDGES:
    for line in open(EDGES):
        f = line.split()
        if len(f) >= 2:
            pos = [x for x in f[2:] if x.startswith('pos=')]
            EMAP[f[0]] = (f[1], 'hs' in f[2:], float(pos[0][4:]) if pos else None)
def edge_for(n):
    if EMAP: return EMAP.get(re.sub(r'\[\d+\]$', '', n), ('L', False))[0]
    for e, pats in EDGE_PATS:
        if any(fnmatch.fnmatchcase(n, p) for p in pats): return e
    return 'L'
pins = re.findall(r'(^\s*PIN (\S+)\n.*?^\s*END \2\n)', t, re.S | re.M)
per_edge = {'L': [], 'R': [], 'T': [], 'B': [], 'C': []}; power = []
if BB:
    for body, n in pins:
        if n in ('VDD', 'VSS'): power.append(body)
    for d, rng, n in re.findall(r'^\s*(input|output)\s*(\[\d+:\d+\])?\s*(\S+?)\s*;', open(BB).read(), re.M):
        bits = [''] if not rng else ['[%d]' % i for i in range(int(rng.strip('[]').split(':')[1]), int(rng.strip('[]').split(':')[0]) + 1)]
        for b in bits:
            nm = n + b; per_edge[edge_for(nm)].append((nm, '    DIRECTION %s ;\n' % d.upper()))
    print("pins from %s: %d signal pins" % (BB, sum(len(v) for v in per_edge.values())))
else:
    for body, n in pins:
        if n in ('VDD', 'VSS'): power.append(body); continue
        per_edge[edge_for(n)].append((n, body))
def natkey(n):
    if EMAP: hs = 0 if EMAP.get(re.sub(r'\[\d+\]$', '', n), ('L', False))[1] else 1
    else: hs = 0 if any(fnmatch.fnmatchcase(n, p) for p in HANDSHAKE) else 1   # handshake cluster first (left end of the top edge)
    return [hs] + [int(x) if x.isdigit() else x for x in re.split(r'(\d+)', n)]
out_pins = []
PITCH = float(__import__("os").environ.get("SYSTOLE_PIN_PITCH", "0.096"))   # 2026-10-23: settable, for the pin spread (0.144 = three tracks)
def bitidx(n):
    m = re.search(r'\[(\d+)\]$', n); return int(m.group(1)) if m else 0
def emap(n): return EMAP.get(re.sub(r'\[\d+\]$', '', n), ('L', False, None))
# 2026-10-23 (pin spread): a pitch per edge, SYSTOLE_PIN_PITCH_<L|R|B|T> (default PITCH), as chain/pinmap_wp6.py
PITCH_ALL = PITCH
PITCH_E = {e: float(__import__("os").environ.get("SYSTOLE_PIN_PITCH_" + e, PITCH_ALL)) for e in 'LRTB'}
for e, lst in per_edge.items():
    PITCH = PITCH_E.get(e, PITCH_ALL)
    lst.sort(key=lambda x: natkey(x[0]))
    length = H if e in 'LR' else W
    if not lst: continue
    if e == 'C':
        coords = [None] * len(lst); step = 0.0
    elif any(emap(n)[2] is not None for n, _ in lst):
        # exact positions from the derived map; unpositioned pins take free slots nearest the middle
        base_min = {}
        for n, _ in lst:
            b = re.sub(r'\[\d+\]$', '', n); base_min[b] = min(base_min.get(b, bitidx(n)), bitidx(n))
        coords = []; used = set()
        for n, _ in lst:
            p0 = emap(n)[2]
            if p0 is None: coords.append(None); continue
            c = p0 + PITCH * (bitidx(n) - base_min[re.sub(r'\[\d+\]$', '', n)])
            coords.append(c); used.add(round(c / PITCH))
        free = sorted((k for k in range(int(BAND / PITCH) + 1, int((length - BAND) / PITCH)) if k not in used), key=lambda k: abs(k * PITCH - length / 2))
        for i, c in enumerate(coords):
            if c is None: coords[i] = free.pop(0) * PITCH
        if len(used) != sum(1 for n, _ in lst if emap(n)[2] is not None): sys.exit('edge %s: two pins on one slot' % e)
        step = PITCH
    else:
        step = max(PITCH, PITCH * ((length - 2 * BAND) // PITCH) / len(lst))   # even spread, never below the track pitch
        step = PITCH * max(1, int(step / PITCH))
        start = BAND + ((length - 2 * BAND) - step * (len(lst) - 1)) / 2
        start = PITCH * round(start / PITCH)
        coords = [start + i * step for i in range(len(lst))]
    for i, (n, body) in enumerate(lst):
        c = coords[i]
        d = re.search(r'DIRECTION (\S+)', body).group(1)
        if e == 'L':   rect = ('M4', 0.0, c - 0.036, 0.164, c + 0.036)
        elif e == 'R': rect = ('M4', W - 0.164, c - 0.036, W, c + 0.036)
        elif e == 'B': rect = ('M5', c - 0.036, 0.0, c + 0.036, 0.164)
        elif e == 'T': rect = ('M5', c - 0.036, H - 0.164, c + 0.036, H)
        else:          # centre pad on the same track phase as the edge pins (place_macro aligns all Metal 4 pins, MPL-0005)
            cy = PITCH_ALL * round(H / 2 / PITCH_ALL); cx = PITCH_ALL * round(W / 2 / PITCH_ALL)
            rect = ('M4', cx - 0.082, cy - 0.036, cx + 0.082, cy + 0.036)
        out_pins.append("  PIN %s\n    DIRECTION %s ;\n    USE SIGNAL ;\n    PORT\n      LAYER %s ;\n        RECT %.3f %.3f %.3f %.3f ;\n    END\n  END %s\n" % (n, d, rect[0], rect[1], rect[2], rect[3], rect[4], n))
    print("edge %s: %d pins, step %.3f um" % (e, len(lst), step))
# obstruction: one blanket per routing layer, BAND um inside every edge (Metal 8/9 kept from the real abstract)
om = re.search(r'(\n\s*OBS\n)(.*?)(\n\s*END\n)', t, re.S)
keep = re.findall(r'(\s*LAYER (M[89]) ;(?:\s*RECT[^;]+;)+)', om.group(2))
obs = "".join("    LAYER %s ;\n        RECT %.3f %.3f %.3f %.3f ;\n" % (L, BAND, BAND, W - BAND, H - BAND) for L in ['M1','M2','M3','M4','M5','M6','M7'])
obs += "".join(k[0].strip('\n') + "\n" for k in keep)
head = t[:t.index('  PIN ')]
tail = "  OBS\n" + obs + "  END\nEND " + re.search(r'^MACRO (\S+)', t, re.M).group(1) + "\nEND LIBRARY\n"
open(dst, 'w').write(head + "".join(power) + "".join(out_pins) + tail)
print("fake abstract written: %d signal pins, blanket obstruction %.1f um inside the edges" % (len(out_pins), BAND))
