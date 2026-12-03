# `rtl/` - elaborated Verilog for the Systole flagship System-on-Chip

This is the generated Verilog for the Systole flagship, snapshotted as a checkpoint
for physical design (PD). It is **machine-generated collateral** from the
Chipyard / Chisel source (see "Regenerate" below to reproduce it), not hand-written
RTL (Register-Transfer Level). The hand-authored design intent lives in the Chisel
source in the Chipyard checkout.

## The design in this snapshot

Configuration: **`SystoleFP8SaturnHierConfig`** (Chipyard 1.14.0, Chisel 6).

- **128x128 Gemmini systolic array**, output-stationary, **FP8 (8-bit floating-point)
  E4M3 in, FP16 (16-bit floating-point) accumulate** (`Float(4,4)` inputs and weights,
  `Float(5,11)` spatial-array output and accumulator).
- **Hierarchical**: the array is a 4x4 grid of **32x32 Tiles** (`meshDim=4, tileDim=32`).
  The Tile is elaborated once through the Chisel `Definition` / `Instance` API and
  instantiated 16 times, so the 128x128 array (16,384 processing elements) elaborates
  in roughly 7 GB of memory instead of exhausting it. The Tile is the unit we harden
  in physical design.
- **Saturn** RISC-V Vector (RVV) unit integrated (the softmax / normalization /
  activation datapath).
- **Rocket** RISC-V control core, TileLink interconnect, L2 (Level-2) cache, and
  peripherals: the full System-on-Chip.

## Hand patches applied on top of the generated RTL

The files under `soc/` are generated, but a small number of hand edits are applied on top of them
for physical-design reasons. Each lives in `patches/` as a unified diff, with a directory holding
the unpatched originals, the evidence that the edit is safe (formal proofs for 0001; structural
check plus co-simulation for 0002), and a `verify.sh` that re-runs it. **After any regeneration, re-apply every patch here in order and run its `verify.sh`.**

| Patch | Files | Effect | Changes the ISA |
| --- | --- | --- | --- |
| `0001-rocket-drop-bitcount` | `soc/core/rocket/Rocket.sv`, `RocketALU.sv` | Rocket 974.1 -> 1334.1 MHz typical | yes: CLZ/CTZ/CPOP and W forms trap |
| `0002-loopconv-half-rate` | 11 LoopConv files in `soc/gemmini/loop/` + 2 private queue copies (`*_hr.sv`) | LoopConv 424.3 -> 942.4 MHz typical (half rate, 2-cycle paths via `flow/common/half_rate.sdc`); 6% short of 1 GHz | no; LoopConv issues at most one command per 2 cycles |
| `0003-loopmatmul-half-rate` | 8 LoopMatmul files in `soc/gemmini/loop/` (shares 0002's queue copies) | LoopMatmul 850.7 -> 1647.3 MHz typical (1195.9 slow) | no; LoopMatmul issues at most one command per 2 cycles |
| `0005-loopconv-split-address` | 6 files in `soc/gemmini/loop/` (needs 0002) | the six longest address sums split across `command_p`'s two stages (contributed to LoopConv 942 -> 1051.7 MHz typical) | no |
| `0006-loopconv-register-slot-dims` | `soc/gemmini/loop/LoopConv.sv` (needs 0002, 0005) | per-slot "rows/columns without dilation" registered (with 0005, LoopConv reached 1051.7 MHz typical) | no |
| `0007-beatmerger-precompute-shift` | `soc/gemmini/dma/BeatMerger.sv` | buffer shift amounts precomputed one cycle early: BeatMerger 893.4 -> 1024.2 MHz typical | no |
| `0008-fpu-split-multiplier` | Chisel source (rocket-chip `FPU.scala`, `SystoleConfigs.scala`) + 18 regenerated files in `soc/core/fpu/` and `soc/core/vector/` | the FMA mantissa multiply split across two stages (carry-save tree, then one adder) and the rounded result registered, FMA latency 3 -> 5: FPU 636.4 -> 1168.4 MHz typical | no |
| `0009-saturn-repipeline` | Chisel source (Saturn: `ExecutionUnit`, `ExecuteSequencer`, `RegisterFile`, `RegisterAccess`, `GatherUnit`, `Compactor`, `FPDiv`, `FPComp`, `IntegerDivide`, `FunctionalUnit`, `ElementwiseMultiplyPipe`, `AddrGen`, `Mem`, `Bundles`) + regenerated files in `soc/core/vector/` | address generators and segmenters from registered queue entries with first-beat constants precomputed, compactor late-signal restructure: VectorMemUnit 810 -> 1087.2 MHz typical; execution-unit write-back stage, no operand gating, split 65x65 multiplier, registered divider inputs and late writes, FP divide unit results over two cycles (multicycle constraint), dedicated register-file read ports and registered element-group ids: VectorBackend 613 -> 1011.8 MHz typical (closed) | no |

## Layout

The per-module Verilog was originally a flat dump of 733 `.sv` in one folder. It is
now organized **by the System-on-Chip's own module hierarchy** into `rtl/soc/`, so
each module lives under the most-specific subsystem that owns it. The SoC nests as
`DigitalTop` > `RocketTile` > `Gemmini` > `Mesh`, which gives an unambiguous home
for every file. Reorganize (or re-apply after a regeneration) with
`tools/reorg_rtl.py --apply`, which derives the buckets from the closures computed by
`tools/gen_filelist.py`.

| Path | Files | What it is |
| --- | --- | --- |
| `SystoleFP8SaturnHier.v` | 1 | The whole design flattened into one plain-Verilog file (via `sv2v`). At the `rtl/` root. |
| `soc/gemmini/systolic/` | 15 | **The systolic array we harden**: `PE_16384`, `Tile`, `Mesh` and their FP8 (8-bit floating-point) multiply-accumulate closure. |
| `soc/gemmini/` | 131 | The rest of the Gemmini accelerator: `ExecuteController`, `Scratchpad`, DMA (Direct Memory Access), `Transposer`, `AccumulatorScale`, `ReservationStation`. |
| `soc/core/` | 213 | `RocketTile`: the Rocket control core, the Saturn RISC-V Vector (RVV) unit, and the L1 (Level-1) caches. |
| `soc/uncore/` | 323 | The SoC fabric: `SystemBus`, TileLink crossbars, clock/reset, `DigitalTop`. |
| `soc/chiptop/` | 55 | `ChipTop`, the input/output cells, the `EICG_wrapper` clock gate, and black-box / SRAM (Static Random-Access Memory) memory stubs. |
| `sim/` | 25 | The Verilator simulation harness (`Sim*.{v,cc,h}`, `TestDriver.v`, `mm*.cc`). **Not part of the chip - ignore for physical design.** |
| `metadata/` | 3 | `seq_mems.json` (the SRAM inventory physical design must satisfy) and the source-file manifests (`filelist.f`, `firrtl_black_box_resource_files.f`). |

## Key modules (for physical design)

| File | What it is |
| --- | --- |
| `soc/gemmini/systolic/MacUnit.sv` | The FP8 (8-bit floating-point) multiply-accumulate. The array's critical path. |
| `soc/gemmini/systolic/PE_16384.sv` | The compute processing element (wraps the MacUnit). Hardened as a macro. |
| `soc/gemmini/systolic/Tile.sv` | The **32x32 Tile** (1,024 processing elements). Built hierarchically from 1,024 PE macros. |
| `soc/gemmini/systolic/Mesh.sv` | The full mesh: 16 Tiles arrayed into 128x128. |
| `soc/core/fpu/` (`FPUFMAPipe_l5_f*.sv`) | Rocket's scalar fused-multiply-add pipelines (FP16 / FP32 / FP64 - 16-, 32-, and 64-bit floating-point), latency 5 since patch 0008; Saturn's vector FMAs run through these same pipes (`useScalarFPFMA`). |
| `soc/uncore/DigitalTop.sv`, `soc/chiptop/ChipTop.sv` | The System-on-Chip top levels. |

## Clocking (as generated)

The entire System-on-Chip in this snapshot runs on **one functional clock**
(`clock_uncore`): Rocket, Saturn, and the Gemmini array all share it. The only
asynchronous crossings are the off-chip serial link and the debug interface. Giving
the array its own clock domain (so it is not throttled by Saturn's FP64 - 64-bit
floating-point - fused-multiply-add) is a planned top-level-integration step and is
**not** present in this snapshot. See the repository `README.md` for the plan.

## Regenerate

The collateral is produced by elaborating `SystoleFP8SaturnHierConfig` in the Chipyard
checkout (the Verilator build target writes it to
`sims/verilator/generated-src/chipyard.harness.TestHarness.SystoleFP8SaturnHierConfig/gen-collateral`).
The configuration lives in
`generators/chipyard/src/main/scala/config/SystoleConfigs.scala`; the
hierarchical-elaboration change is in the Gemmini generator's `Mesh.scala` (the
`Definition` / `Instance` construction) and `Tile.scala` (the `@instantiable` /
`@public` annotations). The flat `SystoleFP8SaturnHier.v` is produced by running
`sv2v` over the collateral.

Patch 0008 lives in the Chisel source rather than in the emitted Verilog: the checkout must
carry `patches/0008-fpu-split-multiplier/chisel/rocket-chip-FPU.scala.patch` and that patch's
`SystoleConfigs.scala` (with `fmaPipeDepth = 6`) before elaborating, or the regenerated FPU
comes back with the single-stage multiplier. The snapshot in this directory was regenerated
that way on 2026-09-23; only the FPU and Saturn modules listed in that patch changed, and every
other module differed from the previous snapshot by source-locator comments only.

Patch 0009 is also Chisel-side: `patches/0009-saturn-repipeline/chisel/saturn.patch` must be
applied in `generators/saturn` as well (on top of 0008's edits). The snapshot's `soc/core/vector/`
files were regenerated that way on 2026-09-23 (evening), and the two hardened Saturn blocks build
from `sv2v_VectorBackend.v` / `sv2v_VectorMemUnit.v`, which `tools/gen_filelist.py` plus
`sv2v -DSYNTHESIS` regenerate from those closures (the generator now ignores `rtl/patches/`, so a
patch's `original/` copy can never shadow the tree's file again).

Chipyard emits the collateral as a flat `gen-collateral/` folder. After copying it
into `rtl/`, run **`tools/reorg_rtl.py --apply`** to sort it into the `soc/`
subsystem tree documented above (the script is idempotent and re-derives the buckets
from the module hierarchy, so it survives a regeneration).
