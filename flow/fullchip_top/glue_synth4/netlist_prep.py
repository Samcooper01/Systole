#!/usr/bin/env python3
# 2026-11-15: two jobs on the flat top's synthesized glue netlist (1_2_yosys.v), streaming, one pass.
# 1. Replace each generic pad cell (GenericDigitalInIOCell / GenericDigitalOutIOCell: ASAP7 has no pads, the chip pins are
#    plain die pins) with an assign, so OpenROAD can load the netlist (ORD-2013: no LEF master for the pad cells).
#    In cell: .pad (chip input) -> .i ; Out cell: .o -> .pad (chip output).
# 2. Macro affinity for the floorplan: for every pair of hard macros, the number of signal nets that join them directly or
#    through at most HOPS glue cells (breadth-first from each macro's pin nets, stopping at other macros).
# 3. (2026-11-15 night) Bind the top memories to their FakeRAM pin names. Chipyard names the memory ports RW0_clk,
#    RW0_en, RW0_wmode, RW0_addr, RW0_wdata, RW0_rdata (+ RW0_wmask); the FakeRAM macros use clk, ce_in, we_in, addr_in,
#    wd_in, rd_out. Without this, OpenROAD silently drops every memory connection (fp1: the 6 memories were unconnected and
#    untimed). FakeRAM writes when ce_in and we_in are both high, so we_in = RW0_wmode is exact. A RW0_wmask connection
#    is a hard error unless MEM_MASK_DROP=1 (a timing-only probe): the real chip serves masked writes by
#    read-modify-write in the RTL, so the generated memories must have no mask port.
# 4. (2026-11-16) Master rename for the two-clock tree: patch 0030 renamed the on-chip scratchpad RAM's generated memory
#    from mem_1_ext to mem_0_0_ext (same shape, 8192 x 64, single port, no mask). The FakeRAM macro serving it is still
#    named mem_1_ext, so the instance's master is mapped back to it.
# Usage: netlist_prep.py <in.v> <out.v> <affinity.tsv> [hops]
import re, sys, collections
src, dst, aff_out = sys.argv[1:4]; HOPS = int(sys.argv[4]) if len(sys.argv) > 4 else 2
MACROS = set('''Rocket FPU DCache Frontend PTW VectorBackend VectorMemUnit LoopConv LoopMatmul AlwaysOutTransposer
ReservationStation DTLB_2 CLINT TLDebugModuleInner TLPLIC DecoupledSerialPhy HW_Scratchpad MeshInt128 cc_banks_0_ext
cc_dir_ext mem_1_ext mem_0_0_ext'''.split())
PADS = {'GenericDigitalInIOCell': ('pad', 'i'), 'GenericDigitalOutIOCell': ('o', 'pad')}
GLOBAL = {'clock', 'reset'}
import os
MEMBIND = {'RW0_clk': 'clk', 'RW0_en': 'ce_in', 'RW0_wmode': 'we_in', 'RW0_addr': 'addr_in', 'RW0_wdata': 'wd_in',
           'RW0_rdata': 'rd_out'}
MEMS = {'cc_banks_0_ext', 'cc_dir_ext', 'mem_1_ext', 'mem_ext', 'mem_0_ext', 'mem_0_0_ext'}
MASTER_RENAME = {'mem_0_0_ext': 'mem_1_ext'}
renamed = 0
MASK_DROP = os.environ.get('MEM_MASK_DROP') == '1'
membound = 0; maskdropped = 0
def bind_mem(buf, name):
    global membound, maskdropped
    out = [buf[0]]; body = buf[1:-1]
    keep = []
    for ln in body:
        pm = pin_re.match(ln)
        if pm and pm.group(1) == 'RW0_wmask':
            if not MASK_DROP: sys.exit('STOP: memory %s has a RW0_wmask connection (set MEM_MASK_DROP=1 for a timing-only probe)' % name)
            maskdropped += 1; continue
        if pm and pm.group(1) not in MEMBIND: sys.exit('STOP: memory %s pin %s has no FakeRAM binding' % (name, pm.group(1)))
        if pm: ln = ln.replace('.' + pm.group(1) + '(', '.' + MEMBIND[pm.group(1)] + '(', 1)
        keep.append(ln.rstrip('\n').rstrip().rstrip(','))
    out += [k + (',' if i < len(keep) - 1 else '') + '\n' for i, k in enumerate(keep)]
    out.append(buf[-1]); membound += 1
    return out
inst_re = re.compile(r'^\s+(\\?\S+)\s+(\\?\S+)\s+\($')
pin_re = re.compile(r'^\s+\.(\w+)\((.*)\),?$')
cell_nets = []            # glue cells: list of net lists
macro_pins = collections.defaultdict(list)   # macro instance name -> nets
net_users = collections.defaultdict(list)    # net -> glue cell indices
net_macros = collections.defaultdict(set)    # net -> macro instance names
pads = 0
widths = {}
wire_re = re.compile(r'^\s*(?:wire|input|output)\s+\[(\d+):(\d+)\]\s+(\\?\S+)\s*;')
def expand(expr):
    # a connection expression -> list of single-bit net names ("name[i]" or "name" for scalars)
    expr = expr.strip()
    if expr.startswith('{') and expr.endswith('}'): items = [x.strip() for x in expr[1:-1].split(',')]
    else: items = [expr]
    out = []
    for it in items:
        if not it or "'" in it: continue
        m = re.match(r'^(\\?\S+?)\s*\[(\d+):(\d+)\]$', it)
        if m:
            a, b = int(m.group(2)), int(m.group(3)); out += ['%s[%d]' % (m.group(1), i) for i in range(min(a, b), max(a, b) + 1)]; continue
        m = re.match(r'^(\\?\S+?)\s*\[(\d+)\]$', it)
        if m: out.append('%s[%s]' % (m.group(1), m.group(2))); continue
        if it in widths:
            a, b = widths[it]; out += ['%s[%d]' % (it, i) for i in range(min(a, b), max(a, b) + 1)]
        else: out.append(it)
    return out
with open(src) as f, open(dst, 'w') as o:
    buf = None; typ = name = None; pins = []
    for line in f:
        if buf is None:
            wm = wire_re.match(line)
            if wm: widths[wm.group(3)] = (int(wm.group(1)), int(wm.group(2)))
            m = inst_re.match(line)
            if m and m.group(1) not in ('module', 'input', 'output', 'wire', 'assign'):
                buf = [line]; typ, name = m.group(1), m.group(2); pins = []
                continue
            o.write(line); continue
        buf.append(line)
        pm = pin_re.match(line)
        if pm: pins.append((pm.group(1), pm.group(2).strip()))
        if line.strip() == ');':
            if typ in PADS:
                a, b = PADS[typ]; d = dict(pins)
                if a in d and b in d and d[a] and d[b]: o.write('  assign %s = %s;\n' % (d[b], d[a]))
                pads += 1
            else:
                if typ in MEMS: buf = bind_mem(buf, name)
                if typ in MASTER_RENAME:
                    buf[0] = buf[0].replace(typ, MASTER_RENAME[typ], 1); typ = MASTER_RENAME[typ]; renamed += 1
                o.write(''.join(buf))
                nets = [n for _, e in pins for n in expand(e) if n not in GLOBAL and 'clock' not in n]
                if typ in MACROS:
                    macro_pins[typ + ':' + name] = nets
                    for n in nets: net_macros[n].add(typ + ':' + name)
                else:
                    i = len(cell_nets); cell_nets.append(nets)
                    for n in nets: net_users[n].append(i)
            buf = None
print('pad cells replaced by assigns: %d; glue cells: %d; macros: %d; memories bound: %d (masks dropped: %d); masters renamed: %d' % (pads, len(cell_nets), len(macro_pins), membound, maskdropped, renamed))
aff = collections.Counter()
for mac, nets in macro_pins.items():
    seen_n = set(nets); seen_c = set(); frontier = set(nets); reached = collections.Counter()
    for n in nets:
        for m2 in net_macros[n]:
            if m2 != mac: reached[m2] += 1
    for _ in range(HOPS):
        nxt = set()
        for n in frontier:
            for c in net_users[n]:
                if c in seen_c: continue
                seen_c.add(c)
                for n2 in cell_nets[c]:
                    if n2 in seen_n: continue
                    seen_n.add(n2); nxt.add(n2)
                    for m2 in net_macros[n2]:
                        if m2 != mac: reached[m2] += 1
        frontier = nxt
    for m2, k in reached.items(): aff[tuple(sorted((mac, m2)))] = max(aff[tuple(sorted((mac, m2)))], k)
with open(aff_out, 'w') as a:
    a.write('macro_a\tmacro_b\tnets_within_%d_hops\n' % HOPS)
    for (x, y), k in aff.most_common(): a.write('%s\t%s\t%d\n' % (x, y, k))
print('affinity pairs: %d -> %s' % (len(aff), aff_out))
