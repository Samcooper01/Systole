# Campaign 00 - RocketConfig baseline

**Stage:** A
**Goal:** establish the reproducible starting point of the whole ladder: the default RocketConfig builds and simulates correctly, before any accelerator is added. This is the origin the config ladder grows from (config-optimization-plan.md Section 6).

## Points

| Point | Config | Functional | PPA | Decision |
|---|---|---|---|---|
| [rocketconfig](rocketconfig/) | RocketConfig = WithNBigCores(1) + AbstractConfig (no accelerator) | riscv-test PASS | pending | keep (origin) |

## Conclusion
The Chipyard 1.11.0 toolchain, the Verilator simulator, and the run flow are verified working (a riscv-test runs to PASS). No Gemmini accelerator is present yet, so there is no matmul, no array utilization, and no Power/Performance/Area (PPA) numbers at this point. This entry exists to pin the reproducible origin.

**Next campaign:** add Gemmini to form `SystoleConfig` (Rocket + Gemmini), then run Gemmini's built-in matmul test for the first cycle count (config-optimization-plan.md Section 8, Stage A steps 1-2).
