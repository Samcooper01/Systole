# Patch 0003: LoopMatmul at half rate

The same change as patch 0002 (read its README for the mechanism), applied to Gemmini's matrix
multiply loop unroller.

**Files edited in place:** `soc/gemmini/loop/{LoopMatmul,LoopMatmulExecute,LoopMatmulLdA,LoopMatmulLdB,LoopMatmulLdD,LoopMatmulStC,LoopMatmulStCSpad,WeightedArbiter}.sv`
(8 files, all instantiated only inside LoopMatmul). **Private copies used:** the same
`soc/gemmini/loop/{Queue2_GemminiCmd_hr,ram_2x274_hr}.sv` that patch 0002 creates (the tool reuses them
after checking they are identical). **Timing constraint:** `flow/common/half_rate.sdc`.

LoopMatmul builds from one flattened plain-Verilog file: regenerate it from the patched sources with
`sv2v -DSYNTHESIS $(cat flow/soc/gemmini/loop/LoopMatmul/files_hr.f) > .../sv2v_LoopMatmul_hr.v`.

## Why

LoopMatmul was 850.7 MHz typical on the fast library at a real 900 ps target: 17.5% short. The 276
failing endpoints are the loop counters of every sub-unit and the three in-flight tallies. The worst
path runs from a store unit's loop bound through the counter increment-and-wrap carry chains and the
command arbiter's fire decision into the execute tally. Half rate gives those paths two cycles.

## Evidence (`proofs/verify.sh`)

Same method as 0002. The stimulus is legal matrix-multiply loops packed exactly as `gemmini_loop_ws`
in [gemmini.h](https://github.com/ucb-bar/gemmini-rocc-tests/blob/dev/include/gemmini.h) packs them
(bounds 1-4 blocks, padding, the optional scratchpad-address configs 0x18/0x19), never with A and B
both transposed (the design asserts against it, LoopMatmul.scala:494), plus pass-through commands.
LoopMatmul needs the shared all-zero initial state: without it an unreset register drives X into the
load tally and the run stalls after one command.
