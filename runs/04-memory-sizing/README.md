# Run 04: memory-subsystem sizing + SRAM macros (pre-PD item 1 + macros)

Size the on-chip memory for the 128x128 FP8 flagship and generate its SRAM macros for
physical design. (The off-chip ~768 GB/s bandwidth from Phase B is a memory-interface
spec, not an on-chip macro, so it is not sized here.)

## Capacities (set in `SystoleFP8GemminiConfig`)
| Buffer | Capacity | Basis |
|---|---|---|
| Scratchpad | **1 MB** (`sp_capacity = 1024 KB`) | Phase B sweet spot: above the ~560 KB decode double-buffer floor, enough prefill tiling headroom, and bigger buys nothing for decode. |
| Accumulator | **128 KB** (`acc_capacity = 128 KB`) | 4x the 32 KB output tile (128x128 x FP16), so the double-buffered output plus headroom. |

## Geometry (scales with array dimension)
Row width is set by the array: scratchpad row = DIM x input_bits, accumulator row = DIM x acc_bits.
```
scratchpad:  width = 128 x 8  = 1024 bits;  1 MB / 4 banks / 1024 b = 2048 rows/bank
accumulator: width = 128 x 16 = 2048 bits; 128 KB / 2 banks / 2048 b = 256 rows/bank
```

## SRAM macros (FakeRAM2.0, ASAP7 7nm, `flagship_srams.cfg` -> `macros/`)
The accumulator's native 2048-bit-wide x 256-deep shape is unbuildable (4107 pins do not fit
the perimeter), so it is built from **512-bit-wide sub-banks** (the same width the int8
baseline accumulator used), composed to give the DIM-wide access. The scratchpad builds at
its native 1024-bit width.

| Macro | Geometry | Size | Area | Count | Total |
|---|---|---|---|---|---|
| `systole_spad_bank` | 1024 w x 2048 d (256 KB) | 132.8 x 663.6 um | 0.088 mm^2 | 4 | **0.353 mm^2** (1 MB) |
| `systole_acc_subbank` | 512 w x 512 d (32 KB) | 66.5 x 166.6 um | 0.011 mm^2 | 4 | **0.044 mm^2** (128 KB) |

**On-chip memory total: ~0.40 mm^2.** Each macro has `.lef` (abstract for place-and-route)
and `.lib` (timing) under `macros/`.

## Area in context
| Block | Area |
|---|---|
| FP8 128x128 mesh | 3.24 mm^2 |
| Scratchpad (1 MB) | 0.35 mm^2 |
| Accumulator (128 KB) | 0.04 mm^2 |
| **Accelerator core (mesh + on-chip memory)** | **~3.64 mm^2** |

On-chip memory is ~11% of the accelerator core - the mesh dominates, as expected.

## Caveat / confirm later
Geometry is computed analytically (the flat 128x128 cannot elaborate - see run 03). The exact
bank names, count, and any secondary buffers (the int8 baseline had a `mem_1_ext`) get
confirmed from the `.mems.conf` at full hierarchical elaboration. The total capacity and area
are correct regardless of the exact bank split.

## Reproduce
```
# capacities are in SystoleFP8GemminiConfig (sp_capacity / acc_capacity)
cd /home/sam/eda/FakeRAM2.0
python run.py .../runs/04-memory-sizing/flagship_srams.cfg --output_dir .../macros
```
