# Systole handoff (2026-10-15)

Everything a new session on another machine needs to continue this project: where every block
stands, what is proven and what is not, what is running (nothing), the exact next step and its
gates, the environment the numbers were produced in, and where the records live. Read this first,
then `docs/pd-sticking-points.md` (the story of every problem solved).

## 1. What the project is

An open-source LLM (Large Language Model) inference accelerator SoC (System on Chip): a 128x128
FP8 (8-bit floating point) output-stationary systolic array (Gemmini with a Systole datapath), a
Saturn RVV (RISC-V Vector) unit, a Rocket control core, taken RTL (Register Transfer Level) to layout
on OpenROAD-flow-scripts with the ASAP7 (Arizona State University 7 nm predictive) PDK (Process
Design Kit). Target: 1 GHz at the typical corner, register to register, zero DRC (Design Rule Check)
violations, per block. Every frequency claim names
the block and the corner.

## 2. Block status

The authoritative table is produced by `tools/reg2reg_sweep.sh tools/monitor_blocks.txt` from the
routed databases (columns: block, ORFS (OpenROAD-flow-scripts) finish-report frequency, slow corner,
typical corner; all register to register, child macro libraries included). The run of 2026-10-15 is
in `flow/soc/gemmini/scratchpad/chain/handoff_sweep.txt` and is copied here in section 2.1. Routed
databases are NOT in the repository (gigabytes); every block is rebuilt from its `config.mk` +
`files.f` under `flow/soc/`.

Closed (at or above 1 GHz typical, 0 violations): the whole array ladder PE (Processing Element)
-> 4x4 -> 16x16 -> 64x64 -> 128x128 Mesh (1027.4 typical / 1018.8 slow, 2026-09-22), Rocket (with
RTL patch 0001), DCache, FPU (Floating Point Unit, patch 0008), Frontend, ITLB (Instruction
Translation Lookaside Buffer), PTW (Page Table Walker), CSRFile (Control and Status Register file),
Compactor, VectorBackend and VectorMemUnit (patch 0009), BeatMerger (patch 0007), AlwaysOutTransposer,
ReservationStation, LoopConv (patches 0002, 0005, 0006), LoopMatmul (patch 0003), AccumulatorMem,
AccumulatorScale, DTLB (Data Translation Lookaside Buffer), CLINT (Core Local Interruptor), the debug
module, PLIC (Platform Level Interrupt Controller), the serial PHY (physical layer).

Not closed: **the Scratchpad**, the one block left. See section 3.

### 2.1 Measured table (2026-10-15 sweep)

Register-to-register, MHz; `finish` is the ORFS (OpenROAD-flow-scripts) finish-report figure (it
counts placeholder port paths, so it is lower; the project's claims are the `typical` column, with
`slow` named beside it). Every one of the 26 routed blocks is at or above 1 GHz typical
(VectorBackend is the closest at 1011.8). DecoupledSerialPhy has no register-to-register path.
The Scratchpad has no routed database (section 3) and is absent.

```
block                          finish       slow    typical
------------------------------------------------------------------
PE_int_slvt                   1163.46     1955.6     2672.5
cluster_int4_slvt             1178.68     1178.7     1596.8
cluster_int16_slvt_defcts     1065.36     1065.4     1430.4
cluster_int64_v5               473.95      901.0     1185.0
mesh_int128_v2                 116.19     1018.8     1027.4
DCache                         792.27      884.6     1177.4
FPU                            774.69      862.7     1168.4
Frontend                       959.49      959.5     1285.9
ITLB                          1196.47     1280.9     1729.3
PTW                           1150.50     1239.1     1662.0
CSRFile                       1355.93     1615.6     2136.3
Rocket                         978.24      978.2     1334.1
Compactor_4                   1083.59     1130.1     1520.0
VectorBackend                  654.00      733.8     1011.8
VectorMemUnit                  770.37      794.5     1087.2
BeatMerger                     747.88      747.9     1024.2
AlwaysOutTransposer            867.40     1219.5     1540.1
ReservationStation             748.00      748.0     1019.2
LoopConv                      1063.15      762.2     1051.7
LoopMatmul                     510.87     1195.9     1647.3
AccumulatorMem                 965.22     1179.3     1497.6
AccumulatorScale               198.01      903.6     1123.7
DTLB_2                        1153.44     1334.8     1819.7
CLINT                         1224.97     1337.0     1980.9
TLDebugModuleInner            1439.01     1729.0     2318.1
TLPLIC                        1948.15     2041.8     2965.3
DecoupledSerialPhy            3778.65        inf        inf
```

## 3. The Scratchpad: state and diagnosis

Flat, the Scratchpad is 1.2M cells and its detailed route needs more memory than the 62 GB machine
has (2026-09-27). It was partitioned (patch 0010, `tools/split_partition.py`,
`flow/soc/gemmini/scratchpad/chain/partition_v2.sh`) into:

- **AccumulatorSubsystem**, a macro: the accumulator banks, the shared accumulate adders, the read-out
  scaler, the two move-in scalers and their input queues. CLOSED 2026-10-06 at **1015.4 MHz typical /
  783.6 slow / 0 violations** (patches 0011 to 0014, 268 minutes). A rebuild with its pins grouped per
  edge came in at 994.9 / 759.2 / 0 (2026-10-07, bound by the adder's rounding stage into the far
  SRAM (Static Random Access Memory) banks' write data), so the pin-grouped macro is NOT exported.
- **the shell**: the DMA (Direct Memory Access) reader and writer, the write-path queues, the
  move-in pixel repeater, the four scratchpad SRAM wrappers and the glue, with the macro and the four
  SRAMs as blocks. NOT closed. Best placement-stage result on the real abstract: router pin gate passed
  (0 of 23402 pins refused), placement timing gate failed on every floorplan.

Why the shell does not close (the diagnosis of 2026-10-07, after reading the placed geometry):

1. Gemmini moves 2048-bit rows every cycle through about a dozen valid/ready handshakes. The RTL
   assumes those registers sit near their sources.
2. The split cuts every handshake loop: each now crosses the macro boundary twice through pins
   along a 689 um edge, with the macro's own combinational input-to-output arcs (415 to 656 ps) in
   the loop. Patches 0013, 0015, 0016, 0017 registered those loops away one at a time; each fix
   exposed the next.
3. A 2048-bit register whose bits arrive from along the macro's edge or from SRAMs a millimetre away
   is spread across the die by the wirelength-driven placer (2048 short data wires beat one long
   enable wire in its cost), and then its single enable net is a 5 to 7 ns buffer tree at the slow
   corner. The writer's data register, write_norm_q, and the writer request queue each did this.
4. Timing-driven placement, the tool that keeps such registers compact, buffers 380k cells on this
   shell chasing 29k placeholder port paths and crashes (signal 11 in the placer's BinGrid).
   Synthesis merges any duplicated enable registers written in Chisel, so the tree cannot be built
   by hand in RTL.

Probe history (fake abstract of the macro, placement only, `chain/shell_probe_fake.sh`):
2026-10-06 night -8.44 ns (writer early ready; patch 0015), 2026-10-07 00:55 -6.28 ns (handshake
pins on two edges, queues strung along an 87 um band; pin plan v3, floorplan v3, patches 0016/0017),
2026-10-07 09:23 **-7.55 ns** (the new writer request queue's own full flag into its 4200 spread
flops). The placement gate is -900 ps at the slow corner on the placed database.

What was NOT tried, in order of promise:
- Timing-driven global placement with every port path false-pathed in the SDC (Synopsys Design
  Constraints) so the placer weights register-to-register nets only (one 45 minute probe; may still
  crash).
- Placement regions (fences) for the wide queues and the writer, which OpenROAD supports through
  database groups but the flow does not expose.
- A commercial flow. Physically aware synthesis and timing-driven placement with register
  duplication would most likely close this shell; the open stack on this machine did not.

Options were put to Sam on 2026-10-07: one more probe (timing-driven, ports false-pathed) or stop and
report the shell honestly. No decision was recorded before this handoff.

## 4. Verified but not yet built

- Patches 0016 (accumulator read request behind a two-entry queue, inside the macro) and 0017 (DMA
  writer request behind a two-entry queue, in the shell): both check programs bit-identical to stock
  on `SystoleAccCheckBoundaryConfig` (2026-10-07 09:33; `rtl/patches/0016-*/proofs/verify.log`).
- acc_latency 6 (the sixth accumulate stage becomes a plain register after the rounding, in front of
  the SRAM write): identical to stock on `SystoleAccCheckLat6Config` (09:41; `proofs/lat6/`).
- The flagship Chisel (`SystoleGemmini.fp8`, `SystoleGemminiHier.fp8`) now carries all of this
  (patches 0011 to 0017, acc_latency 6, scaler latency 5, dma_registered_ready). The RTL under
  `rtl/soc/gemmini/scratchpad/` and the partition outputs in `rtl/patches/0010-scratchpad-partition/`
  are from the 2026-10-07 08:17 regeneration (acc_latency 5 at that moment; the chain regenerates).
- The macro rebuild with all of it is staged and gated: `chain/accsub_v3_chain.sh` (requires
  `VERIFY LAT6 PASSED` and `PROBE PASSED` in `chain/boundary_chain.log`; the second is absent, so it
  will not start). It builds in `flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v3`,
  gates on 1 GHz typical and 0 violations, exports (`tools/export_macro.sh`), then runs the shell on
  floorplan v3 (`tools/gen_shell_floorplan_v3.py`) through `chain/shell_build.sh`'s own gates
  (placement timing, router pin access, memory before routing).

## 5. Nothing is running

The machine was rebooted before this handoff (2026-10-15 05:41); every detached chain is gone,
including the 2026-10-06 macro chain instance that had slept a week at a 50 GB memory gate. The last
sweep of all blocks was launched for this document only.

## 6. How to run anything

- Environment: Ubuntu 22.04, 62 GB RAM (Random Access Memory), 1 GB swap, no sudo. The
  OpenROAD-flow-scripts commit, OpenROAD and Yosys builds, and the two local edits:
  `flow/orfs-patches/`. Chipyard and its submodule commits plus every Chisel edit:
  `rtl/patches/chisel/`. SRAM collateral (FakeRAM-generated, with the hand-fixed wrappers):
  `flow/asap7/srams_systole/` (expected at `/home/sam/eda/srams_systole`).
- Paths are absolute throughout; recreate them or run `tools/handoff/relocate.sh` (see the script).
- One block: `cd flow/soc/<block>; make` (the wrapper Makefile in each block dir drives ORFS with
  that `config.mk`). Numbers: `tools/reg2reg_sweep.sh` on a list of block paths. Live progress:
  `tools/monitor.py` (port 8009).
- Hierarchy: children before parents, each exported with `tools/export_macro.sh` (corner models, a
  detailed abstract with carved pin windows, a coarsened LEF (Library Exchange Format)); the router
  pin gate (`flow/common/pa_gate.tcl` through `chain/shell_build.sh`, or `flow/common/pin_gate.sh`)
  between placement and clock tree at every rung. The rules behind them are in
  `docs/pd-sticking-points.md`.
- Memory: detailed routes peak at 35 to 57 GB (Mesh 57, accumulator macro 48). Every chain script
  gates on MemAvailable before global and detailed route; the browser competes for memory.
- Scratchpad chain scripts, logs and gates: `flow/soc/gemmini/scratchpad/chain/` (96 files; the
  logs there are the evidence trail of 2026-09-27 to 2026-10-07).

## 7. Rules Sam set that still apply

Never run `make run-binary` in chipyard. Kill by explicit PID (Process Identifier) only, never by a
pattern that can match the shell itself. One big route at a time. Promote the fastest finished run
to the canonical directory. Never re-run a closed block. A child macro must be at 1 GHz typical and
clean before its parent is attempted. Do nothing that is guaranteed to fail; gate every stage.
Honest claims: block and corner, always.

## 8. Records

- `docs/pd-sticking-points.md`: 41 numbered entries plus the Scratchpad shell entry (42).
- `rtl/patches/00NN-*/README.md`: why, what, evidence, numbers, for every patch 0001 to 0017.

## 9. What another computer needs besides this repository

The repository holds sources and small collateral only. To build or close anything you also need:

1. **OpenROAD-flow-scripts** at the commit in `flow/orfs-patches/VERSION.txt`, built from source
   (its `build_openroad.sh`; hours), with `flow/orfs-patches/orfs-local.diff` applied. The ASAP7
   platform ships inside it. Expected at `/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts`.
2. **A machine with at least 62 GB of RAM (Random Access Memory)** and the discipline of one big
   route at a time; the Mesh route peaks near 57 GB, the accumulator macro at 48 GB.
3. **Chipyard** (`rtl/patches/chisel/COMMITS.txt`, with the diffs applied) and its conda environment
   with the RISC-V toolchain: needed only to CHANGE the Chisel (every Scratchpad fix so far was a
   Chisel change) or to run the check models; the committed RTL under `rtl/soc` builds without it.
   Expected at `/home/sam/chipyard-saturn`; python3 and miniforge at `/home/sam/miniforge3`.
4. **The paths** of section 6: recreate them or run `tools/handoff/relocate.sh`.
5. **sv2v** (`/home/sam/eda/sv2v-Linux`): referenced by the VectorBackend configuration only; that
   block is closed and needs no rebuild.

What is NOT carried and must be regenerated if wanted: every routed database and report (the
numbers in section 2.1 were measured from them on this machine); the 128x128 Mesh's and the 64x64
cluster's exported abstracts (rebuild the ladder, each rung exported with `tools/export_macro.sh`,
only if a rung is to be rebuilt); the accumulator macro's GDS (Graphic Design System II) merge
input. The accumulator macro's abstract and timing models of the 1015 MHz build ARE carried
(`flow/soc/gemmini/scratchpad/accumulator/abstract_1015/`), so the shell can be attempted at once.
