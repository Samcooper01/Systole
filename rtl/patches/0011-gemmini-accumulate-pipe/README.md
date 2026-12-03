# 0011: Gemmini's accumulate adder pipelined

## Why

The accumulator subsystem macro (patch 0010) routes clean but runs at 496 MHz typical. Its wall,
128 lanes wide, is one structure: the accumulator memory's in-flight write value is forwarded into
the accumulate adder, which is a FULL combinational floating-point fused multiply-add (Gemmini
implements `Float +` as `t * 1 + self` through hardfloat's `MulAddRecFN`, recode and unrecode
included), and its output lands in a register: 2.7 ns at the slow corner in a 900 ps budget. The
pipeline registers of `AccPipe` (`ShiftRegister(op1 + op2, latency)`) sit AFTER the add, and with
the default accumulator latency of 2 there is exactly one of them. This is the FPU's wall of entry
39 in a different block.

## What it does

- `Arithmetic.scala`: `ArithmeticOps` gains `addPipelined(t, latency)`. The default keeps the old
  behaviour (registers after the sum). The `Float` override runs the same `t * 1 + self` through
  patch 0008's `MulAddRecFNPipe` (up to three stages: carry-save multiply, add, round) and adds
  plain registers for any remaining latency. Same computation, split; bit-identical to `+`.
- `AccumulatorMem.scala`: `AccPipe` uses `op1.addPipelined(op2, latency)`, so its latency buys
  frequency instead of sitting behind the combinational add.
- `SystoleConfigs.scala` (`SystoleGemmini.fp8`): `acc_latency = 4`, so `AccPipe` has three stages
  (`acc_latency - 1`) and the accumulator's forwarding of in-flight writes is four deep. Gemmini's
  own FP configurations use 3; the parameter is supported by the design.

Two check configurations exist for verification: `SystoleAccCheckConfig` (Rocket + this FP8
Gemmini at 16x16, the accumulator, scaler and DMA of the flagship) and `SystoleAccCheckStockConfig`
(the same with the stock adder and latency 2, built with these edits stashed).

**Changes the ISA:** no. Every accumulate completes two cycles later; the accumulator forwards.

## Evidence (`proofs/`)

- `acc_accumulate_check.c`: moves six matrices into the accumulator, accumulates six more onto them
  (the read-modify-write path through `AccPipe`), moves the rows out at full width and prints them.
  Patched and stock models: identical, all 1536 words. (In this configuration the accumulator's
  move-in path reduces the fp16 inputs to small values, so this exercises the adder on small
  operands only.)
- Gemmini's `matmul_os` test (output-stationary matrix multiply, the compute path accumulating
  normal-range fp16 products): the 48 printed rows, computed output included, are identical on the
  patched and the stock model (`matmul_os_patched_vs_stock.diff` is empty). Both models fail that
  test's own integer gold, as does the stock model on every Gemmini matrix-multiply test: this FP8
  configuration had never been run against them and its data is integers stored as e4m3 floats.
- The pipelined multiply-add itself was proven bit-exact against the combinational one in patch
  0008 (4640 vector-FMA checks, FP16 included; it is the same generated module).
- One false alarm, fully explained: on the patched model Gemmini's `matmul` test tripped the PE's
  "scaling by denormalized numbers" assertion (a shift of 15). Tracing with prints showed the mesh
  delay logic sampling the control queue's output every cycle while the queue is EMPTY
  (`result_shift = RegNext(req.bits.pe_control.shift)`) and pipelining that uninitialized value into
  the PEs, where the assertion is not qualified by valid. Chipyard builds Verilator with
  `--x-initial fast`, so the uninitialized value is fixed per build: 15 on this build, something
  harmless on the stock build. A stock adder with the same latency of 4 does not trip it. Stock
  Gemmini behaviour, simulation-only, functionally inert (the value is used only under `flip` on a
  valid computation).

## Numbers

| build | typical MHz | slow MHz | violations | notes |
|---|---|---|---|---|
| AccumulatorSubsystem, stock adder, latency 2 | 496.2 | 362.1 | 0 | patch 0010's macro |
| AccumulatorSubsystem, this patch | 621.3 | 468.8 | 0 | routed 2026-09-27 (178 min, peak 47.8 GB; an earlier attempt was killed by the kernel at 39.6 GB). Register-to-register only: the worst path of any kind is 325 MHz slow, an input-port path through the scaler (see below). Global route converged with per-pin landing zones and a 3-cell accepted residual; the post-global-route repair loop ran 10 h 55 min. |

## What the routed macro says (2026-09-27)

The adder wall is gone: no path through `AccPipe` is among the worst 400 register-to-register paths.
The block is now bound by two things the patch did not touch:

1. **The scaler is the next wall.** `AccumulatorScale` applies `scale_func` (a Float multiply: resize
   the FP32 scale to the accumulator format, `MulRecFN`, unrecode, then `clippedToWidthOf` down to
   FP8) combinationally on the whole read row, and its `latency` of 4 is a delay line (`Pipeline`)
   after that logic: about 3 ns of x1 cells in one cycle, the same shape as the adder wall was. The
   DMA-side scalers (`VectorScalarMultiplier`, instances vsm / vsm_1) have the same structure.
2. **The partition left the queues outside.** Patch 0010 put acc_mems_0, acc_adders, acc_scale_unit,
   vsm and vsm_1 in the macro, but the two-entry passthrough queue between the accumulator memory and
   the scaler (`norm_unit_passthru_q`) and the two input queues of the DMA scalers (`vsm_in_q`,
   `vsm_in_q_1`) stayed in the shell. The read response leaves the macro (2148 bits), sits in a shell
   queue and re-enters (2083 bits); the DMA scalers' inputs enter from shell queues (3600 bits). That
   is why the worst path is a port path with a 70 ps placeholder input delay in front of 3 ns of
   logic, and it is a quarter of the macro's 16.9k boundary bits.

Next: move the three queues into the macro (partition script change, no RTL), and pipeline the
scale multiply the way this patch pipelined the add (patch 0012).

## Regenerating

Apply `chisel/gemmini.patch` in `generators/gemmini` (on top of patch 0008's rocket-chip edit, which
provides `MulAddRecFNPipe`), set `acc_latency = 4` in `SystoleGemmini.fp8`, regenerate the flagship,
then patch 0010's partition script.
