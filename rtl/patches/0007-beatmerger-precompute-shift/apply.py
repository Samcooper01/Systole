#!/usr/bin/env python3
"""Patch 0007: precompute BeatMerger's buffer shift amounts one cycle early.

Why: BeatMerger (Gemmini DMA) merges 16-byte beats into a 2048-bit buffer. Every accepted beat is
barrel-shifted into place by amounts computed in the same cycle from three registers
(req_bits_shift, bytesRead, req_bits_bytes_to_read): subtracts, a compare and a clamp feeding the
shifter's select lines. All 1144 failing endpoints (893.4 MHz typical) were buffer bits.

What: when no request is accepted this cycle, the right shift, the left shift and the write
condition depend only on those three registers. A new register pair holds that arithmetic applied
to their NEXT values, loaded every clock edge, so it always equals the arithmetic on their CURRENT
values (from the first clock edge on, long before reset is released). The same-cycle-request case
(right shift = io_req_bits_shift, left shift = 0) is unchanged. Cycle behaviour is identical.

The next values depend on whether a request is accepted this cycle, a decision that itself comes
from bytesSent. So the arithmetic is computed for BOTH outcomes in parallel (each copy is the
original next-value logic with the accept signal fixed to 1 or 0) and the accept signal only picks
between two finished results.

Usage: apply.py <rtl root>
"""
import re, sys, os
TAG = '// patch 0007 (shift precompute)'
p = os.path.join(sys.argv[1], 'soc/gemmini/dma/BeatMerger.sv'); t = open(p).read()
if TAG in t: sys.exit('apply.py: already applied')
code = '\n'.join(l.split('//')[0].rstrip() for l in t.splitlines())   # checks ignore CIRCT's trailing comments
def need(s, n=1):
    if code.count(s) != n: sys.exit(f'apply.py: expected {n} x {s!r}, found {code.count(s)}')
# the exact current forms this patch mirrors
need("wire [8:0]     _rshift_T = {3'h0, _current_lg_len_req_T ? io_req_bits_shift : req_bits_shift} - (_current_lg_len_req_T ? 9'h0 : bytesRead - bytesReadAfterShift);")
need("wire [8:0]     bytesReadAfterShift = bytesRead > _GEN ? bytesRead - _GEN : 9'h0;")
need("wire [8:0]     usefulBytesRead = bytesReadAfterShift < _GEN_0 ? bytesReadAfterShift : _GEN_0;")
need("wire [8:0]     _GEN = {3'h0, req_bits_shift};")
need("wire [8:0]     _GEN_0 = {2'h0, req_bits_bytes_to_read};")
need("wire [8:0]     _GEN_2 = {1'h0, 8'h1 << req_bits_lg_len_req};")
need("wire           io_in_ready_0 = _current_lg_len_req_T | req_valid & bytesRead != _GEN_2;")
need("wire [7:0]     current_len_req = 8'h1 << (_current_lg_len_req_T ? io_req_bits_lg_len_req : req_bits_lg_len_req);")
need("wire [9:0]     _bytesRead_T_2 = {1'h0, _current_lg_len_req_T ? 9'h0 : bytesRead} + 10'h10;")
need("wire           _GEN_18 = io_in_ready_0 & io_in_valid;")
need("wire [8318:0]  _GEN_15 = {8307'h0, _current_lg_len_req_T ? 9'h0 : usefulBytesRead, 3'h0};")
need("wire [127:0]   _GEN_19 = {116'h0, _rshift_T, 3'h0};")
need("    if (_GEN_18 & _rshift_T < 9'h11)")
need("      req_bits_shift <= io_req_bits_shift;")
need("      req_bits_bytes_to_read <= io_req_bits_bytes_to_read;")
need("      bytesRead <= _bytesRead_T_2 > {2'h0, current_len_req} ? {1'h0, current_len_req} : _bytesRead_T_2[8:0];")
need("    else if (_current_lg_len_req_T)\n      bytesRead <= 9'h0;")

def case(f):
    F = "1'h1" if f else "1'h0"; x = f'bm{f}_'
    return (f"  wire       {x}in_ready = {F} | req_valid & bytesRead != _GEN_2;\n"
            f"  wire       {x}beat     = {x}in_ready & io_in_valid;\n"
            f"  wire [7:0] {x}len      = 8'h1 << ({F} ? io_req_bits_lg_len_req : req_bits_lg_len_req);\n"
            f"  wire [9:0] {x}brT2     = {{1'h0, {F} ? 9'h0 : bytesRead}} + 10'h10;\n"
            f"  wire [8:0] {x}br_next  = {x}beat ? ({x}brT2 > {{2'h0, {x}len}} ? {{1'h0, {x}len}} : {x}brT2[8:0]) : {F} ? 9'h0 : bytesRead;\n"
            f"  wire [5:0] {x}rs_next  = {F} ? io_req_bits_shift : req_bits_shift;\n"
            f"  wire [6:0] {x}btr_next = {F} ? io_req_bits_bytes_to_read : req_bits_bytes_to_read;\n"
            f"  wire [8:0] {x}gen      = {{3'h0, {x}rs_next}};\n"
            f"  wire [8:0] {x}bras     = {x}br_next > {x}gen ? {x}br_next - {x}gen : 9'h0;\n"
            f"  wire [8:0] {x}gen0     = {{2'h0, {x}btr_next}};\n"
            f"  wire [8:0] {x}useful   = {x}bras < {x}gen0 ? {x}bras : {x}gen0;\n"
            f"  wire [8:0] {x}rshift   = {{3'h0, {x}rs_next}} - ({x}br_next - {x}bras);\n")
block = (f"  // ---- {TAG}: the no-request shift amounts of the NEXT register values, for both\n"
         f"  // outcomes of this cycle's request accept (each copy = the original logic with it fixed) ----\n"
         + case(1) + case(0) +
         "  reg  [8:0] bm_rshift_r;   // == the no-request _rshift_T of the current registers\n"
         "  reg  [8:0] bm_lshift_r;   // == usefulBytesRead of the current registers\n"
         "  always @(posedge clock) begin\n"
         "    bm_rshift_r <= _current_lg_len_req_T ? bm1_rshift : bm0_rshift;\n"
         "    bm_lshift_r <= _current_lg_len_req_T ? bm1_useful : bm0_useful;\n"
         "  end\n"
         "  wire [8:0] bm_rshift = _current_lg_len_req_T ? {3'h0, io_req_bits_shift} : bm_rshift_r;\n"
         f"  // ---- end {TAG} ----\n")
t = t.replace("wire [8318:0]  _GEN_15 = {8307'h0, _current_lg_len_req_T ? 9'h0 : usefulBytesRead, 3'h0};",
              f"wire [8318:0]  _GEN_15 = {{8307'h0, _current_lg_len_req_T ? 9'h0 : bm_lshift_r, 3'h0}};\t{TAG}")
t = t.replace("wire [127:0]   _GEN_19 = {116'h0, _rshift_T, 3'h0};", f"wire [127:0]   _GEN_19 = {{116'h0, bm_rshift, 3'h0}};\t{TAG}")
t = t.replace("    if (_GEN_18 & _rshift_T < 9'h11)", f"    if (_GEN_18 & bm_rshift < 9'h11)\t{TAG}")
m = re.search(r'^\s*always @\(posedge clock\) begin', t, re.M)
t = t[:m.start()] + '\n' + block + t[m.start():]
open(p, 'w').write(t); print('patch 0007 applied to BeatMerger.sv')
