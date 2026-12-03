# Run: 01-rocket-trim/00-default

- **Date:** 2026-08-08
- **Stage:** A
- **Campaign:** rocket-trim (this is the baseline point, `baseline_ref: self`)

## Goal / hypothesis
Establish the full-characterization baseline for the Rocket trim: the default Rocket (fat `WithNBigCores` core, full Floating-Point Unit) plus the default Gemmini (16x16 int8 systolic array) builds, runs a real matmul correctly, and is measured across every gate. Every later trim point is gated against this row.

## Config delta
Origin. `SystoleConfig` = `gemmini.DefaultGemminiConfig ++ WithNBigCores(1) ++ WithSystemBusWidth(128) ++ AbstractConfig` (matches upstream `GemminiRocketConfig`, renamed). Core Instruction Set Architecture: rv64imafdc (floating point present). Level-1 caches 16 KB each, Level-2 512 KB. See `config/elaborated.txt` and `config/SystoleConfigs.scala`.

## Result
- **Functional: PASS.** `matmul_ws` (all activation / scale / operand combinations, 16x16 tiles) exited 0 against its in-test CPU golden. int8, so bit-exact. See `sim/correctness.log`.
- **Performance (from `tiled_matmul_ws_perf`, 128x256x256 int8):**
  - Cycles taken: **37491**
  - Total multiply-accumulates: 8388608, ideal cycles 32768
  - **Array utilization: 87%** (the array is well fed on this dense matmul)
- **Bandwidth (Gemmini Direct Memory Access counters):** 557056 bytes read + 32768 bytes written = 589824 bytes total over 37491 cycles = **15.7 bytes/cycle**. Absolute gigabytes/second pending the synthesized frequency (Stage B).
- **Gates rollup:** functional PASS, software-runs-on-Instruction-Set-Architecture PASS, no-hang PASS. The relative gates (cycles / utilization / bandwidth held) are `n/a` here because this run **is** the baseline. Fmax-closes-target is TODO (no synthesis yet).
- **Stage timing (tool cost, not chip performance):** build ~840 s (approx, manual), perf sim 1449 s (~24 min), correctness sim 1938 s (~32 min). A concrete data point for the fast-vs-slow tiering: a single moderate matmul in Verilator is a ~25-32 minute run, which is exactly why sweeps parallelize across points and why the abstract tier exists.

## Decision
**Keep** (origin / baseline). This is the reference the whole Rocket trim is measured against.

## What we learned
The full Rocket + Gemmini System-on-Chip builds and runs a correct, well-utilized (87%) int8 matmul on the 16x16 array. The array is up. Notable for the trim ahead: the core carries a **full Floating-Point Unit** (rv64imafd) and 16 KB Level-1 caches, both trim candidates. Next: Stage B synthesis to get the baseline area / power / Fmax (the "before" the trim must beat), then begin trimming from this row.
