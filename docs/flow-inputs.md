# Flow input inventory: what Systole hands the flow, and the industry equivalent

Goal of this document: list **every input the flow needs to harden one of our blocks**,
say **who provides it** (us versus the ASAP7 kit), flag **which ones we actually control
for an effective baseline**, and map each to **what a commercial flow calls the same thing**.

The reference flow is OpenROAD-flow-scripts (ORFS), an unmodified default clone. The
predictive kit is ASAP7 (a 7 nm predictive Process Design Kit, PDK). A commercial flow
means a foundry PDK driven by tools such as Synopsys Fusion Compiler / IC Compiler II or
Cadence Innovus, signed off with Synopsys PrimeTime.

## The mental model: three buckets

1. **Design inputs** - the block-specific files we author. New for every block.
2. **Technology / PDK views** - the silicon technology description. The ASAP7 kit ships
   these; we only reference them. Identical in spirit to what a foundry ships.
3. **Analysis setup** - the methodology choices (which corners, which operating modes).
   The default is not automatically correct: this is where our single-corner problem lives.

An "effective baseline" means bucket 1 is right for our design, bucket 2 is the correct
kit, and bucket 3 reflects real sign-off practice (not just the tool defaults).

---

## Bucket 1: Design inputs (we author, per block)

| Input | ORFS variable | What it is | Commercial-flow equivalent | Our status |
|---|---|---|---|---|
| Logic to build | `VERILOG_FILES` + `DESIGN_NAME` | The synthesizable Register Transfer Level (RTL) source and the name of the top module | Same: RTL handed to synthesis (or an already-synthesized gate netlist) | Provided (13 files for the Processing Element) |
| Timing constraints | `SDC_FILE` | A Synopsys Design Constraints (SDC) file: clock definitions, input/output delays, clock uncertainty, false and multicycle paths | Identical file and format (SDC is the cross-vendor standard) | Provided, but I/O modeling is loose (see gaps) |
| Floorplan size and shape | `CORE_UTILIZATION`, `CORE_ASPECT_RATIO`, `CORE_MARGIN` (or an explicit `DIE_AREA` / `CORE_AREA`) | How big the placement box is and how full it is packed. There is **no default**: every design must state this | The floorplan / area budget from chip planning; `initialize_floorplan` or a seed layout database | Provided, but loose (utilization 40; see gaps) |
| Placement density target | `PLACE_DENSITY` | Upper bound on how tightly the placer packs cells | Placement density / congestion targets in the tool recipe | Not set (tool default) |
| Pin placement | `IO_CONSTRAINTS` (optional) | Where the block's ports sit on its boundary. Without it the tool auto-places pins | Pin constraints / a boundary pin file; for a chip, the pad ring | Not set (auto-placed) |
| Macro placement (hierarchy only) | `MACRO_PLACEMENT` + `ADDITIONAL_LEFS` / `ADDITIONAL_LIBS` | Locations plus the abstract views of any hardened sub-blocks and memories placed inside this block | Macro placement constraints plus the macros' timing (Liberty) and abstract (LEF) views | Not yet (starts at the Tile and the memory level) |
| Power intent | net names `VDD` / `GND`; grid via `PDN_TCL` (kit default) | Which nets are power and ground and how the power grid is built | A Unified Power Format (UPF) or Common Power Format (CPF) power-intent file plus a power-grid specification | Kit default grid; no multi-domain intent (single domain by choice) |

## Bucket 2: Technology / PDK views (ASAP7 provides, we reference)

We do not author any of these. We only point at the ASAP7 kit. They are listed so we can
confirm the baseline uses the correct, complete technology description.

| View | ORFS variable | What it is | Commercial-flow equivalent |
|---|---|---|---|
| Timing / power library | `LIB_FILES` (selected per corner) | Liberty (`.lib`): delay, power, and constraint tables for every standard cell, characterized at one Process-Voltage-Temperature (PVT) corner | Foundry Liberty, one file per corner, in Non-Linear Delay Model (NLDM) or the more accurate Composite Current Source (CCS) form |
| Technology layers | `TECH_LEF` | Library Exchange Format (LEF) technology file: metal layers, vias, and spacing/width design rules | The technology LEF / technology file |
| Standard-cell abstracts | `SC_LEF` | Per-cell LEF: cell size, pin locations, routing blockages (no internal detail) | Standard-cell LEF |
| Cell layout | `GDS_FILES` | The real polygon layout of each cell, in Graphic Design System II (GDSII) form, merged in at the end | Cell GDSII from the foundry |
| Parasitic extraction rules | `RCX_RULES` + `SET_RC_TCL` | How to turn routed wires into resistance and capacitance (the OpenRCX rules deck, plus per-layer resistance/capacitance) | A Quantus (QRC) technology file / capacitance tables |
| Routing tracks and site | `MAKE_TRACKS`, `PLACE_SITE` | The legal routing grid and the standard-cell row height | Technology tracks and site definitions |
| Physical verification and stream-out | `KLAYOUT_TECH_FILE` + layer maps | The KLayout technology used for Design Rule Check (DRC), Layout Versus Schematic (LVS), and writing the final GDSII | Calibre (or equivalent) DRC and LVS rule decks, plus a stream-out layer map |
| Special cells | `TAPCELL_TCL`, `FILL_CELLS`, tie cells, `DONT_USE_CELLS` | Well-tap, filler, and tie cells, plus the list of cells the tools may not use | Same, all specified by the PDK |
| Routing layer limits | `MIN_ROUTING_LAYER` (M2), `MAX_ROUTING_LAYER` (M7) | The lowest and highest metal the router may use | Routing layer constraints |

## Bucket 3: Analysis setup (methodology - the part the default gets wrong for us)

| Choice | ORFS variable | Default | What it should be | Commercial-flow equivalent |
|---|---|---|---|---|
| Timing corner(s) | `CORNER` | `BC` = Best Case = the fast (Fast-Fast, FF) library, **single corner** | Setup checked at the slow (Slow-Slow, SS) corner; hold checked at the fast (FF) corner; ideally both together | Multi-Mode Multi-Corner (MMMC) sign-off: several corners and operating modes analyzed at once |
| Library model | `LIB_MODEL` | Non-Linear Delay Model (NLDM) | NLDM is fine for the flow; Composite Current Source (CCS) is more accurate for final timing | NLDM for optimization, CCS for sign-off |

This bucket is the reason our first numbers are optimistic: the flow signed off at the fast
corner only, so the reported maximum frequency is a best-case bound, not a real one.

---

## What an "effective baseline" needs from us (the gaps to close)

1. **Corners (the big one).** The default runs a single fast corner (`CORNER = BC`), which
   makes the maximum frequency optimistic. For a real setup number we must run the slow
   corner (`CORNER = WC`, which selects the Slow-Slow library). Proper practice is to sign
   off setup at the slow corner and hold at the fast corner together (Multi-Mode
   Multi-Corner, MMMC). Decision to make: run the slow corner as the headline baseline, or
   stand up full multi-corner analysis now.

2. **Utilization / density.** We chose a loose `CORE_UTILIZATION = 40`. The shipped ASAP7
   examples use 65 to 70. Since this block is replicated thousands of times, the baseline
   density should be realistic (about 65) so the die footprint is meaningful.

3. **Timing-constraint realism.** The current constraints charge each primary input a delay
   of 20 percent of the clock period. For the systolic inputs, which in the real array are
   driven straight from a neighbor's register, that is pessimistic and it dominates the
   reported worst path. The block-level constraints should model the in-array context
   (small input delay representing a neighbor's clock-to-output, registered boundaries).

4. **Hierarchy views (coming next).** From the Tile upward we must supply the abstract
   views (Liberty plus LEF) of every hardened sub-block, and for the accelerator the
   Static Random-Access Memory (SRAM) macros (a FakeRAM-style abstract for ASAP7), placed
   via `MACRO_PLACEMENT`. These are the outputs of each lower level, fed into the next.

## The minimal design description we actually provide

For a leaf block like the Processing Element, an effective-baseline `config.mk` is only:

- `PLATFORM` and `DESIGN_NAME` (which kit, which top module)
- `VERILOG_FILES` (the RTL)
- `SDC_FILE` (the timing constraints)
- `CORE_UTILIZATION` + `CORE_ASPECT_RATIO` + `CORE_MARGIN` (the floorplan)
- the corner selection (`CORNER`) as an explicit, deliberate choice

Everything else is inherited from the ASAP7 kit. That short list, plus a correct corner and
a realistic utilization, is what separates a loose first run from an effective baseline.
