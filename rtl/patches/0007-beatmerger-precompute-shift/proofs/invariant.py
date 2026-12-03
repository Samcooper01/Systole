#!/usr/bin/env python3
"""Make a checker copy of the patched BeatMerger with one extra output, `inv`: the precomputed
shift registers equal the ORIGINAL expressions on the current registers. Yosys then proves by
induction that inv holds at every step after the first clock edge (sat -tempinduct -seq 1).
Usage: invariant.py <patched BeatMerger.sv> <out .v>"""
import re, sys
t = open(sys.argv[1]).read()
t = re.sub(r'^module BeatMerger\(', 'module BeatMergerInv(\n  output inv,', t, count=1, flags=re.M)
t = t.replace('endmodule', "  assign inv = bm_rshift_r == ({3'h0, req_bits_shift} - (bytesRead - bytesReadAfterShift)) && bm_lshift_r == usefulBytesRead;\nendmodule", 1)
open(sys.argv[2], 'w').write(t)
