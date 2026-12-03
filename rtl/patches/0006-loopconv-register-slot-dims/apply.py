#!/usr/bin/env python3
"""Patch 0006 (on top of 0002 and 0005): register LoopConv's "input rows/columns without dilation"
per loop slot instead of recomputing them in the path that loads a sub-unit's request.

Why: after 0005 the limiting LoopConv paths load the derived input_spad_stride into LdInput's and
Execute's request registers: output rows x stride + kernel rows + (dilation - 1) x (kernel rows - 1)
- 1, then the dilation / downsample / transpose flags, then two more multiplies. The first part
reads only the loop slot's DIMENSIONS, and those are frozen long before any sub-unit can read them:
  - a slot's dimensions are written only by configuration commands 0x10-0x13, and only while that
    slot is not configured (LoopConv.sv: _GEN_19 includes ~_GEN, _GEN = that slot's configured flag);
  - the loop-start command 0x0F, which sets `configured`, writes no dimension;
  - a sub-unit requests a slot only while it is configured;
  - the command queue delivers at most one command per (half-rate) cycle.
So a slot's dimensions stop changing at least one half-rate cycle before any sub-unit can read them,
and a per-slot register refreshed every half-rate cycle always holds the current value when read.

The per-slot value is the ORIGINAL expression with the slot select fixed to 0 or 1 (every wire in
its cone copied with that substitution, same declared widths), so select ? slot1 : slot0 equals the
original for every input; proofs/comb_equiv.sh proves that. The one-cycle register rests on the
protocol argument above, which the co-simulation against the original LoopConv exercises.

Usage: apply.py <rtl root>
"""
import re, sys, os
TAG = '// patch 0006 (slot dimensions registered)'
root = sys.argv[1]; path = os.path.join(root, 'soc/gemmini/loop/LoopConv.sv')
text = open(path).read()
if TAG in text: sys.exit('apply.py: already applied')
code = '\n'.join(l.split('//')[0] for l in text.splitlines())
wires = {}; order = []
for m in re.finditer(r'^\s*wire\s+(\[[^\]]+\])?\s*(\w+)\s*=\s*(.*?);\s*$', code, re.M):
    wires[m.group(2)] = (m.group(1) or '', m.group(3)); order.append(m.group(2))
IDENT = re.compile(r"(?<![\w'])([A-Za-z_]\w*)")
def ids(e): return IDENT.findall(re.sub(r"\d+'[hdbo][0-9a-fA-F_xXzZ]+", ' ', e))
TARGETS = [('ld_input', 'loop_requesting_ld_input_id'), ('ex', 'loop_requesting_ex_id')]
decls, loads, regs = [], [], []
for unit, sel in TARGETS:
    for rc in ('irows', 'icols'):
        tgt = f'{unit}_io_req_bits_derived_params_{rc}_without_dilation'
        width, expr = wires[tgt]
        # the target's cone, stopping at the slot select
        cone, st = [], [tgt]
        while st:
            x = st.pop()
            if x in wires and x not in cone and x != sel:
                cone.append(x); st += ids(wires[x][1])
        if any(sel in ids(wires[x][1]) for x in cone) is False:
            sys.exit(f'apply.py: {tgt} does not depend on {sel}')
        cone = [x for x in order if x in cone]
        for slot in (0, 1):
            ren = {x: f'hr_s{slot}_{x}' for x in cone}
            ren[sel] = f"1'h{slot}"
            for x in cone:
                w, e = wires[x]
                e2 = IDENT.sub(lambda m: ren.get(m.group(1), m.group(1)), e)
                d = f'  wire {w} hr_s{slot}_{x} = {e2};'.replace('wire  ', 'wire ')
                if d not in decls: decls.append(d)
            regs.append(f'  reg  {width} hr_slot{slot}_{tgt};'.replace('reg   ', 'reg  '))
            loads.append(f'    hr_slot{slot}_{tgt} <= hr_s{slot}_{tgt};')
        # the target itself now reads the registered per-slot values
        new_def = f'{sel} ? hr_slot1_{tgt} : hr_slot0_{tgt}'
        text, k = re.subn(rf'^(\s*wire\s+{re.escape(width)}\s*{tgt}\s*=\s*)(.*?);(.*)$',
                          lambda m: f'{m.group(1)}{new_def};\t{TAG}', text, count=1, flags=re.M)
        if k != 1: sys.exit(f'apply.py: could not rewrite {tgt}')
block = [f'  // ---- {TAG}: per-slot "rows/columns without dilation", refreshed every half-rate cycle ----'] \
      + regs + decls + ['  always @(posedge clock) if (hr_en) begin\t// half rate'] + loads + ['  end', f'  // ---- end {TAG} ----']
# insert just before the first rewritten wire: everything the copies read is declared above it
if 'hr_en' not in text: sys.exit('apply.py: half-rate enable not found (apply 0002 first)')
first = min(text.index(f'{u}_io_req_bits_derived_params_{rc}_without_dilation =') for u, _ in TARGETS for rc in ('irows', 'icols'))
start = text.rindex('\n', 0, first) + 1
text = text[:start] + '\n'.join(block) + '\n' + text[start:]
open(path, 'w').write(text)
print(f'patch 0006 applied: {len(regs)} per-slot registers, {len(decls)} per-slot wires')
