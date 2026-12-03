# Patch 0012: the scalers' multiply inside their pipelines

## Why

Patch 0011 removed the accumulator's adder wall; the routed AccumulatorSubsystem macro (2026-09-27,
0 violations) then ran at 621 MHz typical register-to-register and 325 MHz on its worst port path.
The typical-corner wall analysis (`flow/soc/gemmini/scratchpad/chain/accsub_walls_tt.log`) named
three paths, two of them the same shape as the adder wall was:

1. **Move-in scalers** (`VectorScalarMultiplier`, instances vsm / vsm_1): register -> resize the
   FP16 scale factor to the element format (600 ps) -> broadcast it to 128 multipliers (300 ps) ->
   `MulRecFN` (575 ps) -> the pipeline's first register. Slack -710 ps at typical.
2. **Accumulator read-out scaler** (`AccumulatorScale`): resize the FP32 scale (500 ps) -> multiply
   (480) -> round (370) -> clip FP16 to FP8 (700) in one cycle, entered from a block port because
   patch 0010's partition left the queue in front of it in the shell. Slack -1310 ps.
3. **Accumulator read response**: SRAM output through a flow-through queue's 2048-wide select
   fanout to a port (-560 ps); a partition matter, see below.

In both scalers the configured `latency` (4) is a delay line (`Pipeline`) placed AFTER a
combinational `scale_func` applied to the whole row. Exactly what the accumulate adder was.

## What

`FloatScaleStages.scala` (new) cuts `t * u` as `Arithmetic[Float]` defines it (recode, resize u to t's
format, `MulRecFN`, unrecode; the accumulator scaler then clips with `clippedToWidthOf`) into four
pure stage functions, using hardfloat's own split of `MulRecFN` (`MulFullRawFN`, then the narrowing
plus `RoundRawFNToRecFN`), so the result is bit-identical to the combinational form for every
non-NaN value:

| stage | work |
|---|---|
| 0 (in front of the pipeline's first register) | recode the row; recode and resize the scale ONCE per row |
| 1 | `MulFullRawFN`: the full significand product, packed into a scratch word per element |
| 2 | narrow (as `MulRawFN` does) and `RoundRawFNToRecFN` |
| 3 | resize to the output format (the FP8 clip, accumulator scaler only) and unrecode |

`AccumulatorScale` (the `num_scale_units == -1` whole-row branch) and `VectorScalarMultiplier` (same
branch) gain a staged path driven through gemmini's `Pipeline(gen, latency)(comb)` per-stage
functions, so the stall behaviour of the original pipeline is untouched; the payload is the original
response bundle plus one recoded scale word and one scratch word per element (dead fields fall out
in synthesis). Stage 0 is computed in the parent module because a stage function runs inside the
Pipeline module and cannot reach the parent's registers. Everything is gated by a new
`GemminiArrayConfig` field, `staged_float_scale` (default false, stock behaviour); `SystoleGemmini.fp8`
and `SystoleGemminiHier.fp8` set it. Latency stays 4; the ISA, the cycle counts and the values do
not change.

Not changed: the accumulator's flow-through read-response queue (wall 3). `AccumulatorMem` only
issues a read when that queue will be empty, so a registered queue would halve the accumulator's
read bandwidth; the path gets its register back by moving the shell's passthrough queue into the
macro (partition v2, patch 0010), which also removes the port from walls 2 and 3.

## Verification (`proofs/`)

- `scale_check.c`: the three scale paths and nothing else. Four scale factors each on (A) move-in
  scaling of e4m3 data into the scratchpad, (B) move-in scaling of fp16 data into the accumulator,
  (C) read-out scaling of fp16 accumulator rows to e4m3. Prints every moved-out word; the staged
  model (`SystoleAccCheckConfig`, this patch) and the stock model (`SystoleAccCheckStockConfig`,
  stock adder and scalers) must print identical words. Two built-in references: scale 1.0
  reproduces the input, scale 2.0 raises a normal value's exponent by one.
- `acc_accumulate_check.c` (patch 0011) rerun on the same pair, as a regression.
- `build_check.sh` elaborates and builds the staged model and rebuilds the tests;
  `run_scale_check.sh` runs both models and diffs.

### Result (2026-10-05)

`scale_check`, 12 lines, 3116 words: the staged model and the stock model print identical words
(`proofs/scale_check.staged.words`, `proofs/scale_check.stock.words`), and the built-in references
pass on both (0 bad words). A full run is about 85 minutes of simulation per model; the first runs
were cut off by a one-hour limit, so the long form is `proofs/run_one.sh <Config> scale_check`.

Not changed here but changed next: the read-response queue (wall 3) became patch 0013 once a
registered form that keeps the read bandwidth was found and verified.

## Numbers

| build | typical MHz | slow MHz | violations | notes |
|---|---|---|---|---|
| AccumulatorSubsystem, patch 0011 | 621.3 | 468.8 | 0 | scalers combinational, queues in the shell |
| AccumulatorSubsystem, patches 0011 + 0012 + 0013, partition v2 | 840.7 | 686.1 | 0 | 2026-10-05, 263 min, route peak 44.1 GB. The result line first printed 942.1 / 697.2: the sweep had not loaded the SRAM macro's library, so the SRAM-to-adder paths (the new wall, -289 ps typical) were invisible; corrected with the fixed sweep. +35% over the 621 build, 16% short of the gate |
| AccumulatorSubsystem, patches 0011 + 0012 (scaler latency 5) + 0013 + 0014, partition v2 | 1015.4 | 783.6 | 0 | 2026-10-06 02:15, 268 min, route peak 44 GB, measured with the SRAM paths included. CLOSED at the typical corner. |
