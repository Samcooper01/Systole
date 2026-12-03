# Campaign 01 - Rocket trim

**Stage:** A (step 3)
**Goal:** shrink the Rocket control core (it only orchestrates; Gemmini does the math) so the array dominates the chip, while every gate holds. The first point (`00-default`) is the full-characterization baseline; every trim is gated against it, and the final config must beat it on core area share with all gates held. Method: see `docs/config-optimization-plan.md`, "Trimming Rocket (Stage A step 3, in detail)".

## Points

| Point | Config | Functional | Utilization | Cycles | Core area share | Decision |
|---|---|---|---|---|---|---|
| [00-default](00-default/) | default Rocket (fat, full FPU) + Gemmini 16x16 int8 | PASS | 87% | 37491 | pending synth | keep (baseline) |

## Re-validation (block coupling)
The Rocket core is an orchestrator; the array is fed by Gemmini's Direct Memory Access plus the memory subsystem, not the core, so trimming the core is largely orthogonal to the array knobs. The trim is done here (early) for a clean baseline, then **re-validated against the final array + memory config at the end of Stage C** (plan Section 8, step 11). If a gate regressed against the final array, the core is re-provisioned. A `NN-revalidate` point will be added to this campaign at that time.

## Status
Baseline characterized on the performance/functional side (128x256x256 int8 matmul: 37491 cycles, 87% utilization, correctness PASS). Area / power / Fmax pending Stage B synthesis. Once the baseline is synthesized, trimming begins (preset swap first: `WithNBigCores` -> `WithNMedCores` / `WithNSmallCores`; then surgical: drop the Floating-Point Unit, shrink Level-1 caches).
