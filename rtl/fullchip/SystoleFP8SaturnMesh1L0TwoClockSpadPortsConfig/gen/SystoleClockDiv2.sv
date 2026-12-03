// SystoleClockDiv2 (2026-11-15, option A two clocks): the processor clock = the 1 GHz clock divided by 2.
// One toggle flop (en_div, free running, no reset) drives the enable of one clock gate (EICG_wrapper, the design's
// existing latch-plus-AND clock-gate model, mapped to an integrated clock-gating cell). The gate passes every second
// fast pulse: clock_slow rises with every second rising edge of clock_fast (period 2 ns, high 0.5 ns).
// ph_last is a fast-domain data signal, high in the fast cycle that ends on a rising edge of clock_slow; the
// phase-aligned crossings transfer a ready/valid beat only in that cycle (see the configuration's DESIGN.md).
// A combinational gate (not a flop output) is the clock so that RTL (Register Transfer Level) simulation evaluates
// both domains on one shared edge exactly as silicon does.
module SystoleClockDiv2(
  input  clock_fast,
  output clock_slow,
  output ph_last
);
  reg en_div;
  always @(posedge clock_fast) en_div <= ~en_div;
  EICG_wrapper gate (
    .in      (clock_fast),
    .en      (en_div),
    .test_en (1'b0),
    .out     (clock_slow)
  );
  assign ph_last = en_div;
endmodule
