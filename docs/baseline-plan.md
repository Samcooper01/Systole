# Hardening plan: baseline first, then optimize

**Heading (set 2026-08-10):** get the **entire Systole System-on-Chip hardened to
GDSII (Graphic Design System II) on the DEFAULT OpenROAD-flow-scripts (ORFS) config
first**, record that baseline Power/Performance/Area (PPA), and only then improve it
with settings tweaks via a fork. Baseline before optimization.

## Why baseline-first
- It gives a clean, reproducible reference number using the community-standard default
  flow. Improvements only mean something relative to a baseline: the **delta** is the story.
- The default config is well-tested, so there are fewer flow bugs in the way and we reach
  a first GDSII faster.

## Scope: the whole chip, hardened hierarchically
The 128x128 array cannot be flattened (established earlier: the flat design exhausts
memory to even elaborate, and flat place-and-route of millions of cells is intractable).
So "the whole System-on-Chip" is built bottom-up, every level on ORFS default settings:

1. **Tile (32x32)** - the hardened block (a single PE - Processing Element - run first, to
   learn and validate the flow; already underway).
2. **Mesh** - an array of 16 Tile macros.
3. **Accelerator** - Mesh plus the scratchpad/accumulator SRAM (Static Random-Access
   Memory) macros and the Gemmini control logic.
4. **Full System-on-Chip** - plus the Rocket control core, Saturn (RISC-V Vector unit),
   and the uncore.

Each level: our `config.mk` + `constraint.sdc` + Makefile wrapper drives the **ORFS
default flow**, and we record the PPA. Note: "default config" means we leave ORFS's
tuning knobs (floorplan, placement, routing settings) at their defaults; the hierarchical
macro decomposition is a **structural necessity**, not a tuning choice.

## Repository structure

### Baseline phase (now)
- **The Systole repo commits only our files:** per-level `config.mk`, `constraint.sdc`,
  Makefile wrappers, and docs.
- **ORFS is external, referenced by a pinned link**, not vendored. We record the repo URL
  (https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts) and the exact commit we
  baseline against, plus a setup note on how to obtain it (build or prebuilt).
- **Local convenience:** a gitignored symlink (e.g. `flow/orfs`) to the local ORFS, so we
  browse the flow scripts and outputs from one place without committing anything external.
- **Result:** a user clones Systole, obtains the pinned default ORFS, runs our configs,
  and reproduces the baseline PPA.

### Improvement phase (later)
- **Fork ORFS on GitHub** and apply our flow/platform improvements (floorplan, PDN - Power
  Distribution Network, placement density, CTS - Clock Tree Synthesis, corners, don't-use
  cells, clock strategy, and so on).
- Systole then links to **our fork** for the improved flow; design-level overrides stay in
  Systole.
- The headline is the **improved PPA versus the baseline**.

## How we run it (validated on the PE)
From a block's flow directory (e.g. `flow/PE`), a thin wrapper `Makefile` forwards to
ORFS:
```
make            # full RTL -> GDSII
make synth      # or a single stage: floorplan place cts route finish
make gui_final  # open the routed layout in the OpenROAD GUI
```
The wrapper sources ORFS's `env.sh` (its own OpenROAD 26Q3 + Yosys 0.64) and forces system
Python 3.10 (which has ORFS's Python dependencies), so it works regardless of the active
conda environment. Outputs land under `<ORFS>/flow/{results,reports,logs}/asap7/<DESIGN>/base/`.

## Status and next step
- **PE run:** validated the flow end-to-end through ORFS (synthesis clean via the wrapper;
  timing-driven synthesis area about 460 um^2 at the 500 ps target, versus 200 um^2 from a
  raw area-only Yosys run).
- **Next (after the planned compaction):** proceed up the hierarchy on the default flow -
  Tile baseline, then Mesh, then accelerator, then the full System-on-Chip - recording PPA
  at each level. Then fork ORFS and optimize.

## Key coordinates
- ORFS local build: `/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts` (commit `bde10c7`,
  2026-07-09; bundled OpenROAD 26Q3, Yosys 0.64).
- Our design files: `flow/<block>/config.mk`, `flow/<block>/constraint.sdc`,
  `flow/<block>/Makefile`.
- Related: [`pd-plan.md`](pd-plan.md) (the PD stage detail), and the clock/power-domain
  decisions (async accelerator clock domain deferred to top-level integration).
