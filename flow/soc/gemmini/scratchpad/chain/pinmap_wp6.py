#!/usr/bin/env python3
"""Pin map wp3/wp6 (wp6: acc_write at the bottom of the left edge) for the AccumulatorSubsystem fake (2026-10-21), built from the macro netlist alone so a
repartition that renumbers the boundary nets (patch 0018) needs no old map.

Every port is placed by the instance pin it connects to inside the macro; one interface per edge:
  B  move-in scaled output (vsm.io_resp*) centred at die x 405 between the SRAM write-pin gaps, then
     the write path: read request/response handshake cluster, read-out control, read-out data, full_data
  L  the accumulator write round trip (vsm_1.io_resp*, acc_mems_0.io_write*), from the bottom of the edge
  R  the DMA reader's response (vsm_in_q*.io_enq*), from the bottom of the edge: the reader moves next
     to the writer and the TileLink crossbar (wp2's reader at the top crossed the macro to reach them)
  T  nothing
Positions are exact multiples of PITCH (one Metal 4 track phase). Any unruled port or slot collision stops.
Usage: pinmap_wp3.py <AccumulatorSubsystem.v> <AccumulatorSubsystem_bb.v> <map_out>
"""
import re, sys, fnmatch
sys.path.insert(0, '/home/sam/Geetus2.0/Systole/tools')
from rename_lib_pins import port_to_internal

PITCH = float(__import__("os").environ.get("SYSTOLE_PIN_PITCH", "0.096"))   # 2026-10-23: settable, for the pin spread (0.144 = three tracks)
W = H = 689.2
MACRO_X = 120.0                           # macro origin on the die (macro_place.tcl), R0
# 2026-10-23 (pin spread): a pitch per edge, SYSTOLE_PIN_PITCH_<L|R|B|T> (default PITCH); slots are counted per edge
PITCH_E = {e: float(__import__("os").environ.get("SYSTOLE_PIN_PITCH_" + e, PITCH)) for e in 'LRTB'}
LO_E = {e: int(1.0 / PITCH_E[e]) for e in 'LRTB'}
HI_E = {e: int((W - 1.0) / PITCH_E[e]) - 1 for e in 'LRTB'}
LO, HI = LO_E['L'], HI_E['L']
HS = ['acc_mems_0.io_read_req_*', 'acc_mems_0.io_read_resp_*', 'norm_unit_passthru_q.io_enq_valid', 'norm_unit_passthru_q.io_enq_ready',
      'norm_unit_passthru_q.io_deq_valid', 'norm_unit_passthru_q.io_deq_ready', 'acc_scale_unit.io_in_ready']   # tools/gen_accsub_io_constraints.py

netlist, bb, map_out = sys.argv[1:4]
ports, m = port_to_internal(netlist)
width, order = {}, []
for d, r, n in re.findall(r'^\s*(input|output)\s*(\[\d+:\d+\])?\s*(\S+?)\s*;', open(bb).read(), re.M):
    if n in ('clock', 'reset'): continue
    width[n] = 1 if not r else abs(int(r.strip('[]').split(':')[0]) - int(r.strip('[]').split(':')[1])) + 1
    order.append(n)

def keys_of(p): return sorted(k.split('@')[0] for pt, ks in m.items() if re.sub(r'\[\d+\]$', '', pt) == p for k in ks)
def natkey(n): return [int(x) if x.isdigit() else x for x in re.split(r'(\d+)', n)]

group, hsflag = {}, {}
for p in order:
    ks = keys_of(p)
    if not ks: sys.exit('port %s connects to nothing inside the macro' % p)
    inst, pin = ks[0].split('.', 1)
    hsflag[p] = any(fnmatch.fnmatchcase(k, q) for k in ks for q in HS)
    if hsflag[p]:                                                              g = ('B', 'hs')
    elif inst == 'acc_scale_unit' and pin.startswith('io_out_bits_full_data'): g = ('B', 'full_data')
    elif inst == 'acc_scale_unit' and pin.startswith('io_out_bits_data'):      g = ('B', 'data')
    elif inst == 'acc_scale_unit' and (pin.startswith('io_out') or pin == 'io_in_valid'): g = ('B', 'readout_ctl')
    elif inst == 'norm_unit_passthru_q':                                       g = ('B', 'readout_ctl')
    elif inst == 'vsm' and pin.startswith('io_resp'):                          g = ('B', 'vsm_resp')
    elif inst == 'vsm_1' and pin.startswith('io_resp'):                        g = ('L', 'vsm1_resp')
    elif inst == 'acc_mems_0' and pin.startswith('io_write'):                  g = ('L', 'acc_write')
    elif inst in ('vsm_in_q', 'vsm_in_q_1') and pin.startswith('io_enq'):
        g = ('R', 'vsmin_data' if 'bits_in' in pin else 'vsmin_ctl')
    else: sys.exit('UNRULED port %s (%s.%s)' % (p, inst, pin))
    group[p] = g

used = {e: {} for e in 'LRTB'}; newpos = {}
def take(e, k0, p):
    for k in range(k0, k0 + width[p]):
        if not (LO_E[e] <= k <= HI_E[e]): sys.exit('edge %s: port %s runs off the edge (slot %d)' % (e, p, k))
        if k in used[e]: sys.exit('edge %s: slot %d wanted by %s and %s' % (e, k, p, used[e][k]))
        used[e][k] = p
    newpos[p] = k0
def members(e, g): return sorted((p for p in group if group[p] == (e, g)), key=natkey)
def pack(e, ps_, k):
    for p in ps_:
        take(e, k, p); k += width[p]
    return k

vw = sum(width[p] for p in members('B', 'vsm_resp'))
k = int(round((405.0 - MACRO_X - vw * PITCH_E['B'] / 2) / PITCH_E['B']))
for g in ('vsm_resp', 'hs', 'readout_ctl', 'data', 'full_data'):
    k = pack('B', members('B', g), k) + 1
k = int(round(2.0 / PITCH_E['L']))
for g in ('acc_write', 'vsm1_resp'):            
    k = pack('L', members('L', g), k) + 1
k = int(round(2.0 / PITCH_E['R']))
for g in ('vsmin_data', 'vsmin_ctl'):
    k = pack('R', members('R', g), k) + 1

with open(map_out, 'w') as f:
    for p in sorted(order, key=natkey):
        f.write('%s %s%s pos=%.3f\n' % (p, group[p][0], ' hs' if hsflag[p] else '', newpos[p] * PITCH_E[group[p][0]]))
print('pins per edge:', {e: len(used[e]) for e in 'LRTB'}, '(capacity per edge %s)' % {e: HI_E[e] - LO_E[e] + 1 for e in 'LRTB'})
for e in 'LRTB':
    for g in sorted(set(gg for ee, gg in group.values() if ee == e)):
        ps_ = members(e, g)
        lo = min(newpos[p] for p in ps_) * PITCH_E[e]; hi = max(newpos[p] + width[p] - 1 for p in ps_) * PITCH_E[e]
        die = ('die x %.0f-%.0f' % (MACRO_X + lo, MACRO_X + hi)) if e in 'TB' else ('die y %.0f-%.0f' % (880 + lo, 880 + hi))
        print('  %s %-12s %5d pins  %6.1f-%6.1f um  (%s)' % (e, g, sum(width[p] for p in ps_), lo, hi, die))
