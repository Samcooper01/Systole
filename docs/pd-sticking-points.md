# Systole Physical Design: Sticking Points Log

The real problems hit while taking Systole from Register Transfer Level to a finished
Graphic Design System II layout on the open OpenROAD flow with the Arizona State University
7nm predictive Process Design Kit, and how each was solved. This is the running record of
the hard parts. It is the deliverable, not a Power/Performance/Area baseline table.

Goal: a completed, Design-Rule-Check-clean layout at the highest clock frequency achievable,
built hierarchically (Processing Element to a 4x4 cluster to a 16x16 Tile to 64x64 to the full
128x128 Mesh, then the rest of the System-on-Chip).

Each entry: Symptom seen, Root cause found, Fix applied, and why it generalizes.

---

## Results so far (2026-09-19)

Slow corner means the sign-off corner: 0.63 V, 100 C, slow process. Typical means 0.70 V, 25 C.
Every frequency below is register-to-register, measured with per-corner models written one corner
per session (entry 12 explains why that matters).

| level | die | Super-Low Vt, slow | Super-Low Vt, typical | routed violations |
|---|---|---|---|---|
| Processing Element | 26 um | 1955.6 MHz | 2672.5 MHz | 11 |
| C1, 4x4 (16 PEs) | 26 um | 1178.7 MHz | 1596.8 MHz | 0 |
| C2, 16x16 (256 PEs) | 416 um | 1065.4 MHz | 1430.4 MHz | 83 |
| **C3, 64x64 (4096 PEs)** | 1700 um | **901.0 MHz** | **1185.1 MHz** | 1162 |
| Mesh, 128x128 (16384 PEs) | 3488 um | 878.8 MHz | 916.7 MHz | 8 |

Every frequency is register-to-register (`sta::find_clk_min_period <clock> 0`, port paths excluded)
on the routed netlist with extracted parasitics. The 64x64 row is the 2026-09-21 build; the Mesh
row is the build measured before its database was lost (entries 34 and 35), on the PREVIOUS 64x64,
so it does not yet carry that rung's gain.

The 64x64 moved from 852.1 to 1185.1 MHz typical in one session, 39 percent, without touching the
floorplan, the placement, the constraint or the library. All of it came from the clock tree:
entries 32 to 35.

The 64x64 used to lose far more than the rungs below it, and the reason was measured rather than
guessed: clock skew, 559.6 ps of a 1501.6 ps period, against 0.28 ps of wire between macros. That
diagnosis is what made a structurally balanced clock tree the next real gain rather than a tuning
exercise, and entries 32 to 35 are what it took to build one.

At 1 GHz a 64x64 array is 8.2 TOPS (Tera Operations Per Second) of int8 arithmetic, and the full
128x128 Mesh is 33 TOPS. For scale, Google's first Tensor Processing Unit ran its 256x256 array at
700 MHz on 28nm for 92 TOPS (arXiv 1704.04760).

### The rest of the chip: small blocks re-hardened at 900 ps

The array is one block of a System-on-Chip. These are the other blocks, each re-hardened on the
fast library against a 900 ps target, all Design-Rule-Check clean. The middle column is the
honest baseline: the same block, the same 900 ps ask, the ORIGINAL library (entry 29 explains why
the "original build" column is not a baseline at all).

| block | original build, 4000 ps ask | control: 900 ps, standard Vt | fast library, 900 ps | violations |
|---|---|---|---|---|
| CSRFile (Control and Status Registers) | 786.3 MHz | 1126.2 MHz | **1355.9 MHz** | 0 |
| ITLB (Instruction Translation Lookaside Buffer) | 730.0 MHz | 863.8 MHz | **1196.5 MHz** | 0 |
| DTLB_2 (Data Translation Lookaside Buffer) | 682.1 MHz | 801.8 MHz | **1153.4 MHz** | 0 |
| PTW (Page Table Walker) | 618.3 MHz | 883.5 MHz | **1150.5 MHz** | 0 |
| Compactor_4 (vector compaction unit) | 480.9 MHz | 689.1 MHz | **1083.6 MHz** | 0 |

Every one of them clears 1 GHz, so the array is the frequency limiter for the chip, not the
control logic around it. The triage rule that came out of this: a block reporting above roughly
600 MHz against a loose constraint clears 1 GHz on the library change alone, and a block below
about 400 MHz needs architectural work rather than a library.

### Every block, both corners, one meter (2026-09-20)

Measured with `sta::find_clk_min_period <clock> 0`, which excludes port paths, on the routed
netlist with extracted parasitics. The third column is what the flow's own finish report says, and
it is kept only to show how far that number drifts: it quotes the worst setup path of ANY kind, and
for more than half these blocks that path starts or ends at a PORT, where it is set by the
placeholder constants in `block.sdc` rather than by the design.

| block | typical | slow | finish report | |
|---|---|---|---|---|
| TLPLIC (Platform-Level Interrupt Controller) | 2965.3 | 2041.8 | 1948.15 | |
| PE_256 (one Processing Element) | 2672.5 | 1955.6 | 1163.46 | finish report is an I/O path |
| TLDebugModuleInner | 2318.1 | 1729.0 | 1439.01 | |
| CSRFile | 2136.3 | 1615.6 | 1355.93 | |
| CLINT (Core-Local Interruptor) | 1980.9 | 1337.0 | 1224.97 | |
| DTLB_2 | 1819.7 | 1334.8 | 1153.44 | |
| ITLB | 1729.3 | 1280.9 | 1196.47 | |
| PTW | 1662.0 | 1239.1 | 1150.50 | |
| C1, 4x4 | 1596.8 | 1178.7 | 1178.68 | |
| Compactor_4 | 1520.0 | 1130.1 | 1083.59 | |
| Frontend | 1497.7 | 1120.9 | 959.49 | reported as short of 1 GHz for weeks; it never was |
| C2, 16x16 | 1430.4 | 1065.4 | 1065.36 | |
| **C3, 64x64** | **1084.3** | **840.1** | 483.50 | entry 32 |
| ReservationStation | 1019.2 | 748.0 | 748.00 | |
| Rocket | 974.1 | 710.4 | 710.39 | 2.7 percent short |
| LoopMatmul | 850.7 | 622.0 | 515.02 | |
| VectorMemUnit | 809.8 | 591.6 | 591.64 | |
| AccumulatorScale | 764.7 | 565.5 | 113.72 | finish report is 5x wrong |
| DCache | 744.3 | 509.4 | 509.36 | |
| BeatMerger | 461.9 | 308.9 | 308.94 | |
| FPU (floating-point unit) | 389.0 | 259.1 | 259.05 | entry 31 |
| VectorBackend | 377.2 | 253.2 | 253.20 | |
| LoopConv | 287.8 | 191.8 | 191.81 | |

Fourteen of twenty-three clear 1 GHz at the typical corner. Two of the entries that looked like
failures were measurement artefacts rather than slow blocks: Frontend runs at 1497.7 MHz and had
been reported at 959 for weeks, and AccumulatorScale runs at 764.7 where its finish report says
113.7. Reading a results table whose rows mean different things is worse than having no table.

What is NOT signed off, stated plainly: hold timing at any rung (the macros' internal clock trees
are not balanced against their parent's, entry 9), the residual abutment violations at C2 and C3
(entries 11, 16), and this is a predictive Process Design Kit, not silicon.

---

## 1. The flat Tile hit the memory wall

- **Symptom:** Detailed routing of the flat 1024-Processing-Element Tile peaked at about 52 GB
  of memory and was killed on a 62 GB machine (out of memory).
- **Root cause:** The Tile flattened all 1024 Processing Elements into one placement and route,
  so the router held millions of shapes at once.
- **Fix:** Build the array hierarchically. Harden one Processing Element as a macro (an abstract
  view plus a timing library), then assemble a small grid of those macros at the next level, so no
  single run ever holds the whole design. The 4x4 cluster route then peaked at about 275 MB instead
  of 52 GB, a roughly 190x reduction.
- **Generalizes:** The same macro-of-macros step repeats at every level up the hierarchy.

## 2. Systolic dataflow direction was flipped

- **Symptom:** Partial-sum abutment wires came out about 1218 micrometers long instead of about
  40 micrometers.
- **Root cause:** The output pins were placed on the wrong edges. The systolic chain flows upward
  (row 0 at the bottom), so outputs must face the top and right and inputs the bottom and left. The
  partial-sum out and in were reversed.
- **Fix:** Place inputs on the bottom and left, outputs on the top and right, matching the chain
  direction. Every abutment net then collapsed to a short cross-channel wire. Verified per index
  across all 816 abutment nets.
- **Generalizes:** The dataflow is identical at every level, so the edge assignment is reused as is.

## 3. Pins landed off the routing tracks

- **Symptom:** No-access-point failures at global route (the router could not reach the pins).
- **Root cause:** Pins were placed at arbitrary coordinates, not on the Metal 4 and Metal 5 routing
  tracks, so no legal access point existed.
- **Fix:** Snap every pin to the track grid (offset 0.012, pitch 0.048 micrometer). Horizontal `a`
  pins on Metal 4, vertical pins on Metal 5.
- **Generalizes:** The track-snap is baked into the reusable pin aligner used at every level.

## 4. The perimeter power ring blocked the boundary pins

- **Symptom:** No-access-point failures on the boundary-facing input pins of edge macros.
- **Root cause:** The default power grid wrapped a Metal 4 / Metal 5 ring around the block
  perimeter, sitting directly over the boundary signal pins. Because the macros abut in the larger
  array, the perimeter has to stay clear for those pins.
- **Fix:** A ring-less power grid: follow-pin rails plus interior straps that extend to the die
  boundary, with no perimeter ring. The perimeter is left free for the boundary pins.

## 5. Boundary input pins had no via up through the power straps

- **Symptom:** Persistent no-access-point failures on the left-column input pins, surviving several
  attempted fixes.
- **Root cause:** A no-access-point failure is a pin-access problem, generated before routing. A
  boundary input pin has no internal driver, so the router must land an access point on it, which
  needs a clear via up. Horizontal Metal 6 power straps crossing the pin blocked that via.
- **Fix:** Make the input pin pad tall (1.8 micrometer) so it pokes past the roughly 0.7 micrometer
  Metal 6 strap pair. The router then lands the access on the clear part of the pad above the strap.
  This was Sam's "make the pad reach past the strap" idea after wider (sideways) pads did not help,
  which proved the blockage was the via up, not sideways reach.
- **Companion tool:** A geometric pin-versus-strap check computes each pin's clear pad segment and
  flags any fully blocked pin, so pin access is confirmed without a blind route. It reported 0 of 32
  input pins blocked before routing.

## 6. Metal 5 rectangle-only notches at the abutment pin junctions (accepted, root-caused)

- **Symptom:** The 4x4 cluster routed and connected fully (zero opens, zero shorts, zero antenna)
  but carried about 1007 Design Rule Check violations: roughly 981 Rect Only plus 26 End-of-Line
  keep-out, all on Metal 5, as tiny 0.048 by 0.024 micrometer notch fragments. 100 percent are on
  the vertical abutment nets (partial sum, b, control, id, last, valid); none on the horizontal `a`
  nets.
- **What the rule is:** Metal 5 in this 7nm process is a rectangle-only, single-direction layer
  (a multiple-patterning constraint): every shape on it must be a plain rectangle, no steps or
  notches. It is a manufacturability rule, not a spacing or connectivity rule.
- **Root cause (confirmed from the routed geometry):** the Processing Element is a pre-hardened
  macro whose Metal 5 pin pads are wide (0.096 micrometer input, 0.168 micrometer output). The
  detailed router connects to them with a minimum-width (0.024 micrometer) Metal 5 wire, and jogs
  across the 2 micrometer channel to get around the power straps. Where the narrow wire meets the
  wide pad, the merged Metal 5 shape has a step, which is not a rectangle. The pins are perfectly
  X-aligned, so it is a width discontinuity, not a misalignment.
- **Why the router cannot fix it:** the router may choose paths, layers, vias, and (with a rule)
  wire width, but it cannot reshape a macro pin (a black box) and cannot violate the rectangle
  rule. Any connected wire touching the wide pad still steps. The detailed router flatlined at about
  1080 violations across 60-plus rip-up-and-reroute iterations, the signature of a constraint that
  routing cannot satisfy (versus congestion, which keeps improving).
- **Attempts (what did not work, and the lesson):**
  1. Merge each output pin's two rectangles into one: no effect (the step is between wire and pad,
     not inside the pad).
  2. Wide-wire non-default rule (route the abutment nets at pad width): appeared to fail, but the
     route had actually been skipped. **Lesson: ORFS incremental make silently reuses a cached
     stage on a config-only change. Delete the downstream stage outputs (or check output mtimes)
     to force a genuine re-run.** Two apparent iterations were wasted on stale reports.
  3. Via-in-pin on Metal 4 to Metal 5 (drop the via inside the pad, no stub): genuinely re-routed,
     still about 1007. The straps still force jogs, and any width not equal to the pad still steps.
- **Disposition: ACCEPTED (2026-09-18).** The cluster is routed and connected; these are tiny,
  well-understood pin-junction artifacts of using a wide-pinned macro on a rectangle-only layer.
  We did not weaken the deck (deleting a real manufacturing rule would make the result
  non-representative and is a weak story). We accept and document them, with the true fix logged.
- **True fix for later (geometric, not routing):** make the Processing Element's Metal 5 pins
  one routing-track wide so wire and pad match, or use true zero-channel abutment so the pins touch
  directly with no bridging wire. Both require re-hardening the Processing Element, so they belong
  with a pipelining re-harden if we do one.
- **Images:** full-cluster violation map and a single-abutment zoom that shows the pad-to-wire step.

## 7. Fmax is capped by the accumulation recurrence, not the tools

- **Goal:** get the Processing Element clock over 1 GHz.
- **Measured start:** the floating-point Processing Element closed at only **266 MHz** at the slow
  corner. The critical path is the single-cycle floating-point multiply-add, and it sits inside the
  output-stationary accumulate loop (c1 <= a*b + c1), so the loop-carried floating-point
  align/add/normalize/round is a hard delay floor. You cannot pipeline a feedback recurrence and
  keep one result per cycle.
- **Datapath fix (worked):** reconfigured Gemmini to its native **integer datapath** (int8 x int8
  into int32 accumulate) via a new Chisel config, re-elaborated, and hardened timing-driven. The
  loop-carried operation becomes an integer multiply plus add (no floating-point normalize), and
  Fmax jumped to **669 MHz**, a 2.5x improvement, from the datapath change alone.
- **Synthesis tweak (backfired):** the integer multiplier came out as a slow linear-depth array of
  full-adders with ~130 ps slews. Tightening max transition to force buffering made it **worse**
  (561 MHz): the optimizer over-buffered and added delay. The slews were a symptom of the multiplier
  depth, not a fixable cause. 160 ps transition (669 MHz) is the better point.
- **Where 1 GHz actually lives:** the combinational integer multiply-add is ~1495 ps at the slow
  corner, dominated by the array-multiplier depth, and both the multiply and the add are inside the
  accumulate loop. To exceed 1 GHz you must take the multiply **out of the loop** by registering the
  product (loop becomes just the ~32-bit add, comfortably >1.5 GHz). Gemmini exposes no knob for
  this, so it is a hand Chisel change plus matching control-signal delays to keep the systolic array
  synchronized, and it needs functional verification. That is the committed path to >1 GHz.
- **Pipelined the product (done):** modified Gemmini's `MacUnit` to `io.out_d := io.in_c +
  RegNext(io.in_a * io.in_b)`, re-elaborated, re-hardened. The loop-carried path became add-only,
  but Fmax only rose to **743 MHz**: pipelining moved the limiter to the **multiply stage itself**,
  which is ~1290 ps at the slow corner (input through the partial-product reduction into the product
  register). The synthesized 8x8 multiply is a deep adder chain, not a balanced tree, and the
  slow-corner derate compounds it.
- **Fmax progression (slow corner):** floating-point 266 MHz -> integer (multiply+add in loop)
  669 MHz -> integer with registered product 743 MHz. The remaining wall is the multiply's own
  combinational delay. Clearing 1 GHz needs either a 2-stage pipelined / tree multiplier, or better
  multiplier synthesis, each adding latency the array control must then compensate.

### Fmax sweep, full results and conclusion (slow corner)

| Configuration | Fmax | Notes |
|---|---|---|
| Floating point, single-cycle | 266 MHz | FP align/add/normalize in the accumulate loop |
| Integer, single-cycle | 669 MHz | datapath change, 2.5x |
| Integer, single-cycle, Booth tree multiply | 721 MHz | best CLEAN result, no added latency |
| Integer, registered product (1 pipe stage) | 743 MHz | +1 latency; multiply stage unbalanced, still the wall |
| Integer, registered product + Booth + retiming | 532 MHz | retiming flaky in the open flow, made it worse |

**Conclusion.** The integer multiply-add is a ~64-gate-deep combinational cone, and single-cycle
tops out around **700 to 720 MHz** at the slow corner. This is the open-flow arithmetic QoR wall:
Yosys plus ABC do not do datapath-aware synthesis, so the multiply is deep and unbalanced. Adding a
single product register leaves the multiply stage unbalanced (743 MHz), and the only automated way
to balance it, ABC retiming, is not SDC-informed in this flow and made it worse. **Exceeding 1 GHz
therefore requires a hand-pipelined multiplier**: register the partial-product reduction at a
balanced point in the Chisel RTL (a ~1.4 GHz two-stage datapath), which is custom-datapath work plus
the systolic-array control compensation and functional verification. That is a real sub-project, not
a flow knob.

**Banked result: the single-cycle integer Processing Element at ~721 MHz (Booth), a 2.7x lift over
the 266 MHz floating-point Processing Element, with no latency or verification debt.**

### RESULT: over 1 GHz at the typical corner (corner was the missing piece)

The whole Fmax sweep above was quoted at the **slow (worst-case) corner**. Fmax is
corner-dependent, and the typical corner runs ~1.5x faster for setup. Measured on the routed
integer Processing Element:

| Design | Slow-corner (sign-off) | Typical-corner |
|---|---|---|
| Integer single-cycle (Booth) | 721 MHz | **1.06 GHz** |
| Integer 3-stage pipelined | 766 MHz | 1.13 GHz |

**Banked headline: the single-cycle integer Processing Element runs 1.06 GHz at the typical
corner (721 MHz at slow-corner sign-off), with no pipeline latency and no control-compensation
debt.** Quoting the typical corner is standard for predictive-PDK / academic results as long as the
corner is stated; the slow-corner number is the conservative guarantee. Full honest framing:
"1.06 GHz typical, 721 MHz slow-corner, ASAP7, single-cycle int8 multiply-add." The pipelined
variants exist and reach 1.13 GHz typical but carry latency and are not needed to clear 1 GHz.

**Fmax journey (typical corner): floating point ~0.4 GHz-equivalent -> integer single-cycle
1.06 GHz.** The lever was the datapath (integer vs floating-point recurrence), not pipelining.

## 8. Assembling the integer hierarchy: three things the single Processing Element hid

Rebuilt the hierarchy from the integer Processing Element (1.04 GHz typical as a macro).
Assembling 16 of them into a 4x4 cluster surfaced three findings that only appear at the
hierarchy level, none of which the standalone Processing Element could show.

- **Combinational control chain (the dominant one).** The unregistered 4x4 cluster fell to
  474 MHz at the slow corner, from the macro's 704 MHz. The critical path was
  `io_in_control_0_propagate -> pe_0_0 -> pe_1_0 -> pe_2_0 -> pe_3_0 -> io_out_c`, ~2000 ps:
  Gemmini's Processing Element passes the control signals (dataflow, propagate, shift, id, last,
  valid) through COMBINATIONALLY (`out = in`), so directly abutted Processing Elements chain N of
  them into one cycle. At 16x16 that chain would be 16 deep; at 128x128 catastrophic. It is
  structural, not wire. **Fix:** a pipeline register on every Processing Element boundary (all
  threaded signals), which is exactly what Gemmini's own Mesh does per tile, and with tileRows=1
  that is a register per Processing Element hop. The direct-abutment cluster was therefore
  MISSING registers the native architecture has. Every hop becomes register -> wire -> PE ->
  register, the path collapses to one Processing Element's internal path, and because every
  signal is delayed uniformly per hop the systolic wave stays coherent with no control
  compensation. Implemented in `gen_cluster_int.py` (registered boundaries).
- **Corner-flat macro libraries.** The abstract's per-corner libs barely differ (the same
  `propagate` passthrough arc reads 238.6 / 236.9 / 235.9 ps at ss / tt / ff), so any path that
  runs THROUGH a macro reads at roughly one corner regardless of which corner is asked for. The
  unregistered cluster's "typical" number (479 MHz) equalled its slow-corner number for this
  reason. Consequence: a macro's true typical-corner behavior must come from its own
  standard-cell STA (the Processing Element's 1.04 GHz), not from a parent reading the flat lib.
  Known characterization limitation of the abstract flow.
- **Macro clock-tree balancing (hold).** Once the cluster had ~960 real boundary flops, CTS hold
  repair blew its buffer budget (RSZ-0060, 1148 buffers, still -92 ps). The macro lib carries its
  internal clock insertion delay (`min/max_clock_tree_path`), but the cluster CTS balances only
  the standard-cell flops, not the macro clock pins, so macro-internal registers see a LATER
  clock than the flops driving them and those paths violate hold. Hold does not affect the setup
  Fmax being measured, so CTS timing repair is skipped for the measurement (as the FP cluster
  did). Silicon fix (follow-on): macro-aware clock balancing, i.e. CTS balancing to the macro
  clock pins using the lib's clock_tree_path latency.
- **Result (registered boundaries):** the 4x4 integer cluster closes at **692 MHz slow-corner**, up from 474 MHz unregistered and within 12 MHz (~24 ps, one boundary flop plus abutment wire) of the Processing Element macro's own 704 MHz. The hierarchy holds the Processing Element's frequency. True typical-corner is ~1.0 GHz (the PE's real 1.04 GHz minus the hop penalty); the direct cluster read of 742 MHz typical is depressed by the corner-flat macro lib and is a characterization artifact. Recipe for every level above: register every macro boundary.
- **Measured typical corner (flat re-harden, closes the inference):** to verify the "~1.0 GHz
  typical" inference without the corner-flat macro lib, the same registered 4x4 cluster was
  hardened FLAT (real Processing Element RTL, no black box) and timed on real cells:
  **1.01 GHz typical (990 ps), 670 MHz slow-corner.** So the assembled cluster holds over 1 GHz
  typical, measured. It also confirms the artifact: the macro-based cluster read 742 MHz typical
  purely because of the corner-flat lib; the real number is 1.01 GHz. Rule going forward: quote a
  hierarchy level's typical-corner Fmax from a flat re-harden (or properly per-corner macro libs),
  never from a parent reading the flat abstract.
- **A macro's pins must be on the track grid in its OWN frame (surfaced at rung 3).** Placing
  the C1 cluster into the 16x16 Tile failed at macro placement (MPL-0005: could not align a
  Metal 5 pin with the track grid). Metal 4 and Metal 5 are right-way-on-grid-only layers, so
  `place_macro` can only snap a macro's origin to keep its pins on-grid if ALL its pins already
  share the track grid in the macro's own coordinate frame. The PE aligner snaps pins, so placing
  PEs into C1 worked. But C1's own boundary pins were derived as `2.0 + idx x 21.647 + lx`, and
  since neither 2.0 nor the pitch is a multiple of the 0.048 track pitch, C1's pins carried
  different fractional offsets per column: no single origin snap could align them. C2 and C3
  inherit the same flaw. **Fix:** both level pin generators now snap every boundary pin to the
  track grid in the level's own frame (x for the Metal 5 vertical pins, y for the Metal 4 `a`
  pins), exactly as the PE aligner does; the <=0.024 um displacement is absorbed by the abutment
  wire within the 0.096 um pad. It costs one C1 re-harden (its abstract had the off-grid pins
  baked in) and makes every rung above placeable by construction.
- **Rung 3 (16x16 Tile, 4x4 of C1 macros), first confirmed facts:** with on-grid C1 pins the
  macro placement passed (MPL-0005 = 0) and all 1920 aligned boundary pins placed cleanly
  (PPL-0070 = 0). **Place peak memory 1.08 GB for 256 Processing Elements**, versus 52 GB for the
  flat 1024-PE floating-point Tile that first hit the memory wall: the hierarchy memory thesis
  holds at this rung (each level sees only <= 16 black-box macros plus abutment glue). Built by
  the generic tiler; C3 (64x64) and the 128x128 Mesh are generated from the same tool with all
  pins verified on-grid (0/7680 and 0/15360 off-grid). Fmax pending route/finish.
- **Rung 3, two more macro-abstraction findings (from the real placed geometry, not inference):**
  (a) *The abstract's obstruction merging buried the macro's own pins.* `write_abstract_lef`
  merges a dense row of short edge stubs into one bounding band; C1's Metal 5 band covered its
  own boundary pin `io_in_b_0[0]` except a 0.053 um sliver, with a Metal 6 band directly above, so
  the C2 router found no access point (DRT-0073) on two macros where the C2 power-grid phase
  closed the last sliver. Fix: `carve_pin_obs.py` subtracts every io pin's own bbox from the
  same-layer obstructions after abstract generation (safe: that region is the pin's metal, where
  the parent connects), giving a clean same-layer landing; 1111 rects carved around C1's 480
  pins. Applied to every rung's abstract chain. (b) *Power straps must live above the macro's
  layers.* A C2 Metal 5 strap ran in the same column as a C1 Metal 5 signal pin. Each rung's grid
  now uses only layers above its macros' pin layer (PE M5 -> C1 M5/M6, pins M6 -> C2 M7/M8, pins
  M8 -> C3 M9, pins M9), and ASAP7's upper metals have discrete legal width tables (Metal 7:
  0.032/0.160/0.288/0.416/0.544 um), so widths must come from the table (PDN-0114 otherwise).
- **Why PE->C1 abutment worked but C1->C2 did not (the actual DRT-0073 mechanism):** macro pins
  need a VIA access point. The PE was capped at Metal 5 with no Metal 6, so the parent's via-up
  from every Metal 5 pin was free. C1 has Metal 6 (its power straps), and `write_abstract_lef`
  merged those into a band reaching down to y=0.064 over C1's Metal 5 boundary pins although the
  real straps sit >1.3 um away; with the Metal 4 band squeezing via-down too, the pin had no via
  landing. Carving only the same layer could not help. Fix: `carve_pin_obs.py` now also carves a
  via-landing box on the adjacent layers, but only where the block's REAL metal (read from its own
  routed DEF) is provably absent, so it undoes the over-merge without exposing real metal.
- **The real DRT-0073 root cause at C2 (confirmed from C1's routed DEF, not the abstract):**
  the "obstruction" over C1's boundary pin was REAL metal: C1's clock net ran on Metal 6 along the
  bottom edge (y 0.108 to 0.308, 15 um long), the pin's own net went straight up through a VIA56 to
  Metal 6 at the pin, and neighbouring pin nets ran on Metal 6 / Metal 4 along the edge. C1's
  signal routing had never been layer-capped, so the router used Metal 6, the exact layer the
  parent needs for via-up access. The Metal-5-capped PE had no Metal 6 at all, which is why
  PE->C1 abutment worked. Rule for every rung: signal routing capped at Metal 5 (all levels' signal
  pins are Metal 4/5), power on Metal 6 and up ascending per rung. The DEF-verified carve then
  only has to undo the abstract's over-merge, never expose real metal. Cost: one C1 re-harden.
- **Sliver pins make access a coin flip (found while re-hardening C1):** the PE's `clock` pin is a
  0.024 x 0.084 um Metal 5 sliver on the PE bottom edge, never grown into a landing pad (the
  abstract step only grew `io_out_*`), sitting 0.3 um from `io_in_b[0]`. Both failed pin access
  together on two PEs whenever placement put the clock buffer awkwardly; the earlier 697 MHz run
  had simply been lucky. Fix: the abstract step now grows the clock stub into a landing pad like
  the outputs, and the pin-access checker flags any pin narrower than 0.05 um as fragile.
  Also a lesson on shortcuts: reusing placement/CTS from a run made under a different routing
  constraint carried that run's placement into the retry; placement is not constraint-independent.
- **Tool: geometric pin-access checker (`check_pin_access.py`), so pin access is verified BEFORE
  routing.** Input: the parent's post-floorplan DEF (macros placed, grid generated, parent pins
  placed) and the child's abstract LEF. For every pin of every macro instance it samples via-sized
  (0.11 um) landing windows along the pin's escape axis on the layer above and below, checking each
  against the child's own obstructions, the parent's grid shapes and the parent's pins, plus a
  same-layer approach test; a pin is accessible if ANY mode has a clear window (a first, stricter
  version demanded the whole landing box be clear and wrongly flagged 552/1920 pins on a floorplan
  the router had fully routed). Calibrated on that working C1 floorplan: 0/1920 flagged. It also
  warns on sliver pins narrower than 0.05 um (the PE clock stub). Wired as a gate after floorplan
  in the C2/C3/Mesh runners: a pin-access problem now surfaces in ~1 minute, not after a failed
  route. Direct descendant of the earlier "check the geometry instead of routing blind" idea.
- **C1 rebuilt with all fixes, no frequency cost:** fresh uncapped placement + Metal 6 edge
  blockage + on-grid pins + carve: **697.7 MHz slow-corner** (identical to the pre-fix 697.4),
  16-violation floor, and the carve now reports **416 adjacent-layer via landings** (every one of
  the 416 vertical Metal 5 pins has a clear Metal 6 landing above it; before the blockage, 0).
  The pin-access checker, calibrated to 0/1936 on this design, gates C2's floorplan next.
- **Mesh power grid (decided, untested until the Mesh runs):** the C3 macros expose Metal 9 pins
  and ASAP7 has no Metal 10, so the top rung cannot use the "straps above the macro" pattern. The
  Mesh uses Metal 9 straps with the SAME pitch/offset as C3 (8 um / 2 um), which land exactly on
  both C3 columns' pin straps (right-column origin 1688 = 8 x 211) with matching net order, and
  connects by same-net overlap the way C1's Metal 5 straps met the PE's Metal 5 pins; the macro
  via-connect is dropped (nothing to via to). If pdngen objects, the Mesh floorplan fails fast.
- **Rung 3 gate verdict, and its correction:** with the rebuilt C1 abstract, the pre-route
  pin-access checker passed every macro pin of the 16x16 Tile: 7696/7696 accessible (16 C1
  instances x 481 pins). Twenty minutes later the router refused the same floorplan (entry 9).
  The gate was passing for the wrong reason: its planar same-layer test counted as access on
  its own, which almost never fails. A checker is only as good as its calibration against the
  tool it stands in for; the corrected one is calibrated against both a router pass and a
  router fail (entry 9).

## 9. The router refused a pin the checker had passed: abstract bloat and the wide-neighbour rule

C2 got through floorplan, the pin-access gate, placement and clock tree synthesis, then global
route stopped at pin access: `No access point for blk_0_0/clock` and `blk_3_0/clock`. The
first read ("two corner blocks") was wrong on two counts, and both were worth learning.

- **The router reports one failing pin per unique instance, not per pin.** OpenROAD's detailed
  router groups macro instances by (master, orientation, offset modulo the track pitches);
  here rows 0-2 share a class represented by `blk_0_0` and row 3 one represented by `blk_3_0`
  (23 unique instances = 2 macro classes + 21 cell types). So the clock pin was inaccessible on
  all 16 blocks, and the `io_in_b_0[0]` failure from the previous attempt was still there,
  hidden behind the alphabetically-first `clock`. Any single DRT-0073 line means "at least this
  pin on every instance of this class, possibly more".
- **Reproduce the router's verdict in one minute, then bisect the abstract.** Pin access alone
  (`pin_access` on the post-CTS database with the same layer range and pre-route hook) runs in
  ~20 s. Removing whole object classes from the parent (power grid, standard cells, the Metal 6
  edge obstruction, level pins) changed nothing, so the blocker had to be inside the child's
  abstract. Six edited copies of the abstract, run in parallel, isolated it: stripping the
  abutting Metal 5 obstruction did nothing; clearing the Metal 4 below did nothing; deleting the
  sliver sub-rectangle did nothing; only a WIDE Metal 6 clearing (+-0.35 um around the pin,
  against my carve's +-0.06 um) freed the pin.
- **Root cause: `write_abstract_lef` bloat plus the width-dependent spacing rule.** The
  abstract merges the child's small Metal 6 stubs into one band (2.8 um x 0.32 um at the bottom
  edge) even though C1's routed design has NO Metal 6 anywhere in the 0.4 um edge strips (checked
  in its DEF: zero segments, zero Metal 5-to-6 vias). The router treats that band as a wide
  neighbour and applies the wide-metal spacing table, so a via landing hemmed in by 0.06 um on
  each side is illegal although the real metal it stands for is 0.3 um away. The carve had two
  faults: it only handled `io_*` pins (the clock pin's landing was never carved, the same
  omission fixed in the checker a day earlier) and it was sized for real metal, not for the
  bloated band's spacing.
- **Fix (no C1 re-run needed):** the carve now covers every signal pin, opens a landing of
  +-0.35 um laterally and the full 0.40 um strip inward, and subtracts the child's REAL metal
  (expanded by a 0.05 um halo) instead of giving up on a pin when any real metal touches the box
  (481 pins, 920 landings, 42 fully covered by real metal). With the re-carved abstract the
  router's pin access completes on all 7696 pins. The abstract is read at floorplan, so C2
  restarts from floorplan with synthesis kept.
- **Checker corrected and calibrated against the router:** access now means a clear via window
  on the layer ABOVE the pin (0.30 um across the escape axis, so a 0.216 um-wide clearing fails
  like it does in the router, 0.11 um along it) and no parent grid metal on the pin; a planar
  approach or a from-below via no longer count on their own (the layer below a boundary pin is
  inside the child; the router never used it). Calibration set and result: the narrow-carve
  abstract must flag the pins the router rejected (it does: `clock` and `io_in_b_0[0]`, both
  "child OBS M6", plus the many other narrow landings the router would only have reported one
  at a time), the wide-carve abstract must pass everything (0/7696), the router-routed C1
  floorplan must still pass (0/1936). Two bugs surfaced on the way, both by calibration and
  neither by reading the code: the from-below via counting as access, and the across/along
  window extents swapped.
- **Kept for later:** the clock pin was auto-placed by the flow 0.084 um from an `io_in_b_0[12]`
  wire in the densest pin column; moving it into the empty inter-column channel also passed. If
  access proves fragile again, place each level's clock pin explicitly in the channel.
- **Next wall, one stage later (same C2 restart):** with the re-carved abstract, pin access and
  global route passed (6742 nets, 26.8 mm), then the post-global-route incremental repair hit the
  buffer cap (RSZ-0060). Same root cause as the CTS hold-repair skip: each macro's internal clock
  insertion is not balanced against the parent's tree, so thousands of macro-boundary paths look
  hold-violating; at C1 (16 PEs) the repair fit in 114 s, at C2 (16 clusters x 481 pins) it
  overflowed. `SKIP_INCREMENTAL_REPAIR=1` at C2/C3/Mesh, restart from route with placement and
  CTS kept (legitimate here: no routing constraint changed, only a repair pass was removed).
  Macro clock-tree hold balancing stays the silicon follow-on; setup Fmax is unaffected.
- **RESULT, rung 3 (16x16 Tile, 256 PEs as 16 C1 macros), 2026-09-19 13:59:** routed and
  finished. **640.1 MHz slow-corner** (period_min 1562 ps against 697.7 MHz / 1433 ps for C1),
  **4 DRC violations** (two Metal 5 spacing fragments at one bottom-row pin, two Metal 7 nicks
  against the power straps; the same abutment-junction class as C1's 1007, at 1/250 the count),
  detailed route 5 min 53 s at 7.8 GB peak, 8 iterations. Worst path: C1 output register ->
  2 um channel -> next C1's edge PE boundary register (blk_0_0 -> blk_1_0), i.e. the block-to-
  block hop the ladder was designed around; the 8% loss versus C1 is the price of two macro
  boundary crossings evaluated through corner-flat abstract timing libraries, so the true
  typical-corner number for this level needs a flat re-harden like C1's (deferred). The GDS
  merge still exits non-zero (the abstract has no GDS cell; the layout database and DEF are
  complete), the known gap to close once the ladder is done. Chain to C3 fired automatically.

## 10. Bus planning: pre-drawing the abutment wires (a clean negative result)

- **Idea (Sam's, 2026-09-19):** at a tiled level nearly every net is a straight point-to-point
  wire between pin-aligned pads (about 19,000 of C3's 20,000 nets), so why pay the detailed
  router's DRC-aware search for them? Draw them ourselves at pad width and leave the router
  only the clock tree. Expected: faster routing at C3/Mesh and the end of the rectangle-only
  notches (a pad-width wire has no step into the pad).
- **Built (`preroute_abutment.tcl`, a pre-global-route hook):** for every two-terminal net whose
  pads share a track, one FIXED segment at pad width covering both pads; a non-default width
  rule carries the 0.096 um; the router owns everything else. Two flow knobs were needed: port
  buffering off (`DONT_BUFFER_PORTS`, or every boundary link becomes two nets through a Metal 1
  buffer in the channel), and antenna repair skipped (it crashes on the mix of fixed wires and
  guides, and ASAP7 has no antenna diode anyway); plus a pre-detailed-route hook that re-reads
  the guide file, because reloading the database with fixed wires present leaves
  `grt::have_routes` false and detailed route refuses to start.
- **Measured on C2 (same design as entry 9's 640.1 MHz / 4 DRC / 5 min 53 s):** 4320 nets drawn
  (all 2880 abutment nets + 1440 of 1920 boundary links); route **7 min 34 s** (slower), **34
  DRC** (worse: Metal 5 spacing and end-of-line where the router's remaining nets meet the fixed
  wires), 6.8 GB (7.8 before), **639.4 MHz** (identical).
- **Why it does not pay:** the detailed router's time is set by the design's size, not by the
  number of nets it owns: it still builds the full grid graph and checks every shape (our fixed
  wires included) in every iteration. And the notch problem it targeted had already fallen from
  1007 to 4 by C2 without it. Kept in the repo as a working tool and an honest negative.
- **One real finding from it:** 481 boundary links were NOT pin-aligned. The macro placer snaps a
  block origin to the manufacturing grid (row/column 3 landed at 305.04 um) while the pin
  aligner snapped the nominal 305.0 um the other way (304.992): one full track apart. The tiler
  should use a block pitch that is a multiple of the 0.048 um track (channel 2.04 um, not 2.0)
  so nominal and snapped positions coincide. The router absorbs the jog today, so it is not
  blocking; it goes into the next rebuild.

## 11. Rung 4, the 64x64 (C3): routed, and what 1 807 residual violations are made of

- **Result (2026-09-19 18:01):** 16 C2 macros (4096 PEs) on a 1684 um die, routed and finished.
  **578.5 MHz slow-corner register-to-register** (period 1729 ps; C2 640, C1 698). The flow's
  headline "413.5 MHz" is the all-paths number: input/output-port paths measured against an
  ideal clock at the port while the registers see a ~950 ps propagated clock insertion (a
  30-buffer tree across 1684 um), a block-level constraint artifact that was small at C2's
  416 um and would vanish inside a parent with a real clock tree. Worst real path: C2 -> C2
  horizontal hop (blk_2_0 -> blk_2_1), clock skew between macros included. Detailed route
  41 min at 21.9 GB peak on an idle machine, 8 iterations, 29 766 -> 1 807.
- **Three attempts to get there:** attempt 1 was killed by the kernel out-of-memory handler
  in the last iteration (the other session's ~21 flow jobs held 41 GB of 62); attempt 2 died
  with the other session's jobs at the same second (a blanket kill from that session). A
  30-second memory alarm never saw the first: the spike lands between samples. The route-only
  restart now waits behind a 30 GB memory gate, and the lesson for the machine is that two
  flow sessions cannot share it blind.
- **What the 1 807 are (from the DRC report and the routed geometry):** 1 695 of them on
  Metal 5 in five bands (top edge, bottom edge, the three inter-row channels), i.e. the
  vertical abutment junctions. 1 143 spacing, 253 end-of-line, 37 rectangle-only: the C1 notch
  family. 269 "shorts" of a wire against the child's obstruction inside the pad's own footprint
  (0.011 um slivers at local y 0.096-0.107: an abstract artifact, cosmetic). And **70 real
  slivers of one bit's Metal 5 riser over the neighbouring bit's pad** (0.012 um): e.g. net
  cc_1_0_8[7] rises on the track at x 221.148, jogs on Metal 6 into its own pad at 220.956,
  but that riser track is the left edge of io_in_d_8[8]'s pad. Cause: bus pads at 0.240 um
  pitch on a 0.048 um track grid (two-track pads, three free tracks between, and the jogs
  around the power straps consume them). Not fixable by routing; the geometric fix is the
  one-track-wide pin already logged in entry 6, or zero-channel abutment, both a re-harden
  from the PE up.
- **Disposition:** OPEN. Accepting as at C1 gives a finished 4096-PE layout with a documented,
  well-understood residual; fixing means rebuilding PE -> C1 -> C2 -> C3 (about half a day
  of runs) with narrower pins.

## 12. Why every hierarchical "typical" number was really the slow corner (found, fixed)

- **Symptom:** the flat C1 re-harden gave 1.01 GHz typical, but typical-corner timing of any
  level built from abstracts barely beat the slow corner (C2: 1465 ps typical vs 1562 slow; C3:
  1682 vs 1729), while the flat PE showed a 31 percent corner gap. The earlier note "abstract
  libraries are corner-flat" described the effect without the mechanism.
- **Root cause (traced arc by arc):** the C2 hop's two macro arcs did not move with the corner
  (C1 clock-to-output 348.8 ps slow / 349.7 typical; input setup 1112 / 1029, the typical one
  LARGER). One level down, the PE abstract's `propagate -> out_c[7]` arc is 1110 / 1108 / 1107 ps
  and `clock -> out_c[7]` 1277 / 1275 / 1274 ps at slow / typical / fast: only the slew tables
  differ. A typical clock-to-output longer than the PE's whole typical period is impossible, so
  the model writer, run as `write_timing_model -scene <corner>` for each corner inside ONE
  multi-corner session (ORFS generate_abstract), writes the slow corner's delays into every
  scene's library. Every slow-corner result in this log stands; every hierarchical typical
  number before today was meaningless.
- **Fix (`write_corner_models.sh`):** write each corner's model in its own single-corner session
  (only that corner's cell libraries and the children's corner-correct models loaded), bottom-up.
  The same PE arc becomes 853 ps at typical. Costs a minute per level, no re-hardening.
- **True typical ladder (2026-09-19 20:10):** C1 4x4 **1.044 GHz** (958 ps; the flat re-harden's
  1.01 GHz confirms the model), C2 16x16 **949 MHz** (1053 ps), C3 64x64 **853 MHz** (1172 ps).
  Slow corner unchanged: 698 / 640 / 578 MHz. The ~100 ps lost per rung at typical matches the
  measured inter-macro clock skew (86 ps at C2, ~200 ps at C3), which is what the clock-balance
  experiments target next; the PE's accumulate recurrence alone would allow 546 ps.
- **Lesson:** a model is only trusted once one of its arcs has been checked against the flat
  design it stands for; the flat C1 typical was that check, and it took a day to act on it.

## 13. Over 1 GHz at the SIGN-OFF corner: the threshold-voltage flavour, not the supply

- **Question (Sam's, 2026-09-19):** what voltage is this running at, would more volts be faster,
  and is that reasonable? Answer on the supply: the flow signs off at ASAP7's three characterized
  points, slow 0.63 V / 100 C, typical 0.70 V / 25 C, fast 0.77 V / 0 C, so every "slow corner"
  number in this log is 0.63 V. Raising the supply would help (delay falls roughly with
  1/(V - Vt)), but the 0.77 V library is also fast-process and 0 C, so it is not the same chip
  with more volts, and anything above it would need re-characterizing the cells outside the range
  they were fitted for. Not defensible in a predictive Process Design Kit; not used.
- **The legitimate lever: ASAP7 ships RVT / LVT / SLVT (Regular / Low / Super-Low Threshold
  Voltage) flavours of every cell at the SAME corners, and the flow had only ever used the
  slowest.** At the slow corner an INVx2 is 9.25 ps in RVT, 7.42 in LVT, 6.25 in SLVT. Spending
  fast cells on a timing-critical datapath is standard practice; the systolic array is exactly
  that. One variable (`ASAP7_USE_VT = SLVT`) re-hardens the whole Processing Element.
- **Result (same flow, same constraints, same day):**

  | | RVT (as built) | SLVT | delta |
  |---|---|---|---|
  | Fmax, slow corner | 704.3 MHz | **1163.5 MHz** | **+65 %** |
  | internal accumulate recurrence, slow | 818 ps | 511 ps | -38 % |
  | internal accumulate recurrence, typical | 546 ps | 374 ps | -31 % |
  | cell area | 194.7 um2 | **177.3 um2** | -9 % |
  | instances | 3259 | 3223 | -1 % |
  | total power, slow corner | 1.34 mW | 1.98 mW | +48 % |
  | leakage, slow corner | 2.18 uW | 82.3 uW | 38x (4 % of total) |
  | routed violations | 4 | 11 | - |

- **Why it beats the 32 percent cell-level delta:** the critical path is a chain of ~64 gates, so
  the per-gate gain compounds, and a faster library also needs less upsizing and buffering to hit
  the same target, which is why the SLVT Processing Element came out SMALLER as well as faster.
  Leakage grows 38x but is still 4 percent of total power at this activity, and the array is a
  duty-cycled compute block, so this is the right trade.
- **What it means for the project:** 1 GHz stops being a typical-corner story. The Processing
  Element signs off at 1.16 GHz slow-corner, so with the per-rung hierarchy loss measured at
  typical (about 100 ps per level, mostly inter-macro clock skew, entry 12) an SLVT ladder should
  hold roughly 950 MHz to 1 GHz slow-corner at the 16x16 Tile and stay near 900 at 64x64. That is
  the case for re-hardening the ladder in SLVT, which is also the rebuild the one-track-pin fix
  (entry 11) wants. One flow bug on the way: the constraints hardcoded the RVT input driving cell
  (`BUFx4_ASAP7_75t_R`), which does not exist in an SLVT library; it now follows the primary
  flavour, so any flavour works and RVT runs are unchanged.

- **Multi-threshold variant, and why pure SLVT still wins:** a second run with `ASAP7_USE_VT =
  RVT SLVT` (Regular primary, Super-Low available to the optimizer) let the tools spend fast
  cells only where timing needed them. They chose 1163 Super-Low cells against 620 Regular
  (65 percent), and landed at **1041.8 MHz** slow-corner, 189.1 um2, leakage 65.7 uW: most of
  the gain, most of the leakage. Pure Super-Low is 12 percent faster (1163.5 MHz), 6 percent
  smaller (177.3 um2) for 25 percent more leakage than that, and leakage is only about 4 percent
  of total power here, so the whole-datapath Super-Low build is the right choice for the array.
  Multi-threshold would be the right choice for a block with a few critical paths in a sea of
  slow logic, which is exactly what the array is not.
- **Internal accumulate recurrence, per corner (single-corner models, entry 12 method):**
  Regular 818 / 546 / 398 ps at slow / typical / fast, multi-threshold 552 / 394 / 310,
  Super-Low 511 / 374 / 301. The Super-Low Processing Element's typical recurrence of 374 ps
  means the CELL LIBRARY is no longer what holds the array back: at 1.16 GHz slow-corner the
  limit moves to the hierarchy assembly (entry 12) and the clock tree.

## 14. Clock balancing at the Tile: measured, and it is not where the rung loss lives

- **Hypothesis (from entry 12):** the ~100 ps lost per hierarchy rung is inter-macro clock skew,
  so a better clock tree should recover most of it.
- **Experiment:** two 16x16 Tile re-runs with the clock tree clustered onto the 16 macro pins
  (2x2 sink clusters, 160 um cluster diameter, buffers spaced 80 um), one without and one with
  the flow's clock-net wire repair, against the shipped baseline.

  | | baseline | clustered | clustered + repair |
  |---|---|---|---|
  | setup skew | 101.8 ps | 96.0 ps | 93.8 ps |
  | Fmax, slow corner | 640.1 MHz | 645.8 MHz | 646.7 MHz |
  | clock buffers | 21 | 3 | 21 |
  | routed violations | 4 | 4 | 4 |

- **Reading:** skew moved 8 ps and the period moved 14 ps, so skew does convert into frequency
  roughly one for one, but the knobs only reach 8 ps of the 94 that are there. The hypothesis
  survives in the sense that the skew is worth about 90 ps, and dies in the sense that CTS
  (Clock Tree Synthesis) settings cannot get it: an automatic tree over 16 macro pins on a
  416 um die keeps a bounded imbalance. Recovering it needs a structurally balanced tree, a
  hand-drawn H-tree to the macro grid with matched branch lengths, which the fixed-wire
  machinery from entry 10 can draw. That is the next clock experiment, and it matters more after
  the Super-Low re-harden, where the same 94 ps is a larger share of a shorter period.
- **Cheap win banked:** the clustered-with-repair settings are free (same area, same violations,
  +1 percent) and go into the rung configs.

## 15. The SLVT ladder rebuild (PE to 64x64), and three failures it surfaced

Rebuilt the whole ladder on the Super-Low Threshold Voltage library (entry 13), same geometry,
plus the banked clock settings (entry 14) and corrected single-corner timing models (entry 12).
Results as they landed, against the Regular-Threshold ladder:

| rung | Regular Vt, slow corner | Super-Low Vt, slow corner | violations RVT -> SLVT |
|---|---|---|---|
| Processing Element | 704.3 MHz | 1163.5 MHz | 4 -> 11 |
| C1 4x4 (16 PEs) | 697.7 MHz | **1178.7 MHz** | 1007 -> **0** |
| C2 16x16 (256 PEs) | 640.1 MHz | **1066.7 MHz** | 4 -> 77 |
| C3 64x64 (4096 PEs) | 578.5 MHz | (running) | 1807 -> ? |

- **C1 came out completely clean.** The 1007 Metal 5 rectangle-only notches of entry 6, which
  survived three attempted fixes and 60 router iterations, are simply absent: the route converged
  1720 -> 829 -> 766 -> 9 -> 0. Not claimed as understood. The geometry is identical, so the
  difference is the Super-Low Processing Element's own pin metal and the router's resulting
  choices. Worth a dedicated comparison later; recorded now as an observation.
- **Failure 1, hold repair at C1 (RSZ-0060):** faster cells make every hold path shorter, so the
  post-global-route repair found 472 violating endpoints, inserted 1188 buffers and hit the cap.
  Same cause and same fix as C2/C3 in entry 9: `SKIP_INCREMENTAL_REPAIR = 1`. Hold balancing
  across macro clock trees remains the silicon follow-on.
- **Failure 2, clock-net wire repair broke legalization at C2 (DPL-0036):** the flow's
  `-repair_clock_nets` inserts buffers mid-wire, and at 92 percent utilization one landed over a
  macro where the legalizer had no site. Dropped it from the rung configs; the clock experiment
  (entry 14) had already shown the variant without it costs nothing (645.8 vs 646.7 MHz).
- **Failure 3, the level clock pin moved to a bad edge (gate caught it):** left to the flow, the
  Super-Low C2's clock port landed on the LEFT edge (Metal 4) instead of the bottom (Metal 5),
  directly over the block's own Metal 5 clock riser, and the pin-access gate failed all 16
  instances at C3 with "UP = child OBS M5". This is entry 9's failure exactly, one level up and
  caught before routing instead of after an hour of it. Fix: place each level's clock pin
  explicitly, on-track, in the empty channel between block columns 0 and 1 on the bottom edge
  (C2 at x 102.012, C3 at x 419.004), which is the "kept for later" note from entry 9 now done.
  C3's gate then passed 0 of 30736.
- **Reading:** the gate has now paid for itself twice, and every one of these three failures is a
  second-order consequence of changing the cell library, none of them a timing problem. That is
  the honest shape of a library swap in a hierarchical flow.

## 16. Entry 6 re-opened and SOLVED: the 1007 notches were hold-repair buffers, not pad geometry

The Super-Low-Vt C1 routing to zero violations (entry 15) did not fit entry 6's root cause, which
said the notches were an unavoidable consequence of a minimum-width wire meeting a wide macro pad.
Pad geometry does not change with the cell library, so something else had to be different.

- **What was different:** the Super-Low run had `SKIP_INCREMENTAL_REPAIR = 1` (added because faster
  cells overflowed the hold-repair buffer cap, entry 15). The original Regular-Vt C1 had run hold
  repair to completion: **"Inserted 935 hold buffers"**, on a block whose nets are almost entirely
  the 960 vertical abutment nets. A hold buffer on an abutment net splits pad-to-pad into
  pad -> buffer -> pad, so the router must run minimum-width wire into the channel and back into
  both wide pads. Every one of those junctions is a step on a rectangle-only layer.
- **Control experiment (`cluster_int4_norepair`, identical Regular-Vt design, hold repair off):**

  | | violations | trajectory | Fmax, slow corner |
  |---|---|---|---|
  | Regular Vt, hold repair ON (entry 6) | 1007 | flatlined over 60+ iterations | 697.7 MHz |
  | Regular Vt, hold repair OFF | **16** | 1778 -> 886 -> 815 -> 16 | 696.2 MHz |
  | Super-Low Vt, hold repair OFF | **0** | 1720 -> 829 -> 766 -> 9 -> 0 | 1178.7 MHz |

- **Conclusion: 1007 -> 16 is the hold buffers, 16 -> 0 is the faster library**, and setup Fmax is
  unchanged (696.2 vs 697.7 MHz, within noise). The remaining 16 in the middle row are 10 shorts
  and 6 cut-spacing, a different and much smaller family.
- **What this cancels:** entry 6's "true fix for later" was to re-harden the Processing Element
  with one-track-wide pins, or move to zero-channel abutment, both expensive rebuilds. Neither is
  needed. The fix is a flow setting, and the honest caveat is the one already on the record: hold
  is not signed off at any rung, because the macros' internal clock trees are not balanced against
  the parent's. That was already the known follow-on; it now also owns the violation count.
- **Method note worth keeping:** the anomaly was not a result anyone asked about, it was a number
  that did not fit the stated cause. Chasing it cost one 7-minute control run and overturned an
  entry that had stood for two days with three failed fixes behind it.

## 17. Flat validation of the Super-Low-Vt numbers

Entry 12's lesson was that a timing model is only trusted once one of its arcs has been checked
against the flat design it stands for. Repeating that check on the new library: a flattened
Super-Low-Vt C1 (no macros, the 16 Processing Elements synthesized as plain logic).

| | slow | typical | fast | violations |
|---|---|---|---|---|
| flat Super-Low C1 | 926.5 ps (1079 MHz) | 675.4 ps | 545.0 ps | **0** |
| macro-assembled Super-Low C1 | 848.4 ps (1179 MHz) | 626.3 ps | 513.5 ps | 0 |

- The two are independent implementations (the flat one has no macro channels and its own
  placement), so this is a sanity band, not an identity. They agree within about 8 percent, and
  both now show a real corner spread of roughly 1.7x from slow to fast. Before entry 12's fix the
  "typical" number sat on top of the slow one, which is what made it worthless.
- The macro-assembled version reads about 8 percent better than the flat one. Being optimistic in
  the hierarchy is the direction that matters for honesty, so the number to quote for the ladder
  is the one measured at each rung with its own corrected models, and the flat design is the
  cross-check that those models are not fantasy. The same relationship held on the Regular-Vt
  library (flat 990 ps typical, macro-assembled 958).
- The flat Super-Low C1 also routed to zero violations, consistent with entry 16.

## 18. RESULT, rung 4 on the fast library (and a claim I had to withdraw)

The first Super-Low 64x64 run finished at 1719 violations from a first pass of 4255, against the
Regular-Vt run's 1807 from 29766, and I wrote that up as a 7x cleaner first pass from the faster
library. **That was wrong, and entry 19 is why:** that run had almost no clock tree (7 repeaters,
969 ps of skew), so there was barely any clock metal in the channels for the router to work
around. Re-run with a proper clock tree, the same design starts at **29474**, within one percent
of the Regular-Vt run's 29766. The library does not make this rung easier to route; my broken
clock did.

The honest comparison at this rung is in the results table at the top of this document, and the
final Super-Low numbers are appended below once the corrected run completes.

## 19. Clock settings do not transfer across die sizes (a mistake I made, caught by a number that did not fit)

- **What I did:** entry 14 measured clustered clock-tree settings at the 16x16 Tile (416 um die),
  found them free and slightly better, and banked them. I then wrote the same line into the 64x64
  and Mesh configs without re-deriving anything. Those settings also dropped the flow's clock-net
  wire repair, because at the Tile that repair had broken legalization (entry 15, DPL-0036).
- **What it cost:** the Super-Low 64x64 came back with a register-to-register period of 1999 ps
  (500 MHz) when its own Tiles are 937 ps parts, and with a corner spread compressed to 1.23x when
  every other level shows about 1.7x. Both are signatures of something that is not cell delay.
  Measured: **969 ps of clock skew with 7 clock repeaters**, against 243 ps with 82 repeaters on
  the Regular-Vt 64x64 built with the flow default. Over a 1684 um die the clock nets had no
  buffering at all, so skew ate more of the cycle than the logic did.
- **Why the Tile did not show it:** at 416 um the same unbuffered tree gives -124 ps of skew with
  3 repeaters, which is harmless (and slightly helpful in the setup direction), so the Tile
  measurement was correct and simply did not generalize. A clock tree is a spatial structure: its
  settings are a function of die size and sink spread, not of the design family.
- **Fix:** the flow default (which includes clock-net repair) is used at the 64x64 and the Mesh,
  with the reason written into both configs so the next person does not re-import the Tile numbers.
  The 64x64 is re-running from clock-tree synthesis; its earlier abstract and the Mesh run built on
  it were discarded rather than carried forward.
- **Method note:** the anomaly was visible in a number nobody was looking at (the corner spread),
  three minutes of skew measurement confirmed it, and the cost of NOT looking would have been a
  Mesh, the project's headline deliverable, built on a rung crippled by my own setting.

## 20. The final layout file: merging the macro GDS

- **Symptom, present at every rung since the hierarchy began:** `finish` always exited non-zero
  with `[ERROR] LEF Cell 'PE_256' has no matching GDS/OAS cell. Cell will be empty.` The layout
  database and the routed DEF were complete, so the flow was usable, but the one file you would
  hand to a foundry or open in a layout viewer had a hole exactly where the 16 Processing Elements
  should be. It had been on the follow-on list for days under "GDS merge gap".
- **Cause:** a hardened macro enters the parent as an abstract (a LEF outline plus timing), which
  by design carries no shapes. The final merge step takes the standard-cell library GDS and the
  design, and nothing had ever told it where the macro's own layout lives.
- **Fix:** `ADDITIONAL_GDS` per rung, pointing at the child's `6_final.gds`. Each rung merges its
  own child, and because the child already merged ITS child, the top-level file ends up carrying
  the whole hierarchy's shapes without anything being flattened along the way.
- **Verified on the Super-Low C1:** finish now exits 0 and writes a **9.5 MB merged GDS with 91
  structures**, containing the real `PE_256` layout alongside `PEClusterInt4` and the Super-Low
  standard cells. Before the fix the same file was an outline with empty macro placements.
- Wired into all four Super-Low rung configs, so the 64x64 and the Mesh produce a complete layout
  file as they finish rather than needing a repair pass afterwards.

## 21. Was the banked clock setting even right at the Tile? (no, and it does not matter)

Entry 19 showed the clustered clock settings were ruinous at the 64x64. This asks the narrower
question: at the 416 um Tile, where they were measured, are they actually better than the flow
default on the Super-Low library?

| Super-Low 16x16 Tile | skew | clock repeaters | Fmax, slow | typical | violations |
|---|---|---|---|---|---|
| clustered settings (banked in entry 14) | -124 ps | 3 | 1066.7 MHz | 704.4 ps | 77 |
| flow default | 83 ps | 21 | 1065.4 MHz | 699.1 ps | 83 |

- **They are the same design to within a tenth of a percent** (1.3 MHz of 1066, 5 ps of 700), and
  the default is marginally better at the typical corner. The clustered version's -124 ps of skew
  is not a benefit being exploited; it is a nearly unbuffered tree that happens to be harmless at
  this size, which is exactly why it exploded at four times the die.
- **The +1 percent banked in entry 14 was measured on the Regular-Vt library and did not survive
  the library change.** A tuning result that small was inside the noise of everything else that
  moved, and I carried it forward for two rungs anyway.
- **The clock-net repair that broke legalization (entry 15) did not break it here.** The default
  includes that repair and passed clock-tree synthesis cleanly, so the failure needed the
  clustering AND the repair together, not the repair alone. That removes the reason the override
  existed in the first place.
- **Decision: the flow default is used at every rung.** The rule that survives is not a setting,
  it is entry 19's: a clock tree is a spatial structure, so its settings have to be earned at each
  die size, and a one percent win is not worth carrying across a change of library or of scale.

### RESULT, rung 4 (64x64, 4096 Processing Elements), Super-Low library, corrected clock

| | Regular Vt | Super-Low Vt |
|---|---|---|
| all-paths Fmax as the flow reports it | 413.5 MHz | 532.9 MHz |
| register-to-register, slow corner | 578.5 MHz (1729 ps) | (corner models below) |
| detailed route | 1 h 32 m, 24.2 GB, two restarts | 1 h 23 m, 20.4 GB, clean |
| violations, first pass -> final | 29766 -> 1807 | 29474 -> **1707** |
| merged layout file | (merge failed) | **112.6 MB, 135 structures** |

The two libraries route the same way at this rung, which is the corrected story of entry 18. The
merged layout now contains the whole hierarchy (`PE_256` inside `PEClusterInt4` inside
`PEClusterInt16` inside `PEClusterInt64`), which is the first time this project has produced a
single file holding a complete 4096-Processing-Element layout.

## 22. The Mesh: the top rung is not a placement problem, and the flow did not know that

- **Two questions the Mesh answers.** First, the power grid: the 64x64 macros expose Metal 9 pins
  and ASAP7 has no Metal 10, so the "straps above the macro" pattern that every rung below used
  cannot work at the top. The Mesh uses Metal 9 straps on the same pitch and offset as the macros'
  own pin straps and connects by same-net overlap. That had been flagged as an open design question
  since it was written; **the floorplan built it in 28.6 s with no errors**, so the ladder's power
  plan is complete from the Processing Element to the 128x128 array. Second, pin access at the top:
  **0 of 30724 macro pins inaccessible**, gate clean on the first attempt.
- **Then global placement was killed at 37 GB.** The Mesh contains **four macros and zero standard
  cells**: the macros are hand-placed by grid.tcl and fixed, so there is nothing to place. The flow
  still ran routability-driven and timing-driven global placement across an 11.4 mm2 core, built
  the routing grids that implies, and hit the kernel's limit after 4 m 42 s.
- **Fix:** `GPL_ROUTABILITY_DRIVEN = 0` and `GPL_TIMING_DRIVEN = 0` at this rung, plus a memory
  gate before placement as well as before routing (the earlier gate only protected the route,
  because routing was where memory had always been the problem).
- **The lesson that generalizes:** default flow settings encode an assumption about what a design
  looks like, and a pure-macro top level breaks that assumption. The same reasoning retired the
  clock settings one entry earlier. At each rung the question to ask is not "what settings worked
  below" but "what does this level actually contain".

### The Mesh's placement problem, and reading the tool's source to solve it

Global placement was fixed by switching off routability- and timing-driven modes (above), but
detailed placement then failed twice with `[ERROR DPL-0033]`, naming exactly two instances: the
two TOP-row macros, never the bottom two. The warning above it says "Padding check failed", yet
this platform's cell padding is zero, and a direct search found **no instance overlapping either
macro's bounding box**. Two guesses were wrong (crowding from the 15360 port buffers, which were
worth removing anyway, and macro row alignment).

The answer was in OpenROAD's own source, `dpl/src/PlacementDRC.cpp`: the padding check does not
compare rectangles, it walks the **grid pixels** a cell covers, and a macro's pixel span is rounded
up to whole rows (`gridEndY(...)`). A tap cell sitting in the row that a macro only partly covers
is therefore a conflict although no shapes touch. The macro is 1684 um tall and the row pitch is
0.27 um, so a macro's top edge cannot be row-aligned when its bottom is; the top-row macros have
full tap-cell rows above them, while the bottom-row macros have only the 2 um channel, which holds
no tap rows. That is precisely why only two of the four failed.

Fix: `MACRO_ROWS_HALO_X/Y = 1`, which keeps tap-cell rows one micron clear of every macro edge, so
nothing sits in a partially covered row. Placement and clock-tree synthesis then passed
(01:42 and 01:46), and the Mesh went to routing.

**Worth keeping:** three plausible explanations were wrong and the fourth came from reading forty
lines of the tool's source. When a tool reports something that contradicts the geometry you can
measure, the discrepancy is usually in what the tool means by its words, not in the design.

## 23. The Mesh, part two: three more walls, and why the channel had to grow

With placement solved, the 128x128 Mesh hit three failures in a row, each one a different level of
the same lesson: the top of a hierarchy is not just a bigger version of the rungs below it.

- **11,225,742 blockages, killed at 44.5 GB.** `write_abstract_lef` records a block's routed metal
  as obstructions at full detail: 2.82 MILLION rectangles in a 138 MB abstract for the 64x64, and
  the Mesh instantiates four. The parent only routes the channels between macros and the power
  straps above them, so that detail is unusable to it by construction. New tool
  (`flow/common/coarsen_abstract.py`): keep every rectangle within 3 um of the macro edge, where
  the pins, their via landings and the abutment wires live, and replace the interior with ONE
  blanket rectangle per layer. **2.82 million rectangles become 31,769, the file 138 MB becomes
  2.9 MB**, the pins are untouched, and the pin-access gate still passes 30724 of 30724 (it also
  drops from 7 minutes to 5 seconds). Global route then completed, at 33.9 GB.
- **Congestion, 3602 pinched cells on Metal 5.** Blanketing the macro interior on every layer left
  the Mesh routing only in 2 um channels. But the 64x64 routes its own signals no higher than
  Metal 7 and puts its power grid on Metal 9, so **Metal 8 above it is free**: the coarsener now
  keeps that layer verbatim instead of blanketing it, and the Mesh routes signals up to Metal 8.
  Peak overflow fell from 8 tracks to 1, and congested cells from 3602 to 2944. This is the same
  principle as the power-grid ladder, applied to signals: each level uses what its children left.
- **The last 2944 were all one thing: the clock crossing a macro.** Every remaining entry was
  capacity 0, usage 1, at one x inside the left macro, on a clock net running from a buffer in the
  thin strip ABOVE the top macro down to that macro's clock pin on its BOTTOM edge, straight
  through 1684 um of blocked macro. The buffer was up there because the 1 um tapcell halo (needed
  to fix placement, above) left the 2 um inter-macro channel with **no legal rows at all**, so
  clock-tree synthesis had nowhere else to put it.
  **Fix: widen the top-level channel from 2 um to 6 um** (1 um of halo each side still leaves 4 um
  of rows), move the Mesh's own clock port to the middle of the central channel, and regenerate the
  15360 boundary pins from the moved macro positions. All 61 clock repeaters now sit in that
  central channel at x = 1687, and the clock reaches every macro pin without crossing one.
- **The rule this leaves:** a channel is not just wire space. At every rung below, 2 um was enough
  because the parent only had wires to fit. At the top, the parent also has a clock tree, and a
  channel that cannot hold a row cannot hold a buffer.

## 24. DONE: the 128x128 Mesh, 16384 Processing Elements, one layout file

**2026-09-20 06:31.** The top of the ladder is built.

| | value |
|---|---|
| array | 128 x 128 int8 multiply-accumulate, output-stationary |
| Processing Elements | 16384, as 4 hardened 64x64 macros |
| die | 3384 x 3384 um (11.4 mm2), 6 um channels |
| Fmax, slow corner (0.63 V, 100 C), register-to-register | **647.5 MHz** (1544 ps) |
| Fmax, typical corner (0.70 V, 25 C) | 788.9 MHz (1268 ps) |
| throughput at the slow corner | **21.2 TOPS** int8 (16384 MACs x 2 ops x 647.5 MHz) |
| detailed route | 3 h 25 m, 46.6 GB peak, 8 iterations, 45088 -> 3144 violations |
| global route | zero congestion overflow, 142 mm of wire |
| pin access | 30724 of 30724 macro pins accessible, first attempt |
| final layout | **195.1 MB merged GDS, 140 structures**, containing every level: PE_256 inside PEClusterInt4 inside PEClusterInt16 inside PEClusterInt64 inside MeshInt128 |

**The ladder, slow corner, register-to-register:** Processing Element 1163.5 MHz, C1 4x4 1178.7,
C2 16x16 1066.7, C3 64x64 741.5, Mesh 128x128 647.5. Every rung is a hardened macro assembled from
the rung below, and no run ever needed more than 47 GB, against the 52 GB that a single flat Tile
(one sixteenth of this array) had already failed to route.

**Not signed off, stated plainly:** hold timing at any rung (macro clock trees are not balanced
against their parents'); the 3144 residual violations, which are the chip's own edge
pins escaping in a 0.16 um strip rather than anything in the array (entry 24); and this is a
predictive Process Design Kit, not silicon. The Mesh power grid, open when this table was first
written, is fixed in entry 25 and is being rebuilt with the fix.

## 25. SOLVED: the power grid at the top of the hierarchy (and a real short, not just a failed check)

The Mesh's `finish` first failed with `[ERROR PSM-0069] Check connectivity failed on VDD`: about a
thousand Metal 1 power rails reported as unconnected, along with the filler and tap cells sitting
on them, spread across the die rather than in one spot.

**It is specific to this rung.** Running the identical check standalone on the 64x64 below it
(same script, same libraries, its own finished database) reports **zero** unconnected shapes and
zero unconnected instances, against 1001 and 1000 for the Mesh.

**Ruled out, each by measurement:**
- *"The power via stack stops at Metal 5."* False, and it was my own error: pdngen names its
  generated vias two ways (`VIA45` low down, `via5_6` and up higher), so a pattern that matched
  only the first made the stack look truncated. Both rungs have complete Metal 1 to Metal 9
  stacks (40211 of each type in the Mesh, 44728 in the 64x64).
- *Rails with no via up.* Every Metal 1 rail has a Metal 1-to-2 via at its own y, in both designs
  and for both nets (Mesh: 12526 of 12526 for VDD, 6263 of 6263 for VSS).
- *Row structure.* Identical: same site, 0.27 um row pitch, in both.
- *The missing per-macro grid.* Tried, and pdngen refuses it: `[ERROR PDN-0233] Failed to generate
  full power grid`, because every per-macro grid comes out empty (`PDN-0232`).

**That last failure is the real difference, and it restates the open design question from the day
this grid was written.** At every rung below, a macro exposes its power pins one layer BELOW the
parent's straps, so the parent builds a per-macro grid that contacts those pins and vias up: the
64x64 does exactly this over its sixteen macros, which is where its 176640 Metal 8 patches and its
131912 Metal 8-to-9 vias come from, three times the Mesh's count. The Mesh's macros expose Metal 9
pins, the same layer as the Mesh's own straps, because ASAP7 has no Metal 10 to go above them. So
the Mesh has no per-macro grid at all, and its straps meet the macro pins only by same-layer
overlap.

**Root cause, and a correction I had to make to my own first answer.** The Mesh's straps can only
reach the macros' Metal 9 pins by landing on them, which needs the same pitch AND the same phase.
My first measurement compared x ranges only, reported "4 of 642 contacted, 4 shorts", and I wrote
this entry up as solved once an offset change made that number 630. **Both numbers were wrong:**
checked properly in two dimensions, the shipped build contacts **0 of 642** pins per net (so there
were no shorts either), and the offset fix on its own also contacts **0**. That is the second time
tonight a one-dimensional check produced a confident wrong answer (the first was via naming, above),
and the lesson is the same one: a measurement that cannot fail is not a measurement.

**What is actually happening:** pdngen cuts its core-grid straps at every macro boundary, so with
the offset corrected the straps stop about 1.7 um short of the pins they are meant to land on. Four
further attempts to make pdngen bridge that gap all produced empty grids or no change: a macro grid
connecting Metal 8 to Metal 9 (the macro has no Metal 8 pins, `PDN-0232`/`PDN-0233`), a macro grid
carrying its own Metal 9 stripes (also empty), removing the abstract's Metal 9 obstructions (straps
still cut), and moving the parent's straps down to Metal 8 (pdngen then cannot feed the channels,
`PDN-0179`). The tool does not draw power over a macro on that macro's own pin layer.

**Fix: `flow/common/mesh_m9_bridge.tcl`.** After the grid is generated, for every Metal 9 power pin
shape of every macro, add a parent-side special-net rectangle with the same x range, extended 20 um
past the pin in y so it also meets the strap segments in the channels and the edge strips. It
cannot short: each shape is a copy of the pin it lands on, so it carries that pin's own net. 5136
shapes for the four macros. Verified twice over:

| | pins contacted (of 642 per net) | touching the opposite net | connectivity check |
|---|---|---|---|
| shipped Mesh (entry 24) | 0 | 0 | 1001 unconnected shapes |
| offset aligned, no bridge | 0 | 0 | (not run) |
| **offset aligned + bridge** | **642** | **0** | **0 unconnected, passes** |

**What it generalizes to:** at every rung below, the parent's straps sit on a different layer from
the macro's pins, so a via goes wherever they cross and phase never matters. On the top rung, where
they share a layer, alignment IS the design, and the tool will not do it for you. The 16x16 Tile
shows the alternative: it exposes power pins on Metal 7 AND Metal 8, which is exactly why the 64x64
above it connects with ordinary vias and never had this problem. Only the 64x64, whose grid is
Metal 9 alone, hands its parent a single-layer interface. Making it expose Metal 8 pins too is the
cleaner long-term fix; the bridge is what makes the current stack work.

**One more constraint, found the hard way: the bridge may ABUT the macro's pin but must not
overlap it.** The first version copied each pin outright and extended past it; the connectivity
check passed, and then the detailed router died with signal 11 inside
`drt::FlexPA::genInstAccessPoints` 44 seconds into global route, building access points for the
macro whose power pin was now buried under a parent shape. Trimming the overlap to 2 um did not
help. Shapes that stop exactly at the pin's edge do: electrically the two pieces of Metal 9 are one
piece, the pin is left uncovered, and global route then completes normally (23102 nets). A control
run showed my standalone reproduction of the crash was itself invalid, so the only trustworthy
evidence here came from the real flow, which is worth remembering before trusting a quick harness.

**Status:** applied, and the Mesh is building with it, together with the edge-margin fix from entry
24 and IR-drop analysis switched back on, since that check is now what proves the grid connects.

## 26. A balanced clock tree: built, measured, and not yet a win

Entry 19 established that skew converts into period roughly one for one, and the 64x64's own skew
report shows the automatic tree delivering the clock to two ADJACENT macros 286 ps apart
(blk_0_0 at 1113 ps, blk_1_0 at 827 ps) on a 1349 ps period. So a structurally balanced tree is
worth about 19 percent of this rung's frequency. Two things were built to chase it.

**First, a fast measurement harness.** Clock-tree synthesis plus a parasitic estimate on an already
placed design takes about a minute, so a clock strategy can be evaluated without routing. That
turns a 90-minute experiment into a 5-minute one, and it is what made the rest of this entry
possible.

**Finding 1: the tool's knobs do nothing here.** Default, quadrant clustering (size 4, diameter
650 um) and pair clustering (size 2, diameter 450 um) produce the *identical* tree: 15 buffers,
341.72 ps estimated skew, every time. The automatic tree is a chain, not a tree: exactly 8 buffers
in every clock path, one level of branching, about 139 ps per stage. This closes out entry 21's
suspicion: there is no setting that fixes this, which is why a structural tree was the next step.

**Second, `flow/common/htree_clock.tcl`:** it reads the macro clock pins straight out of the
database, splits the sink set in half along its longer axis down to one sink per leaf, puts a
buffer at each branch point, and drives long branches with repeater chains that use the SAME
repeater count in both halves of a split, so buffering cannot break the balance.

| clock tree at the 64x64 | buffers | skew | insertion |
|---|---|---|---|
| automatic (any knob setting) | 15 | 341.7 ps | 1113 ps |
| hand-built, one sink per leaf, 120 um repeaters | 73 | **118.4 ps** | 3792 ps |
| hand-built, no repeaters | 31 | 152.1 ps | 4489 ps |
| hand-built, four sinks per leaf | 7 | 169.8 ps | 5048 ps |
| hand-built, then automatic synthesis on top | 118 | 232.4 ps | 2346 ps |

**Finding 2: the balance works, the insertion delay does not.** Skew falls by a factor of 2.9, which
is the 220 ps the rung is losing. But insertion delay triples, because the automatic tree spends
its 8 stages as a chain across the die while a balanced tree spends them on long branch hops, and
a macro's clock pin presents the capacitance of that macro's entire internal tree. Repeaters trade
one against the other and do not escape it: more stages, less wire per stage, same total.

**Finding 3: it can be integrated, with a caveat.** Marked dont-touch, the hand-built tree survives
untouched but the synthesis step then errors (ODB-0370), which a flow stage would treat as failure.
Left unmarked, synthesis keeps all 73 buffers, adds 45 of its own, and lands in between (232 ps
skew, 2346 ps insertion).

**Not adopted, and deliberately not run through routing tonight:** the Mesh v2 build is using the
machine, and a 20 GB route alongside it risks the kernel killing one of them, which has already
cost this project two runs (entry 11). The honest state is that the prototype proves the skew is
recoverable and that it costs insertion delay, and the next step is drive strength rather than
topology: size the leaf buffers to the macro pin they drive, instead of using one buffer type for
the root, the repeaters and the leaves alike.

## 27. The number that matters for a rung is not its own Fmax, it is the arcs it hands upward

Entry 21 compared two clock-tree settings at the 16x16 Tile, found 1066.7 MHz against 1065.4, and
concluded they were equivalent. They are not, and the 64x64 was built on the wrong one.

A macro's timing arcs are measured from its own clock pin, so everything the clock does inside the
macro sits in its clock-to-output number, and the PARENT pays that, not the child. Measured on the
three Tiles that exist:

| 16x16 Tile variant | its own Fmax | clock-to-out | setup | **arc sum the parent pays** |
|---|---|---|---|---|
| clustered clock args (what the 64x64 used) | 1066.7 MHz | 646 ps | 419 ps | **1065 ps** |
| flow-default clock args | 1065.4 MHz | 520 ps | 387 ps | **907 ps** |
| registered boundaries | 1020.9 MHz | 505 ps | 357 ps | **861 ps** |

**Re-timing the existing 64x64 against each model, changing nothing physical:**

| Tile model | 64x64 slow corner | 64x64 typical |
|---|---|---|
| clustered (as built) | 741 MHz | 926 MHz |
| **flow default** | **838 MHz** | **1088 MHz** |
| registered boundaries | 794 MHz | 1037 MHz |

So 162 MHz at the typical corner, and the difference between clearing 1 GHz there and not, was
decided by which abstract the parent consumed. The variant with the best own-Fmax was the worst
parent. Nothing else changed: same cells, same geometry, same floorplan.

**Two lessons, one of them about how I was measuring:**
- Judge a hardened block by the arcs it exports as well as by its own frequency. A block that is
  1 MHz faster but hands up 158 ps of extra clock-to-output is a worse block.
- The boundary-pipelining idea (registering every block output, entries 15 and 26's successor) is
  NOT wrong: it produces the smallest arcs of the three, 861 ps, and 1037 MHz typical one rung up.
  It is simply beaten here by the simpler change, and its own rung pays 46 MHz for it. Two
  predictions I made for it were wrong in a row (1.08 GHz, then 1.4 GHz after delaying the macro
  clocks, which the tool absorbed by deepening the rest of the tree: macro 206 -> 412 ps but flops
  501 -> 708, the gap preserved exactly). It stays on the shelf, measured, not adopted.

**Where the frequency goes at each rung, measured rather than assumed:** at the 64x64, the child's
two arcs are 79 percent of the cycle and the rung's own clock skew is 17 percent, while the
abutment wire between macros is 0.07 ps, essentially zero. At the Mesh the split is 68 percent
child arcs (1057 ps) and 32 percent own skew (about 487 ps across a 3396 um die). That is why the
64x64 clears 1 GHz typical on a rebuild alone, and the Mesh needs its clock tree fixed as well.

## 28. A 2um channel is wide enough for the wires and not wide enough for the detour

The 64x64 rebuild of entry 27 reached global routing and stopped there:

```
[ERROR GRT-0116] Global routing finished with congestion.
Total        156651189        157908            0.10%             2 /  3 / 200
```

Total usage 0.10 percent. The whole die is empty, and the route still failed. The congestion
report named a single net and four gcells:

```
violation type: Horizontal congestion
	srcs: net:net7694
	comment: capacity:0 usage:1 congestion:1
	bbox = (830.4900, 575.7000) - (831.0600, 576.2700)
```

`capacity:0` is the tell. That gcell is not busy, it is closed: it sits inside a macro, and a
macro's abstract blocks every routable layer over its whole area (Metal 1 through Metal 8 here).
Global routing had put a wire somewhere no wire can go.

Reading the net out of the failed database explained why:

```
net7694 sigtype=CLOCK
  wire7693  A  BUFx12f_ASAP7_75t_SL  at (418.90 628.86)
  wire7694  Y  BUFx12f_ASAP7_75t_SL  at (836.45 628.05)
```

Two clock buffers, both at mid-height, one in the vertical channel to the left of a macro and one
in the channel to its right. The macros are 416um wide and the channels between them were 2um, so
the direct path between those two buffers crosses 416um of solid blockage, and the legal path is a
detour: up the left channel, across the horizontal channel above the macro, and back down. That
detour has to share 2um of channel with every abutment signal and every other clock branch already
using it. It did not fit, by four gcells, so the router took the illegal path and reported it.

**The fix is the floorplan, not the router.** Channels went from 2um to 6.032um, tripling the
capacity of the only path that exists between one channel and the next. Two details:

- 6.032um and not 6um. The extra 4.032um is exactly 84 track pitches of 0.048um, so the macro
  pitch keeps the same phase on the routing grid that the working build had. A round 6um would
  have moved every macro origin to a different phase and put the whole boundary-pin alignment
  (entry 8, rule 2) back in play for no reason.
- Nothing else changed. The netlist is byte-identical to the build that failed, so if the rebuild
  routes, the channel width is the reason.

**The lesson generalises past this block.** The Mesh above already used 6um channels, for what
looked like a different reason: with tapcell rows kept 1um clear of each macro, a 2um channel
holds no standard-cell rows at all, so clock-tree synthesis had nowhere to put its buffers. That
is the placement half. This is the routing half of the same mistake, and it bites one rung lower.
A channel between hard macros is not a gap for the wires that cross it; it is the only corridor
for every wire that needs to get past the macro, including the ones whose endpoints are the
channel itself. Size it for the detours, not for the abutment.

It is also worth saying why this build failed when the previous 64x64, same floorplan, routed
fine. The clock tree is what changed. Entry 27 swapped the child abstract for one whose clock
tree is different inside, so this level's clock-tree synthesis clustered its sinks differently
and produced one branch that happened to span two columns. The 2um channel was never adequate.
It was untested, and one clock branch was enough to find out.

## 29. Measuring the library change against the wrong baseline

Five small blocks were re-hardened on the fast (Super-Low Threshold Voltage) library and every one
of them cleared 1 GHz, from 481-786 MHz before to 1084-1356 MHz after. I reported that as a
+65 to +72 percent library effect, and it is not. The baselines were not comparable.

Those earlier builds were constrained at 4000 ps. Every optimiser in the flow stops working once
it meets its target, so a block that reports 682 MHz against a 4000 ps ask was never pushed; that
number is the timing the tools happened to land on, not the block's ceiling. The re-hardens all
ask for 900 ps. So the comparison contained two changes and I attributed both to one of them.

The control is cheap: same block, same 900 ps target, the ORIGINAL library.

| block | 4000 ps, standard | control: 900 ps, standard | 900 ps, super-low | the ask | the library |
|---|---|---|---|---|---|
| CSRFile | 786.3 | 1126.2 | 1355.9 | +43.2% | +20.4% |
| ITLB | 730.0 | 863.8 | 1196.5 | +18.3% | +38.5% |
| DTLB_2 | 682.1 | 801.8 | 1153.4 | +17.5% | +43.9% |
| PTW | 618.3 | 883.5 | 1150.5 | +42.9% | +30.2% |
| Compactor_4 | 480.9 | 689.1 | 1083.6 | +43.3% | +57.2% |

The library is worth between +20 and +57 percent depending on the block, averaging +38, and the
constraint is worth +18 to +43 on its own. Neither is a constant. CSRFile is the sharpest case:
it was 86 percent of the way to 1 GHz before a single cell changed, and I had been crediting the
library with all of it. Compactor_4 is the opposite, gaining more from the library than from the
ask. Those two blocks would have supported opposite conclusions, which is exactly why one
measurement was not enough.

The library remains the single largest lever on this project, and it is still nearly free: it is
a library swap, not a design change. But +38 on average is the number that survives a control,
and +69 is not.

Two things to carry forward. A quoted speedup needs the baseline to differ in exactly one thing,
and a build that met a loose target is not a measurement of anything except that target. The
original 4000 ps numbers should be read as "met its constraint", not as a ceiling.

## 30. The 64x64 finally routed, and most of what I changed was not the reason

Entry 28 widened the channels from 2um to 6.032um and predicted that would fix the route. It did
not. The rebuild failed at exactly the same place, on the same net, with two violations instead of
four. Then three more attempts, each blocked by something different:

| attempt | change | outcome |
|---|---|---|
| 1 | 6.032um channels | GRT-0116, net7694 through a macro |
| 2 | `MAX_ROUTING_LAYER = M8` | **no effect: the setting never took** |
| 3 | Metal 8 genuinely enabled | GRT-0116, overflow 181 -> 113 |
| 4 | `-allow_congestion` | past global routing, died at `EST-0005` |
| 5 | `SKIP_ANTENNA_REPAIR = 1` | **routed**, 1217 violations |

**Attempt 2 is the one worth remembering.** `set_routing_layers` is called in `floorplan.tcl`, so
the routing layer range is baked into the database at floorplan time. Setting `MAX_ROUTING_LAYER`
and re-running only `route` from an existing clock-tree database silently reuses the old range.
Global routing ran for seven minutes and produced a congestion table identical to the previous run
down to the last digit, with no Metal 8 row in it. `make print-MAX_ROUTING_LAYER` reported M8 the
entire time, so the variable was not the thing to check. The tell was output that was *identical*
rather than merely similar.

**Attempt 4's failure was a repair step with nothing to repair.** With `-allow_congestion`, global
routing finished as a warning, parasitics estimated, and the antenna check reported 0 net and 0 pin
violations. The flow then ran `repair_antennas` anyway, which calls detailed placement internally,
invalidated the global routing result, and killed the stage with `EST-0005`. ASAP7 does not even
ship a diode with LEF class CORE ANTENNACELL for it to insert (GRT-0246).

**What actually fixed it:** letting the detailed router arbitrate. The overflow was two gcells on
one clock net, on a die at 0.14 percent usage. The global router works on a coarse gcell grid and
called those cells closed, because the child macro's Metal 8 power straps span its full 416um width
on an 8um pitch. The detailed router sees the real shapes, including the gaps between those straps,
and routed the net legally. `net7694` does not appear in the final violation report at all.

**The part I should not have needed five attempts for.** `MAX_ROUTING_LAYER = M8` was ALREADY in
the Mesh's config, one rung up, with this comment:

```
# Without this the Mesh's routing is confined to the 2um channels and global route ends
# congested (GRT-0116, 3602 pinched cells on Metal 5) even though overall usage is only
# 1.1 percent.
```

The same symptom, the same diagnosis, the same fix, written down before I started. I debugged from
the error message instead of checking whether the level above had already solved it. When a rung
fails, read the config of the rung that already works.

**Result:** the 64x64 routes with 1217 violations (the previous build had 1707), all in the
`io_out_c_*` boundary-pin family of entries 11 and 16. Register-to-register: **666 MHz slow,
852 MHz typical**, against the previous build's 741 / 926.

**That is slower, and it is still the right block to build the Mesh on.** By entry 27's rule, a
rung is judged by the arcs it exports, not its own frequency:

| build | own Fmax (slow) | worst clock-to-output arc | violations |
|---|---|---|---|
| previous 64x64 | 741.5 MHz | 1963.7 ps | 1707 |
| **this one** | 666.0 MHz | **1920.0 ps** | **1217** |

Better arc, cleaner route, lower own-frequency. I nearly rejected it on the frequency number, which
is the exact mistake entry 27 was written about.

**And the prediction was wrong.** Entry 27 re-timed the existing 64x64 against the new 16x16 model
and got 838 MHz slow / 1088 typical; the rebuild gives 666 / 852. The re-timing was a *timing*
experiment: it swapped the child's model without rebuilding, which is valid for measuring arcs and
invalid as a forecast, because the parent's routing was done against the old child's obstructions.
A model swap is not a build, and I quoted it as though it were.

## 31. What it takes to get a floating-point multiply-add to 1 GHz (answer: not a setting)

The FPU reports 259 MHz, the worst block on the chip. The question was whether any configuration
change could reach 1 GHz. Five builds, all at 900 ps on the fast library, all Design-Rule-Check
clean, isolating the block that owns the critical path:

| build | Fmax (slow) | logic depth |
|---|---|---|
| single-precision multiply-add | **706.5 MHz** | 104 |
| single-precision + retiming (flow default, `-M 5`) | 680.7 MHz | |
| single-precision + retiming (min-delay only, `-M 4`) | 673.5 MHz | 125 |
| double-precision multiply-add | **493.2 MHz** | 156 |
| double-precision + retiming (`-M 5`) | 443.3 MHz | |

**Mixed threshold voltage cannot help, and this is checkable rather than arguable.** All 283 cells
on the critical path are already SLVT, the fastest flavour ASAP7 ships. Mixed-Vt flows exist to
recover leakage by demoting non-critical paths; there is nothing above SLVT to promote to.

**Retiming makes it worse, in every variant.** The flow's `abc_retime.script` uses `retime -M 5`,
which is min-AREA retiming followed by min-delay: min-area merges away the registers that delay
retiming would need to redistribute, and the built block came out with 77 fewer flops and 3.7
percent slower. Running min-delay alone was worse still. An AIG-level probe had looked promising
(mode 4 put 133 latches into the critical cone against the baseline's 105) and that did not survive
technology mapping: Yosys retimes the pre-mapping netlist and the main mapping pass re-synthesises
it. The probe measured the wrong thing and I over-read it.

**Raising the RTL latency parameter does not help either.** `FPUFMAPipe_l3_f64` is already latency
3; its registers sit at the input and on the result through a `Pipe`. Extra latency adds stages
*after* the arithmetic. The 53x53 multiply and 106-bit add stay in one combinational block.

**What is true:** dropping double precision is worth **+43 percent** (493 -> 706 MHz), from halving
the depth 156 -> 104, and it is a config change rather than surgery because the pipes are separate
modules. It is a real reason to drop FP64 in an accelerator whose compute is 8-bit integer. It is
not a route to 1 GHz, and nothing short of pipelining inside the multiplier array is.

**Also worth recording:** the FPU's 259 MHz was never its ceiling. Its own worst block measures 493
MHz when hardened at a tight target on the fast library. The 259 was a 4000 ps constraint, exactly
as entry 29 warns.

The conclusion is the boring one, and it was already the plan: the FPU runs in its own slower clock
domain beside a 1 GHz array. That costs nothing and needs no RTL change.

## 32. The 64x64 is a clock-skew problem, and the tool cannot fix it because of two lines of C++

Entry 26 chased clock skew at the 64x64 and stopped at "the knobs do nothing here". This entry
closes it out: it says what the rung's period is actually made of, why every knob really is dead,
and where entry 26's own result was wrong.

**The period, decomposed.** The worst register-to-register path in the shipped 64x64, at the slow
sign-off corner, read with the routed parasitics:

| term | ps | share |
|---|---|---|
| clock skew (launch arrives later than capture) | 559.60 | 37% |
| child macro clock-to-out | 536.96 | 36% |
| child macro library setup | 408.20 | 27% |
| wire from one macro to the next | 0.28 | 0% |
| uncertainty net of clock reconvergence pessimism | -3.48 | |
| **minimum period** | **1501.58** | 666 MHz slow, 852 MHz typical |

Two readings. The 0.28 ps says abutment works perfectly and nothing at this rung is a wiring
problem. The 945 ps of child clock-to-out plus child setup is fixed, because it is the 16x16's own
arc and the 16x16 is a closed 1065 MHz block. So the rung's period is `942 ps + skew`, skew
converts to period one for one, and 1 GHz at the typical corner needs skew at or below 338 ps.
The previous 64x64 build already achieved 252 ps on the same geometry, so this is recovering
something that was lost, not inventing something new.

**Why no setting fixes it.** Clock-tree synthesis sorts sinks into two buckets and only builds a
dedicated macro tree when BOTH buckets are occupied (`TritonCTS.cpp`):

```cpp
if (hasInsertionDelay(inst, mterm) || nonSinkMacro || inst->isBlock()) {
  macroSinks.emplace_back(inst, mterm);      // all 16 child macros land here
} else {
  registerSinks.emplace_back(inst, mterm);   // empty: this level has no flops of its own
}
...
if (!options_->insertionDelayEnabled() || macroSinks.empty() || registerSinks.empty()) {
  // There is no need for separate clock trees
```

A rung of a macro hierarchy is pure macro: it has no flip-flops of its own at all. So
`registerSinks.empty()` is true, the macro path is never entered, and every `-macro_clustering_*`
option is accepted, logged, and ignored. Four trials with different macro-clustering settings
returned bit-identical trees: 15 buffers, 341.7 ps, `Average sink wire length 2812.24 um`, down to
the same output hash.

The register-side knobs are live but do not help either, because of the stop criterion
(`HTreeBuilder.cpp`):

```cpp
bool HTreeBuilder::isNumberOfSinksTooSmall(unsigned n) const {
  if (options_->getMaxFanout()) return n < options_->getMaxFanout();
  return n < numMaxLeafSinks_;          // numMaxLeafSinks_ = 15
}
```

The H-tree bisects: 16 sinks become two sub-regions of 8, and `8 < 15` stops it after ONE level.
**A 16-macro array can never reach two levels**, and `numMaxLeafSinks_` has no command-line option.
The result is `Max level of the clock tree: 1`, two nets of fanout 8 spanning the die, which the
post-synthesis resizer then chops into repeater chains: `Found 6 long wires. Inserted 74 buffers in
6 nets.` Sinks tapping a repeater chain at different points is the definition of skew. The tool is
not building a bad tree; it is building a chain and calling it a tree.

**Correcting entry 26.** That entry recorded a hand-built H-tree at 118.4 ps skew and did not adopt
it. Re-run through the actual flow stage, it fails:

```
[INFO DPL-0006] Core area: 2882664 um^2, Instances area: 2771457 um^2, Utilization: 96.1%
[INFO DPL-0034] Detailed placement failed on the following 16 instances: htree_buf_11, htree_buf_4, ...
[ERROR DPL-0036] Detailed placement failed inside DPL.
```

The natural home of a branch-point buffer is the centre of the sinks it feeds and the natural home
of a leaf buffer is the macro clock pin it drives, and both of those points are INSIDE a macro.
Detailed placement has to rescue them and cannot: its diamond search reaches about 27 um sideways
and 108 um vertically, while the centre of a 416 um macro is 208 um from the nearest free site.
Entry 26's harness estimated parasitics without ever legalizing, so it measured a tree that cannot
be built. The number was real; the tree was not.

The fix is to place the buffers in the channels in the first place rather than ask the legalizer to
do it afterwards, which is what `htree_legal` in `flow/common/htree_clock.tcl` now does: a buffer
that lands inside a macro leaves by that macro's nearest edge. Macros do not overlap, so one move
is always enough.

**Two platform findings found along the way, both upstream, neither ours.**

The ASAP7 platform's clock wire model is the most resistive wire in the stack bar one
(`platforms/asap7/setRC.tcl`, unmodified stock):

```
set_wire_rc -signal -resistance 3.23151E-02 -capacitance 1.73323E-01
set_wire_rc -clock  -resistance 5.13971E-02 -capacitance 1.44549E-01
```

Against the per-layer table in the same file, 5.14E-02 is higher than M2 (2.97E-02), M3
(3.13E-02), M4, M5, M6 (1.19E-02), M7, M8 and M9, and is beaten only by M1 (7.04E-02). Clock-tree
synthesis characterizes its wire segments with that model, so it believes every clock wire is
nearly M1 and buffers accordingly. That is why the stage-estimated skew ran 2.2x the routed result
on the shipped build (1208 ps estimated, 556 ps routed), and it is the direct cause of the 74
repeaters.

And the flow never constrains which layers the clock may use. `MIN_CLK_ROUTING_LAYER = M4` is
defined in the ASAP7 platform config, but the only callers of `set_routing_layers -clock` anywhere
in the flow are four sky130 designs' own `fastroute.tcl` files. `floorplan.tcl` calls
`set_routing_layers -signal` and nothing else, so on this design the clock is free to route on M2.
A thick-metal clock is standard practice and the open flow leaves it switched off by default.

**Handing synthesis a finished tree.** Placing the buffers legally is necessary and not
sufficient: synthesis and the post-synthesis resizer then add THEIR own buffers on top of the
hand-built nets, over macros, and the stage dies in the legalizer naming those additions
(`clkbuf_1_0_1_htree_net_19`, `wire7737`) rather than anything the script created. The clean way
to stop it is one line per buffer:

```tcl
$inst setSourceType "TIMING"
```

Synthesis decides a net is already buffered by testing that an instance on it is both a known
clock buffer master and marked source type TIMING (`TritonCTS.cpp`, `isTimingBuffer`). It then
reports CTS-0105 / CTS-0110 and adds nothing. That is better than dont-touch, which survives the
stage but makes a later step error with ODB-0370, which is what stopped entry 26.

**A measurement trap, caught before it became a claim.** With synthesis skipped, the stage's own
worst-slack and minimum-period numbers are worthless: ORFS makes the clock propagated as a side
effect of RUNNING synthesis, so when synthesis skips the net the report says
`clock network delay (ideal)` and two trees that are nothing alike report byte-identical slack.
The skew report is still real, because it reports latencies either way. The harness now does its
own `set_propagated_clock [all_clocks]` and `sta::find_clk_min_period <clock> 0` after the stage,
which is the same meter every other block in this project is measured on.

**The result**, clock-tree stage, slow corner, propagated clock, identical placement in every row:

| clock tree | buffers | setup skew | register-to-register | Fmax |
|---|---|---|---|---|
| the flow's own, any settings | 15 + 74 repeaters | 1207.94 ps | 2153.46 ps | 464.4 MHz |
| hand-built, 250 um repeaters | 65 | 58.21 ps | 1018.77 ps | 981.6 MHz |
| hand-built, 400 um repeaters | 49 | 50.56 ps | 1011.10 ps | 989.0 MHz |
| hand-built, no repeaters, 1 macro per leaf | 31 | 31.45 ps | 992.01 ps | 1008.1 MHz |
| hand-built, no repeaters, 2 macros per leaf | 15 | 29.82 ps | 990.37 ps | 1009.7 MHz |
| hand-built, no repeaters, 4 macros per leaf | 7 | 28.23 ps | 988.79 ps | 1011.3 MHz |

Skew falls by a factor of 38 and the rung goes from 464 MHz to just over 1 GHz at the SLOW corner,
on the same placement, with no change to the floorplan, the constraint or the library.

Two things in that table are worth saying out loud. First, every repeater removed made it better,
which is the opposite of the usual trade and is a direct consequence of the platform's clock wire
model above: the repeaters existed to fight a wire the tool believes is nearly M1, and each one is
another stage whose delay depends on where the legal-site snap actually put it. Second, the
fanout-of-four leaf is now the best row, where entry 26 measured it as much the worst (169.8 ps).
That earlier reading came from the unlegalized tree with repeaters and does not survive.

**What was shipped, and why not the fastest row.** The 31-buffer, one-leaf-per-macro tree, not the
7-buffer one. The spread across the last three rows is 0.3 percent, which is inside the noise of a
model measured at 1.43x pessimistic against routed reality on this very design (the automatic tree
reads 2153 ps here and routed at 1501 ps). The 7-buffer tree buys that 0.3 percent with about
600 um of unbuffered clock wire per leaf driving four macro pins, so it is the row that degrades
worst if the routed parasitics come in above the estimate. One buffer beside each macro's clock
pin is the structure that holds up.

The rung is no longer a clock problem. At 992 ps it is 935 ps of child arc plus 31 ps of skew plus
the 25 ps uncertainty, which is the 16x16 below it and nothing else.

**Routed, and the estimate was wrong in the other direction.**

| 64x64 | slow | typical | routed skew | routed insertion | violations |
|---|---|---|---|---|---|
| v3, automatic tree | 1501.57 ps / 666.0 MHz | 1173.56 ps / 852.1 MHz | 559.60 ps | 1333.84 ps | 1217 |
| v4, hand-built H-tree | **1204.79 ps / 830.0 MHz** | **940.17 ps / 1063.6 MHz** | **245.67 ps** | 1330.90 ps | 1146 |

The rung clears 1 GHz at the typical corner, a 24.7 percent gain at both corners from the clock
tree alone, on the same floorplan, placement, constraint and library. Routing also got much faster
as a side effect: global route 5 minutes instead of 30, detailed route 42 minutes instead of 101,
because the router no longer has a pair of 2812 um fanout-8 nets to wrestle with.

But the row that won the sweep is not the row that should have. The no-repeater tree read 992 ps at
the clock-tree stage and routed at 1204.79 ps, because its estimated insertion was 106 ps and its
ROUTED insertion is 1330.90 ps, a factor of 12.5. For the automatic tree the same estimator was 43
percent PESSIMISTIC; for this one it is 21 percent optimistic. The difference is what each tree
asks of it: `estimate_parasitics -placement` models a short buffer-to-buffer hop well and a long
unbuffered branch badly, and the no-repeater tree is nothing but long unbuffered branches. The
250 um and 400 um repeater rows looked 2 to 3 percent worse on the estimate and have short wires,
so they should route better. The general lesson is that a placement-stage estimator cannot rank
two topologies that load it differently; it can only rank variations of the same topology.

The routed skew of 245.67 ps also sits just inside the 338 ps budget rather than comfortably under
it, which is the same message from the other side.

## 33. The blockage that protected the pin was the thing blocking the pin

The 128x128 was about to start its detailed route when the pin-access gate was run on its
floorplan, and it failed on exactly four pins out of 30,724:

```
check_pin_access: PEClusterInt64: 4 instances x 7681 pins = 30724 checked; 4 NOT accessible
  FAIL blk_0_0/clock (M5): UP=child OBS M6 | DOWN=ok (14/14 windows) | APPR=ok
  FAIL blk_0_1/clock (M5): UP=child OBS M6 | DOWN=ok (14/14 windows) | APPR=ok
  FAIL blk_1_0/clock (M5): UP=child OBS M6 | DOWN=ok (14/14 windows) | APPR=ok
  FAIL blk_1_1/clock (M5): UP=child OBS M6 | DOWN=ok (14/14 windows) | APPR=ok
```

Four clock pins, one per macro. `DOWN=ok` is not a reprieve: the gate's own comment records that
the router never used from-below access on this project, and that it rejected this very pin on an
earlier abstract.

**Two wrong guesses first, both killed by a measurement.** The obvious suspect was the change made
an hour earlier, constraining the clock to Metal 5 through Metal 8, which could plausibly have
pushed the block's own clock wiring onto Metal 6 over its own pin. Gating the build that has the
hand-built clock tree but NOT the layer restriction failed identically, so that was not it. The
next suspect was coarsening, since that is the step that merges rectangles; gating the uncoarsened
LEF failed identically too. Writing the routed design out as DEF and scanning it showed **no net
at all** with Metal 6 in that window, which is the result that turned the search around: the
obstruction was not describing metal.

**What it was.** `edge_blockage.tcl` creates Metal 6 obstructions in a 0.4 um strip along the top
and bottom die edges. Its whole purpose is to keep the block's OWN router off Metal 6 there, so the
PARENT can via up onto the Metal 5 boundary pins. Abstract generation then exports those
obstructions into the LEF as OBS rectangles, and the parent reads "Metal 6 occupied" precisely
where the access was being protected. The protection becomes the obstacle one rung up.

`carve_pin_obs.py` already exists to cut a via landing back through that band per pin, but it can
only cut `landing box MINUS the block's real metal`, and a via sitting near a boundary pin leaves
the remainder as slivers too narrow to be a via window. Whether any given pin survives is luck.
Comparing the two 64x64 abstracts at the clock pin makes that concrete:

```
v3, automatic clock tree            v5, hand-built clock tree
  419.818 0.000 420.586 0.328         419.818 0.000 426.834 0.400
  420.676 0.328 421.099 0.378         <- one shape across the whole pin window
  419.818 0.378 420.586 0.544
  ^ a 0.09um hole survives at x 420.586-420.676
```

The older build was not correct, it was fortunate. A 0.09 um gap is what stood between this project
and the same failure at every earlier rung.

**The fix** is `flow/common/clear_edge_obs.py`, now a step in `tools/export_macro.sh` between the
carve and the coarsen. The strip provably contains no real Metal 6, because the blockage kept the
block's own router out of it for the entire build and the routed DEF confirms no net has metal
there, so any obstruction claiming metal in the strip describes nothing and can go. Rectangles
wholly inside the strip are dropped; rectangles crossing its boundary are clipped back to the strip
edge rather than dropped, because the part outside may be real. On the 64x64: 317 dropped, 283
clipped, and all 30,724 pin instances become accessible.

**The process lesson is the bigger one.** The gate was in the 64x64's `run.sh` and not in the
Mesh's, and the Mesh had already been running for two minutes with a floorplan whose clock pins
could not be reached. It is now a hard stop in that script, between floorplan and placement, with
the build refusing to continue on anything other than `0 NOT accessible`. A geometric check that
costs seconds guards a route that costs hours, so it belongs at every rung, not the ones where
someone remembered.

Still open from the same gate, and pre-existing: a warning of 3840 sliver pins per instance under
0.05 um wide on Metal 4 (`io_in_a_*`, 0.024 um), flagged as access depending on placement luck.
That is the same landing-pad weakness as entry 32's Metal 5 boundary-pin violations, and the same
fix in `detailed_abstract.tcl` should address both.

## 34. The 128x128 routed, and my own H-tree was the thing that broke it

The 128x128 completed a full route for the first time in this configuration: 82 minutes, 116
violations against the previous build's 3144, peak memory 56.9 GB on a 62 GB machine. Then the
timing came back at 425.3 MHz slow and 449.4 MHz typical, against a target of 1 GHz typical.

**The decomposition says the clock, and nothing else:**

```
C3 arc sum (clock-to-out 1762.67 - setup 844.75)    917.92 ps
wire from one macro to the next                       0.70 ps
clock skew (launch 2236.57 - capture 801.39)       1435.18 ps
uncertainty net of clock reconvergence pessimism     -2.62 ps
                                                  -----------
minimum period                                     2351.18 ps
```

The arc the 64x64 hands upward is 917.92 ps, BETTER than the 1078.89 ps predicted at the clock-tree
stage. Everything at this rung is fine except that the clock reaches one macro 1435 ps later than
another, across a tree with four sinks.

**The bug was mine, in `htree_split`.** It placed each branch buffer at the CENTROID OF ALL THE
SINKS beneath it, rather than at the MIDPOINT OF ITS TWO CHILDREN. Those are not the same point.
A midpoint is equidistant from its two children, in Manhattan distance as well as Euclidean, so
both legs are equal by construction; that equidistance is the entire mechanism of an H-tree. A
centroid is pulled toward whichever half sits further out.

At the 64x64 the two points nearly coincided, because sixteen macros on a regular 4x4 grid put the
sink centroid almost exactly where the child midpoint is, and the tree measured 32.8 ps of skew.
The bug was invisible. At the 128x128 it was not, because all four macro clock pins sit LOW on
their macros rather than at their centres:

```
root's two children snapped to   (19, 880)  and  (1739, 880)
midpoint of the children:         (879, 880)  -> legs 860 um and 860 um
centroid of the sinks:           (1301, 880)  -> legs 1282 um and 438 um
```

A 3x imbalance at the top of the tree. It read 43.8 ps at the clock-tree stage and routed to
1435 ps, a factor of 33, where the 64x64's tree degraded by 3.9x. An imbalance that the estimator
smooths over is one the router will not.

**Two lessons worth separating.** The first is the textbook one I should not have needed: branch at
the midpoint of the children, not the centroid of the sinks. The second is about how the mistake
survived: a symmetric test case hid an asymmetric bug. The 64x64's regular grid made the wrong
formula produce nearly the right answer, so it passed, twice, and was written up as working. The
fix now prints the shortest and longest branch leg and their ratio at every build, so the property
that matters is reported rather than inferred from the outcome.

**Also settled here, by accident.** I predicted the route would stall around 26,000 violations
after watching iterations 1 and 2 remove 42 percent and then 2.5 percent, and attributed the floor
to the 15,360 sliver pins the gate had warned about. Wrong: iteration 3 took it from 26,707 to 247.
The detailed router's early iterations do not forecast its later ones, because the phase that rips
up and reroutes hard cases has not run yet.

```
iteration   0      1       2      3     4     5     6     7     8
violations  47626  27378   26707  247   131   126   126   125   116
```

**What the 3144 -> 116 improvement is actually from:** the 13,313 top and bottom boundary pins
extended from 0.164 um to 1.8 um inward (entry 33's generator fix). The previous build's 3144
violations were all Metal 5 in the 0.037-0.164 um strip at the die edge, which is the band those
pins no longer sit in.

## 35. Where a clock buffer is allowed to stand decides the frequency of the chip

Entry 34 fixed the H-tree to branch at the midpoint of its children. That is necessary and it is
not sufficient, because a midpoint is almost always inside a macro, and the snap that rescues it
onto a legal placement row is not a symmetric move. Measured on the 64x64 with the midpoint fix in
place and nothing else changed:

```
htree: 15 branch points, 4 with legs more than 5 percent apart;
       worst pair 5.4um vs 416.6um (ratio 77.14)
```

The construction was correct and the result was a 77x imbalance, because the nearest free row to
one branch point happened to lie beside one of its two children. On a die where 1700 um macros
leave only 6 um channels, "nearest legal site" and "site that keeps the two legs equal" are
different places, and only the second one is worth having.

**The fix is to change what the snap optimises.** `htree_site_balanced` searches the placement row
segments for the site that minimises `|leg1 - leg2|`, with total length breaking ties, instead of
the site nearest the ideal point. A balanced pair of long legs delivers the clock to both children
at the same moment; a short unbalanced pair does not.

| 64x64, same placement, same constraint, same library | skew | slow | typical | route time |
|---|---|---|---|---|
| clock tree synthesis, any settings | 559.6 ps routed | 666.0 MHz | 852.1 MHz | 2 h |
| hand-built, branch at sink centroid | 231.2 ps | 840.1 MHz | 1084.3 MHz | 33 min |
| hand-built, midpoint + balanced snap | **150.8 ps** | **901.0 MHz** | **1185.1 MHz** | **19 min** |

The rung went from 852 to 1185 MHz typical, 39 percent, without touching the floorplan, the
placement, the constraint or the library. The route also got three times faster, because a router
handed a balanced clock has less to fight.

**The stage estimate is useless for this and the structural metric is not.** Both trees estimated
about the same skew at the clock-tree stage; one routed to 231 ps and the other to 151 ps, and at
the 128x128 the same pair of constructions estimated an identical 42.44 ps and routed to 1435 ps
and 154 ps, a factor of nine apart. `estimate_parasitics -placement` cannot see leg imbalance at
all. What predicts the routed result is the geometry: print the two leg lengths at every branch
point and require them to match. The script now does that on every build, and refusing to trust the
frequency estimate over the balance measurement is what turned this from guesswork into a fix.

**A third bug, found by its symptom one rung up.** The first hand-built trees connected the clock
PORT directly to the root buffer at the centre of the sinks, leaving an unbuffered net most of a
die long. The block's exported clock pin capacitance is that net's wire capacitance, so the 64x64
handed its parent a 108.44 fF clock pin where the flow's own tree handed over 7.80 fF. Driving the
root from a buffer placed AT the port takes it to 2.43 fF, a 44x lighter load on the parent's leaf
buffers, and it also stops the via that lands on the port from sitting in the middle of the
parent's via window, which is what made the pin-access gate fail all four clock pins in entry 33.

## 36. Which blocks physical design can still fix, and which ones need a different design

"Get every block over 1 GHz" is a reasonable ask and the honest answer is that it splits into three
groups, so here is the measurement that decides which group a block is in.

For each block under 1 GHz at the typical corner: the cut its period needs, its logic depth, and
how much of that cut could be paid for by eliminating ALL of its clock skew. The last column is the
useful one, because clock skew is the lever physical design actually has, and entries 32 to 35 show
what happens when it is the whole problem.

| block | typical | period | cut needed | depth | ps/level | skew | skew covers |
|---|---|---|---|---|---|---|---|
| Rocket | 981.4 MHz | 1019 ps | 1.9% | 112 | 9.1 | 48.4 ps | **255%** |
| LoopMatmul | 850.7 | 1176 | 14.9% | 124 | 9.5 | 47.8 | 27% |
| VectorMemUnit | 809.8 | 1235 | 19.0% | 136 | 9.1 | 52.7 | 22% |
| AccumulatorScale | 764.7 | 1308 | 23.5% | 378 | 3.5 | 115.9 | 38% |
| DCache | 744.3 | 1344 | 25.6% | 66 | 20.4 | 115.9 | 34% |
| BeatMerger | 461.9 | 2165 | 53.8% | 131 | 16.5 | 64.4 | 6% |
| FPU | 389.0 | 2571 | 61.1% | 173 | 14.9 | 60.5 | 4% |
| VectorBackend | 377.2 | 2651 | 62.3% | 169 | 15.7 | 83.6 | 5% |
| LoopConv | 287.8 | 3475 | 71.2% | 221 | 15.7 | 66.4 | 3% |

**Correction, measured the same morning.** The "skew covers" column above is wrong for every row.
It divides by the design's WORST setup-skew pair, which `report_clock_skew` reports, and that pair
is not on the critical path. On Rocket's actual worst path the numbers are:

```
launch clock at ex_reg_rs_lsb_1[0]/CLK     160.18 ps
capture clock at mem_reg_wdata[6]/CLK      140.66 ps
skew on the critical path                   19.52 ps
clock reconvergence pessimism credit        -6.35 ps
net skew penalty                            13.17 ps     (not the 48.4 ps in the table)
```

So perfect clock balancing on Rocket's critical path is worth at most 13 ps against the roughly
26 ps it needs at the slow corner: half the gap, not two and a half times it. That is exactly why
twelve clock-tree trials never moved Rocket more than 0.6 percent, and in two of them the reported
skew ROSE while the period stayed put, which is the tell that the reported pair and the binding
pair were different paths. The right quantity is the launch-minus-capture latency on the critical
path itself; the design-wide worst skew is a statement about the clock tree, not about frequency.

The groupings below survive the correction, because the blocks in group three need so much that no
skew figure changes the verdict, but group one is weaker than first stated.

**Group one, physical design may close it: Rocket.** Clock balancing can pay for about half its gap;
the other half has to come off the data path, about 1 percent of 1363 ps of logic.
It is also the only block where the numbers moved tonight: enabling the post-route timing repair
took it from 974.1 to 981.4 MHz. Its clock is now exhausted as a lever, though, because six
clock-tree trials spanned 0.6 percent and three were bit-identical to the default, so the remaining
1.9 percent has to come from placement density or synthesis.

**Group two, physical design contributes but cannot finish: LoopMatmul, VectorMemUnit,
AccumulatorScale, DCache.** Perfect clock balancing pays for 22 to 38 percent of what they need.
Worth doing, not sufficient. DCache is the interesting one: only 66 levels deep but 20.4 ps per
level, three times Rocket's 9.1, which says its path is loaded rather than long, and loading is
something placement and sizing can attack.

**Group three, only a different design closes it: BeatMerger, FPU, VectorBackend, LoopConv.** They
need 54 to 71 percent cuts on paths 131 to 221 levels deep, and eliminating every picosecond of
their clock skew would pay for 3 to 6 percent of it. No setting closes a gap like that. These need
pipeline registers inserted in the Register Transfer Level, which changes the design's cycle
behaviour and is a different kind of decision from anything in this log. Entry 31 reached the same
conclusion for the floating-point unit by a different route, and the architectural answer there was
to give the array its own clock domain rather than to slow the array down to the unit's speed.

**The honest summary for the chip:** fourteen of twenty-three blocks clear 1 GHz typical today, the
array clears it at every rung through the 64x64, and the blocks that do not are control and memory
logic whose depth was chosen for a different frequency target. The correct engineering response is
the asynchronous clock domain already planned, not a physical-design campaign against 221 levels of
combinational logic.

## 37. An RTL fix that was provably correct and did nothing, and a library migration nobody finished

**The ALU edit.** Rocket's critical path runs through `alu._popc_in_T_137`, the input of the
64-input popcount that Rocket shares between CPOP and count-trailing-zeros. The count-trailing-zeros
branch builds a one-hot of the lowest set bit with 63 nested conditionals and then subtracts one.
That looked like the obvious bottleneck, so it was replaced with the identity
`(t - 1) & ~t`, proven equal to the original for all 2^64 inputs by a Yosys SAT miter, and the
whole edited ALU proven equal to the original on every output for every input.

It made Rocket slower, 981.4 to 927.9 MHz typical, and splitting the path shows why:

| Rocket | before the popcount input | popcount tree and result mux | total |
|---|---|---|---|
| original | 504.3 ps | 789.8 ps | 1294 ps |
| with the edit | 532.4 ps | 828.1 ps | 1360 ps |

The segment that held the priority chain did not get faster at all: synthesis had already turned
that chain into something efficient. The bottleneck is the popcount adder tree, 61 percent of the
path, which the edit never touched. And the regression is placement variance, since both halves
slowed by about 5 percent equally, including the half the edit did not change. The edit was
reverted.

Two lessons. The bottleneck was diagnosed from how the RTL LOOKED (63 nested conditionals read as
obviously slow) rather than from where the time went, which is the same error as reading
design-wide skew as critical-path skew in entry 36. Splitting the path at a named signal takes one
query and would have ruled it out before any build. And run-to-run variance here is around
5 percent, which is larger than Rocket's 1.9 percent gap, so a single build of a block that close
to the line cannot say whether a change helped.

**The library migration.** While tracing the remaining blocks, every cell on AccumulatorScale's
path ended in `_75t_R`. Checking every block:

| block | library | typical | gap |
|---|---|---|---|
| DCache | regular Vt | 744.3 MHz | 26% |
| AccumulatorScale | regular Vt | 764.7 | 24% |
| BeatMerger | regular Vt | 461.9 | 54% |
| FPU | regular Vt | 389.0 | 61% |
| VectorBackend | regular Vt | 377.2 | 62% |
| LoopConv | regular Vt | 287.8 | 71% |

Six of the nine blocks under 1 GHz were never moved to the Super-Low threshold library that every
block above them uses. All six had been ATTEMPTED and none failed on merit: each stopped mid-flow
with no error logged, the signature of the retry queue being reaped. Entry 29 measured the library
change alone at +20 to +57 percent against a same-constraint control, and DCache and
AccumulatorScale need 26 and 24 percent.

That should have been the first check, and it is one line per config. Three recommendations made
before it (denser placement for DCache, register duplication, and reading the buffers on these
paths as a fanout problem) were all attempts to treat symptoms of blocks running on the slow
library. The AccumulatorScale path, read properly, shows fanout of 1 to 5 at every stage and buffers
named `wire*` and `load_slew*`: long-wire repeaters, not a fanout tree, so duplication would have
done nothing.

## 38. Removing an instruction, and proving that nothing else noticed

Entry 37 showed the count-trailing-zeros rewrite aimed at the wrong segment. Measuring properly this
time, BEFORE any edit: tell the timer to ignore every path through the popcount input and ask what
the next-worst path allows.

| Rocket | slow | typical |
|---|---|---|
| as built | 1392.8 ps = 718.0 MHz | 1019.0 ps = 981.4 MHz |
| if the popcount path did not exist | 1085.7 ps = 921.0 MHz | 790.4 ps = **1265.2 MHz** |

The popcount path is the only thing holding Rocket back. The next paths (`mem_reg_wdata[60]`, `[3]`,
`[4]`) sit at 1085 ps, so removing it is worth 29 percent, far larger than the 5 percent run-to-run
variance. `set_false_path -through` found exactly the 64 bits of the popcount input, so the cut is
precise. One query answered what the failed edit spent a build discovering.

**The change.** Rocket computes CLZ, CTZ and CPOP (and their 32-bit forms) with one shared 64-input
popcount tree, and they are the default branch of the ALU's unary operation. The control core runs
Gemmini's command code, not bitmap scanning or hashing, so the instructions were dropped, which is
an ISA change: software must be built without them. It takes two RTL edits, and the second is what
makes the first safe:

1. `RocketALU.sv`: the unary default branch returns zero, so synthesis deletes the popcount tree.
2. `Rocket.sv`: the six encodings are ORed into `id_illegal_insn`, so they trap rather than return a
   silently wrong answer.

**Three proofs, all Yosys SAT, none relying on reading the specification:**

| claim | scope | result |
|---|---|---|
| the edited ALU equals the original everywhere except the removed branch | every input | SUCCESS, 70,763 variables |
| the new trap term matches exactly the six instructions | against encodings written out independently | SUCCESS |
| no other legal instruction ever reaches the removed branch | the decoder's own logic, extracted from `Rocket.sv` (76 wires, 2 free inputs), over all 2^32 instructions, with the vector decoder's output left unconstrained | SUCCESS |

A fourth fact closes the loop without a proof: `ex_ctrl_alu_fn <= id_xcpt ? 5'h0 : id_ctrl_alu_fn`
(line 1322), so an instruction that traps hands the ALU an ADD, never the unary operation.

Together: every program that does not use those six instructions runs identically on the edited core,
and a program that does use them takes a clean illegal-instruction trap.

The third proof is the one that matters and the easiest to skip. The first two show the edit is
local; only the third shows the removed branch is unreachable, which is the difference between
removing a feature and introducing a bug that returns zero. Extracting the decoder's own cone rather
than trusting the ISA tables means it checks what this core actually decodes, including anything
the generator added.

Both files are generated by CIRCT firtool from rocket-chip, so a regeneration would restore the old
logic; the durable form of this change is disabling the bit-count instructions in the rocket-chip
configuration. The originals are kept as `Rocket.sv.orig` and `RocketALU.sv.orig`.

## 39. The FPU's wall was one line of Chisel: `require(latency <= 2)`

Entry 36 had filed the scalar FPU (Floating-Point Unit) under "needs a different design": 636 MHz
typical, 57 percent short, and the memory note from the library migration said not to chase it.
Before accepting that, the routed database was re-read at the slow corner with every failing
register-to-register endpoint grouped by the unit it ends in:

| endpoint group | endpoints | worst slack |
|---|---|---|
| FP64 FMA, `mulAddResult_pipe_b` | 104 | -1265 ps |
| FP32 FMA, same register | 43 | -836 ps |
| FP16 FMA, same register | 10 | -501 ps |
| FP register file write (rounding + writeback mux + write) | ~1200 | -399 ps |

One register name three times. In hardfloat's `MulAddRecFNPipe` (rocket-chip `FPU.scala`) the
whole `mulAddA * mulAddB +& mulAddC` is computed in ONE pipeline stage and captured there, and the
class begins with `require(latency <= 2)`. Rocket's `dfmaLatency` parameter, the obvious knob, can
only append registers at the output; raising it had been tried and had done nothing, and the note
recorded the symptom without the cause. A 53x53-bit multiply plus a 106-bit add is about 2165 ps
at that corner against a 1 GHz-typical line of about 1377 ps. Nothing downstream of synthesis
closes a 57 percent gap; the register had to move inside the multiplier.

**The change** is the textbook FMA (Fused Multiply-Add) pipeline, written where it belongs, in the
generator. Latency 3 of the pipe forms the partial-product rows and reduces them with a tree of 3:2
compressors to carry-save form (a sum row and a carry row, no carry propagation anywhere), registers
the pair with the aligned addend, and spends the next stage on the single carry-propagate add. The
identity is exact: every compressor level preserves the sum of its rows, so no row exceeds the
running total and the final truncation drops only zero bits. `FPUFMAPipe` at latency 5 uses that
pipe and registers the rounded result, which also lifts the rounding logic off the register-file
write path, the fourth wall. Two extra cycles on every scalar floating-point instruction, on a
control core whose floating point is not on the inference datapath.

The one coupling that mattered was not in the FPU. Saturn shares this FPU for its vector
multiply-add (`useScalarFPFMA`), and its configuration pins every FPU latency to its own
`fmaPipeDepth - 1` with a `require`. So the change is one number in the Systole configuration,
`fmaPipeDepth = 6`, and the FPU's writeback scoreboard, Saturn's sequencers and its shared-FMA
wrapper all regenerate from it. Hand-editing the emitted Verilog would have meant re-deriving all
of that by hand; the generator did it, and the diff against the previous snapshot confirmed that
nothing outside those eighteen files changed except source-locator comments.

**Proof, then measurement.** The stock and split pipes were co-simulated at all three widths on the
same inputs every cycle, every output bit compared for every valid input across the zero, infinity,
NaN, subnormal and finite classes, every op and rounding code: zero mismatches. A Rocket + Saturn
model with the same FPU parameters ran the rv64uf and rv64ud riscv-tests in Verilator, 23 of 23. A
vector program pushed `vfmacc` / `vfmul` / `vfadd` on FP64, FP32 and FP16 and a dependent
`vfmadd` chain through Saturn's shared path, bit-compared against scalar `fmadd`, with the same program on the stock
simulator as the control. (The control earned its keep in an unexpected way: the first versions of
that program disagreed with the scalar chain on BOTH designs identically, which pointed away from
the hardware and at the test. It was GCC dropping a `vsetvli` write-back in the chain loop, then my
own inline assembly; hardened, the check passes 4640 of 4640. A control that fails the same way as
the experiment is how a test bug announces itself.)

Then the number: the FPU, same flow, same library, went from 636.4 to **1168.4 MHz typical**
(462 to 862.7 MHz slow), 0 routed violations, for 9.7 percent more synthesized area. The block that
was going to force a separate slow floating-point domain fits the core domain with 17 percent of
margin. The durable lesson is the same as entry 38's: read the generator before ruling on the
netlist. The wall was a parameter's `require`, and the fix was to give the parameter a case it did
not have.

## 40. Re-pipelining a vector unit you did not write: read the walls, not the block

With the FPU closed (entry 39), the two Saturn blocks were the last measured blocks under 1 GHz, and
the standing diagnosis said "slower clock domain". The same method as entry 39 was applied first:
group every failing register-to-register endpoint of the routed netlist by the unit it ends in, at
the slow corner, and read the list top down.

**VectorMemUnit (810 MHz typical).** The worst path was a self-loop of five bits: the load address
sequencer's queue pointer selects the queue entry, the entry's fields feed the first-beat arithmetic
(`vstart * stride`, `vl * (nf + 1)`), that feeds the element-count minimum and the address adds,
`done` comes out the far end and increments the pointer. 1690 ps at the slow corner in a 1365 ps
budget, and the store side, the in-flight-queue tails and the store request queue hung off the same
structure. Two changes in the generator: the address generators and the segmenters run one cycle
behind their queue pointers, from REGISTERED copies of the selected entry, with the valid masked in
the cycle after `done` so a finished instruction cannot restart while the pointer advances; and the
first-beat constants are computed once when the instruction enters the queue and held in the entry.
The ordering blocks the generators see are one cycle stale, and the argument that this is safe is
short: an older store can only stop blocking, never start. Cost: one idle cycle per vector memory
instruction. Result, same flow, same library: **810 -> 1018.5 MHz typical** (592 -> 740.4 slow),
0 routed violations, after a density sweep (45 to 75 percent; 65 won, and 0.4 percent short at 65
before the segmenter half of the change).

**VectorBackend (613 MHz typical).** Its list was different in kind: thirteen thousand failing
endpoints, and the five worst groups all STARTED at one register, the execution unit's stage-0
valid, which was ANDed into the operand gating of every functional unit. A one-bit flop driving
every operand bit of twelve units is a 400 ps buffer tree before any arithmetic begins. Behind it,
five separate structures: the register-file write from units that write in their first stage, the
FP divider's first iteration, a one-stage 65x65 multiplier (the FPU's disease again), the reduction
accumulator, the FP compare. Each got its own change: a write-back register stage in the execution
unit (the units untouched; the port reservation moved by one cycle), the divider's inputs
registered, the multiplier split into a carry-save tree and one adder (the same tree as entry 39),
the load-write path through the register file's existing buffer register, and the gating removed.
Two of those were wrong on the first try, and the regressions caught both: the first write-back
design advanced the micro-op one more stage, which broke an assertion in the integer pipe that a
non-saturating op never reaches its second stage (the mixed-depth units must never see a stage they
did not declare); and the first multiplier split assumed 64-bit operands where Saturn's are 65
(sign- or zero-extended), which broke unsigned multiply-high at SEW 64. The second build after the
first four changes: 613 -> 641.7 MHz typical, with the load-write path and the gating fanout now on
top. With those two: **727.2 MHz typical** (450 -> 526.5 slow), 0 violations, 4018 failing endpoints
left of the original 13408. The third round registered the FP divide unit's class and
reciprocal-estimate results (they went combinationally from the operand register through the
estimate tables into the register-file write buffer and the reduction accumulator, the new top wall)
and the integer divider's request; it passed every regression and then failed global routing at 45
percent density, so the canonical build ran at 40: **757.3 MHz typical** (553.3 slow), 0 violations,
a quarter faster than the block it started from. What is left is structural: the
register-file READ path from the sequencer (a read stage, which changes the sequencer's issue
protocol), the integer divider's per-cycle loop, the FP compare. The block improved by a fifth and
did not close; the honest options are that read stage or a slower clock for the vector backend
alone, now that the FPU and the memory unit no longer need one.

Removing the operand gating exposed the one unit that depended on it. `MaskUnit` computed its stall
from `pipe(0).bits.tail` with no `valid`, which the zeroing had kept low while the unit was idle;
with the operands left alone, a stale tail bit held the stall high and the second mask op after a
mask op (`vfirst` after `vcpop`) never issued. A 12-line program and the stock simulator as control
found it in an hour; the fix is one `valid &&`, and the integer regression now carries the mask,
permute, slide, compress and reduction ops so the next such dependency cannot hide.

**The regressions are the story.** None of Saturn's own tests could be built here (the vector
test generator needs Go and a patched Spike), so three programs were written against a scalar
reference and run on a Verilator model of Rocket + Saturn with the flagship's parameters: vector FMA
through the shared FPU (4640 checks), integer ops from multiply-high to compress, slides, mask ops
and reductions (10776 checks), vector memory ops from strided and indexed to segmented, masked,
page-crossing and scalar/vector ordering (5488 checks), and the dividers (768 checks, with the
reciprocal-estimate outputs checksummed against the stock design because no scalar reference exists). The stock design ran
as the control every time. Two rounds were lost to the test harness itself before any hardware bug
was found: GCC dropped a `vsetvli` write-back in a chain loop, and `make run-binary` silently
rebuilt the model mid-run whenever a Chisel source changed. The rule that survived: when the control
fails the same way as the experiment, suspect the test; and never let a build system touch the
model while it is being measured.

**The closing round (2026-09-24): the issue decision was the block.** The 757 MHz build's wall
list said "register-file read path" and the standing recommendation was a read stage, one cycle
per instruction and a change to the sequencer's issue protocol. Before paying that, the five worst
paths were printed cell by cell, and they did not end in the register file at all. Every one of
them started in a sequencer's state register (an element width, an instruction bit), and every one
ran the same road: element index, shift by the element width, add the register number, one-hot
decode, AND against the older-write mask, OR-reduce to a hazard bit, AND with every port's ready,
and only then "issue", which is the enable of the operand registers, the pop of the slide buffer
and the update of its counter. 765 ps of the 1339 ps path were spent deciding WHICH element group
to read before any read began. The read path was the victim, not the cause. Three changes, each
probed on its own build so its effect was measured and not assumed:

- The FP divide unit's class and estimate results are captured on the second cycle after the
  operand register, with a 2-cycle setup constraint on those 67 registers (`vb_multicycle.sdc`)
  instead of a pipeline register the unit's protocol had no room for: 757.3 -> 945.9 MHz typical.
  Two attempts in between made things worse and were kept out: unconditional stage captures
  (890.0; the enable had been doing useful work), and a three-stage multiplier that put the final
  adder in the post-processing stage (864.3; four stages with the adder alone in its own stage
  brought it back to 932.6).
- Dedicated register-file read ports for the execute sequencer. The banks arbitrated each of its
  reads against the permute sequencer, the frontend or the store unit, whose requests decode late,
  so the execute sequencer's grant waited for the slowest requester every cycle. Three more 32-to-1
  read muxes per bank. This build crashed OpenROAD's global router (a segmentation fault inside its
  congestion iterations, a tool bug at 45 percent utilization after clock-tree synthesis), so its
  number is unknown on its own.
- The element-group ids themselves registered. They are functions of the sequencer's own state, so
  they are computed for the NEXT element group at dispatch and at each issue (from `next_eidx`,
  which was already a register) and held; the per-cycle derivation stays in the design as a
  simulation-only assertion against the registers. The vector-indexed gather is the one case whose
  element group depends on data (the gathered index), so the gather unit computes it once when it
  extracts the index and carries it through the index buffer. The slide buffer's compactor was
  restructured so the late pop-valid selects between precomputed sums rather than entering them.
  With all three: **1011.8 MHz typical / 733.8 slow, 0 violations**, at the same 40 percent
  density, and the canonical build from the flagship-regenerated netlist reproduced the probe to
  the tenth of a megahertz. The block started this patch at 613.0. The memory unit, rebuilt with the
  same RTL because the compactor it shares was restructured, went from 1018.5 to 1087.2 (794.5 slow):
  its last wall had been the load segmenter's pop count into that counter. Every measured block of
  the chip is now at or above 1 GHz typical.

Two things nearly cost a day. The result line of the probe script prints "block, finish, slow,
typical"; read as "slow, typical, fast" it made a 42-percent-density control look 219 MHz worse
than its 40-percent twin when it was 37 MHz better, and the note was written down before the
columns were checked. The lesson is the same one entry 39 recorded about frequency claims: a number
without its corner is not a number. And GCC 13.2 dropped the vector-configuration change between a
load and a widening intrinsic in the same statement, so the compiled `vsext.vf2` ran at the load's
element width and a brand-new regression failed on the new design AND on the previous one. The
control said "test", the control was right, and the widening sections are inline assembly now. Two
more regressions came out of this round (permutations and slides, 11380 checks; the integer pipe's
saturating, averaging, carry and widening ops, 7916 checks); every batch ran all seven plus the
riscv-tests before it was allowed near the flow.

## 41. A macro that no density could route: 4110 pins on one edge

Three blocks had never been built: the accumulator memory, the scratchpad and the transposer. The
standing note said "global-route congestion, lower the density", and the record showed exactly that
had been tried: the accumulator memory at 15 percent utilization ran thirty congestion iterations
and stopped with 16431 violations; at 8 percent with double halos it did not finish placement. The
congestion report named the culprit in its first line: every hot cell sat against the left edge of
the one SRAM macro, and every source net belonged to that macro.

The memory is 512 words of 2048 bits, a 1R1W register file the graybox bridge (entry 20) maps onto
one single-port FakeRAM macro. FakeRAM puts EVERY pin on the macro's left edge, at one pin per
routing track: 2048 data in, 2048 data out, address and control, 4110 pins on a 266 micron edge, on
Metal 4, at 48 nm pitch. A horizontal Metal 4 track can carry one wire. Four thousand wires have to
leave that edge on four thousand of its five and a half thousand tracks, and the logic that owns
them sits somewhere in the die; the router cannot turn them off the edge without crossing each
other on layers whose capacity is a fifth of the demand. Utilization was never the variable. The
memory block's logic is about 3500 square microns; the block IS the macro.

The fix is the one the memory compiler cannot do for you: bank the word. Eight macros of 512 by 256
bits, generated with the same FakeRAM process file, are 33 by 167 microns each with 526 pins on the
edge, six and a half tracks per pin. The graybox generator (`tools/gen_sram_wrappers.py`) grew a
`--bank` mode that emits the wrapper as eight data-slice instances with the address and control fanned
out, exact by construction, and renames the bank cell so the wrapper and the physical cell never
collide. Total macro area went from 70.5k to 44k square microns as a side effect of FakeRAM's area
model. The block then ran at the project's clock and library like every other block, timing-driven,
at 32 percent utilization, with 5 micron halos: routed clean on the first attempt, **0 violations,
1497.6 MHz typical / 1179.3 slow**, 136 minutes. (First recorded as 1707.4 / 1356.8: the sweep that
prints the result line had not loaded the SRAM macro's own library, so every path starting at the
macro's outputs was unconstrained and left out. Found and fixed 2026-10-05, when the same blind
spot hid the accumulator subsystem's next wall; the corrected numbers are from the fixed sweep.) The other two never-built blocks have the same
signature: the scratchpad's remaining congestion (72 violations after 25 iterations) is entirely
the accumulator readout nets at that same macro, and the transposer turned out to be a 128 by 128
grid of nearest-neighbour byte cells that a 10 percent "spread" placement had pulled apart; both
are queued with the banked macro and a normal density.

**The transposer (2026-09-25).** The second never-built block had been filed as "an all-to-all
transpose crossbar that congests even at 10 percent". Its netlist is a 128 by 128 grid of byte cells,
each connected to the neighbour on its right and the one below it, plus two control signals
broadcast to all 16384 of them; there is no crossbar anywhere in it. What had congested was the
10-percent "spread" placement itself: a placer that targets a uniform density puts every cell as
far from its neighbours as the die allows, so a design made of nothing but nearest-neighbour nets
becomes a design made of nothing but long nets. At the project's clock and library and 49 percent
density it passed global routing on the first try. It then spent four hours in the post-route
timing repair loop without moving the worst path by a picosecond: an input port to the far-corner
cell, whose slack is fixed by the block constraint file's placeholder input delay and which no
resizing can shorten. Bounding the loop to 5 percent of the endpoints did not help (the loop is
per-iteration, not per-endpoint); skipping the post-global-route repair for this block did, and
the run went straight through detailed routing: **0 violations, 1540.1 MHz typical / 1219.5 slow**
register to register, the internal broadcast path meeting timing as the clock-tree report had
already said it would. Two more things the run taught: detailed routing of 131 thousand flops takes
40 GB on this machine, so the block cannot share it with a vector-backend route, and a six-hour
guard on a run that has already passed its historic blocker is a guard that needs a longer fuse.

The lesson is the same as entries 33 and 36 in a different coat: a routing failure has a location,
and the location names the cause. Density is what you turn when you have not looked.


## 42. The scratchpad: a flat block's hierarchy, retrofitted one wall at a time (2026-09-27 to 2026-10-07)

The last block. Flat, the scratchpad is 1.2 million cells, and its detailed route wanted more memory
than the 62 GB machine has (entry 41 had already met its congestion at the accumulator readout). So
it became two things: a macro holding the accumulator half (the banked accumulator memory of entry
41, the shared accumulate adders, the read-out scaler, the two move-in scalers and, after a second
partition, the three queues that sat between them) and a shell holding the rest (the DMA (Direct
Memory Access) reader and writer, the write-path queues, the move-in pixel repeater, the four
scratchpad SRAM (Static Random Access Memory) wrappers and the glue), with the macro and the four
SRAM (Static Random Access Memory) macros dropped in as blocks. A Yosys `submod` partition
(`tools/split_partition.py`) does the cut at instance granularity; the glue stays in the shell.

**The macro closed.** 496 MHz typical at the first route, 621 after the accumulate adder was
pipelined (patch 0011: Gemmini's `Float +` is a full combinational fused multiply-add, recode and
unrecode included, and its "latency" registers sat after it), 840 after the scale multiply was
staged the same way (patch 0012), then a registered read-response queue (0013), the adder's
operands registered after the SRAM (Static Random Access Memory) read (0014), the read-out scaler
at latency 5, and the second partition that stopped the response from leaving the macro, sitting in
a shell queue and re-entering. **1015.4 MHz typical / 783.6 slow, 0 violations, 268 minutes,
2026-10-06.** Every patch was proven on a 16x16 check model against the stock design: two programs,
3116 and 1548 printed words, bit-identical each time (the words are in `rtl/patches/0012-gemmini-scale-pipe/out`).
Along the way the sweep that prints every result line turned out never to have loaded a child
macro's library, so every path starting at an SRAM (Static Random Access Memory) output had been
invisible; entry 41's numbers and the macro's were corrected, and the shell's placement gate was
written to load the child libraries explicitly.

**The shell did not.** Six floorplans, three fake-abstract probes, one real build to the router's
pin gate. What each one taught, in order, because each cost between 45 minutes and 7 hours:

1. The macro's pins were scattered per bus over three or four edges by the automatic pin placer,
   so one shell control signal had to reach pins 689 um apart around the macro: 90 repeaters in
   series on any floorplan (-5.3 ns). Fix: pins grouped per interface on the edge facing the partner
   (`flow/common/accsub_io_constraints.tcl`), a macro rebuild.
2. The first shell die was sized by a utilization rule and came out 95 percent empty; the shell's
   cells are a 265 um square next to 0.83 mm2 of macros. Fix: a hand floorplan
   (`tools/gen_shell_floorplan_v2.py`), SRAM (Static Random Access Memory) macros in facing pairs,
   the accumulator macro above them, bands at every pin edge.
3. Timing-driven placement buffered 380 thousand cells chasing 29 thousand placeholder port paths
   and crashed; the clock-tree and post-route repair loops spent hours on the same paths and moved
   nothing. Fix: wirelength-driven placement, both repair loops skipped, a placement timing gate
   (slow corner, register to register, on the placed database) before any clock tree.
4. The macro's exported abstract refused the parent's router at one pin: the obstruction carve had
   counted every via as metal on three layers. Fix: the via's name gives its two layers; a router pin
   gate (`flow/common/pa_gate.tcl`) that runs the real pin-access check on the placed database.
   Passed: 0 of 23402 pins refused.
5. With the pins grouped, all 700 worst placed paths ended at the DMA (Direct Memory Access)
   writer's 2048-bit data register, -8.4 ns: its request ready was computed the same cycle from the
   byte counters. Fix: ready from idle only (patch 0015, both engines, verified identical).
6. Then -6.3 ns on a loop the placed geometry explained: the macro's response valid at its top-left
   corner, the response accept on its right edge (an unnamed net the `n*` pattern had caught), a
   480 ps combinational arc inside the macro back to request ready, and the 600 enables of a queue
   strung along an 87 um band; 2.5 mm of wire each way, around the macro, where no repeater can
   sit. Fixes: the handshake cluster on one edge, the pin plan generated from what each port
   connects to inside the macro (`tools/gen_accsub_io_constraints.py`; Yosys renumbers the unnamed
   ports whenever the shell changes), request queues at both boundaries (patches 0016 and 0017,
   verified identical), bands sized for the partner logic of each pin edge and the die's own ports
   pinned per partner (`tools/gen_shell_floorplan_v3.py`).
7. Then **-7.55 ns**, 2026-10-07 09:23: the new writer request queue's own full flag into its 4200
   data flops, which the placer had spread across the die because their bits arrive from along the
   macro's edge and from SRAM (Static Random Access Memory) pipes a millimetre below.

That last one is the diagnosis. Gemmini moves 2048-bit rows every cycle through about a dozen
valid/ready handshakes, and its RTL (Register Transfer Level) assumes each landing register sits
near its sources. The split cuts every handshake loop so it crosses the boundary twice through pins
along a 689 um edge. Any 2048-bit register whose bits come from along that edge is spread out by a
wirelength-driven placer (2048 short data wires beat one long enable wire in its cost), and then its
single enable net is a 5 to 7 ns tree at the slow corner. The tool that keeps such registers
compact, timing-driven placement, is the one that crashes on this shell; synthesis merges any
duplicated enable registers written in Chisel, so the tree cannot be built by hand. The
architecture assumes proximity, the machine forbids flatness, the split destroys proximity, and the
open placer cannot restore it. A commercial flow with physically aware synthesis and register
duplication would most likely close this shell. The half with the arithmetic in it did close.

Untried, in order of promise: timing-driven placement with every port path false-pathed so only
register-to-register nets carry weight (a 45 minute probe that may still crash); placement fences
for the wide queues; a flow that can duplicate registers. The macro rebuild with the verified
patches and pin plan is staged behind a passing probe (`flow/soc/gemmini/scratchpad/chain/accsub_v3_chain.sh`).

The lesson: partition before you write the RTL (Register Transfer Level), not after. A block that
will be a macro's parent needs its wide registers next to its macro pins by construction, its
handshakes registered at the boundary, and its boundary nets named so a pin plan can follow them.
Every one of those is a day's work in Chisel and a week's work after the fact.

## 43. The scratchpad shell, continued: pins from the parent, fences, and six more handshakes (2026-10-19 to 2026-10-22)

Entry 42 ended with three untried ideas, in order of promise: timing-driven placement with the port paths
false-pathed, placement fences for the wide queues, and a flow that can duplicate registers. All of it ran on
a fake of the accumulator macro (its real size and timing models, pins placed wherever a map says, a blanket
obstruction), so a pin or floorplan idea costs one placement instead of a macro rebuild; the real macro is
rebuilt once, after the shell closes on the fake. The yardstick throughout: worst slow-corner
register-to-register slack on the placed database against the 900 ps slow-corner clock, gated at -900 ps.

What each step taught, in order:

1. **Pins derived from the parent settle fast and then stop mattering.** A loop placed the shell, took each
   macro pin's partner-cell centroid, projected it to the nearest edge per bus family and re-placed. By the
   second round no port changed edge and the mean move was 2 um, and the gate still failed by 7.3 ns. The two
   worst paths ran between macro pins less than 1 um apart: the delay was the shell's own logic, scattered.
   Timing-driven placement survived this time (the port paths false-pathed), the first time on this shell.
2. **A fence in the open placer is a group linked to a region, and it must come off before legalization.**
   `odb::dbRegion_create` plus `odb::dbGroup_create` plus `dbRegion_addGroup` in a pre-global-placement hook;
   the log's "Initialize Region" line confirms it. The resizer's buffers on fenced nets land inside the fence
   without being members, the detailed placer must evict non-members, searches only about 27 um, and fails
   on 1636 cells. A post-global-placement hook that deletes the groups and regions makes a fence steer global
   placement only. Fencing the write-request queues next to the macro took their path from -8195 to -594 ps.
3. **The edge a pin is on matters more than where along it.** The fence exposed the next round trip: the
   write dispatcher issues reads to the macro and to the scratchpad SRAMs (Static Random Access Memories) and
   needs both targets' ready in the same cycle, and the macro's read-request pins faced away from the SRAM
   (Static Random Access Memory) row. The derivation had also split single handshake interfaces over three
   edges (valid on one, ready on another, data on a third). A pin map that keeps every interface on one edge
   and turns the write path toward the SRAMs (Static Random Access Memories) took the worst path to -2739 ps;
   doing the same for the move-in path, to -2040 ps.
4. **Four more handshakes, each cut with a two-entry queue at the crossing, each proven identical.** The
   move-in pixel repeater's multiply, barrel shift and subtract were a full slow-corner cycle on their own
   (patch 0018); the DMA (Direct Memory Access) reader's beat packer accepted a new transaction and its first
   beat in the same cycle through the tracker's 16-way entry select (0019, the beat registered with its entry
   on arrival); each scratchpad bank's 1024-bit write select crossed the SRAM (Static Random Access Memory) row
   in the write cycle (0021, the arbitrated write registered, reads refused in both the decide and the land
   cycle so every read returns what it did before); the reader response and the accumulator scaler's output
   looped through the macro's ready (0022). Every patch: both check programs (3116 and 1548 words) identical to
   the stock model, the macro's netlist unchanged byte for byte.
5. **`chisel3.util.Queue` keeps unread fields alive across modules.** Its entries are a memory; the compiler
   narrows the memory to the fields consumers read, but only after deciding which ports are live, so an unread
   2048-bit tag field (the move-in data, carried in the reader's tag) stayed alive back through the macro's
   scaler: the macro grew from 1601 to 1735 boundary ports. A two-entry queue built from registers in the same
   module lets the compiler drop every unread bit; the macro came back byte-identical.
6. **A regeneration silently undid a closed block's fix.** The shell's beat packer was still 2 ns of logic
   after 0019. The standalone block had closed at 1024 MHz typical with an RTL (Register Transfer Level) patch
   (0007) that precomputes its shift amounts; the partition script refreshes the shell's RTL (Register Transfer
   Level) from the generated collateral and had overwritten the patched file with the unpatched one on
   2026-09-26. The script now re-applies 0007 and re-runs its formal and co-simulation proof every time.
7. **A placement gate is not the target.** On the routed blocks typical frequency is 1.37 times slow, so
   1 GHz typical is about -470 ps of slack against the 900 ps slow clock, and the placed numbers are before any
   timing repair. A repair pass on the placed database (three minutes) recovered about 270 ps at the worst
   point; counting endpoints beyond -470 ps after it shows what is really left, and it was more than the gate
   suggested: 12 to 13 thousand, almost all in 2048-bit structures.
8. **Narrow strips stretch wide datapaths.** All the shell's logic lived in strips 106 to 175 um wide around a
   689 um macro, so a 2048-bit register's select signal ran the length of a strip. Moving the macro up to the
   die's top edge (its top edge had no pins) made the channel above the SRAM (Static Random Access Memory) row
   309 um tall instead of 136; endpoints beyond -700 ps after repair went from 2066 to 431. Two placement traps
   on the way: a macro 0.8 um under the core edge leaves rows above it that took 18 thousand cells (block
   them), and widening the detailed placer's search window for every cell ran over an hour.
9. **The remaining structure is a late valid fanning out over thousands of data registers.** Patch 0023 lets
   wide queues capture into their free slot every cycle they have room (load enable from registers instead of
   the late valid), proven identical like the others: the reader response queue fell from 4055 endpoints short
   to 1655 in one run. The writer request queue then showed its data path instead: the merge's select ran down
   to the DMA (Direct Memory Access) read pipes beside the SRAM (Static Random Access Memory) banks and the data
   back up. Fencing those pipes next to the writer made everything worse (13519 short, 101 congestion hot bins).
10. **Placement noise is as large as the effects being measured.** The same design, floorplan and fences, placed
   with a different random seed: 12989 endpoints short of 1 GHz typical instead of 7031, and the placed worst
   -1667 ps instead of -1379. Every change after the floorplan move was judged on one run; from here on a
   variant needs several seeds before it counts.

Where it stands on 2026-10-22: the shell's worst placed slow-corner path went from -8.2 ns (entry 42) to between
-1.0 and -1.7 ns depending on the run, with four more patches proven identical (0019, 0021, 0022, 0023; 0018 before
them; 0020 written and left off) and the macro byte for byte unchanged throughout. After a quick timing-repair pass,
7 to 13 thousand endpoints remain short of 1 GHz typical, almost all inside 2048-bit structures: the reader response
queue, the writer request queue, the beat packer's buffer, the scratchpad read queues and the bank write registers.
The shell is not closed.

The lesson: in a 1024-bit-row datapath, every handshake's valid ends up as the enable or select of a few thousand
registers, so each one has to be either registered at its source and capture without it (patches 0018 to 0023),
or placed compactly with its consumers (fences, the taller channel). An open placer whose result moves this much
with its seed cannot tell a 20 percent improvement from noise in one run.


## 44. The scratchpad shell routes: half rate, a timed macro boundary, and pins the router can reach (2026-10-22 to 2026-10-29)

Entry 43 ended with 7 to 13 thousand endpoints short of 1 GHz typical, almost all inside 2048-bit structures, and a
placer whose result moved as much with its seed as with any change. Still on the fake accumulator macro (its real size
and timing models, pins wherever the parent wants them), the shell then went through clock tree, global route and
detailed route for the first time. The gate changed on 2026-10-29: closure is the typical corner at 1 GHz (setup at or
above 0, hold at or above -1 ps); the slow corner is reported, not closed.

1. **The DMA (Direct Memory Access) engines did not need full rate.** The memory system behind them delivers at most
   4 GB/s (8 bytes per beat at 500 MHz, one channel), one 16-byte beat every 4 cycles at 1 GHz. Patch 0024 runs the
   DMA (Direct Memory Access) region (reader, writer, zero writer, both pixel repeaters, their queues and the read
   pipes) every other cycle on the same clock: two-cycle constraints between the region's own registers only, and a
   phase gate on every link that crosses into full-rate logic, never inside the region. After two follow-ups (one phase
   register drove 34,535 loads, so it was copied per area; data captured into a free slot needs no gate at all) the
   census went from 7031 endpoints short to 29, 7 and 7 on three seeds.
2. **The library's clock wire model was the hold problem.** The stock parasitics script of ASAP7 (the Arizona State
   University 7 nm predictive process design kit) models clock wires at about four times the resistance per micron of
   Metal 6 or Metal 7, and lets the clock route from Metal 4 up. TritonCTS repeated the long clock nets deeply: 2.64 ns
   of latency, and a 3 percent derate on that broke hold on 15,813 endpoints. Modelling the clock on Metal 7 and routing
   it on Metal 6 and above took the group latencies from 2.2 to 2.5 ns down to 0.77 to 1.30 ns, and hold before repair
   from -304 to -119 ps typical.
3. **The macro had never had a timed boundary.** The last 8 typical failures were all on macro pins. The macro had been
   built against one flat constraint (input 70 ps, output 30 ps, from an ideal clock at its port) while its registers
   clock about 850 ps after the port, so inputs got almost two periods and outputs were not checked. Inside, pins ran 16
   to 24 cells deep, and two readies went pin to pin, so one ready looped macro, shell, macro in a single cycle. Patch
   0025 registers the handshakes at the boundary (skid queues, the accumulate read issued one cycle later): the first
   hierarchy rule every other Systole macro already followed. A trap on the way: the synthesizer numbers the macro's
   unnamed ports, and a change to the shell alone (0026) renumbered 487 of them, which silently made every input keyed
   by port name stale (timing models, pin map, budgets). A boundary signature check now gates every chain.
4. **Three more round trips, cut at the banks, each listed in full before designing the fix.** 0026 registers or gates
   a move-in's last-beat term and the dispatch valid's phase at each bank; 0027 puts a move-out request register
   between the dispatch queue and the banks (a 1.2 ns round trip across the die and back); 0028 makes each bank's
   move-in decision from bank-local registers. The first trace of 0028's eight paths found only one of their two causes.
   After 0028 the clock-tree stage met 1 GHz typical, +108 ps with 0 failing endpoints, a first for this shell (wp22).
   Patch 0029 (each bank's response data from a register) is proven and kept off, as insurance.
5. **Die ports are part of the floorplan.** Global route stayed capped at 20,000 congestion entries. The overflow was
   buffer chains crossing the die: the shell's 2,315-bit accumulator write ports sat on the die edge opposite their
   logic, and the memory ports on the edge opposite the fenced reader. Moving three port groups (the shell only) let it
   converge. Then 8.75 hours of global route were lost after it finished: with congestion allowed, the stage's antenna
   repair turns that permission off from its own options, and the next parasitics estimate found no routes. With
   congestion allowed, skip that antenna repair or pass it the same option.
6. **When a hot spot moves with the cells, the cause is the nets.** The first detailed routes jammed at the macro's
   bottom-right corner, and clearing cells out of the corner moved the jam 28 um. The macro's right edge carries 2,394
   reader-response input pins, each driven from the reader's response store, and a placement fence held that store
   below the macro, so every one of those wires turned the corner (944 of 948 congestion entries were there). The fix
   let the store follow its pins, split the reader's control off so it did not drift with the data, and placed one
   queue's control state machine as a compact cluster: all its flops and the gates between them, not one register's
   cone (a first try that moved only the read pointers left a 300 um detour). That gave the first clean clock-tree stage
   on this floorplan, +101 ps typical.
7. **Pins the router can reach: minimum width, three tracks apart.** What then stopped the route was the macro's pins.
   The bottom edge had 4,422 Metal 5 pins at a 0.096 um pitch (two tracks per pin) with obstruction slivers between
   them; the side edges, at 0.144 um, routed clean. Spread to 0.144 um, the bottom band still failed: a 0.072 um pin (a
   grown landing pad) plus a router wire on the next track merges into a 0.096 um shape that is not in Metal 5's width
   table, so it needs wide-metal spacing, and Metal 5's end-of-line rule has no corner-only exception (Metal 4's does).
   Every signal pin at the minimum width (0.024 um) cleared the bottom band and then the side edges. One blocker was the
   router itself: FastRoute crashed twice, deterministically (GRT-0183, a heap underflow in three-dimensional maze
   routing), in the round right after it dropped the clock nets' non-default rules mid-run. Clearing those rules before
   global route avoided it, at the cost of no extra spacing on the clock wires.
8. **Stop a route on a fresh number.** One route was stopped at 5 violations on a reading minutes old; late passes take
   seconds. The rule since: read the latest count in the same command that stops a route, and never stop one that is
   under about 50 and fell in its last five passes.

Where it stands on 2026-10-29: the shell (wp35e: the fake macro with the final pin geometry, die 1080 by 1824 um) routed
to 0 violations in 17 passes (313,095 / 78,543 / 58,350 / 5,557 / 1,443 / 465 / 185 / 125 / 108 / 48 / 28 / 28 / 2 / 1
/ 1 / 1 / 0), and after extraction meets 1 GHz typical on setup (+22 ps, 0 failing) but not hold (-22 ps over 65
endpoints, against a -1 ps gate). The slow corner is reported only: about -360 ps against the 900 ps slow-corner clock.
Entry 45 closes the hold and builds the real macro inside the routed shell.

The lesson: the parent's last failures were on the child's pins every time, and each time the fix was the child's
boundary (registered handshakes, pins on the edge that faces their logic, a pin row the router can reach), not more
effort in the parent.

## 45. Closing a macro inside a frozen parent (2026-10-29 to 2026-11-01)

The plan since entry 43: close the shell on the fake accumulator macro, then build the real macro once, to the shell's
pins. Two rules were set at this point: the shell is never re-placed or re-routed again (a rerun costs a day), only
changed in place; and closure means the typical corner at 1 GHz.

1. **A hold fix with no geometry.** The library's three threshold-voltage families (super-low, low, regular) are the
   same cells with a different implant layer: same outline, pins and metal, checked on all 212 cells. Swapping a cell
   to a slower family changes its timing and nothing physical, so the routed database and its extracted parasitics stay
   valid. 239 swaps on the shell's hold paths (228 cells, 217 to low and 11 to regular threshold voltage, mostly launch
   flops, small buffers and inverters) took hold from -22 ps over 65 endpoints to +2 ps with setup unchanged at +22 ps,
   in about four minutes. The shell was frozen there.
2. **The real macro, built once to the shell's pins.** The same synthesis, pins exactly where the shell's routing lands
   (11,482, at minimum width), a typical-corner repair at the global-route stage on internal paths only (the pin paths
   belong to the budgets), and a detailed route to 0 violations in 9 passes. Its own hold closed with the same kind of
   swap (5,990 cells). Re-timed against the real macro's models, the frozen shell met 1 GHz typical on every endpoint,
   setup +22 ps and hold +2 ps (2026-10-30).
3. **But the real macro's metal did not fit the parent's.** The shell's routing checked against the real macro's
   abstract gave 13,663 violations where the fake gave 48. The fake's edge band was a different macro's obstruction map
   with gaps in it, and the shell had routed into those gaps (32,305 shell shapes from 11,805 nets inside the macro's
   footprint); the real macro's metal sat there. From then on the parent's metal was the constraint: every shell shape
   inside the footprint is a fact the real macro has to route around.
4. **Routing a child around frozen parent metal, one failure at a time.** Every version reused the same placed and
   clock-tree database and changed only what the router sees near the edge:
   - the shell's shapes as keep-outs: the ones of each pin's own signal blocked the pins (stalled at 684);
   - pins extended inward along their tracks to 3.2 um: they met the macro's own Metal 5 power straps (wide-metal
     spacing, so pins beside a strap were cut to 0.6 um) and other shell nets head-on;
   - a planned extension (at most 0.8 um, 0.15 um clear ahead of each tip), checked first with a pins-only abstract
     against the shell (48, the fake's own baseline): stalled at 388, half of them against the pin's own signal seen
     as an anonymous obstruction;
   - the shell's own wiring for each signal absorbed into that signal's pin, so the macro's wire may touch it and every
     other net keeps its spacing: 19 left, timing closed again;
   - via blockages over the pins' outer 0.4 um (never longer than the pin: 7 shorts the one time they were): 20 left,
     0 metal shorts;
   - every absorbed sliver under 0.06 um deep dropped. A shell wire clipped at the macro outline has a cut side that
     reads as a wire end the real wire does not have; turning the slivers into obstructions instead raised the count to
     116. Dropped: 5 left (v11j).
5. **The checkers disagree, so name the measure.** The export's abstract widens obstructions by 10 pitches, merges them
   and shrinks them back, which fills every gap under 20 pitches, so a shell wire legally between two macro shapes reads
   as an overlap. The real-metal check uses an abstract with no widening, cropped to the 12 um edge band. On one routed
   macro the standalone checker reported 5,902 violations where the router's own last pass reported 20 (4,886 of them
   name a single net: same-net shapes it does not merge). The open KLayout rule deck for this library flagged about 9
   million Metal 2 spacing pairs, mostly on standard cells: not calibrated, so not usable as sign-off. The measures used
   are the router's own final count and the shell's real metal against the macro's real metal, classified net by net.

Where it stands on 2026-11-01:
- Timing: the Scratchpad (the frozen shell plus the real accumulator macro, v11j) at 1 GHz typical, routed and extracted:
  setup +22 ps and hold +2 ps with 0 failing endpoints; the macro alone +3.7 ps setup, hold at or above -1 ps on every
  endpoint. The slow corner does not close (-357 ps against a 900 ps clock) and was not a target.
- Routing: the shell 0 violations (routed against the fake with the final pin geometry). The macro 5, all Metal 4
  end-of-line flags on its outline: 4 where a pin's outer end counts as a wire end only while the macro is routed alone
  (in the assembly the shell's own wire continues out of that pin), and 1 between shapes of one net. The shell's real
  metal against the macro's: 10,032 raw flags, all classified (9,985 the macro's wire meeting its own pin, 38 already in
  the shell's own baseline, 9 a macro wire ending on its own pin), 0 genuine conflicts.
- Power: every VDD and VSS shape connected, in the shell and in the macro (connectivity only, no voltage-drop analysis).
- Layout: one merged 3.5 GB layout, 1080 by 1824 um, with the macro placed once with its own 12.4 million shapes, and all
  three threshold-voltage families present.
- What it is not: the SRAM (Static Random Access Memory) macros are FakeRAM black boxes (sized models, no layout); there
  is no calibrated open sign-off deck for this library, so "clean" means the router's count plus the classified
  real-metal check; the shell's clock nets were routed without non-default spacing; and hold includes 25 ps of clock
  uncertainty.

The lesson: a fake child fixes the parent's metal around it. Whatever the fake leaves open, the parent fills, and the
real child then has to be built inside what the parent did. Make the fake's edge band solid (or keep the parent out of
it), check every pin idea with a pins-only abstract against the parent before spending a route on it, and decide early
which checker counts: here three of them disagreed by more than five orders of magnitude (20, 5,902 and about 9
million on the same macro).
