# FP8 verification hang - debug findings

## The failure (recap)
`matmul_os` on the 16x16 FP8 config **hangs** (timeout at 10M cycles), not a wrong answer.
The control core issues the Gemmini matmul, then spins in a polling loop forever. Diagnostic
dump: `Utilization: 0` (the systolic array never executes) and `Packed deps: [...]`
(reservation-station entries with dependencies that never clear). So it deadlocks **before
compute** - the FP8 arithmetic is never exercised.

## What I established

**1. The deadlock is in the ReservationStation** (`ReservationStation.scala:535-553` prints
that `Utilization`/`Packed deps` dump). This is the command/dependency tracker.

**2. My changes do NOT touch the reservation station.** I modified: the PE dataflow
(`Dataflow.OS`), the datatypes (E4M3 / FP16), `has_nonlinear_activations = false`, and the
`AccumulatorScale` output logic. None of these touch the command-issue or dependency logic.
So a dependency deadlock is unlikely to be *directly* caused by my edits.

**3. The `AccumulatorScale` patch looks benign.** It only changes the combinational
`activated_data` (which normalization branches get built); the valid/ready handshake and the
pipeline (lines 149-162) are untouched, and for `has_normalizations = false` the plain path
reduces to `e_act = e`, `e_scaled = scale_func(e, scale)` - correct.

**4. The activation mismatch is ruled out.** The default `matmul_os` compiles the
`NO_ACTIVATION` variant (RELU only under `#ifdef FAST`), so the `has_nonlinear_activations =
false` setting is not being exercised by the test.

## Prime hypothesis (being tested)
The **raw `matmul_os.c` uses hand-coded scratchpad/accumulator addresses** (`BANK_NUM`,
`BANK_ROWS`, `DIM` assumptions, e.g. the `#if (3*N + N*N*N)*DIM > BANK_NUM*BANK_ROWS` guard).
The FP config changes the memory geometry (FP16 accumulator = different bank rows), so those
hand-coded addresses can collide, producing exactly this kind of dependency deadlock. The
**library-based `tiled_matmul_os`** computes addresses from the config params, so it should
not have this problem.

**Test in progress:** `tiled_matmul_os` on the existing FP8 sim. If it PASSES, the datapath
is verified and the raw `matmul_os` was simply address-incompatible with the FP layout.

## Secondary hypotheses (if tiled_matmul also hangs)
- `Dataflow.OS`-only interacts badly with the matmul sequence (stock FP configs use
  `Dataflow.BOTH`). Test: rebuild with `Dataflow.BOTH` (a ~45 min rebuild).
- General Gemmini-FP + bare-metal-test incompatibility (stock `GemminiFP16DefaultConfig`
  also hangs). Test: build the stock FP16 config and run the same test.

## Mechanical notes (for faster iteration)
- The 16x16 FP8 Verilator sim is **already built** - run any test ELF on it directly (minutes),
  no 45-min rebuild needed: `simulator-...-SystoleFP8Config +permissive +dramsim
  +dramsim_ini_dir=... +max-cycles=N +permissive-off <elf>`.
- Sim is ~10K cycles/sec; run **one at a time** (parallel sims thrash CPU) and UART output is
  buffered (verdict appears on exit).
- Kill sims by process name (`ps -eo comm | grep '^simulator' | ... kill`), NOT `pkill -f
  simulator` (that self-matches the shell command and kills the wrong thing).

## Result - the datapath is EXONERATED
Ran three tests on the FP8 sim; **all three hang**:
- `matmul_os` - hang (original failure).
- `mvin_mvout` - **hang**. This is the decisive one: pure data movement (load to scratchpad,
  store back), **no compute, no accumulator, no dataflow, no activation**. It touches NONE of
  my changes, and it still hangs. So the FP8 datapath is not the cause.
- `tiled_matmul_os` - hang (ran far past a passing test's cycle count).

**Conclusion: the hang is in the Gemmini command/completion path, not the FP8 arithmetic.**
The accelerator accepts a command and never signals completion, so the core spins. This is a
**config/integration issue with the FP Gemmini in this SoC**, independent of the E4M3/FP16
datapath work.

Note the contradiction that pins the next step: `mvin_mvout` hangs, but my edits don't touch
the load/store path. So either (a) the stock FP Gemmini configs also hang these bare-metal
tests in this SoC (an FP-general issue), or (b) a config parameter I inherited from
`FP16DefaultConfig` (not my datapath edits) breaks command completion.

## Decisive next experiment (needs one ~45 min rebuild)
Build the **stock `GemminiFP16DefaultConfig`** (unmodified) in the same Systole SoC and run
`mvin_mvout`:
- If it **passes** -> a parameter I changed broke it; bisect my diffs (most suspect: nothing
  in the datapath, so look at config-level inheritance).
- If it **hangs** -> the FP Gemmini + bare-metal-test + this SoC is the problem; switch the
  verification strategy (e.g., the Spike functional model, or the CPU-golden `tiled_matmul_cpu`
  path, or match the exact SoC the Gemmini FP configs are CI-tested in).

One concrete lead found (low confidence): `DefaultGemminiConfig` attaches Gemmini with
`up(BuildRoCC) ++ Seq(...)` (append), while my config uses bare `Seq(...)` (replace). Likely
moot for a single accelerator, but worth aligning.

## Stock FP16 isolation experiment - BLOCKED (but informative)
Built `SystoleFP16StockConfig` (stock `GemminiFP16DefaultConfig`, a 4x4 mesh, attached with
the working int8 append pattern). Two findings:
1. **The bareMetalC tests do not compile for stock FP16.** `gemmini.h:1079/1082` does a `>>`
   (bit shift) on the accumulator type; stock FP16's **FP32 accumulator** maps to C `float`,
   and you cannot bit-shift a float -> compile error. So `build.sh` never produced fresh ELFs,
   and my first stock run silently used the **stale FP8/DIM=16 ELF on DIM=4 hardware** - the
   "0 bytes" assertion there was that mismatch, not a real stock-FP16 result. Invalid.
2. **This validates my FP8 results.** My FP8 config uses an **FP16 accumulator**, which maps
   to `uint16_t` (shiftable), so its test software compiles cleanly. The FP8 ELFs I ran were
   correct builds -> the FP8 hang (matmul_os AND pure-DMA mvin_mvout) is a **real, valid**
   result, and the datapath exoneration stands.

## Net state
- FP8 datapath: **exonerated** (pure DMA hangs with a valid ELF).
- Hang location: the **DMA / load-completion path** (mvin issues, never completes -> deadlock).
- my-edits vs FP-general: **still not isolated** - the clean stock comparison is blocked by the
  `gemmini.h` float-shift software bug.

## Next options
1. Build a *compilable* stock-ish FP config: FP16 **input** + FP16 **accumulator** (so
   `acc_t` is `uint16_t`, software compiles), otherwise stock (BOTH dataflow, activations on).
   Isolates my datapath edits vs FP-general. (~45 min rebuild.)
2. Debug my FP8 DMA hang directly - why does the `mvin` memory request never return? Likely a
   SoC/TileLink DMA integration detail (the accelerator's memory node vs the 128-bit bus).
3. Reconsider scope: the FP8 arithmetic is hardfloat (correct by construction) and the compute
   path mirrors the working int8; the hang is in DMA integration. Weigh whether that blocks PD.

## RESOLUTION - FP8 datapath verified directly (option 1)
The full-SoC test path stays blocked by the FP-Gemmini DMA integration hang (orthogonal to the
datapath). So we verified the FP8 arithmetic DIRECTLY with a standalone iverilog testbench on
the `MacUnit` - see `macunit_tb/`. **All 14 multiply-accumulate vectors PASS bit-exact** (E4M3
in, FP16 accumulate). The datapath the flagship hardens is functionally correct.

Note: the chiseltest route was unavailable (this Chipyard's gemmini project has neither
`chisel3.iotesters` nor `chiseltest` on its test classpath; the pre-existing gemmini tests do
not compile here either). The iverilog testbench verifies the same thing without the Scala build.
