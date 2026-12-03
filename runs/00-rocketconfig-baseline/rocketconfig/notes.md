# Run: 00-rocketconfig-baseline/rocketconfig

- **Date:** 2026-08-08
- **Stage:** A
- **Campaign:** rocketconfig-baseline

## Goal / hypothesis
Establish the reproducible origin of the config ladder: confirm the default RocketConfig builds and simulates correctly before any accelerator is added.

## Config delta
Origin point. RocketConfig = `WithNBigCores(1)` composed onto `AbstractConfig`. No accelerator, default caches, full Floating-Point Unit (FPU).

## Result
- **Functional:** PASS. The Verilator simulator was built (`sims/verilator/simulator-chipyard.harness-RocketConfig`) and a riscv-test ran to PASS. A separate bare-metal program (`tests/systole.c`: sum of squares, Fibonacci) also ran with correct integer results.
- **Key metrics:** none yet. There is no Gemmini array, so there is no matmul, no array utilization, and no Power/Performance/Area (PPA). Those fields are `null` in `metrics.json` by design.

## Decision
Keep, as the origin. This is the starting state every later run is measured against.

## What we learned
The toolchain (Chipyard 1.11.0, Verilator, RISC-V GNU toolchain, firtool) and the build/run flow are all working end to end on this machine. The path is clear to add Gemmini and start producing real matmul cycle counts.
