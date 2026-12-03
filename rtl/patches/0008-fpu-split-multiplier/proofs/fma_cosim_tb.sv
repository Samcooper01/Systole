// Co-simulation: stock MulAddRecFNPipe (latency 2, unsplit multiply) against the split-multiplier
// pipe (latency 3). Same inputs every cycle; the split pipe's result for the input of cycle t
// appears one cycle after the stock pipe's. Every output bit is compared for every valid input.
// Inputs are recoded-format words drawn so that zero, infinity, NaN, subnormal and finite
// exponent classes all occur, with every op and rounding-mode code.
//   +seed=N  +steps=N  +sparse=1 (random validin instead of every cycle)
`timescale 1ns/1ps
module tb;
  parameter EXPW = 11, SIGW = 53;
  localparam W = EXPW + SIGW + 1;
  reg clock = 0, reset = 1;
  reg validin; reg [1:0] op; reg [W-1:0] a, b, c; reg [2:0] rm;
  wire [W-1:0] out_old, out_new; wire [4:0] exc_old, exc_new;
  `OLD old (.clock(clock), .reset(reset), .io_validin(validin), .io_op(op), .io_a(a), .io_b(b), .io_c(c),
            .io_roundingMode(rm), .io_out(out_old), .io_exceptionFlags(exc_old));
  `NEW nw  (.clock(clock), .reset(reset), .io_validin(validin), .io_op(op), .io_a(a), .io_b(b), .io_c(c),
            .io_roundingMode(rm), .io_out(out_new), .io_exceptionFlags(exc_new)`NEWEXTRA);
  integer seed = 1, steps = 100000, sparse = 0, errors = 0, n = 0, checked = 0, i;
  // an operand with a chosen exponent class (recoded: top 3 exponent bits select the class)
  function [W-1:0] operand(input integer k);
    reg [2:0] cls; reg [W-1:0] r; begin
      r = {$random(seed), $random(seed), $random(seed)};
      case (k % 8)
        0: cls = 3'b000;            // zero
        1: cls = 3'b110;            // infinity
        2: cls = 3'b111;            // NaN
        3: cls = 3'b001;            // smallest finite range (subnormals live here)
        default: cls = r[EXPW+SIGW-1 -: 3];
      endcase
      r[EXPW+SIGW-1 -: 3] = cls;
      if (k % 5 == 0) r[SIGW-2:0] = 0;                 // clean fraction
      if (k % 7 == 0) r[SIGW-2:0] = {SIGW-1{1'b1}};    // all-ones fraction
      operand = r;
    end
  endfunction
  // history: the stock pipe's output of the previous cycle, and whether the input 3 cycles ago was valid
  reg [W-1:0] out_old_d; reg [4:0] exc_old_d; reg [3:0] vhist;
  always #5 clock = ~clock;
  initial begin
    if (!$value$plusargs("seed=%d", seed)) seed = 1;
    if (!$value$plusargs("steps=%d", steps)) steps = 100000;
    if (!$value$plusargs("sparse=%d", sparse)) sparse = 0;
    validin = 0; op = 0; a = 0; b = 0; c = 0; rm = 0; vhist = 0;
    repeat (3) @(posedge clock); #1 reset = 0;
    for (n = 0; n < steps; n = n + 1) begin
      @(negedge clock);
      validin = sparse ? $random(seed) : 1'b1;
      op = $random(seed); rm = $random(seed);
      a = operand($random(seed)); b = operand($random(seed)); c = operand($random(seed));
    end
    repeat (6) @(negedge clock); validin = 0;
    $display("COSIM seed=%0d steps=%0d checked=%0d, %0d errors", seed, steps, checked, errors);
    $finish;
  end
  always @(posedge clock) begin
    out_old_d <= out_old; exc_old_d <= exc_old; vhist <= {vhist[2:0], validin & ~reset};
    // input of cycle t: stock result during t+2 (vhist[1] set), split result during t+3 (vhist[2] set)
    if (vhist[2]) begin
      checked = checked + 1;
      if (out_new !== out_old_d || exc_new !== exc_old_d) begin
        errors = errors + 1;
        if (errors <= 5) $display("MISMATCH at %0d: old=%h/%h new=%h/%h", n, out_old_d, exc_old_d, out_new, exc_new);
      end
    end
  end
endmodule
