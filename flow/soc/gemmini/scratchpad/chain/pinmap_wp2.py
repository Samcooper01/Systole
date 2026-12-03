#!/usr/bin/env python3
"""Pin map wp2 for the AccumulatorSubsystem fake (2026-10-21, second step of option 1): wp1 plus the
move-in path's scaled output (vsm.io_resp, which feeds the pixel repeater and the SRAM writes) on the
bottom edge, centred between the two SRAM write-pin gaps (die x 223 and 588), and the accumulator
write round trip at the bottom of the left edge. The reader response stays on the top edge with
the reader (it has no SRAM partner). Derived from wp1 (pinmap_writepath_bottom.py, kept as it was):

Why: the pin loop's derivation chose each signal family's edge on its own, so one interface ended
up spread over several edges (the read-out bundle: valid bottom, ready left, fromDMA top, data top,
full_data bottom). And write_dispatch_q issues reads to the macro AND to the SRAM banks with the
target's ready used in the same cycle, so its macro pins must face the SRAMs (the bottom edge).

Moves, by the instance pin each port connects to inside the macro:
  B  the read request/response handshake cluster (hs), acc_scale_unit.io_out* (read-out), the
     acc_scale_unit.io_in_valid and norm_unit_passthru_q.io_enq_bits*: one block over the SRAM row
  L  the accumulator write round trip: vsm_1.io_resp* and acc_mems_0.io_write*
  R  vsm.io_resp* (its control joins its data)
  T  vsm_in_q*.io_enq* (the DMA reader response; its control joins its data)
Positions are exact multiples of PITCH (one Metal 4 track phase, MPL-0005). Unmoved ports keep
their derived position. Any slot collision or unruled port stops the script.
Usage: pinmap_wp2.py <map_in> <AccumulatorSubsystem.v> <bb.v> <map_out>
"""
import re, sys
sys.path.insert(0, '/home/sam/Geetus2.0/Systole/tools')
from rename_lib_pins import port_to_internal

PITCH = 0.096
W = H = 689.2
LO = int(1.0 / PITCH)                     # slot 10 (0.96 um), the lowest slot tools/derive_macro_pins.py uses
HI = int((W - 1.0) / PITCH) - 1

map_in, netlist, bb, map_out = sys.argv[1:5]
ports, m = port_to_internal(netlist)
width, order = {}, []
for d, r, n in re.findall(r'^\s*(input|output)\s*(\[\d+:\d+\])?\s*(\S+?)\s*;', open(bb).read(), re.M):
    width[n] = 1 if not r else abs(int(r.strip('[]').split(':')[0]) - int(r.strip('[]').split(':')[1])) + 1
    order.append(n)
old = {}
for line in open(map_in):
    f = line.split()
    if len(f) >= 2:
        pos = [float(x[4:]) for x in f[2:] if x.startswith('pos=')]
        old[f[0]] = (f[1], 'hs' in f[2:], pos[0] if pos else None)

def inst_pin(p):
    keys = sorted(k.split('@')[0] for pt, ks in m.items() if re.sub(r'\[\d+\]$', '', pt) == p for k in ks)
    return keys[0].split('.', 1) if keys else (None, None)

def natkey(n): return [int(x) if x.isdigit() else x for x in re.split(r'(\d+)', n)]

# classify every port
group = {}   # port -> (edge, group name, rank within edge)
for p in old:
    e0, hs, _ = old[p]
    inst, pin = inst_pin(p)
    if hs:
        g = ('B', 'hs', 0)
    elif inst == 'acc_scale_unit' and pin.startswith('io_out_bits_full_data'):
        g = ('B', 'full_data', 3)
    elif inst == 'acc_scale_unit' and pin.startswith('io_out_bits_data'):
        g = ('B', 'data', 2)
    elif inst == 'acc_scale_unit' and (pin.startswith('io_out') or pin == 'io_in_valid'):
        g = ('B', 'readout_ctl', 1)
    elif inst == 'norm_unit_passthru_q':
        g = ('B', 'readout_ctl', 1)
    elif inst == 'vsm_1' and pin.startswith('io_resp'):
        g = ('L', 'vsm1_resp', 0)
    elif inst == 'acc_mems_0' and pin.startswith('io_write'):
        g = ('L', 'acc_write', 1)
    elif inst == 'vsm' and pin.startswith('io_resp'):
        g = ('B', 'vsm_resp', 0)
    elif inst in ('vsm_in_q', 'vsm_in_q_1') and pin.startswith('io_enq'):
        g = ('T', 'vsmin_keep' if e0 == 'T' else 'vsmin_ctl', 0 if e0 == 'T' else 1)
    else:
        sys.exit('UNRULED port %s (%s.%s, now %s)' % (p, inst, pin, e0))
    group[p] = g

used = {e: {} for e in 'LRTB'}
newpos = {}
def take(e, k0, p):
    for k in range(k0, k0 + width.get(p, 1)):
        if not (LO <= k <= HI): sys.exit('edge %s: port %s runs off the edge (slot %d)' % (e, p, k))
        if k in used[e]: sys.exit('edge %s: slot %d wanted by %s and %s' % (e, k, p, used[e][k]))
        used[e][k] = p
    newpos[p] = k0

# 1. ports that keep their place (unmoved data blocks on R and T)
for p, (e, g, _) in group.items():
    if g == 'vsmin_keep':
        take(e, int(round(old[p][2] / PITCH)), p)

def pack(e, ports_, k):
    for p in ports_:
        while any(kk in used[e] for kk in range(k, k + width.get(p, 1))): k += 1
        take(e, k, p); k += width.get(p, 1)
    return k

def members(e, g): return sorted((p for p in group if group[p][0] == e and group[p][1] == g), key=natkey)

# 2. bottom: the scaled move-in output centred at die x 405 (between the SRAM write gaps), then the
#    write-path block (handshake first) immediately to its right
vw = sum(width.get(p, 1) for p in members('B', 'vsm_resp'))
k = int(round((405.0 - 120.0 - vw * PITCH / 2) / PITCH))
k = pack('B', members('B', 'vsm_resp'), k) + 1
for g in ('hs', 'readout_ctl', 'data', 'full_data'):
    k = pack('B', members('B', g), k) + 1
# 3. left: accumulator write round trip, centred on the edge
k = int(round(2.0 / PITCH))             # bottom of the left edge (die y 882 up), near the channel
for g in ('vsm1_resp', 'acc_write'):
    k = pack('L', members('L', g), k) + 1
# 4. right / top: control right after the kept data block
for e, keep, ctl in (('T', 'vsmin_keep', 'vsmin_ctl'),):
    kept = [newpos[p] + width.get(p, 1) for p in members(e, keep)]
    pack(e, members(e, ctl), (max(kept) + 1) if kept else int(round(W / 2 / PITCH)))

with open(map_out, 'w') as f:
    for p in sorted(old, key=natkey):
        e = group[p][0]
        f.write('%s %s%s pos=%.3f\n' % (p, e, ' hs' if old[p][1] else '', newpos[p] * PITCH))
cnt = {e: len(used[e]) for e in 'LRTB'}
print('pins per edge:', cnt, '(capacity %d)' % (HI - LO + 1))
for e in 'LRTB':
    for g in sorted(set(group[p][1] for p in group if group[p][0] == e)):
        ps_ = [p for p in group if group[p][0] == e and group[p][1] == g]
        lo = min(newpos[p] for p in ps_) * PITCH; hi = max(newpos[p] + width.get(p, 1) - 1 for p in ps_) * PITCH
        print('  %s %-14s %5d pins  %6.1f-%6.1f um%s' % (e, g, sum(width.get(p, 1) for p in ps_), lo, hi,
              ('  (die x %.0f-%.0f)' % (120 + lo, 120 + hi)) if e in 'TB' else ('  (die y %.0f-%.0f)' % (880 + lo, 880 + hi))))
