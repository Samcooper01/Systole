# Patch 0014: the adder's operands registered after the SRAM read

## Why

After patches 0011 to 0013 and partition v2, the routed AccumulatorSubsystem macro (2026-10-05)
measured 840.7 MHz typical with the SRAM paths included, and every one of its 600 worst paths was
the same one: an SRAM bank output, through the bank mux and the recode, into the first pipeline
register of the accumulate adder. 1.19 ns at the typical corner, -289 ps against the 900 ps clock.
The accumulate issues its bank read in the cycle the write fires and feeds the data straight into
the adder; patch 0011 pipelined the adder but its first register still sat behind the SRAM.

A second, hidden wall sat behind it: the passthrough queue's output into the read-out scaler's
first register, carrying the scale factor through the queue's 2148-wide output mux and the FP32 to
FP16 resize, -161 ps. Visible only once the SRAM paths were excluded from the report.

## What

`AccumulatorMem` gains `adder_input_registered`: the adder's two operands and its valid are
registered after the bank mux, one cycle later. The shared adder (`AccPipeShared`) is built one
stage shorter so the sum still arrives for the oldest pipelined write, and `acc_latency` is 5. The
hazard window (`pipelined_writes`) grows with it. Config flag `GemminiArrayConfig.acc_adder_input_registered`,
default false; `SystoleGemmini.fp8` and `SystoleGemminiHier.fp8` set it with `acc_latency = 5`.

For the second wall the read-out scaler runs at latency 5: `FloatScaleStages` gained a two-step
scale path (recode in its own format in front of the first register, resize in the next stage), used
by both scalers when their latency is 5 or more. Configured through `acc_scale_args.copy(latency = 5)`.

## Verification (`proofs/`)

- `SystoleAccCheckAdderInConfig` (patches 0011 to 0014, scaler at 4): `scale_check` 3116 words
  and `acc_accumulate_check` 1548 words identical to stock.
- `SystoleAccCheckAllConfig` (everything proposed, scaler at 5): identical to stock on both,
  references pass. This is the configuration that was built.

## Numbers

| build | typical MHz | slow MHz | violations | notes |
|---|---|---|---|---|
| AccumulatorSubsystem, patches 0011 + 0012 + 0013, partition v2 | 840.7 | 686.1 | 0 | 2026-10-05, SRAM paths included |
| AccumulatorSubsystem, patches 0011 + 0012 (scaler latency 5) + 0013 + 0014, partition v2 | 1015.4 | 783.6 | 0 | 2026-10-06 02:15, 268 min, route peak 44 GB. CLOSED at the typical corner. |
