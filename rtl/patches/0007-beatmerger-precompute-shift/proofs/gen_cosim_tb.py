#!/usr/bin/env python3
"""Co-simulation testbench for patch 0007: the ORIGINAL BeatMerger (module BeatMerger) and the
PATCHED one (module BeatMerger_p) on the SAME clock with identical, fully random inputs (requests,
16-byte beats, output backpressure). The patch changes no cycle behaviour, so every output must
match on every cycle: the handshakes always, the output bits whenever io_out_valid.
Usage: gen_cosim_tb.py <original BeatMerger.sv> <out .v>"""
import re, sys
src = open(sys.argv[1]).read()
hdr = src[src.index('module BeatMerger('):src.index('\n);', src.index('module BeatMerger('))]
ports = []
for line in hdr.splitlines():
    m = re.match(r'\s*(input|output)\s+(\[(\d+):0\])?\s*(\w+)', line.split('//')[0])
    if m: ports.append((m.group(1), int(m.group(3)) + 1 if m.group(3) else 1, m.group(4)))
ins = [p for p in ports if p[0] == 'input' and p[2] not in ('clock', 'reset')]
outs = [p for p in ports if p[0] == 'output']
bits = [p for p in outs if p[2].startswith('io_out_bits_')]
hand = [p for p in outs if p not in bits]
L = ['`timescale 1ns/1ps', 'module cosim;', '  reg clock = 0, reset = 1;']
L += [f'  reg [{n-1}:0] {nm};' for d, n, nm in ins]
L += [f'  wire [{n-1}:0] o_{nm}, p_{nm};' for d, n, nm in outs]
conn = lambda pre: ', '.join(['.clock(clock)', '.reset(reset)'] + [f'.{nm}({nm})' for d, n, nm in ins] + [f'.{nm}({pre}{nm})' for d, n, nm in outs])
L += [f'  BeatMerger o ({conn("o_")});', f'  BeatMerger_p p ({conn("p_")});']
L += ['  integer seed, seed0, steps, step, errors = 0, reqs = 0, beats = 0, rows = 0;',
      '  task drive; begin']
for d, n, nm in ins:
    if nm == 'io_req_valid':   L.append(f'    {nm} = ({{$random(seed)}} % 8) == 0;')
    elif nm == 'io_in_valid':  L.append(f'    {nm} = ({{$random(seed)}} % 4) != 0;')
    elif nm == 'io_out_ready': L.append(f'    {nm} = ({{$random(seed)}} % 4) != 0;')
    elif nm in ('io_req_bits_lg_len_req', 'io_req_bits_shift', 'io_req_bits_bytes_to_read'): continue
    else: L.append(f'    {nm} = {{' + ', '.join(['$random(seed)'] * ((n + 31) // 32)) + '};')
# a LEGAL request (as StreamReader issues them): length 16..128 bytes, shift below the length,
# 1 <= bytes_to_read <= length - shift. Fully random fields deadlock the original (a shift past
# the length leaves no useful bytes, so it waits for data that never comes).
L += ['    io_req_bits_lg_len_req = 4 + ({$random(seed)} % 4);',
      '    io_req_bits_shift = {$random(seed)} % ((1 << io_req_bits_lg_len_req) > 64 ? 64 : (1 << io_req_bits_lg_len_req));',
      '    io_req_bits_bytes_to_read = 1 + {$random(seed)} % ((((1 << io_req_bits_lg_len_req) - io_req_bits_shift) > 127) ? 127 : ((1 << io_req_bits_lg_len_req) - io_req_bits_shift));']
L += ['  end endtask', '  task compare; begin']
L.append('    if (' + ' || '.join(f'o_{nm} !== p_{nm}' for d, n, nm in hand) + ') begin')
L.append('      errors = errors + 1; if (errors < 10) $display("step %0d: handshake mismatch", step); end')
L.append("    if (o_io_out_valid === 1'b1 && (" + ' || '.join(f'o_{nm} !== p_{nm}' for d, n, nm in bits) + ')) begin')
L.append('      errors = errors + 1; if (errors < 10) $display("step %0d: output bits differ", step); end')
L += ["    if (io_req_valid && o_io_req_ready === 1'b1) reqs = reqs + 1;",
      "    if (io_in_valid && o_io_in_ready === 1'b1) beats = beats + 1;",
      "    if (io_out_ready && o_io_out_valid === 1'b1) rows = rows + 1;",
      '  end endtask',
      '  initial begin',
      '    if (!$value$plusargs("seed=%d", seed)) seed = 1; seed0 = seed;',
      '    if (!$value$plusargs("steps=%d", steps)) steps = 100000;',
      '    drive; repeat (4) begin #5 clock = 1; #5 clock = 0; end reset = 0;',
      '    for (step = 0; step < steps; step = step + 1) begin',
      '      drive; #4 compare; #1 clock = 1; #5 clock = 0;',
      '    end',
      '    $display("COSIM seed %0d: %0d cycles, %0d requests, %0d beats, %0d rows out, %0d errors", seed0, steps, reqs, beats, rows, errors);',
      '    $finish;', '  end', 'endmodule']
open(sys.argv[2], 'w').write('\n'.join(L) + '\n')
print(f'{len(ins)} inputs, {len(outs)} outputs wired')
