# SCALE-Sim sweep (Tier 1 abstract exploration)

The abstract, analytical exploration of the systolic array datapath and its memory behavior, and the plan for sweeping it to cover the design space **effectively** (not exhaustively). Companion to [config-optimization-plan.md](config-optimization-plan.md) (this is Tier 1 in detail).

## What SCALE-Sim is
[SCALE-Sim](https://github.com/scalesim-project/scale-sim-v2) (Systolic Convolutional-neural-network Accelerator Simulator) is an **analytical** model of a systolic array: it computes performance from formulas plus a scheduling model, **not** by simulating Register-Transfer Level (RTL). So each point runs in **seconds**. It models the **array plus its on-chip scratchpads plus the off-chip memory traffic** for a matmul. It does **not** model the control core, interconnect, vector unit, or real area / timing / power.

- **Inputs:** an **array config** (height x width, dataflow, scratchpad sizes, memory bandwidth) and a **workload** (matmul shapes M, N, K in General Matrix Multiply mode).
- **Outputs per point:** cycles, array utilization, on-chip scratchpad accesses, off-chip memory accesses, bandwidth demand, and a compute-bound vs memory-bound verdict.
- **One iteration** = evaluate a single (array config, matmul) pair.

---

## Devising an effective sweep

### The design space
Four array/memory knobs, plus the workload is itself a dimension:

| Knob | Candidate values |
|---|---|
| Array dimension | 16x16, 32x32, 64x64, 128x128 |
| Dataflow | weight-stationary, output-stationary |
| Scratchpad size | small, medium, large |
| Memory bandwidth | low, medium, high |
| **Workload** | the Llama matmuls x {prefill, decode} |

### Why not a full grid
The full Cartesian product is (4 dims)(2 dataflows)(3 scratchpads)(3 bandwidths)(~10 workloads) = **hundreds to a thousand-plus points**. Even at seconds each that is wasteful, because **most points are uninformative**: many knob combinations are dominated, and several knobs barely interact. Effective coverage means sampling where the response actually changes, not uniformly everywhere.

### Coverage strategy (the principles)
1. **Factor by interaction.** Knobs that interact are swept together; knobs that are roughly separable are held at a sensible default while another is swept. This replaces one huge grid with a couple of small ones.
   - **Array dimension and dataflow** interact strongly with **utilization** -> sweep together.
   - **Scratchpad size and bandwidth** interact with **memory-boundedness** -> sweep together.
   - Compute efficiency (utilization) is roughly independent of scratchpad size *once the scratchpad is big enough*, so we can isolate the compute question by holding the scratchpad large.
2. **Representative workloads, not all of them.** Cover the **shape space** (square, wide, skinny, and the head-dimension-inner attention shape) rather than every matmul. A handful of shapes spans the behavior.
3. **Coarse-to-fine.** Sweep the big knobs coarsely first to find the promising region, then refine only there. Avoids a uniform fine grid everywhere.
4. **Anchor to the 16x16 baseline.** 16x16 is the current default Gemmini, so every point is a **delta** from a known reference, which makes the results interpretable.

### The prefill/decode split (which regime drives which knob)
The two regimes have different optima and stress different blocks, so we **analyze them separately even though we design one chip**. Each regime drives a different knob:

| Regime | Drives | Block | Why |
|---|---|---|---|
| **Prefill** (M large, compute-bound) | array **size + dataflow** | the compute array | the array fills up, so **utilization** is the question |
| **Decode** (M = 1, memory-bound) | **bandwidth + scratchpad** | the memory subsystem | the array is starved regardless of size, so **bandwidth** is the question |

Key consequence: **there is no separate "best array size for decode."** Because decode is memory-bound, a bigger array just sits idle waiting on memory. The decode lever is **bandwidth**, not array size. So the **array is chosen from prefill**, and the **memory from decode**. That is why the two phases below are split by regime.

### The phased sweep

**Phase A - prefill drives the array.** Sweep **array dimension x dataflow** on the **prefill** workloads, with the scratchpad held **large** and bandwidth **high** (isolate compute). Answers: the best **array size and dataflow**.
- Points: 4 dims x 2 dataflows x ~5 representative prefill matmuls = **~40 points**.
- Also run a few **decode** points here, **only to confirm** array size does not rescue decode (utilization stays low regardless of size). This is a check, not an optimization.

**Phase B - decode drives the memory.** Fix the array at the Phase-A winner(s), then sweep **scratchpad size x bandwidth** on the **decode** workloads (the memory-bound regime). Answers: the **minimum scratchpad** that keeps the array fed and the **bandwidth the memory wall demands**. Re-check prefill does not regress.
- Points: ~2 array finalists x 3 scratchpads x 3 bandwidths x ~5 matmuls = **~90 points** (minutes total).

**Phase C (optional) - refine.** If Phase A shows a knee between two array sizes, add the intermediate (for example 48x48 or 96x96) on the representative shapes only.

### Array size is a mix-weighted compromise
There is one real tension the sweep must resolve. **Prefill wants a big array** (throughput); **decode is indifferent to array size** (memory-bound), but a big array is **wasted area and power** during decode. So the array **size** is a **compromise weighted by the prefill-to-decode mix**:
- If **decode dominates** wall-clock (typical serving: short prompt, long generation), a huge array is mostly idle, so a **moderate** array may be the better whole-chip choice.
- If **prefill matters more** (long prompts, short generation), lean **bigger**.

The separated results make this **data-driven**: Phase A shows prefill's utilization gain from a bigger array, Phase B confirms decode's indifference, and the synthesis area (Tier 2) shows the cost of the extra cells. The final size trades those off against the target workload mix.

### Representative workloads (the shape space)
Chosen to span the aspect ratios that make the array behave differently:

| Shape | M x K x N (prefill) | Why it is representative |
|---|---|---|
| Feed-forward up | 2048 x 4096 x 14336 | the big wide matmul, ~80% of compute |
| Feed-forward down | 2048 x 14336 x 4096 | the wide-inner-dimension transpose |
| Query projection | 2048 x 4096 x 4096 | the square projection |
| Key/Value projection | 2048 x 4096 x 1024 | the skinny output (Grouped-Query Attention) |
| Attention score | 2048 x 128 x 2048 | the head-dimension-inner shape |

Each is also run in **decode** form (M = 1) for the memory-bound regime. So ~5 shapes x 2 regimes = **~10 workload points**.

### The attention matmuls, explicit (prefill vs decode)
The two **attention** matmuls (the score and the context) are the ones whose shape changes dramatically between regimes, so it helps to write them out. Notation: `[rows x inner] . [inner x cols] -> [rows x cols]`. `S` = tokens processed this step, `T` = context length (tokens already in the Key/Value (KV) cache). head dimension = 128. These are **per query head** (32 query heads; the Key/Value heads are shared in groups of 4 by Grouped-Query Attention (GQA)).

Attention is two matmuls back to back: **score = Query . Key-transpose**, then **context = softmax(score) . Value**.

| Matmul | Prefill (S = 2048, T = 2048) | Decode (S = 1, T = 2048) |
|---|---|---|
| **Score** = Q . Kᵀ | `[2048 x 128] . [128 x 2048] -> [2048 x 2048]` | `[1 x 128] . [128 x 2048] -> [1 x 2048]` |
| **Context** = score . V | `[2048 x 2048] . [2048 x 128] -> [2048 x 128]` | `[1 x 2048] . [2048 x 128] -> [1 x 128]` |

In SCALE-Sim's General Matrix Multiply (GEMM) form (M x K x N):

| | Prefill | Decode |
|---|---|---|
| Score | M=2048, K=128, N=2048 | **M=1**, K=128, N=2048 |
| Context | M=2048, K=2048, N=128 | **M=1**, K=2048, N=128 |

**The contrast (attention's own prefill/decode split):**
- **Prefill attention** is a **large, near-square** matmul (the score is S x S = 2048 x 2048). It is compute-heavy and grows **quadratically** with sequence length. **Compute-bound**: it fills the array.
- **Decode attention** is a **skinny** matmul (one query row, M = 1). The compute is tiny, but it **reads the entire Key/Value (KV) cache** (all T keys for the score, all T values for the context) to produce **one** token. **Memory-bound**: the array is starved, and the bottleneck is Key/Value (KV)-cache bandwidth.

So attention splits exactly like the rest of the model: **prefill attention exercises the array, decode attention exercises the memory** (the Key/Value (KV)-cache reads). This is why the score matmul appears in the prefill workload set (it stresses the array) and its decode form is a memory-bandwidth probe (it stresses the Key/Value (KV) cache). The **projections** (Query / Key / Value / Output) are fixed weight matmuls and are covered in the representative-shapes table above; see [workload.md](workload.md) for all of them.

### Deciding array shape: the weighted-total method (square first, non-square only if it wins)
The array serves a **mix** of matmuls, so array shape is decided by a single **compute-weighted total**, not by any one shape.

**The metric.** For each candidate array, compute the **total prefill cycles** = the sum of every matmul's cycles, each counted by how often it runs per layer:
- projections (Query / Key / Value / Output): one matmul each,
- feed-forward (gate / up / down): one matmul each,
- attention (score, context): modeled **per head** (M=S, K=128, N=T) and counted **x32 query heads**.

This total already **weights** each matmul by its real compute share, so "how much does attention dominate?" is **baked in** - you do not judge dominance as a separate step.

**Square first.** Sweep **square** arrays x dataflow (Phase A) and rank by the **lowest weighted total** (per unit area, toward the figure of merit). The projections and feed-forward tile well on square, so square is the right default.

**Non-square only if it wins the weighted total.** If the square winner leaves **attention poorly utilized**, add non-square candidates (Phase C) and keep one **only if the weighted total improves** - i.e.:

> attention's weighted **gain** > projections' weighted **loss**

Because attention's compute share **grows with sequence length** (its score is quadratic in S), non-square is more likely to win at **long prompts** and essentially never at short ones. Illustrative crossover: at a ~15% attention share, square wins; at ~40% (long S), non-square can win.

**Two things the cycle total does not capture** (so the abstract sweep proposes, Tier 2 confirms):
- **Non-square's area / routing cost.** The figure of merit is per **area**, checked at Tier 2 (real synthesis), so a lower cycle count must still justify any extra area.
- **The workload mix you weight by.** Attention's share depends on the sequence length and the prefill-to-decode ratio, so we must fix a **representative mix** to compute the total. This is the same mix-weighted compromise that sets the array size.

### Point budget and output
- Total: roughly **~130 points** (Phase A ~40 + Phase B ~90), a few minutes of wall-clock, fully parallel and local.
- Output: a table of (array config -> cycles, utilization, bandwidth) per workload, from which we pick **~3-5 finalist array configs** for Tier 2 (Gemmini RTL plus synthesis).
- **Cross-validation:** SCALE-Sim's predicted cycles are checked against Gemmini's actual RTL cycles for a few points, to calibrate trust (it is idealized, so used for relative narrowing, not final numbers).

### Open questions to settle before running
- `[todo]` **Representative workload mix** for the weighted total: which sequence lengths (128 / 512 / 2048 / add 8192?) and what prefill-to-decode ratio. This weighting drives the whole array decision.
- `[todo]` Include input-stationary dataflow, or just weight-stationary vs output-stationary?
- `[todo]` The concrete scratchpad and bandwidth values (small / medium / large in kilobytes, low / medium / high in bytes-per-cycle).
- `[done]` Non-square arrays: **resolved** - sweep square first, add non-square only if the weighted-total method (above) shows attention's gain outweighs the projections' loss.
