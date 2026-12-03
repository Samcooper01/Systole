# Physical Design (PD) Plan

**Status (2026-08-10): the physical-design flow has not started.** Everything to date
has been preparation: elaboration, datapath verification, synthesis area, and workload
sizing. This document is the plan to take Systole from the elaborated Verilog to layout
(GDSII - Graphic Design System II) on the open OpenROAD flow with the ASAP7 7nm
predictive process design kit (PDK).

The approach is **bottom-up and hierarchical**: harden the 32x32 **Tile** as a block
first (it is the repeated unit of the 128x128 array), get the real numbers, then
assemble the top level. We bring the flow up **single-clock first** to establish a
known-good baseline, and add the clock-domain work at top-level integration.

---

## What we already have

- ASAP7 **tech LEF (Library Exchange Format)** and **cell LEF** (all threshold-voltage
  flavors: RVT / LVT / SLVT - Regular / Low / Super-Low Vt - plus SRAM), the physical
  abstracts. Under `/home/sam/eda`.
- The **Tile synthesized netlist** (`runs/02-array-size/tile/Tile.netlist.v`).
- **Yosys** (synthesis) and **KLayout** (DRC - Design Rule Check / LVS - Layout Versus
  Schematic / GDSII viewing) installed.
- The elaborated flagship Verilog in [`rtl/`](../rtl/) (config `SystoleFP8SaturnHierConfig`).
- FakeRAM2.0 **SRAM (Static Random-Access Memory) macros** generated (for the accelerator
  level, `runs/04-memory-sizing`).

---

## Phase A - setup that must land before any place-and-route

1. **OpenROAD.** The place-and-route and physical-design engine. It was not found on
   PATH or under `/home/sam/eda` (only Yosys and KLayout are). This is the primary
   blocker: no floorplan, placement, clock-tree synthesis, or routing without it. First
   task is to confirm it is in the `eda` conda environment or install it. (OpenSTA -
   Open Static Timing Analysis - for sign-off timing comes bundled with it.)
2. **Assemble the ASAP7 place-and-route platform.** We have the LEFs, but not the flow
   configuration around them: routing **tracks**, via and layer rules, a **PDN (Power
   Distribution Network)** template, tapcell / endcap placement rules, and **RC
   (Resistance-Capacitance) extraction rules**. The open ASAP7 platform from
   OpenROAD-flow-scripts can seed this.
3. **A proper Tile SDC (Synopsys Design Constraints).** Clock defined, registered
   input/output boundaries, clock uncertainty, so the reported critical path is the real
   MAC (Multiply-Accumulate) path rather than a control-feedthrough artifact.

---

## Phase B - block-level flow on the Tile (produces the real numbers)

The Tile is **pure standard-cell logic** (no SRAM inside; the scratchpad and accumulator
memories live above it), so it is the simplest possible first bring-up: no macro
placement.

4. **Floorplan** - die and core area, cell rows, pin placement.
5. **PDN (Power Distribution Network)** - power rings, straps, and rails.
6. **Placement** - global then detailed.
7. **CTS (Clock Tree Synthesis)**.
8. **Routing** - global then detailed.
9. **Sign-off** - RC (Resistance-Capacitance) extraction, then STA (Static Timing
   Analysis) for the **real maximum frequency (Fmax)**, DRC (Design Rule Check), LVS
   (Layout Versus Schematic), and antenna checks.
10. **GDSII (Graphic Design System II)** out, then **ratchet the clock constraint to
    convergence**: tighten until timing just closes post-route. That closing period is
    the real Fmax, and it replaces the optimistic post-synthesis estimate (about
    2.70 GHz) with a signed-off number.

Deliverable of Phase B: a hardened Tile with real post-route Fmax, area, and power - the
figure-of-merit inputs the results rest on.

---

## Phase C - top-level (after the Tile is hardened)

11. Abstract the hardened Tile as a **macro** (LEF plus timing library).
12. **Mesh** - place the 16 Tile macros in a 4x4 grid, route the inter-tile systolic
    bundles.
13. **Accelerator** - add the scratchpad and accumulator SRAM (Static Random-Access
    Memory) macros and the Gemmini control logic.
14. **Full System-on-Chip** - integrate the Rocket control core, Saturn (RISC-V Vector
    unit), and the uncore.
15. **Clock domains** - give the accelerator its own asynchronous clock domain here, so
    its fast clock is not throttled by Saturn's FP64 (64-bit floating-point)
    fused-multiply-add. See the decisions below.

---

## Deferred

- **Power domains.** ASAP7 ships no isolation, level-shifter, power-switch, or retention
  cells, so true power gating and multiple supply voltages would require modeling custom
  cells. Multi-threshold-voltage (RVT / LVT / SLVT) optimization and clock gating remain
  available as leakage and dynamic-power levers.

---

## The immediate next step

**Confirm or install OpenROAD, and stand up the ASAP7 place-and-route platform** (Phase A,
items 1 and 2). Until that is in place, Phase B cannot run. Once it is up, the Tile flow
is a clean, standard-cell-only bring-up that yields the first real Fmax, area, and power.

---

## Key decisions this plan assumes

- **Bottom-up, hierarchical, single-clock first.** Harden the Tile as a block, get its
  real Fmax, then assemble the top level; add clock domains at integration, not up front,
  to keep the baseline flow simple to debug.
- **Fmax is found, not guessed.** The real maximum frequency comes from post-route timing
  closure by ratcheting the clock constraint to convergence, not from a synthesis
  estimate.
- **Accelerator gets its own asynchronous clock domain** (Phase C), decoupling the array
  from Saturn's FP64 fused-multiply-add. Crossing type: asynchronous. Gemmini has no
  native support for this, so it is a top-level clock-domain-crossing (CDC) task on the
  RoCC (Rocket Custom Coprocessor) command/response, DMA (Direct Memory Access), and
  address-translation interfaces.
- **Power domains deferred** (see above).
