# Run 02: array-size finalization (Tier 2 - real area + timing)

Finalizes the systolic array dimension with real post-synthesis area and timing,
combining the Phase A prefill sweep (cycles per size) with a synthesized processing
element (area + frequency). No full-Gemmini synthesis needed: only the array (mesh)
scales with size, and the mesh is DIM^2 identical processing elements.

## Inputs
- **Phase A** (`sweeps/scale-sim/phase-a`): weighted prefill cycles + utilization per size, output-stationary.
- **PE_256** (`timing/`): the compute processing element (multiply-accumulate + 32-bit accumulators + output shift/round), synthesized standalone to ASAP7 RVT.

## Processing-element results (`timing/`)
| Metric | Value | How |
|---|---|---|
| Area | **129.72 um^2** (1397 cells) | Yosys synth of `PE_256`, ASAP7 RVT typical |
| Critical path | **330.4 ps** | OpenSTA, worst reg-to-reg (through output shift/round) |
| Frequency | **3.03 GHz** | post-synth, pre-layout, ideal clock, typical corner |

Frequency is **size-independent**: a systolic array communicates only between adjacent
processing elements, so the per-element path does not grow with the array. The 3.03 GHz
is optimistic (no wire parasitics yet); it **derates in physical design** - use a
conservative ~1 GHz clock target for place-and-route, then close up from there.

## Figure of merit (`figure_of_merit.py`)
Area = DIM^2 x 129.72 um^2 (only the mesh scales). Peak TOPS = 2 x DIM^2 x Fmax.

| array | mesh area | util% | peak TOPS | sust TOPS | prefill (ms, 32 layers) | TOPS/mm^2 |
|---|---|---|---|---|---|---|
| 16  | 0.033 mm^2 | 98.6 | 1.6  | 1.5  | 20130 | 46.1 |
| 32  | 0.133 mm^2 | 97.1 | 6.2  | 6.0  |  5108 | 45.4 |
| 64  | 0.531 mm^2 | 94.3 | 24.8 | 23.4 |  1315 | 44.1 |
| **128** | **2.125 mm^2** | **89.2** | **99.3** | **88.6** | **348** | **41.7** |

## Decision: 128x128, output-stationary
1. **Area efficiency (TOPS/mm^2) is flat** across sizes (46 -> 42). A systolic array gives
   you what you pay for in processing elements, so the figure of merit does not penalize
   going big - the small drop is only falling utilization.
2. **Absolute throughput and prefill latency strongly favor big**: 128x128 is ~58x faster
   than 16x16 at essentially the same area efficiency. Prefill latency (time-to-first-token)
   drops from 20 s to 0.35 s for the whole model.
3. **128 is the knee**: utilization only falls to 89% at 128 because attention's 128-deep
   matmuls (head dimension = 128) fit a 128-wide array exactly - no tiling waste. Going past
   128 would waste columns on attention and blow area.
4. Confirms the North Star flagship target (128x128) with rigorous justification rather
   than assertion.

## Drives physical design
- **Array area budget**: 2.125 mm^2 for the mesh (plus peripherals: scratchpad/accumulator SRAM, controller).
- **Clock target**: ~1 GHz for place-and-route (derated from 3.03 GHz post-synth).
- **Sustained compute**: ~88 TOPS at 89% utilization (8-bit).

## Numerics: int8 vs 8-bit floating-point (E4M3)
The signature datapath is 8-bit floating-point. Built as `SystoleFP8Config` (Chipyard):
E4M3 `Float(4,4)` inputs, FP16 `Float(5,11)` partials, FP32 `Float(8,24)` accumulate -
the H100-style mixed-precision scheme. The FP8 compute processing element is `PE_16`
(synthesized in `timing-fp8/`). Two Gemmini generator fixes were needed (the integer
GELU/softmax unit cannot elaborate with a floating-point accumulator - see below).

| datapath | PE area | mesh @128 | Fmax | sustained TOPS @128 (89% util) |
|---|---|---|---|---|
| int8 (PE_256, BOTH)          | 129.7 um^2 | 2.13 mm^2 | 3.03 GHz | 88.6 |
| FP8 E4M3, FP32 acc (OS)      | 454.7 um^2 | 7.45 mm^2 | 0.64 GHz | 18.7 |
| **FP8 E4M3, FP16 acc (OS)**  | **197.8 um^2** | **3.24 mm^2** | **2.70 GHz** | **79.0** |

**The "FP8 tax" was really an "FP32-accumulate tax."** With an FP16 accumulate, FP8 collapses
to ~1.5x int8 area and near-parity throughput (0.89x), at 2.70 GHz post-synthesis
(~1.4-1.6 GHz expected post-route, comfortably over 1 GHz). FP8 buys wider dynamic range
(preserves Large Language Model accuracy where int8 quantization degrades it).

**LOCKED datapath: FP8 E4M3 inputs, FP16 partials, FP16 accumulate, output-stationary.**
FP16 accumulate was chosen to clear the >1 GHz target. Known risk accepted: FP16's 5-bit
exponent can overflow on the deepest reductions (K up to 14336); mitigate with input/loss
scaling.

**Why lightening the accumulator was the lever (not pipelining):** Gemmini's processing
element is combinational by design ("fully combinational when integrated into a Mesh"), so
the array clocks at the processing-element combinational delay. `tile_latency` only adds
delay registers *between* tiles (`ShiftRegister(in_a, tile_latency+1)`); it does not split
the processing element's internal logic, so there is no config knob to internally pipeline
the MAC. The FP32 shift/clip/add was the heavy path; FP16 accumulate is the clean, low-risk
fix (versus RTL surgery to pipeline the MAC against Gemmini's combinational assumption).

### Gemmini generator changes (FP datapath)
- `AccumulatorScale.scala`: the integer GELU/softmax approximations (`iexp`/`igelu`, using
  `32.S`) are elaborated in every `MuxCase` branch and cannot mux with a `Float`
  accumulator. Guarded those branches at the Scala level on `has_normalizations`
  (behavior-preserving for integer configs, where they are dead hardware).
- `SystoleFP8Config`: `has_nonlinear_activations = false` (nonlinear activations run on the
  control core), and `dataflow = Dataflow.OS` (output-stationary only removes the
  weight-stationary combinational MAC-to-output path).

## Reproduce
```
bash timing/run.sh            # int8: synth PE_256 + OpenSTA -> area, Fmax
python3 figure_of_merit.py    # array-size table + decision
# FP8:
bash runs/02-array-size/elab_fp8.sh                       # elaborate SystoleFP8Config
# sv2v gen-collateral -> /home/sam/eda/build/SystoleFP8Config.v, then:
( cd timing-fp8 && yosys -s synth_pe.ys && sta -no_init -exit sta_pe.tcl )
python3 datapath_compare.py   # int8 vs FP8 tax
```
