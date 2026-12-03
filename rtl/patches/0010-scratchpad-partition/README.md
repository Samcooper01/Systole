# 0010: the Scratchpad partitioned into an accumulator macro and a shell

## Why

The Scratchpad was the last block of the chip that had never been built. Flat, it is 1.2 million
standard cells (137k square microns) around five SRAM (Static Random-Access Memory) macros. With
the accumulator memory banked (patch 0009's sibling change to `tools/gen_sram_wrappers.py`,
`--bank`) and 30 percent utilization, its global route CONVERGED for the first time on 2026-09-25
(8634 congestion violations at iteration 5, 4 at iteration 15), and the run then died in the
post-route repair step at 59.6 GB, the 62 GB machine's limit. Detailed routing has needed four to
five times global routing's memory on every block so far (the transposer: 10.6 GB to 40 GB), and
this block's global route alone runs near 50 GB. The flat Scratchpad does not fit this machine at
detailed route, whatever the knobs.

98k of the 137k square microns of standard cells are the accumulator subsystem: the banked
accumulator memory (`AccumulatorMem`, 47.6k including its 44k of banks), the accumulator adders
(`AccPipeShared`, 32.9k), the scaler (`AccumulatorScale`, 32.4k) and the two scalar multipliers
(`VectorScalarMultiplier`, 7.7k, and `_1`, 21.5k). Hardening those five as ONE macro leaves a shell
of about 40k square microns of logic (the four scratchpad banks' control, the DMA (Direct Memory
Access) reader and writer, the queues) around six macros. That is the partition the August note
planned when the flat route first failed; it fits, and the chip assembly needs the macro anyway.

## What it is

The five instances are siblings inside `Scratchpad`, not a module of their own, so the grouping
is done on the netlist by Yosys rather than by editing the Chisel: `yosys/partition.ys` reads the
Scratchpad's file list, runs `proc` on the top module only, tags the five instances with the
`submod` attribute and lets the `submod` pass move them into a new module, computing the
boundary ports from the connections themselves (17k pins: 1192 inputs, 1056 outputs). The pass
is Yosys's own hierarchy transformation, so the result is equivalent by construction; the two
modules it changed (`Scratchpad`, now instantiating `AccumulatorSubsystem`, and
`AccumulatorSubsystem` itself) are written to `Scratchpad_partitioned.v`. Every other module is
unchanged and comes from `rtl/soc/` as before. The FakeRAM physical cells are read as blackbox
stubs (`yosys/*_bb.sv`) so the hierarchy check passes.

**Changes the ISA (Instruction Set Architecture):** no. **Changes the function:** no (pure hierarchy).

## Blocks

- `flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem`: the macro, built like every
  other block (project clock, SLVT (Super-Low Threshold Voltage) library, the eight 512x256 banks
  as macros), then exported with `tools/export_macro.sh` (corner models, detailed abstract with
  landing-pad pins, coarsened LEF (Library Exchange Format)).
- `flow/soc/gemmini/scratchpad/Scratchpad`: the shell, consuming that macro plus the four
  `mem_ext` SRAM macros.

## What the macro boundary taught (2026-09-26)

The first shell attempts failed one setup step at a time, each a real lesson for a macro whose
ports the flow named and placed automatically rather than by hand like the systolic cells:

1. **Power pins under signal layers.** Built with the default layer cap the macro routed signals on
   Metal 7 with its power pins on Metal 6, so no parent grid could bridge to them (PDN-0006 and
   PDN-0233). Capped at Metal 6 it overflowed global routing at 30 percent density. The answer was
   the ladder's: the macro carries its own Metal 7 and 8 straps and exposes Metal 8 power pins
   (`flow/common/accsub_pdn_m7m8.tcl`); the shell's straps live on Metal 8 and 9
   (`flow/common/shell_pdn_m8m9.tcl`), its Metal 8 straps aligned to the macro's pins by a hand
   placement with the macro's origin on the strap pitch (`tools/gen_shell_floorplan.py`), and a
   Metal 9 macro grid vias down onto them as a second contact.
2. **Sliver pins.** The abstract generator grew landing pads only for pins named like the systolic
   cells' (`io_out_*`, `clock`); the subsystem's 17k Yosys-named ports stayed 24 by 84 nanometre
   stubs and the shell's router refused them after 2.5 hours of placement and clock tree
   (DRT-0073). `ABSTRACT_GROW_PINS = *` in the block config grows every pin; the export now refuses
   an abstract with any pin lacking a landable pad; the shell build gates on the geometric
   pin-access check right after floorplan.
3. **The via-up layer over the pins.** Even grown, the left-edge Metal 4 pins had the macro's own
   Metal 5 wires over their pads, so the parent could not via down; clearing the abstract's edge
   strips in an experiment made the router accept every pin. The macro now keeps Metal 5 clear in
   0.4 micron strips along its left and right edges and Metal 6 along the top and bottom while it
   routes (`flow/common/edge_blockage_all.tcl`), the four-edge form of the ladder's rule.

## Partition v2: the queues belong inside (2026-10-05)

The first cut named five instances: the accumulator memory, the adders, the read-out scaler and the
two move-in scalers. It left three two-entry queues in the shell that sit BETWEEN those instances:
`norm_unit_passthru_q` (accumulator memory to read-out scaler) and `vsm_in_q` / `vsm_in_q_1` (in
front of the move-in scalers). The routed macro showed the cost (patch 0011's README): the
accumulator's read response left the macro, sat in a shell queue and came back in, so the scaler
paths and the read-response path were port paths with placeholder delays in front of 1.4 to 2.7 ns
of logic, and a quarter of the boundary was the same data crossing twice.

The submodule set now includes the three queues. Nothing else changes.

| boundary | first cut | v2 |
|---|---|---|
| ports | 2248 (1192 in, 1056 out) | 1600 (677 in, 923 out) |
| bits | 16917 | 11517 |
| largest input | 2360, a queue's output | 2401, the DMA (Direct Memory Access) reader's response, registered on entry |

The rule this adds to the ladder's: when cutting a macro out of a flat block, a queue or register
stage that connects two instances inside the cut goes inside with them. A boundary should cross
where the design already has a register on both sides, not through the middle of a pipeline.

`flow/soc/gemmini/scratchpad/chain/partition_v2.sh` regenerates the flagship, refreshes the
Scratchpad's files from its collateral, runs the partition and derives both file lists
(`tools/split_partition.py` does the split). It stops if the partition fails and never reuses an
old output: the first v2 run failed on a redefined memory module and the split quietly processed the
previous partition.

## Numbers

| build | typical MHz | slow MHz | violations | notes |
|---|---|---|---|---|
| Scratchpad flat, banked accumulator memory, 30% | (global route converged; post-route repair out of memory at 59.6 GB) | | | `repair_retry/Scratchpad_banked30`, 622 min |
| AccumulatorSubsystem macro, 40% | 496.8 | 363.0 | 0 | `flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem`, 308 min: routes clean; the speed is the accumulator's own read-modify-write and floating-point add paths (see the wall analysis) |

## Regenerating

`cd rtl/patches/0010-scratchpad-partition/yosys && yosys partition.ys` (the ORFS (OpenROAD
Flow Scripts) Yosys), or, for the whole sequence, `flow/soc/gemmini/scratchpad/chain/partition_v2.sh`. The partition reads
the FULL Scratchpad file list (`chain/scratchpad_full_files.f`); the shell's own `files.f` is the
shell closure derived from it.
