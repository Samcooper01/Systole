// 2026-11-16: one fast-clock register on a level signal that crosses from the fast (1 GHz) domain into the slow
// processor domain (1 GHz / 2, rising with every second fast edge). Used for signals with no handshake (Gemmini's busy
// and interrupt), so the slow side's capture path starts at a register instead of deep fast-domain logic (in fp2 the
// unregistered busy path from LoopMatmul through Rocket into the FPU failed by 634 ps at the typical corner).
// Effect on timing of events: a change that happens in the fast cycle right after a slow edge (for example busy rising
// because a command was accepted on that slow edge) is captured at the next fast edge and reaches the slow side at the
// following slow edge, exactly as without the register. A change in the other fast cycle reaches the slow side one
// slow cycle later. No reset: the register holds a fresh copy after one fast cycle, long before reset ends.
module SystoleXingReg #(parameter W = 1) (
  input              clock,
  input  [W-1:0]     d,
  output reg [W-1:0] q
);
  always @(posedge clock) q <= d;
endmodule
