#!/usr/bin/env python3
"""Patch 0004: compute each vector memory instruction's first-beat values when it is enqueued,
instead of inside the address generator's one-cycle loop.

Why: Saturn's AddrGen (one for loads, `las`, one for stores, `sas`) closes a one-cycle loop every
beat: queue pointer -> select the instruction's fields -> this beat's address -> elements in this
beat -> element index -> "instruction done" -> advance the pointer. On an instruction's first beat
(r_head) that loop also contains two multiplies: the start address (base_offset + vstart x stride)
and the element limit (vl x (nf + 1)), plus a third (vstart x (nf + 1)) for the start index. All
three depend ONLY on the instruction's fields, which are written once at enqueue and never change
while the instruction waits. So they are computed at enqueue (next to Saturn's own precomputed
bound_offset, which already multiplies there), stored per queue entry, and handed to AddrGen.

Cycle behaviour is unchanged. The three expressions are copied from AddrGen with io_op_* renamed to
io_enq_bits_*, so each stored value is the same function of the same fields.

Usage: apply.py <rtl root>   (refuses if already applied)
"""
import re, sys, os
ROOT = sys.argv[1]; V = os.path.join(ROOT, 'soc/core/vector')
TAG = '// patch 0004 (first-beat precompute)'
def die(m): sys.exit(f'apply.py: {m}')
def sub(p, r, t, n, what, flags=re.M):
    new, k = re.subn(p, r, t, flags=flags)
    if k != n: die(f'expected {n} match(es) for {what}, found {k}')
    return new

ag = open(os.path.join(V, 'AddrGen.sv')).read()
vm = open(os.path.join(V, 'VectorMemUnit.sv')).read()
if TAG in ag or TAG in vm: die('already applied')

# ---- AddrGen: three new inputs replace the three first-beat sub-expressions
HEAD_EADDR = "io_op_base_offset + _GEN * (_next_eaddr_T_1 ? io_op_stride : {5'h0, {3'h0, _GEN_0 + 4'h1} << io_op_elem_size}) + {6'h0, _eaddr_T_6}"
MAX_EIDX   = "fast_segmented ? _GEN_1 * {9'h0, _GEN_0 + 4'h1} : _GEN_1"
HEAD_EIDX  = "_GEN * {8'h0, {1'h0, ~fast_segmented | io_op_whole_reg ? 3'h0 : io_op_nf} + 4'h1}"
for e, what in ((HEAD_EADDR, 'head address'), (MAX_EIDX, 'element limit'), (HEAD_EIDX, 'head index')):
    if ag.count(e) != 1: die(f'AddrGen {what} expression found {ag.count(e)} times (expected 1)')
ag = ag.replace(HEAD_EADDR, 'io_op_pre_head_eaddr')
ag = ag.replace(f'wire [12:0] max_eidx = {MAX_EIDX};', 'wire [12:0] max_eidx = io_op_pre_max_eidx;')
if 'io_op_pre_max_eidx' not in ag: die('max_eidx declaration not in the expected form')
ag = ag.replace(HEAD_EIDX, 'io_op_pre_head_eidx')
ag = sub(r'^(\s*)input(\s+)io_op_whole_reg,(.*)$',
         rf'\1input\2io_op_whole_reg,\3\n\1input  [11:0] io_op_pre_head_eaddr,\t{TAG}\n\1input  [12:0] io_op_pre_max_eidx,\t{TAG}\n\1input  [11:0] io_op_pre_head_eidx,\t{TAG}',
         ag, 1, 'AddrGen whole_reg port')

# ---- VectorMemUnit: the same three expressions on the enqueue bits
pre = f'''
  // ---- {TAG}: an instruction's first-beat values, computed at enqueue ----
  // Copied from AddrGen's expressions with io_op_* -> io_enq_bits_*; widths as in AddrGen.
  wire [2:0]  vmupre_nf_eff = io_enq_bits_whole_reg ? 3'h0 : io_enq_bits_nf;
  wire [3:0]  vmupre_nf_4 = {{1'h0, vmupre_nf_eff}};
  wire        vmupre_fast_sg = io_enq_bits_mop == 2'h0 & io_enq_bits_segend == vmupre_nf_eff & io_enq_bits_segstart == 3'h0;
  wire [11:0] vmupre_vstart = {{4'h0, io_enq_bits_vstart}};
  wire [5:0]  vmupre_segoff = {{3'h0, io_enq_bits_segstart}} << io_enq_bits_elem_size;
  wire [12:0] vmupre_vl = {{4'h0, io_enq_bits_vl}};
  wire [11:0] vmupre_head_eaddr = io_enq_bits_base_offset + vmupre_vstart * (io_enq_bits_mop == 2'h2 ? io_enq_bits_stride : {{5'h0, {{3'h0, vmupre_nf_4 + 4'h1}} << io_enq_bits_elem_size}}) + {{6'h0, vmupre_segoff}};
  wire [12:0] vmupre_max_eidx = vmupre_fast_sg ? vmupre_vl * {{9'h0, vmupre_nf_4 + 4'h1}} : vmupre_vl;
  wire [11:0] vmupre_head_eidx = vmupre_vstart * {{8'h0, {{1'h0, ~vmupre_fast_sg | io_enq_bits_whole_reg ? 3'h0 : io_enq_bits_nf}} + 4'h1}};
'''
regs = ''
for q in ('liq', 'siq'):
    for i in range(4):
        regs += f'  reg  [11:0] {q}_{i}_pre_head_eaddr;\t{TAG}\n  reg  [12:0] {q}_{i}_pre_max_eidx;\t{TAG}\n  reg  [11:0] {q}_{i}_pre_head_eidx;\t{TAG}\n'
    for f, w in (('head_eaddr', 11), ('max_eidx', 12), ('head_eidx', 11)):
        regs += f'  wire [3:0][{w}:0] vmupre_{q}_{f} = {{' + ', '.join(f'{{{q}_{i}_pre_{f}}}' for i in (3, 2, 1, 0)) + f'}};\t{TAG}\n'
anchor = re.search(r'^\s*wire \[15:0\]\s+_enq_bound_max_T_5 = ', vm, re.M)
if not anchor: die('enq_bound anchor not found')
vm = vm[:anchor.start()] + '\n' + regs + pre + vm[anchor.start():]
for q in ('liq', 'siq'):
    for i in range(4):
        vm = sub(rf'^(\s*){q}_{i}_bound_offset <= enq_bound;(.*)$',
                 rf'\1{q}_{i}_bound_offset <= enq_bound;\2\n\1{q}_{i}_pre_head_eaddr <= vmupre_head_eaddr;\t{TAG}\n\1{q}_{i}_pre_max_eidx <= vmupre_max_eidx;\t{TAG}\n\1{q}_{i}_pre_head_eidx <= vmupre_head_eidx;\t{TAG}',
                 vm, 1, f'{q}_{i} bound write')
# hand the stored values to the two address generators (not the segmenters)
for q, ptr in (('liq', 'liq_las_ptr'), ('siq', 'siq_sas_ptr')):
    vm = sub(rf'^(\s*)\.io_op_whole_reg(\s*)\((_GEN_\d+)\[{ptr}\]\),(.*)$',
             rf'\1.io_op_whole_reg\2(\3[{ptr}]),\4\n\1.io_op_pre_head_eaddr (vmupre_{q}_head_eaddr[{ptr}]),\t{TAG}\n\1.io_op_pre_max_eidx (vmupre_{q}_max_eidx[{ptr}]),\t{TAG}\n\1.io_op_pre_head_eidx (vmupre_{q}_head_eidx[{ptr}]),\t{TAG}',
             vm, 1, f'{ptr} AddrGen instance')
open(os.path.join(V, 'AddrGen.sv'), 'w').write(ag)
open(os.path.join(V, 'VectorMemUnit.sv'), 'w').write(vm)
print('patch 0004 applied: AddrGen.sv, VectorMemUnit.sv')
