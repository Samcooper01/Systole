# Patch 0013: a registered accumulator read-response queue

## Why

The third wall of the routed AccumulatorSubsystem macro (patch 0011's build, 2026-09-27) was the
accumulator memory's read response: SRAM output (224 ps) through a one-entry FLOW-THROUGH queue,
whose select fans out to 2048 data bits (450 ps of buffering), then out to the next stage. 1.4 ns
at the typical corner. Partition v2 (patch 0010) removes the port and the long wire by bringing the
destination queue into the macro, which by estimate leaves 0.8 to 0.9 ns: the path most likely to
land just under 1 GHz. This patch removes the combinational pass-through itself.

## What

`AccumulatorMem` builds its read-response queue as `Queue(..., 1, pipe = true, flow = true)` and
only issues a read when that queue WILL BE EMPTY the next cycle, because the response arrives one
cycle after the request and is not backpressured. Registering that queue naively (flow = false)
would make the rule accept a read only every other cycle and halve the accumulator's read
bandwidth.

With `read_resp_registered` the queue is a plain two-entry queue and the rule becomes "the queue
will hold AT MOST ONE entry next cycle", which still guarantees a free slot for the in-flight
response. In steady state with a ready consumer the queue holds one entry and a read is issued
every cycle, as before; when the consumer stalls the queue fills to two and reads stop. Responses
arrive one cycle later.

Gated by `GemminiArrayConfig.acc_read_resp_registered` (default false, stock behaviour); set in
`SystoleGemmini.fp8` and `SystoleGemminiHier.fp8`. The ISA and the values do not change.

## Verification (`proofs/`)

`SystoleAccCheckRegRespConfig` (patches 0011 + 0012 + this one, 16-column check model) against the
stock model (`SystoleAccCheckStockConfig`), run 2026-10-05:

- `scale_check` (patch 0012's program; its read-out phase reads accumulator rows back through
  this queue under four scale factors): 3116 words, identical; built-in references pass.
- `acc_accumulate_check` (patch 0011's program; move-in, accumulate, full-width read-out of six
  matrices): 1536 words, identical. Its own two reference matrices report FAIL on BOTH models: the
  program uses the default move-in scale, and the generated header's `MVIN_SCALE_IDENTITY 1.0` is
  cast to the 16-bit `scale_t`, which the hardware reads as the fp16 bit pattern 0x0001, a
  denormal. A harness artefact of this floating-point configuration, present on stock; the
  model-versus-model comparison is unaffected.

`build_and_check.sh` builds the model and runs both programs; a full run takes about 85 minutes of
simulation per program (the words are printed through the simulated console), so use
`run_one.sh` with its three-hour limit.

## Numbers

| build | typical MHz | slow MHz | violations | notes |
|---|---|---|---|---|
| AccumulatorSubsystem, patches 0011 + 0012 + 0013, partition v2 | 840.7 | 686.1 | 0 | 2026-10-05, 263 min, route peak 44.1 GB. The result line first printed 942.1 / 697.2: the sweep had not loaded the SRAM macro's library, so the SRAM-to-adder paths (the new wall, -289 ps typical) were invisible; corrected with the fixed sweep. +35% over the 621 build, 16% short of the gate |
| AccumulatorSubsystem, patches 0011 + 0012 (scaler latency 5) + 0013 + 0014, partition v2 | 1015.4 | 783.6 | 0 | 2026-10-06 02:15, 268 min, route peak 44 GB, measured with the SRAM paths included. CLOSED at the typical corner. |
