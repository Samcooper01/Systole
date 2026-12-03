# Patch 0008: the scalar FPU's fused multiply-add pipelined inside the multiplier

**Effect (probe, same files, `flow/repair_retry/FPU_l5probe`):** FPU (Floating-Point Unit)
636.4 -> **1168.4 MHz** at the typical corner (+84%), 462 -> 862.7 MHz at the slow corner,
0 routed violations. Synthesized area 7403 -> 8124 um^2 (+9.7%: the compressor tree's carry-save
registers and two more pipe stages). Measured register-to-register on the routed netlist.

**Files (all generated; `original/` holds the pre-patch versions):**
`soc/core/fpu/`: `FPU.sv`, `FPToFP.sv`, `IntToFP.sv`, `regfile_32x65.sv` (comment-only),
`FPUFMAPipe_l5_f{16,32,64}.sv` (replace `_l3_`), `MulAddRecFNPipe_l3_e{5_s11,8_s24,11_s53}.sv`
(replace `_l2_`). `soc/core/vector/`: `ExecuteSequencer.sv`, `ExecutionUnitfp_int.sv`,
`PipeScheduler.sv`, `PipeScheduler_1.sv`, `RegisterAccess.sv`, `RegisterFile.sv`,
`SharedScalarElementwiseFPFMA.sv`, `VectorBackend.sv` (Saturn's side of the deeper pipe).

## Why

At 900 ps the FPU's failing endpoints fell into four walls (slow corner): the FP64 FMA's
`mulAddResult_pipe_b` register at -1265 ps (104 endpoints), the FP32 FMA at -836, the FP16 FMA at
-501, and about 1200 register-file write endpoints at -399 (rounding + writeback mux + write). The
first three are the same structure: hardfloat's `MulAddRecFNPipe` (in rocket-chip's `FPU.scala`)
computes the whole `mulAddA * mulAddB +& mulAddC` in ONE stage, and `require(latency <= 2)` means
Rocket's `dfmaLatency` knob can only append registers at the output. A 53x53-bit multiply plus a
106-bit add is about 2165 ps at that corner; the 1 GHz-typical line is about 1377 ps. No cell
choice closes that, and retiming had already been measured to hurt.

## What it does (Chisel, `chisel/rocket-chip-FPU.scala.patch`)

`MulAddRecFNPipe` gains latency 3: stage A forms the `sigWidth` partial-product rows and reduces
them with a tree of 3:2 compressors to carry-save form (sum, carry), with no carry propagation
anywhere, then registers the pair with the aligned addend and the pre-multiply flags; stage B is a
single carry-propagate add of the three (Yosys builds it as one compressor level plus one adder);
stage C is the normalization (`postMul`) as before; rounding follows. `FPUFMAPipe` uses that pipe at
latency 5 and above and registers the rounded result before the writeback mux, which takes the
rounding logic off the register-file write path (the fourth wall). Latencies up to 4 elaborate
exactly as before.

The arithmetic is exact, not approximate: every compressor level preserves the sum of its rows, so
no row ever exceeds the running total, and the true product plus addend is below 2^(2*sigWidth+1),
so the final truncation drops only zero bits.

Saturn shares this FPU for its vector floating-point multiply-add (`useScalarFPFMA`), and its
`WithRocketVectorUnit` fixes every FPU latency to `fmaPipeDepth - 1`, so the change is made at the
one place both sides read it: `SystoleVector.params = VectorParams(fmaPipeDepth = 6)` in
`chisel/SystoleConfigs.scala` (full file: it is untracked in the Chipyard checkout). That gives
`sfmaLatency = dfmaLatency = ifpuLatency = fpmuLatency = 5`. Rocket's scoreboard, the FPU's
`wen` / `wbInfo` writeback pipeline and Saturn's sequencers are all generated from these parameters.

**Cost:** every scalar FMA, add, multiply and conversion completes two cycles later (3 -> 5); so do
Saturn's vector FMAs through the shared pipe. Scalar floating point is not on the inference datapath
(the array and Saturn are), so the workload impact is negligible. **Changes the ISA:** no.

## Evidence (`proofs/verify.sh`)

- **Co-simulation, three widths (`fma_cosim_tb.sv`):** the stock latency-2 pipe against the split
  latency-3 pipe, same inputs every cycle, every output bit compared for every valid input (the split
  pipe answers one cycle later). Operands cover the zero / infinity / NaN / subnormal / finite
  exponent classes, every op code and rounding-mode code, with `validin` every cycle and random.
  FP64, FP32, FP16: 3 runs x 20000 cycles each, 0 mismatches.
- **riscv-tests on the core (Verilator, `SystoleFPUCheckConfig` = Rocket + Saturn, same FPU
  parameters as the flagship):** rv64uf and rv64ud, all 23 binaries pass (fadd, fmadd, fdiv, fcvt,
  fcmp, fmin, fclass, ldst, move, recoding, structural).
- **Vector side (`vfma_check.c`, same simulator):** `vfmacc` on FP64 / FP32 / FP16, `vfmul`,
  `vfadd`, and four 16-deep dependent chains (`vfmadd` and `vfmacc` forms, each with and without
  scalar FMAs interleaved with the in-flight vector ops, so both users of the shared pipe compete),
  every element compared bit-for-bit against the scalar `fmadd` of the same operands: 4640 checks,
  0 errors. Control: the same program on the stock-FMA simulator (built 2026-08-10).
  The test itself had to be hardened twice, and the record matters because early versions disagreed
  on both designs identically: GCC 13.2 compiled the intrinsic form of the chain loop with the
  `vsetvli` write-back dropped (it took `vl` to be the requested count), and a first inline-assembly
  version let the compiler reuse the store-address register; the chains are now inline assembly with
  early-clobber outputs and `vl` / `vtype` clobbers. Nothing in those failures was the hardware.

## Regenerating

The Chipyard checkout (`/home/sam/chipyard-saturn`) must carry `chisel/rocket-chip-FPU.scala.patch`
(applied in `generators/rocket-chip`) and `chisel/SystoleConfigs.scala` before
`make CONFIG=SystoleFP8SaturnHierConfig verilog`; then copy the files listed above from
`gen-collateral/` (the module names encode the latency, so the old `_l3_` / `_l2_` files are
removed and `flow/soc/core/fpu/FPU/files.f` regenerated with `tools/gen_filelist.py FPU`).
`flow/soc/core/vector/VectorBackend/sv2v_VectorBackend.v` was regenerated from the new closure.
