# Phase A: array dimension + dataflow selection (Tier 1)

The SCALE-Sim Tier 1 sweep that picks the **dataflow** and shortlists the **array dimension** by prefill compute efficiency. See [../../../docs/scale-sim-sweep.md](../../../docs/scale-sim-sweep.md) for the overall sweep design.

## Findings (the answer)
1. **Dataflow: output-stationary.** It wins at **every** array size, and the margin **grows with array size** (0.8% at 16x16 up to 5.8% at 128x128). Reason: weight-stationary pays a per-tile weight-load overhead of about 3x the array dimension; output-stationary avoids it (about 2x). That overhead matters more on bigger arrays.
2. **Array dimension: prefill is highly utilized at every size** (98.6% at 16x16 down to 89.2% at 128x128). The Llama matmuls are large (thousands in K and N), so they tile well even on a big array. Bigger arrays give proportionally more throughput (about 4x fewer cycles per doubling) with only a modest utilization drop. So **on prefill alone, bigger is better**; the final array size defers to area (Tier 2) and the decode/memory side (Phase B), per the mix-weighted compromise.

## The SCALE-Sim memory blocker, and our fix
SCALE-Sim could not run the real Llama matmuls: the feed-forward matmul (4096 x 14336) on a 16x16 array made it materialize a demand matrix needing **57 GB**, and it was out-of-memory killed (reducing the sequence length did not help; the blowup is the weight matrix folded onto a small array).

Fix: an **analytical cycle model** ([model.py](model.py)) that computes the same quantity in closed form, structured exactly like SCALE-Sim's tiling model (verified in the SCALE-Sim source: per tile = weight-load(rows) + stream + drain(cols-1), tiled by ceil(K/rows) x ceil(N/cols)). The per-tile overhead constants are **fit against SCALE-Sim** on small matmuls where it runs ([calibrate.py](calibrate.py)).

**Calibration accuracy: mean absolute error 0.03%, max 0.08%** across 24 points (2 dataflows x 2 array sizes x 6 shapes). The model reproduces SCALE-Sim almost exactly, then covers the large matmuls SCALE-Sim cannot. Fitted overheads: weight-stationary rc=2.99 (about 3x array), output-stationary rc=1.99 (about 2x array) - matching the physical difference (weight-stationary loads weights each tile, output-stationary does not).

## How a matmul's cycles are computed
GEMM `C[M x N] = A[M x K] . B[K x N]` on an R(rows) x C(cols) array:
- **weight-stationary:** rows <- K, cols <- N, stream M
- **output-stationary:** rows <- M, cols <- N, stream K
```
row_fold = ceil(dim_mapped_to_rows / R)
col_fold = ceil(dim_mapped_to_cols / C)
per_tile = stream + rc*(R+C)/2 + c        # rc, c fit per dataflow (calibration.json)
total_cycles = row_fold * col_fold * per_tile
utilization  = (M*N*K) / (R*C*total_cycles)
```

## How the weighted total prefill cycles was calculated
For each (array, dataflow), run the model on every per-layer matmul, then:
```
weighted_total_cycles_per_layer = sum over matmuls of ( cycles[matmul] x count_per_layer[matmul] )
```
The counts weight each matmul by how many run per transformer layer (attention is per-head, so x32):

| Matmul | count / layer |
|---|---|
| Query / Key / Value / Output projection | 1 each |
| Feed-forward gate / up / down | 1 each |
| Attention score (per query head) | 32 |
| Attention context (per query head) | 32 |

This single number bakes in how much each matmul (including attention) dominates, so the array/dataflow decision needs no separate "is attention dominant?" judgment.

## Workload (Llama-3-8B prefill matmuls, sequence length S = 2048)
[workload.topo.csv](workload.topo.csv), in SCALE-Sim GEMM form (M, N, K). Counts in [counts.csv](counts.csv).

## Results
Full per-config-per-matmul numbers: [results_detail.csv](results_detail.csv). Per-config summary: [results_summary.csv](results_summary.csv).

| array | dataflow | weighted total cycles / layer | overall utilization |
|---|---|---|---|
| 16x16 | ws | 1,921,212,757 | 97.8% |
| 16x16 | **os** | **1,906,048,939** | **98.6%** |
| 32x32 | ws | 491,282,773 | 95.6% |
| 32x32 | **os** | **483,696,555** | **97.1%** |
| 64x64 | ws | 128,310,485 | 91.5% |
| 64x64 | **os** | **124,516,299** | **94.3%** |
| 128x128 | ws | 34,822,517 | 84.3% |
| 128x128 | **os** | **32,925,155** | **89.2%** |

## Reproduce
```
source /home/sam/eda/scalesim-venv/bin/activate   # SCALE-Sim 2.0.2 for calibration
python3 calibrate.py        # runs SCALE-Sim on small matmuls, fits calibration.json, validates
python3 run_phase_a.py      # runs the sweep, writes results_detail.csv + results_summary.csv
```

## Files
- `model.py` - the analytical cycle/utilization model
- `calibrate.py` - fits + validates the model against SCALE-Sim (writes `calibration.json`, `calibrate.log`)
- `run_phase_a.py` - the Phase A sweep + weighted totals
- `workload.topo.csv`, `counts.csv` - the Llama prefill matmuls and per-layer counts
- `results_summary.csv`, `results_detail.csv` - the outputs
- `configs/` - the SCALE-Sim config template used for calibration

## Hand-off to Phase B / Tier 2
- **Dataflow = output-stationary** is settled.
- **Array dimension** is not finalized here (prefill likes bigger; the final size trades throughput against area and against decode's indifference). Carry all four sizes forward: Phase B (decode -> memory) and Tier 2 (real area via synthesis) plus the mix-weighted compromise finalize it.
