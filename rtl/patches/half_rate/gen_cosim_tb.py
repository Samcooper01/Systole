#!/usr/bin/env python3
"""Generate the co-simulation testbench for a half-rate loop unroller from the unit's own port list.

Usage: gen_cosim_tb.py <original top .sv> <out .v> --top LoopConv|LoopMatmul --kind conv|matmul

The ORIGINAL unit (module <top>) takes one step per clock. The HALF-RATE unit (module <top>_hr)
takes two clocks per step: an off-phase clock whose command and handshake inputs are
random junk that it must ignore, then an on-phase clock with the step's real inputs. Completion
counts for each step are split randomly across the two clocks (exercising the accumulators).

Checked on every step: io_in_ready, io_out_valid, io_busy equal; io_out_bits equal whenever valid.
Checked on every off-phase clock: the half-rate unit offers no handshake (in_ready = out_valid = 0).
"""
import argparse, re, sys
ap = argparse.ArgumentParser(); ap.add_argument('src'); ap.add_argument('out')
ap.add_argument('--top', required=True); ap.add_argument('--kind', required=True, choices=['conv', 'matmul'])
A = ap.parse_args(); TOP = A.top
src = open(A.src).read()
hdr = src[src.index(f'module {TOP}('):src.index('\n);', src.index(f'module {TOP}('))]
ports = []
for line in hdr.splitlines():
    m = re.match(r'\s*(input|output)\s+(\[(\d+):0\])?\s*(\w+)', line.split('//')[0])
    if m: ports.append((m.group(1), int(m.group(3)) + 1 if m.group(3) else 1, m.group(4)))
ins  = [p for p in ports if p[0] == 'input' and p[2] not in ('clock', 'reset')]
outs = [p for p in ports if p[0] == 'output']
bits = [p for p in outs if p[2].startswith('io_out_bits_')]
CONV_REFILL = r'''  reg [6:0] sf [0:5]; reg [63:0] sa [0:5], sb [0:5]; integer ns, si, sj; reg [6:0] tf; reg [63:0] ta, tb;
  task stage(input [6:0] f, input [63:0] a, input [63:0] b);
    begin sf[ns] = f; sa[ns] = a; sb[ns] = b; ns = ns + 1; end
  endtask
  task refill;
    integer ch;  // channel ceiling: most loops small (many distinct loops), a quarter large (partial 128-wide blocks)
    reg [63:0] bs, ird, icd, ich, och, ord, ocd, str, pad, kd, bat, por, poc, poch, kr, kc, kch, orw, ocl, mpp;
    reg [6:0] f;
    begin
      if (({$random(seed)} % 8) == 0) begin
        f = {$random(seed)} % 128; if (f >= 7'h0F && f <= 7'h15) f = 7'h01;
        push(f, {$random(seed), $random(seed)}, {$random(seed), $random(seed)});
      end else begin
        ch = (({$random(seed)} % 4) == 0) ? 300 : 40;
        bs = rnd(1, 2); ird = rnd(3, 10); icd = rnd(3, 10); ich = rnd(1, ch); och = rnd(1, ch);
        ord = rnd(1, 8); ocd = rnd(1, 8); str = rnd(1, 2); pad = rnd(0, 1); kd = rnd(1, 3);
        bat = rnd(1, 2); por = rnd(1, 4); poc = rnd(1, 4); poch = rnd(1, ch);
        kr = rnd(1, 3); kc = rnd(1, 3); kch = rnd(1, ch); orw = rnd(1, 4); ocl = rnd(1, 4); mpp = rnd(1, 4);
        ns = 0;
        stage(7'h10, (och << 48) | (ich << 32) | (ird << 16) | bs,
                    (pad << 56) | (str << 48) | (ocd << 32) | (ord << 16) | ord);
        stage(7'h11, (kd << 48) | (ocd << 32) | (64'd1 << 16) | (64'd1 << 8) | 64'd0,
                    (bat << 48) | (por << 32) | (poc << 16) | poch);
        stage(7'h12, (kr << 48) | (kc << 32) | (kch << 16) | rnd(0, 1),
                    (rnd(0, 1) << 48) | (rnd(0, 1) << 32) | (rnd(0, 1) << 24) | (64'd0 << 16) | icd);
        stage(7'h13, (orw << 48) | 64'd1,
                    (ich << 48) | (och << 32) | (och << 16) | ocl);
        stage(7'h14, rnd(1, 32'h7fff_ffff) << 4, rnd(1, 32'h7fff_ffff) << 4);
        stage(7'h15, rnd(1, 32'h7fff_ffff) << 4, rnd(1, 32'h7fff_ffff) << 4);
        // the hardware accepts the six configuration commands in ANY order (each writes only its own
        // fields); shuffling them puts a dimension write right before the run command sometimes,
        // which is the tight case for the per-slot registers of patch 0006
        for (si = 5; si > 0; si = si - 1) begin
          sj = {$random(seed)} % (si + 1);
          tf = sf[si]; sf[si] = sf[sj]; sf[sj] = tf; ta = sa[si]; sa[si] = sa[sj]; sa[sj] = ta; tb = sb[si]; sb[si] = sb[sj]; sb[sj] = tb;
        end
        for (si = 0; si < 6; si = si + 1) push(sf[si], sa[si], sb[si]);
        push(7'h0F, (rnd(0, 3) << 18) | (rnd(0, 3) << 16) | (mpp << 8) | (rnd(0, 7) << 3) | (rnd(0, 1) << 1) | rnd(0, 1),
                    (rnd(0, 3) << 3) | (rnd(0, 1) << 1) | (({$random(seed)} % 4) != 0));
      end
    end
  endtask
'''
MATMUL_REFILL = r'''  task refill;
    reg [63:0] I, J, K, pI, pJ, pK;
    reg [6:0] f;
    begin
      if (({$random(seed)} % 8) == 0) begin
        f = {$random(seed)} % 128; if ((f >= 7'h08 && f <= 7'h0F) || f == 7'h18 || f == 7'h19) f = 7'h01;
        push(f, {$random(seed), $random(seed)}, {$random(seed), $random(seed)});
      end else begin
        // gemmini_loop_ws: bounds in DIM-sized blocks, padding below one block
        I = rnd(1, 4); J = rnd(1, 4); K = rnd(1, 4);
        pI = (({$random(seed)} % 2) == 0) ? 0 : rnd(0, 127); pJ = (({$random(seed)} % 2) == 0) ? 0 : rnd(0, 127);
        pK = (({$random(seed)} % 2) == 0) ? 0 : rnd(0, 127);
        push(7'h09, (pK << 32) | (pJ << 16) | pI, (K << 32) | (J << 16) | I);
        push(7'h0A, rnd(1, 32'h7fff_ffff) << 4, rnd(1, 32'h7fff_ffff) << 4);
        push(7'h0B, (({$random(seed)} % 4) == 0) ? 64'd0 : (rnd(1, 32'h7fff_ffff) << 4), rnd(1, 32'h7fff_ffff) << 4);
        push(7'h0C, rnd(1, 1024), rnd(1, 1024));
        push(7'h0D, rnd(1, 1024), rnd(1, 1024));
        if (({$random(seed)} % 4) == 0) push(7'h18, {$random(seed), $random(seed)}, {$random(seed), $random(seed)});
        if (({$random(seed)} % 4) == 0) push(7'h19, {$random(seed), $random(seed)}, {$random(seed), $random(seed)});
        push(7'h08, (rnd(0, 3) << 18) | (rnd(0, 3) << 16) | (rnd(0, 7) << 8) | (rnd(0, 1) << 2) | (rnd(0, 1) << 1) | rnd(0, 1),
                    (rnd(0, 1) << 2) | ((({$random(seed)} % 3) == 0) ? 64'b10 : (({$random(seed)} % 2) ? 64'b01 : 64'b00)));  // never A and B both transposed (LoopMatmul.scala:494)
      end
    end
  endtask
'''
L = []
w = L.append
w('`timescale 1ns/1ps')
w('module cosim;')
w('  reg clk_h = 0, clk_o = 0, reset = 1;')
for d, n, name in ins:
    w(f'  reg [{n-1}:0] o_{name}, h_{name};')
for d, n, name in outs:
    w(f'  wire [{n-1}:0] o_{name}, h_{name};')
def inst(mod, pre, clk):
    c = [f'.clock({clk})', '.reset(reset)'] + [f'.{p[2]}({pre}{p[2]})' for p in ports if p[2] not in ('clock', 'reset')]
    return f'  {mod} {pre[0]} (' + ', '.join(c) + ');'
w(inst(TOP, 'o_', 'clk_o'))
w(inst(TOP + '_hr', 'h_', 'clk_h'))
w('''
  integer seed, seed0, steps, step, errors = 0, cmds_out = 0, cmds_in = 0, loops_run = 0;
  integer ld_c, st_c, ex_c, ld_a, st_a, ex_a;
  // ---- command source: legal convolution loops, packed exactly as gemmini.h's gemmini_loop_conv_ws
  // (github.com/ucb-bar/gemmini-rocc-tests, include/gemmini.h), plus occasional pass-through commands.
  // A command is held (stable bits) until the original accepts it, like a real valid/ready producer.
  reg [6:0]  cq_f [0:15];
  reg [63:0] cq_a [0:15], cq_b [0:15];
  integer cq_n = 0, cq_h = 0;
  function [63:0] rnd(input integer lo, input integer hi);
    rnd = lo + ({$random(seed)} % (hi - lo + 1));
  endfunction
  task push(input [6:0] f, input [63:0] a, input [63:0] b);
    begin cq_f[(cq_h + cq_n) % 16] = f; cq_a[(cq_h + cq_n) % 16] = a; cq_b[(cq_h + cq_n) % 16] = b; cq_n = cq_n + 1; end
  endtask
''' + (CONV_REFILL if A.kind == 'conv' else MATMUL_REFILL) + '''  task drive_real;  // the step's real command/handshake inputs, to both models
    begin
      if (cq_n == 0) refill;''')
for d, n, name in ins:
    if name == 'io_in_bits_cmd_inst_funct':
        w(f'      o_{name} = cq_f[cq_h];')
    elif name == 'io_in_bits_cmd_rs1':
        w(f'      o_{name} = cq_a[cq_h];')
    elif name == 'io_in_bits_cmd_rs2':
        w(f'      o_{name} = cq_b[cq_h];')
    elif name == 'io_in_valid':
        w(f'      o_{name} = ({{$random(seed)}} % 3) != 0;')
    elif name == 'io_out_ready':
        w(f'      o_{name} = ({{$random(seed)}} % 10) < 7;')
    elif name.endswith('_completed'):
        continue
    else:
        w(f'      o_{name} = {{$random(seed), $random(seed), $random(seed)}};')
    w(f'      h_{name} = o_{name};')
w('''    end
  endtask
  task drive_junk;  // off-phase: everything except the completion counts is random junk
    begin''')
for d, n, name in ins:
    if not name.endswith('_completed'):
        w(f'      h_{name} = {{$random(seed), $random(seed), $random(seed)}};')
w('''    end
  endtask
  // completions: at most what the ORIGINAL has in flight (its own tallies), so the environment is legal
  task pick_completions;
    begin
      ld_c = (o.ld_utilization == 0) ? 0 : {$random(seed)} % (o.ld_utilization + 1);
      st_c = (o.st_utilization == 0) ? 0 : {$random(seed)} % (o.st_utilization + 1);
      ex_c = (o.ex_utilization == 0) ? 0 : {$random(seed)} % (o.ex_utilization + 1);
      if (({$random(seed)} % 3) != 0) begin ld_c = 0; st_c = 0; ex_c = 0; end   // mostly nothing completes
      ld_a = (ld_c == 0) ? 0 : {$random(seed)} % (ld_c + 1);
      st_a = (st_c == 0) ? 0 : {$random(seed)} % (st_c + 1);
      ex_a = (ex_c == 0) ? 0 : {$random(seed)} % (ex_c + 1);
      o_io_ld_completed = ld_c; o_io_st_completed = st_c; o_io_ex_completed = ex_c;
    end
  endtask
  task compare;
    begin
      if (o_io_in_ready !== h_io_in_ready || o_io_out_valid !== h_io_out_valid || o_io_busy !== h_io_busy) begin
        errors = errors + 1;
        if (errors < 10) $display("step %0d: handshake mismatch in_ready %b/%b out_valid %b/%b busy %b/%b", step,
          o_io_in_ready, h_io_in_ready, o_io_out_valid, h_io_out_valid, o_io_busy, h_io_busy);
      end
      if (o_io_out_valid === 1'b1 && (''' + ' || '.join(f'o_{p[2]} !== h_{p[2]}' for p in bits) + ''')) begin
        errors = errors + 1;
        if (errors < 10) $display("step %0d: command bits differ (funct %h/%h rs1 %h/%h rs2 %h/%h)", step,
          o_io_out_bits_cmd_inst_funct, h_io_out_bits_cmd_inst_funct, o_io_out_bits_cmd_rs1, h_io_out_bits_cmd_rs1,
          o_io_out_bits_cmd_rs2, h_io_out_bits_cmd_rs2);
      end
      if (o_io_out_valid === 1'b1 && o_io_out_ready) cmds_out = cmds_out + 1;
      if (o_io_in_valid && o_io_in_ready === 1'b1) begin cmds_in = cmds_in + 1; cq_h = (cq_h + 1) % 16; cq_n = cq_n - 1; end
      if (o_io_in_valid && o_io_in_ready === 1'b1 && o_io_in_bits_cmd_inst_funct == ''' + ("7'h0F" if A.kind == 'conv' else "7'h08") + ''') loops_run = loops_run + 1;
    end
  endtask
  initial begin
    if (!$value$plusargs("seed=%d", seed)) seed = 1;
    seed0 = seed;
    if (!$value$plusargs("steps=%d", steps)) steps = 20000;
    drive_real; drive_junk;
    o_io_ld_completed = 0; o_io_st_completed = 0; o_io_ex_completed = 0;
    h_io_ld_completed = 0; h_io_st_completed = 0; h_io_ex_completed = 0;
    // reset: 4 original steps (8 half-rate clocks); the phase bit resets to the off phase
    repeat (4) begin #5 clk_o = 1; clk_h = 1; #5 clk_h = 0; #5 clk_h = 1; #5 clk_o = 0; clk_h = 0; end
    reset = 0;
    for (step = 0; step < steps; step = step + 1) begin
      // ---- off-phase clock of the half-rate unit ----
      pick_completions;
      drive_real;             // the original sees the real inputs for the whole step
      drive_junk;             // the half-rate unit sees junk ...
      h_io_ld_completed = ld_a; h_io_st_completed = st_a; h_io_ex_completed = ex_a;  // ... and part of the completions
      #4;
      if (h_io_in_ready !== 1'b0 || h_io_out_valid !== 1'b0) begin
        errors = errors + 1;
        if (errors < 10) $display("step %0d: half-rate unit offered a handshake on its off phase", step);
      end
      #1 clk_h = 1; #5 clk_h = 0;
      // ---- on-phase clock: the real inputs and the rest of the completions ----''')
for d, n, name in ins:
    if not name.endswith('_completed'):
        w(f'      h_{name} = o_{name};')
w('''      h_io_ld_completed = ld_c - ld_a; h_io_st_completed = st_c - st_a; h_io_ex_completed = ex_c - ex_a;
      #4 compare;
      #1 clk_h = 1; clk_o = 1; #5 clk_h = 0; clk_o = 0;
    end
    $display("COSIM seed %0d: %0d steps, %0d commands in, %0d loops started, %0d commands out, %0d errors",
             seed0, steps, cmds_in, loops_run, cmds_out, errors);
    $finish;
  end
endmodule''')
open(A.out, 'w').write('\n'.join(L) + '\n')
print(f'{len(ins)} inputs, {len(outs)} outputs ({len(bits)} command-bit fields) wired')
