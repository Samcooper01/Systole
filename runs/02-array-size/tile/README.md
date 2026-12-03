# Tile synthesis - the hierarchical physical-design unit (pre-PD item 4)

The flat 128x128 array cannot be elaborated or hardened as one netlist (run 03), so physical
design is hierarchical: harden **one Tile** as a macro, then array it 128x128. This
characterizes that Tile.

## What the Tile is
The Gemmini `Tile` is the mesh's repeating unit. With `tileRows = tileColumns = 1`, it is one
compute processing element (`PE_256`/`PE_16`, the FP8 E4M3 multiply + FP16 accumulate) plus a
thin tile wrapper (the boundary registers and control fan-through). The mesh is 128x128 of
these tiles.

## Result (ASAP7 RVT, post-synth)
| Metric | Value |
|---|---|
| Area | **198.64 um^2** (2377 cells) |
| vs one processing element | 197.84 um^2 - the wrapper adds ~0.8 um^2 (negligible) |

So the Tile is effectively one processing element, which confirms the DIM^2 x PE-area scaling
used for the mesh (3.24 mm^2 at 128x128).

Timing: the standalone-module static-timing number is unreliable here (the accumulate loop is
not captured as a register-to-register path, an artifact seen throughout run 02). The real
per-cycle path is the processing element's **2.70 GHz** post-synth; the closure frequency
comes from actual place-and-route.

## Role in physical design
This Tile is the macro that gets hardened once (place / route / clock-tree / timing ->
LEF + timing abstract) and then arrayed 128x128 with abutted routing, next to the scratchpad
and accumulator SRAM macros (run 04).

## Reproduce
```
yosys -s synth_tile.ys        # -> Tile.rpt (area), Tile.netlist.v
sta -no_init -exit sta_tile.tcl
```
