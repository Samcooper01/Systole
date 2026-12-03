#!/usr/bin/env python3
"""Extract the combinational cone behind Rocket's id_ctrl_legal and id_ctrl_alu_fn from the
ORIGINAL (unpatched) Rocket.sv, and emit a module whose single output `ok` is 1 exactly when no
legal instruction other than the six trapped bit-count instructions can reach the ALU's removed
unary default branch.

Why extract rather than write the property from the RISC-V tables: this checks what THIS core
actually decodes, including anything the generator added, not what the specification says it
should decode.

Usage: extract_decoder_cone.py <original Rocket.sv> <output .v>
"""
import re, sys
src = re.sub(r'//[^\n]*', '', open(sys.argv[1]).read())
defs, widths = {}, {}
for m in re.finditer(r'\bwire\s*(\[[^\]]+\])?\s*([A-Za-z_]\w*)\s*=\s*(.*?);', src, re.S):
    w, n, e = m.groups(); defs[n] = e; widths[n] = w or ''
for m in re.finditer(r'\bwire\s*(\[[^\]]+\])?\s*([A-Za-z_]\w*)\s*;', src):
    w, n = m.groups(); widths.setdefault(n, w or '')
KW = {'wire','reg','input','output','assign','begin','end','if','else','module','endmodule'}
ids = lambda e: {x for x in re.findall(r'\b([A-Za-z_]\w*)\b', re.sub(r"\d+'[hbdo][0-9a-fA-FxXzZ_]+", '', e)) if x not in KW}
need, stack = set(), ['id_ctrl_legal', 'id_ctrl_alu_fn']
while stack:
    n = stack.pop()
    if n in need: continue
    need.add(n)
    if n in defs: stack += [x for x in ids(defs[n]) if x not in need]
order, seen = [], set()
def visit(n):
    if n in seen or n not in defs: return
    seen.add(n); [visit(x) for x in ids(defs[n])]; order.append(n)
visit('id_ctrl_legal'); visit('id_ctrl_alu_fn')
leaves = sorted(x for x in need if x not in defs)
I = '_ibuf_io_inst_0_bits_inst_bits'
out = ['module dec_cone(', ',\n'.join([f'  input {widths.get(l,"")} {l}' for l in leaves] + ['  output ok']), ');']
out += [f'  wire {widths[n]} {n} = {defs[n]};' for n in order]
out.append(f"""
  wire bitcount = {I}[31:25] == 7'b0110000 & {I}[24:22] == 3'b000 & {I}[21:20] != 2'b11
                & {I}[14:12] == 3'b001 & {I}[6:4] == 3'b001 & {I}[2:0] == 3'b011;
  function automatic matches(input [31:0] x, input [11:0] f12, input [2:0] f3, input [6:0] op);
    matches = x[31:20] == f12 && x[14:12] == f3 && x[6:0] == op;
  endfunction
  wire handled = matches({I},12'h604,3'b001,7'b0010011) || matches({I},12'h605,3'b001,7'b0010011)
              || matches({I},12'h080,3'b100,7'b0111011) || matches({I},12'h6B8,3'b101,7'b0010011)
              || matches({I},12'h287,3'b101,7'b0010011);
  assign ok = !(id_ctrl_legal && !bitcount && id_ctrl_alu_fn == 5'h10) || handled;
endmodule""")
open(sys.argv[2], 'w').write('\n'.join(out))
print(f'decoder cone: {len(order)} wires, free inputs: {leaves}')
