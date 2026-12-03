#!/usr/bin/env python3
"""For every field patch 0005 split, prove  original expression == recombined expression  for ALL
inputs (Yosys SAT). Checks the width handling: each captured term must be declared at exactly the
width Verilog evaluates it at in the original, or the sum changes.

Builds one combinational module per field from the two real files: the original unit's wires, the
patched unit's captured-term definitions (t_d) and recombination with every captured register t
replaced by its definition t_d. Leaves (registers and inputs of the unit) become module inputs.
Usage: comb_equiv.py <original unit .sv> <patched unit .sv> <out dir>   -> writes <field>.v files
"""
import re, sys, os
orig, new, out = sys.argv[1:4]
def code(p): return '\n'.join(l.split('//')[0] for l in open(p).read().splitlines())
o, n = code(orig), code(new)
decl = {}
for m in re.finditer(r'^\s*(?:input|output|wire|reg)\s+(?:\[(\d+):(\d+)\])?\s*(\w+)', o + '\n' + n, re.M):
    decl.setdefault(m.group(3), (int(m.group(1)) - int(m.group(2)) + 1) if m.group(1) else 1)
wires = {m.group(1): m.group(2) for m in re.finditer(r'^\s*wire\s+(?:\[[^\]]+\])?\s*(\w+)\s*=\s*(.*?);\s*$', o, re.M)}
IDENT = re.compile(r"(?<![\w'])([A-Za-z_]\w*)")
def ids(e): return IDENT.findall(re.sub(r"\d+'[hdbo][0-9a-fA-F_xXzZ]+", ' ', e))
fields = re.findall(r'wire\s+\[\d+:0\]\s+(\w+)_s1_next\s*=', n)
os.makedirs(out, exist_ok=True)
for f in fields:
    e_orig = re.search(rf'\.io_in_bits_{f}\s*\((.*)\),?\s*$', o, re.M).group(1)
    e_new = re.search(rf'wire\s+\[\d+:0\]\s+{f}_s1_next\s*=\s*(.*?);\s*$', n, re.M).group(1)
    terms = dict(re.findall(rf'wire\s+\[\d+:0\]\s+({f}_s0_t\d+)_d\s*=\s*(.*?);\s*$', n, re.M))
    e_new = IDENT.sub(lambda m: m.group(1) + '_d' if m.group(1) in terms else m.group(1), e_new)
    need, stack = [], ids(e_orig) + [i for t in terms.values() for i in ids(t)]
    leaves = set()
    while stack:
        x = stack.pop()
        if x in wires:
            if x not in need: need.append(x); stack += ids(wires[x])
        elif x in decl and x not in terms: leaves.add(x)
    order = [x for x in wires if x in need]          # file order is dependency order
    W = decl['_command_p_io_out_bits_' + f]
    L = [f'module chk(' + ', '.join([f'input [{decl[x]-1}:0] {x}' for x in sorted(leaves)] + ['output ok']) + ');']
    L += [f'  wire [{decl[x]-1}:0] {x} = {wires[x]};' for x in order]
    L += [f'  wire [{decl[t]-1}:0] {t}_d = {e};' for t, e in terms.items()]
    L += [f'  wire [{W-1}:0] o_orig = {e_orig};', f'  wire [{W-1}:0] o_new = {e_new};', '  assign ok = o_orig == o_new;', 'endmodule']
    open(os.path.join(out, f'{os.path.basename(new)[:-3]}_{f}.v'), 'w').write('\n'.join(L) + '\n')
    print(f'{f}: {len(terms)} terms, {len(leaves)} leaves, {len(order)} wires')
