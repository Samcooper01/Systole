# Systole: full-chip summary (2026-12-02)

Systole is an open-source accelerator for large language model inference, taken from architecture to a placed and routed chip on open tools:
- the [OpenROAD](https://github.com/The-OpenROAD-Project/OpenROAD) physical-design flow ([OpenROAD-flow-scripts](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts));
- the [ASAP7](https://github.com/The-OpenROAD-Project/asap7) 7 nm predictive process kit from Arizona State University.

The design is built from [Chipyard](https://github.com/ucb-bar/chipyard) generators:
- a 128x128 systolic matrix array ([Gemmini](https://github.com/ucb-bar/gemmini) with a Systole datapath);
- the [Saturn](https://github.com/ucb-bar/saturn-vectors) vector unit;
- a Rocket control core.

This page says what was built, what was measured, and what is not finished. Every frequency names the block and the corner. ASAP7 is a predictive kit, not a real manufacturing process, so none of this is silicon.

<p align="center"><img src="img/01_chip.jpg" alt="The routed Systole chip top, 5128 by 3888 micrometres, with every hardened block outlined and named: the 128x128 matrix array (Mesh) on the right with its four 64x64 clusters, the Scratchpad at the bottom left, and the processor cluster blocks at the top left" width="900"></p>

## 1. The blocks (each hardened on its own)

The chip was built bottom up. Each block went through the whole flow on its own: synthesis, floorplan, placement, clock tree, routing and extraction. Each finished block was then frozen and used as a fixed macro by the level above it. The goal for every block was 1 GHz at the typical corner, register to register. The slow corner is reported next to it but was never a target.

The full measured table (26 routed blocks) is in [`HANDOFF.md`](HANDOFF.md), section 2.1. The blocks worth naming:

| Block | Typical corner | Slow corner | Notes |
| --- | --- | --- | --- |
| 64x64 array cluster (4,096 processing elements) | 1185 MHz | 901 MHz | Hand-built, balanced clock H-tree; the stock clock tree tool cannot build trees on a macro-only level (traced to two conditions in its C++ source) |
| 128x128 Mesh (16,384 processing elements) | 1344 MHz (setup only) | 1017 MHz (setup only) | **Hold is not met between its four 64x64 clusters at typical.** The Mesh is frozen, so this is carried as a stated caveat |
| Rocket control core | 1334 MHz | 978 MHz | Was 974 MHz typical. Raised by a register transfer level change proven safe by formal equivalence checks (bit-count instructions now trap) |
| Floating-point unit | 1168 MHz | 863 MHz | Was 636 MHz typical. Pipelined inside the Berkeley hardfloat multiplier, in Chisel |
| Vector backend / vector memory unit | 1012 / 1087 MHz | 734 / 795 MHz | Re-pipelined across 19 Chisel change batches |
| Data cache | 1177 MHz | 885 MHz | Faster threshold-voltage library plus a density fix |
| Scratchpad (shell plus hardened accumulator macro) | meets 1 GHz | not closed | Setup +22 ps, hold +2 ps, 0 failing endpoints at typical. A macro inside a frozen parent |

Every routed block in the table reaches 1 GHz or more at the typical corner. Each problem that stood in the way is written up as a story in [`pd-sticking-points.md`](pd-sticking-points.md) (45 entries).

Caveats that apply to every block:
- **The memories are stand-in models.** They have the right size, pins and timing, but nothing inside them.
- **Routing violations are the router's own count.** No calibrated open design rule deck exists for ASAP7, so there is no independent design rule sign-off.

## 2. The chip top

All blocks frozen, assembled into one flat top in `flow/fullchip_top/fp6/`.

**Register transfer level.** One consistent full-chip register transfer level (configuration `SystoleFP8SaturnMesh1L0TwoClockSpadPortsConfig`, built by `tools/build_fullchip_rtl.sh`) that uses every hardened block's exact sources. The work included:
- **Mesh wrapper:** the hardened Mesh is the 8-bit integer array. A generated wrapper (`tools/gen_mesh_int_wrapper.py`) and an integer-to-16-bit-float converter fit it into the floating-point Gemmini. Every converter input value was checked against a reference.
- **Two clocks:** the processor cluster runs at half rate (500 MHz) through phase-aligned synchronous crossings. The array, the Scratchpad and the uncore run at 1 GHz.
- **Patches 0030 to 0033:** read-modify-write logic for the masked top memories, and registered Scratchpad boundaries.
- **Simulation before layout:** each change was simulated first.
  - A Mesh co-simulation passed 10,000 random cycles with 0 mismatches.
  - A matrix multiply ran correctly on the full-chip simulator. The tests are in `flow/fullchip/tests/`.

**Physical top.**

| Item | Value |
| --- | --- |
| Die | 5128 x 3888 µm (19.9 mm²) |
| Top-level cells | 1,060,623 |
| Macros | 24 |
| Power-grid bridges into the hardened blocks | 4,270 of 4,270 connected |
| Clock tree | One hand-placed buffer branch per consumer, each padded up to the Mesh's internal clock delay of about 5.7 ns |
| Filler and decoupling cells | About 16.2 million |

**Routing.** The detailed route of a 1.3-million-net top would not fit in 62 GB of memory with the stock router. I patched the OpenROAD detailed router (`flow/fullchip_top/fp6/route/openroad_gcell_pitches.patch`) to:
- start a worker only when memory allows;
- return freed memory to the system once a minute during a batch;
- drop each finished worker's rule-checking engine at once.

With the patch, the route ran at a steady 50 GB peak. It took seven attempts: memory kills, one stopped for its margin, one lost to a shutdown.

## 3. Where the top stands (honest)

The chip is **assembled, placed, routed and filled. It is not closed.**

**Routing violations: 1,359,831.** The router's count after three repair passes (1,749,501, then 1,442,921, then 1,359,831), where it stopped improving. The violations are real congestion, mostly over the Scratchpad, not first-pass noise. Global routing already showed 218,241 overflows on the upper metal there.

**Timing (typical corner, extracted parasitics of the routed top, 1,280,186 nets):**

| Check | Failing endpoints | Worst slack | Total negative slack |
| --- | --- | --- | --- |
| Setup | 44,247 | -29,992 ps | -164.2 million ps |
| Hold | 26,673 | -2,037 ps | (not recorded) |

The largest failing groups: top-level logic to top-level logic (28,941 setup endpoints), and top-level logic into the Mesh (7,414 hold endpoints). So the chip as a whole makes no frequency claim. The blocks keep their own.

**Not done:**
- A final layout file that includes the top-level power grid and filler.
- A full-chip design rule check with an independent deck.
- A layout versus schematic check.
- Power and voltage-drop analysis.
- The placement check of one of the four filler windows (the check itself ran out of memory; the other three are clean).

Closing the top would take weeks of work on top-level congestion and timing. That is out of scope for this checkpoint.

## 4. Pictures

Rendered from a merged layout with every block's real geometry. Metal 9, which inside the blocks is almost all power straps, is hidden. Stand-in memories show as empty boxes.

| | |
| --- | --- |
| <img src="img/02_mesh_hierarchy.jpg" alt="The 128x128 Mesh with its four 64x64 clusters named and the 16x16 clusters outlined" width="420"> | <img src="img/04_mesh_cluster4.jpg" alt="One 4x4 cluster with its 16 processing elements, each showing its own cells and wiring" width="420"> |
| The Mesh: four 64x64 clusters, each made of 16x16 clusters | One 4x4 cluster: 16 processing elements |
| <img src="img/05_processor_cluster.jpg" alt="The processor cluster blocks: floating-point unit, Rocket core, vector units, data cache and others, each outlined and named" width="420"> | <img src="img/06_scratchpad.jpg" alt="The Scratchpad block with the hardened accumulator macro outlined inside it" width="300"> |
| The processor cluster | The Scratchpad with its hardened accumulator macro |

## 5. Where things are

| Path | What it holds |
| --- | --- |
| `docs/pd-sticking-points.md` | Every physical-design problem solved, told as a story (45 entries) |
| `docs/HANDOFF.md` | Block status, measured table, build order and environment |
| `flow/soc/` | One directory per hardened block: `config.mk`, file list, pin and grid scripts |
| `flow/common/`, `tools/` | Shared flow scripts: clock H-tree, macro export, pin gate, timing sweeps |
| `rtl/patches/` | Every register transfer level and Chisel patch, each with its proof or simulation |
| `rtl/fullchip/` | The full-chip register transfer level the top was built from |
| `flow/fullchip/` | Full-chip simulation and the Mesh co-simulation |
| `flow/fullchip_top/fp6/` | The chip top: floorplan, macro placement, power grid, clock tree, routing, filler, routed timing and picture scripts |

Databases, netlists, timing models and layouts are build outputs (tens of gigabytes) and are not in the repository. Each is rebuilt from the configurations and scripts above.
