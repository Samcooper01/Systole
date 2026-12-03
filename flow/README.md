# `flow/` - the physical-design flow, mirroring `rtl/soc/`

Each hardenable block has a folder **at the same path as its RTL**, holding only the
OpenROAD-flow-scripts (ORFS) configuration for that block. To harden a block, `cd`
into its folder and run `make` - it hardens "whatever folder you are in".

## Layout

```
flow/
  common/                         shared, block-agnostic pieces
    block.mk                        the generic ORFS wrapper (every block's Makefile includes it)
    asap7-mmmc.mk                   multi-corner (setup @ SS, hold @ FF, power @ TT) setup
    block.sdc                       shared timing constraints (grounded in-array boundary model)
  soc/                            mirrors rtl/soc/
    gemmini/systolic/
      PE/    config.mk constraint.sdc Makefile sweep.sh ...   the FP8 processing element (a macro)
      Tile/  config.mk macro_grid.tcl Makefile                32x32 = 1024 PE macros on a grid
      Mesh/  config.mk Makefile                               16 Tile macros
  asap7/                          ASAP7 platform setup notes
  run_overnight.sh, view.tcl, ...  driver / utility scripts
```

As we harden more blocks, each gets a folder at its RTL path (e.g. a future
`soc/gemmini/execute/` or `soc/core/rocket/`).

## Running a block

```
cd flow/soc/gemmini/systolic/PE
make            # full RTL -> GDSII
make synth      # or a single stage: floorplan place cts route finish
make gui_final  # open the routed layout in the OpenROAD GUI
make clean_all  # remove this block's outputs
```

Each block folder's `Makefile` is one line - `include .../flow/common/block.mk` - which
sources ORFS's `env.sh` (its own OpenROAD + Yosys), forces system Python, and points
`WORK_HOME` at the folder so every output (`results/ reports/ logs/ objects/`) lands
there. ORFS itself stays external and read-only.

## What each block provides

Only our design description: `config.mk` (platform, top module, RTL closure, floorplan,
corner) and timing constraints (`constraint.sdc`, or the shared `common/block.sdc`).
Everything else - OpenROAD, Yosys, KLayout, the ASAP7 PDK, the default ORFS platform - is
referenced from upstream, never vendored.
