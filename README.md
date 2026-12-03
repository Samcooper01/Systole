# Systole

> **Still in progress.** Every block is finished and the full chip is assembled and routed, but the top level is not yet timing-closed. [Where it stands](#where-the-top-level-is).

**A chip for running large language models, taken from architecture to a routed 7 nm layout as a solo project on open-source tools: 26 blocks at 1 GHz at the typical corner, and the full chip assembled and routed.**

| 19.9 mm² | 7 nm | 24 | 34.7 M | 1.28 M | 2 clocks |
| :---: | :---: | :---: | :---: | :---: | :---: |
| die, 5.1 x 3.9 mm | predictive process from Arizona State University | hardened blocks and memories placed as fixed macros | standard cells of logic across every block, plus 73 M filler cells | nets routed at the top level, between the blocks | 1 GHz array side, 500 MHz processor side (targets) |

<a href="https://samcooper01.github.io/Systole/"><img src="docs/banner.png" alt="Systole: large language model inference accelerator, from architecture to a routed 7 nm chip. 34.7 million standard cells of logic, every block at 1 GHz at the typical corner, a 128x128 systolic array, a 19.9 mm² die. Read the interactive write-up at samcooper01.github.io/Systole." width="100%"></a>

<p align="center">
  <a href="https://samcooper01.github.io/Systole/"><b>Interactive write-up</b></a> ·
  <a href="docs/fullchip-summary.md">Results summary</a> ·
  <a href="docs/pd-sticking-points.md">Problems solved</a> ·
  <a href="https://www.linkedin.com/in/sam-cooper12/">Sam Cooper on LinkedIn</a>
</p>

The project started from the architecture: how big the array should be, how much on-chip memory it needs, and what the vector unit has to handle, all sized against the matrix shapes in Llama-3-8B. The hardware is generated with [Chipyard](https://github.com/ucb-bar/chipyard) and laid out with [OpenROAD](https://github.com/The-OpenROAD-Project/OpenROAD) (via [OpenROAD-flow-scripts](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts)) on the [ASAP7](https://github.com/The-OpenROAD-Project/asap7) predictive 7 nm kit from Arizona State University. ASAP7 is a research kit, not a real foundry process, so none of this has been to silicon.

All 26 blocks were built to finished layout on their own, and each one runs at 1 GHz or better at the typical corner. They were then assembled into a single routed chip. The top level is not timing-closed; the reasons are further down.

The [interactive write-up](https://samcooper01.github.io/Systole/) walks through the design with a systolic array you can step through, a clickable chip and a zoom from the chip down to 16 multiply-add units. If you only read one other file, make it [`docs/pd-sticking-points.md`](docs/pd-sticking-points.md). It's a log of 45 problems hit along the way and how each one was worked through. [`docs/fullchip-summary.md`](docs/fullchip-summary.md) has the results on two pages, and [`docs/HANDOFF.md`](docs/HANDOFF.md) covers every block's status and how to rebuild it.

## The design

<p align="center">
  <img src="docs/img/01_chip.jpg" alt="The routed Systole chip, 5128 by 3888 micrometres. The large square on the right is the 128x128 matrix array, split into four 64x64 clusters. The tall block at the bottom left is the Scratchpad memory, and the processor blocks sit above it at the top left." width="900">
  <br><em>The routed chip, about 20 mm². The big square on the right is the 128x128 matrix array, the tall block at the bottom left is the Scratchpad, and the processor blocks sit at the top left.</em>
</p>

Running a large language model is mostly multiplying big matrices, so most of the chip is a systolic array: a 128x128 grid of small multiply-add units, 16,384 in all. Data moves across the grid one step per clock, so every number fetched from memory gets reused many times. The design takes 8-bit floating-point inputs and accumulates in 16-bit floating point. The array in the layout, though, is the 8-bit integer version of the array, and a wrapper adapts it to the rest of the chip.

<p align="center">
  <img src="docs/soc.png" alt="Block diagram: a Rocket tile holds the Rocket control core, the Gemmini matrix accelerator with the 8-bit floating-point datapath, and the Saturn vector unit; the tile connects over the TileLink interconnect to a level-2 cache, a memory controller and off-chip memory holding the model weights; a serial link connects to the host." width="760">
</p>

Around the array:
- The Scratchpad, an on-chip memory that feeds the array and collects its results.
- A [Saturn](https://github.com/ucb-bar/saturn-vectors) vector unit for everything that isn't a matrix multiply: softmax, normalization, activations and position encoding.
- A Rocket core that runs the generation loop and drives the other blocks.
- A level-2 cache, a memory controller and a serial link to the host.

The array itself is [Gemmini](https://github.com/ucb-bar/gemmini) with a custom 8-bit floating-point datapath. On top of the generated code sit about 30 patches, mostly to make slow blocks fast enough. The architecture sweeps are in `sweeps/` and `docs/`.

## How it was built

The whole chip is far too big to lay out in one pass on a 62 GB machine, so it was built from the bottom up. Each block went through synthesis, floorplanning, placement, clock tree, routing and extraction on its own. Once a block was done, it was frozen and used as a fixed piece in the level above.

The array alone has five of these levels:

```
multiply-add unit  ->  4x4 cluster  ->  16x16 cluster  ->  64x64 cluster  ->  128x128 array
     19.6 µm             99 µm            416 µm             1700 µm            3488 µm
```

Every level broke in a new way: pins the router couldn't reach, power straps sitting on top of pins, a clock tree the tool wouldn't build. Those are the stories in the sticking-points log.

| <img src="docs/img/02_mesh_hierarchy.jpg" alt="The 128x128 array with its four 64x64 clusters named and their 16x16 clusters outlined" width="400"> | <img src="docs/img/04_mesh_cluster4.jpg" alt="One 4x4 cluster: 16 multiply-add units, each showing its own cells and wiring" width="400"> |
| :---: | :---: |
| The 128x128 array, built from four 64x64 clusters | One 4x4 cluster of 16 multiply-add units |

## Results

These are register-to-register numbers. Typical is 0.70 V at 25 °C, and slow is 0.63 V at 100 °C. The target was 1 GHz at typical; slow is reported alongside it.

| Block | Typical | Slow | Notes |
| --- | --- | --- | --- |
| 64x64 array cluster | 1185 MHz | 901 MHz | Hand-built clock tree; routed skew went from 559.6 ps to 150.8 ps |
| 128x128 array | 1344 MHz | 1017 MHz | Setup only. Hold fails between the four clusters |
| Rocket core | 1334 MHz | 978 MHz | Up from 974. Dropped the bit-count instructions, proved the rest unchanged |
| Floating-point unit | 1168 MHz | 863 MHz | Up from 636. Pipelined inside the multiplier |
| Vector backend | 1012 MHz | 734 MHz | Up from 613. Re-pipelined in 19 verified steps |
| Data cache | 1177 MHz | 885 MHz | Up from 744. Faster cell library plus a density fix |
| Scratchpad | 1 GHz | not met | A hardened memory macro inside a frozen parent block |

The full table of 26 blocks is in `docs/HANDOFF.md`.

## Where the top level is

The assembled chip is 5128 x 3888 µm. It has about 1.06 million top-level cells, 24 blocks and memories, and 1.28 million routed nets. It runs on two clocks: the processor side at half rate, everything else at 1 GHz. It's placed, routed, has its power grid and filler cells, and it doesn't close.

The router flattened out at about 1.36 million violations, most of them from congestion over the Scratchpad. At the typical corner there are 44,247 setup failures and 26,673 hold failures. So there is no frequency claim for the chip as a whole, only for the individual blocks. Fixing the top would mean weeks of congestion and timing work, so the project stops at an assembled checkpoint.

There are a few other limits:
- The on-chip memories are stand-in models. They have the right size, pins and timing, but no real memory inside.
- ASAP7 has no open, calibrated design-rule deck, so violation counts are the router's own.
- The 128x128 array misses hold between its clusters. It stays frozen rather than being respun.
- The array in the layout is the 8-bit integer version of the design, wrapped to fit the floating-point chip.

## Some of the more interesting problems

All of these are written up in full in the sticking-points log.

**The clock tree the tool couldn't build (entry 32).** In the 64x64 cluster, clock skew was 37% of the cycle. The OpenROAD source turned out to have two conditions that keep its clock tree builder from working on a level made only of macros. The fix was a balanced tree built by hand and handed to the tool already finished. That took the cluster from 852 MHz to 1185 MHz typical.

**Dropping instructions the core didn't need (entry 38).** The Rocket core's slowest path ran through six bit-counting instructions that the control code never uses, so they were dropped. Formal checks in [Yosys](https://github.com/YosysHQ/yosys) confirmed nothing else changed. That took it from 974 MHz to 1334 MHz.

**Fitting the router in memory.** The full-chip detailed route wouldn't fit in 62 GB. A patch to the OpenROAD router holds back workers when memory runs high and hands freed memory back sooner. With it, the route finished at a steady 50 GB.

## Repository layout

- `docs/` holds the summary, the sticking-points log, the handoff and the pictures.
- `rtl/` is the generated Verilog for each block plus the full-chip version. `rtl/patches/` has every patch with its proof or simulation.
- `flow/soc/` has one folder per block with its flow config, file list and pin scripts.
- `flow/common/` and `tools/` are the shared scripts: clock trees, macro export, pin checks, timing sweeps.
- `flow/fullchip/` is the full-chip simulation, and `flow/fullchip_top/fp6/` is the final chip top.
- `sweeps/` and `runs/` are the early architecture sweeps and synthesis runs.

## Rebuilding

Layout databases, netlists and timing models are build outputs, tens of gigabytes in all, so they aren't checked in. Everything can be rebuilt from the configs and scripts. `docs/HANDOFF.md` lists the build order and tool versions. The biggest steps take most of a 62 GB, 32-core machine. The configs still contain absolute paths from the original build machine (`/home/sam/...`), so you'll need to point them at your own checkout.
