#!/usr/bin/env python3
# fullchip_two_clock.py (2026-11-15, option A): split the full-chip RTL (Register Transfer Level) into two synchronous
# clock domains, in place on a build tree's gen/ copies (never on rtl/soc or the elaboration).
#   slow (1 GHz / 2): everything in DigitalTop's tile_prci_domain except the Gemmini subtree
#   fast (1 GHz):     Gemmini and everything outside tile_prci_domain
# Divider: SystoleClockDiv2 (rtl/fullchip/src) instance system.tile_clock_div, fed by the tile's existing clock tap.
# Crossings: phase-aligned (see rtl/fullchip/<config>/DESIGN.md): on each ready/valid channel only the signal that
# enters the fast side is ANDed with ph_last (slow-to-fast: valid; fast-to-slow: ready). Every other boundary
# signal is a level or the payload of a gated channel and is wired as is. The tool refuses (exit 1) if a boundary
# valid/ready input of the fast side is not in its gate list, or if any edit does not match exactly once.
# Usage: fullchip_two_clock.py <gen dir>
import re, sys, os
G = sys.argv[1]
PH = 'systole_ph_last'; FAST = 'systole_clock_fast'

def rd(n): return open(os.path.join(G, n)).read()
def wr(n, s): open(os.path.join(G, n), 'w').write(s)
def die(m): print('TWO-CLOCK STOP: ' + m); sys.exit(1)

def ports(text, module):
    # {name: 'input'|'output'} from a module header
    m = re.search(r'^module %s\((.*?)\n\);' % re.escape(module), text, re.S | re.M)
    if not m: die('no header for ' + module)
    d = {}
    for line in m.group(1).split('\n'):
        pm = re.match(r'\s*(input|output)\s+(?:\[[^\]]*\]\s*)?(\w+)', line)
        if pm: d[pm.group(2)] = pm.group(1)
    return d

def instance(text, typ, name):
    # (start, end) span of an instance block "  typ name (" ... "  );"
    m = re.search(r'^  %s %s \(.*?^  \);' % (re.escape(typ), re.escape(name)), text, re.S | re.M)
    if not m: die('no instance %s %s' % (typ, name))
    return m.start(), m.end()

def conn_sub(block, port, fn):
    # rewrite the expression connected to .port in an instance block; must match exactly once
    pat = re.compile(r'(\.%s\s*\()([^()]*?)(\))' % re.escape(port))
    hits = pat.findall(block)
    if len(hits) != 1: die('port %s matched %d times' % (port, len(hits)))
    return pat.sub(lambda m: m.group(1) + fn(m.group(2).strip()) + m.group(3), block)

def gate(e): return '%s & %s' % (e, PH)

def add_ports(text, module, lines):
    # insert new input ports right after the module's "input clock," line (or first input)
    m = re.search(r'^module %s\(\s*//[^\n]*\n' % re.escape(module), text, re.M)
    if not m: die('no module line ' + module)
    ins = ''.join('  input         %s,\n' % p for p in lines)
    return text[:m.end()] + ins + text[m.end():]

# ---- RocketTile: Gemmini on the fast clock, its boundary gated
T = rd('RocketTile.sv')
gp = ports(rd('Gemmini.sv'), 'Gemmini')
GATE_GEMMINI = ['auto_spad_id_out_a_ready', 'auto_spad_id_out_d_valid', 'io_cmd_valid', 'io_resp_ready',
                'io_ptw_0_req_ready', 'io_ptw_0_resp_valid']
for p, d in gp.items():
    if d == 'input' and re.search(r'(_valid|_ready)$', p) and p not in GATE_GEMMINI:
        die('Gemmini handshake input %s is not classified' % p)
unexpected = [p for p in gp if re.match(r'io_(exception|mem_|fpu_)', p)]
if unexpected: die('Gemmini has ports this design did not plan for: ' + ' '.join(unexpected[:5]))
a, b = instance(T, 'Gemmini', 'gemmini'); blk = T[a:b]
blk = conn_sub(blk, 'clock', lambda e: FAST)
for p in GATE_GEMMINI: blk = conn_sub(blk, p, gate)
# (2026-11-16) Gemmini's level outputs (no handshake) cross through one fast-clock register (SystoleXingReg): fp2 timing
# showed busy's unregistered path (LoopMatmul -> busy OR tree -> Rocket -> FPU) failing by 634 ps at the typical corner.
XREG = ['io_busy', 'io_interrupt']
for p in XREG:
    if gp.get(p) != 'output': die('Gemmini has no output ' + p)
    blk = conn_sub(blk, p, lambda e, p=p: (e == '_gemmini_%s' % p or die('unexpected %s connection %s' % (p, e))) and '_gemmini_%s_fast' % p)
T = T[:a] + blk + T[b:]
# placed just before RocketTile's endmodule, after every wire declaration it uses
mt = re.search(r'^module RocketTile\(', T, re.M)
if not mt: die('no RocketTile module')
em = T.find('\nendmodule', mt.end())
if em < 0: die('no RocketTile endmodule')
xr = ''.join('  SystoleXingReg #(.W(1)) gemmini_%s_xing (.clock(%s), .d(_gemmini_%s_fast), .q(_gemmini_%s));\n'
             % (p, FAST, p, p) for p in XREG)
T = T[:em + 1] + xr + T[em + 1:]
# the new wires are declared right after the header, before the Gemmini instance uses them
hm = re.search(r'^module RocketTile\(.*?\n\);[^\n]*\n', T, re.S | re.M)
if not hm: die('no RocketTile header end')
T = T[:hm.end()] + ''.join('  wire _gemmini_%s_fast;\n' % p for p in XREG) + T[hm.end():]
T = add_ports(T, 'RocketTile', [FAST, PH])
wr('RocketTile.sv', T)

# ---- TilePRCIDomain: pass the fast clock and the phase down to the tile
P = rd('TilePRCIDomain.sv')
a, b = instance(P, 'RocketTile', 'element_reset_domain_rockettile'); blk = P[a:b]
blk = blk.replace(' (\t', ' (\t', 1)
blk = re.sub(r'^(  RocketTile element_reset_domain_rockettile \([^\n]*\n)',
             lambda m: m.group(1) + '    .%s (%s),\n    .%s (%s),\n' % (FAST, FAST, PH, PH), blk, count=1, flags=re.M)
P = P[:a] + blk + P[b:]
P = add_ports(P, 'TilePRCIDomain', [FAST, PH])
tp = ports(P, 'TilePRCIDomain')
wr('TilePRCIDomain.sv', P)

# ---- DigitalTop: divider, slow clock into the tile domain, TileLink channels gated
D = rd('DigitalTop.sv')
a, b = instance(D, 'TilePRCIDomain', 'tile_prci_domain'); blk = D[a:b]
m = re.search(r'\.auto_tap_clock_in_clock\s*\(([^()]*?)\)', blk)
if not m: die('no tile clock tap connection')
tap = m.group(1).strip()
blk = conn_sub(blk, 'auto_tap_clock_in_clock', lambda e: '_tile_clock_div_clock_slow')
blk = re.sub(r'^(  TilePRCIDomain tile_prci_domain \([^\n]*\n)',
             lambda m: m.group(1) + '    .%s (%s),\n    .%s (_tile_clock_div_ph_last),\n' % (FAST, tap, PH), blk, count=1, flags=re.M)
D = D[:a] + blk + D[b:]
# boundary classification: every tile-domain output that is a valid or ready must be one of the gated five
GATE_TILE = {'auto_tl_master_clock_xing_out_a_valid', 'auto_tl_master_clock_xing_out_b_ready',
             'auto_tl_master_clock_xing_out_c_valid', 'auto_tl_master_clock_xing_out_d_ready',
             'auto_tl_master_clock_xing_out_e_valid'}
outs = {p for p, d in tp.items() if d == 'output' and re.search(r'(_valid|_ready)$', p)}
if outs != GATE_TILE: die('tile boundary handshake outputs differ from the plan: %s' % sorted(outs ^ GATE_TILE))
for p in sorted(GATE_TILE):
    # the wire is driven by the tile instance's own output connection; gate its one READER outside that instance
    w = '_tile_prci_domain_' + p
    a, b = instance(D, 'TilePRCIDomain', 'tile_prci_domain')
    rest = D[:a] + '\0' + D[b:]
    uses = re.findall(r'\(\s*%s\s*\)' % re.escape(w), rest)
    if len(uses) != 1: die('%s is read %d times in DigitalTop outside the tile instance' % (w, len(uses)))
    rest = re.sub(r'\(\s*%s\s*\)' % re.escape(w), '(%s & _tile_clock_div_ph_last)' % w, rest)
    pre, post = rest.split('\0'); D = pre + D[a:b] + post
# declarations go right after the module header (the gated uses may come before the divider instance in the text)
hm = re.search(r'^module DigitalTop\(.*?\n\);[^\n]*\n', D, re.S | re.M)
if not hm: die('no DigitalTop header end')
D = D[:hm.end()] + '  wire _tile_clock_div_clock_slow;\n  wire _tile_clock_div_ph_last;\n' + D[hm.end():]
div = ('  SystoleClockDiv2 tile_clock_div (\n    .clock_fast (%s),\n    .clock_slow (_tile_clock_div_clock_slow),\n'
       '    .ph_last    (_tile_clock_div_ph_last)\n  );\n' % tap)
a, _ = instance(D, 'TilePRCIDomain', 'tile_prci_domain')
D = D[:a] + div + D[a:]
wr('DigitalTop.sv', D)
print('two-clock transform done: Gemmini gated %d, registered %d, tile gated %d, tile clock tap %s' % (len(GATE_GEMMINI), len(XREG), len(GATE_TILE), tap))
