# Deriving core area and power share

Shows exactly how the `core_share` numbers in `metrics.json` were computed from the synthesis reports, so they are reproducible, not hand-waved.

**Reports used:** `synth/area.rpt` (hierarchical, per-module area), `synth/power.rpt` (estimated, per-module power).

## Area share (the trimming decision metric)

Synthesis area reports break the design down by module hierarchy. Sum the Rocket core's modules for `core_area`, take the top-level for `total_area`:

```
core_area  = area( <top>/tile/core )        # fetch / decode / execute
           + area( <top>/tile/frontend )     # Level-1 instruction cache
           + area( <top>/tile/dcache )        # Level-1 data cache
           + area( <top>/tile/fpu )           # Floating-Point Unit, if present
total_area = area( <top> )                    # whole design
core_share = core_area / total_area * 100
```
Exclude the Gemmini accelerator and the shared uncore from `core_area` (they are not "the core" we are trimming).

Fill in from `area.rpt`:
- module paths used: `____`
- core_area  = `____`
- total_area = `____`
- **core_share = ____ %**

## Power share (directional per step; accurate only at the endpoints)

For the trim sweep, **area is the decision metric**. Accurate power needs the physical (place-and-route) flow, so per trim step we log only the **synthesis-estimated** power share as a directional number, and we do not gate on it. Accurate power share is computed once at the endpoints (the fat baseline and the lean final) from place-and-route with real activity.

```
core_power  = estimated power of the same core modules as above
total_power = estimated power of <top>
core_share  = core_power / total_power * 100    # source: synthesis-estimate (directional)
```
Fill in from `power.rpt`:
- core_power  = `____`
- total_power = `____`
- **core_share = ____ %  (synthesis-estimate; confirm at endpoints via place-and-route)**

## Note
A collector script (planned, plan Section 7) will automate this extraction (filter the module paths, sum, divide) and write the shares straight into `metrics.json`, so this file becomes the audit trail rather than a manual step.
