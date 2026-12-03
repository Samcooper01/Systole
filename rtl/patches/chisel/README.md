# Chisel working trees behind the generated RTL (Register Transfer Level)

Captured 2026-10-15 from the chipyard checkout at `/home/sam/chipyard-saturn` (commit and remote per
submodule in `COMMITS.txt`). Nothing here was committed in those trees; these diffs ARE the source of
every hand patch 0008 to 0023 and of the check models the proofs ran on.

| file | tree | what it carries |
|---|---|---|
| `gemmini.diff` | generators/gemmini | patches 0011 to 0023: pipelined accumulate add, staged scale multiply (with `untracked/FloatScaleStages.scala`), registered read response queue, registered adder operands, DMA (Direct Memory Access) ready from idle, read request queue, writer request queue, pixel repeater response queue (0018), DMA reader beat stage (0019), repeater queue head register (0020, off), scratchpad bank write register (0021), move-in boundary queues (0022), free-capture register queues (0023), shared register queues in Util.scala; plus the Mesh/Tile edits of the FP8 (8-bit floating point) datapath |
| `rocket-chip.diff` | generators/rocket-chip | patch 0008: `MulAddRecFNPipe` (the pipelined multiply-add inside hardfloat) and the FPU (Floating Point Unit) latency |
| `saturn.diff` | generators/saturn | patch 0009: the Saturn vector unit re-pipelining campaign (19 batches) |
| `gemmini-rocc-tests.diff` + `untracked/*.c` | gemmini software | the two check programs (`scale_check.c`, `acc_accumulate_check.c`) and their Makefile entry |
| `inclusive-cache.diff` | generators/rocket-chip-inclusive-cache | patch 0030: the L2 (level 2 cache) directory writes its memory only as whole rows (read-modify-write), flag `dirRMW` |
| `testchipip.diff` | generators/testchipip | patch 0030: the on-chip scratchpad RAM (random-access memory) writes only whole beats (flag `fullWordWrites`, fragment `WithScratchpadFullWordWrites`) |
| `untracked/SystoleConfigs.scala` | generators/chipyard | every Systole configuration: the flagship `SystoleFP8SaturnHierConfig`, the 16x16 check models (`SystoleAccCheck*Config`) |
| `chipyard-root.diff`, `untracked/chipyard-root.*.sh` | chipyard root | conda requirement edits and the elaboration helper scripts |

## Applying on another machine

1. Clone chipyard at the root commit in `COMMITS.txt`, run its `build-setup.sh`, check out each
   submodule at the listed commit.
2. `git apply` each diff inside its tree; copy the `untracked/` files to the paths named above
   (`FloatScaleStages.scala` next to the other gemmini sources, `SystoleConfigs.scala` into
   `generators/chipyard/src/main/scala/config/`, the `.c` files into `bareMetalC/`).
3. Regenerate: `flow/soc/gemmini/scratchpad/chain/gen_flagship.sh` elaborates the flagship
   (`make CONFIG=SystoleFP8SaturnHierConfig verilog` in `sims/verilator`); the per-block RTL under
   `rtl/soc/` is refreshed from that collateral by `tools/reorg_rtl.py` and, for the Scratchpad, by
   `chain/partition_v2.sh`. Patches 0001 to 0007 are RTL-level (`rtl/patches/000*.patch`) and must be
   re-applied after any regeneration, in order, each with its `proofs/verify.sh`.
4. Check models: `make CONFIG=SystoleAccCheckLat6Config` (the configuration of the planned macro
   rebuild) and compare the printed words to `rtl/patches/0012-gemmini-scale-pipe/out/*.words`
   via `rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh`.

**RTL-level patch 0007 and regeneration (2026-10-21):** `chain/partition_v2.sh` refreshes the Scratchpad's RTL
from the flagship collateral and so overwrote `soc/gemmini/dma/BeatMerger.sv` (patch 0007) with the unpatched
copy (the shell built without 0007 from 2026-09-26 to 2026-10-21). The script now re-applies 0007 and re-runs
its proof (`proofs/verify.sh`) whenever the refresh removed it; the regeneration fails if either step fails.
