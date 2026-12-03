#!/usr/bin/env python3
"""Prove, for each value patch 0006 registers per slot:
   select ? <slot-1 copy> : <slot-0 copy>  ==  <original expression>   for ALL inputs.
Built from the real files: the original LoopConv's cone and the patched file's per-slot copies
(before the register). Usage: comb_equiv.py <original LoopConv.sv> <patched LoopConv.sv> <out dir>"""
import re, sys, os
orig, new, out = sys.argv[1:4]
def code(p): return '\n'.join(l.split('//')[0] for l in open(p).read().splitlines())
o, n = code(orig), code(new)
def wires_of(c): return {m.group(2): (m.group(1) or '', m.group(3)) for m in re.finditer(r'^\s*wire\s+(\[[^\]]+\])?\s*(\w+)\s*=\s*(.*?);\s*$', c, re.M)}
wo, wn = wires_of(o), wires_of(n)
decl = {}
for m in re.finditer(r'^\s*(?:input|output|wire|reg)\s+(?:\[(\d+):(\d+)\])?\s*(\w+)', o, re.M):
    decl.setdefault(m.group(3), (int(m.group(1)) - int(m.group(2)) + 1) if m.group(1) else 1)
IDENT = re.compile(r"(?<![\w'])([A-Za-z_]\w*)")
def ids(e): return IDENT.findall(re.sub(r"\d+'[hdbo][0-9a-fA-F_xXzZ]+", ' ', e))
os.makedirs(out, exist_ok=True)
for unit, sel in (('ld_input', 'loop_requesting_ld_input_id'), ('ex', 'loop_requesting_ex_id')):
    for rc in ('irows', 'icols'):
        tgt = f'{unit}_io_req_bits_derived_params_{rc}_without_dilation'
        body, leaves = [], set()
        for pool, root in ((wo, tgt), (wn, f'hr_s0_{tgt}'), (wn, f'hr_s1_{tgt}')):
            need, st = [], [root]
            while st:
                x = st.pop()
                if x in pool and x not in need and x != sel: need.append(x); st += ids(pool[x][1])
                elif x not in pool: leaves.add(x)
            order = [x for x in pool if x in need]
            for x in order:
                name = x if pool is wn else f'o_{x}'
                e = pool[x][1] if pool is wn else IDENT.sub(lambda m: 'o_' + m.group(1) if m.group(1) in wo and m.group(1) != sel else m.group(1), pool[x][1])
                line = f'  wire {pool[x][0]} {name} = {e};'
                if line not in body: body.append(line)
        leaves.discard(sel)
        # Case split on the select, held CONSTANT in each file: Yosys then folds the original's slot
        # muxes and both sides become structurally identical, which SAT proves instantly. (With the
        # select free, SAT must show mul(mux) == mux(mul), the classic hard multiplier case.)
        for v in (0, 1):
            L = ['module chk(' + ', '.join([f'input [{decl[x]-1}:0] {x}' for x in sorted(leaves)] + ['output ok']) + ');']
            L += [f"  wire {sel} = 1'b{v};"] + body + [f'  assign ok = ({sel} ? hr_s1_{tgt} : hr_s0_{tgt}) == o_{tgt};', 'endmodule']
            open(os.path.join(out, f'{tgt}_sel{v}.v'), 'w').write('\n'.join(L) + '\n')
