# Phase C: vector workload characterization + Saturn sizing

Measures the non-matmul (vector) work a Llama-3-8B layer needs - the work **Saturn**
(RISC-V Vector) runs - so Saturn can be sized to not bottleneck the 128x128 matmul
engine (Amdahl's law). Analytical, matching the Phase A/B methodology. Per layer.

## The vector ops
RMSNorm (x2), RoPE (Rotary Position Embedding, on Q and K), softmax (attention),
SwiGLU (feed-forward activation), residual adds (x2). Softmax and SwiGLU carry the
transcendentals (exp, sigmoid); RMSNorm carries rsqrt.

## Findings

### 1. The vector workload is tiny by FLOPs - but softmax dominates and grows with context
At prefill S=2048 the vector work is **0.10% of the matmul MACs**. Breakdown of the
vector FLOPs: **softmax 61%**, RMSNorm 15%, SwiGLU 13%, RoPE 7%, residual 4%.

Softmax is O(sequence^2), so its share grows with context:

| S | vector/matmul (FLOP/MAC) | softmax % of vector |
|---|---|---|
| 512  | 0.05% | 28% |
| 2048 | 0.10% | 61% |
| 4096 | 0.15% | 76% |
| 8192 | 0.24% | 86% |

### 2. Saturn sizing: ~128 floating-point lanes with hardware transcendentals
If Gemmini and Saturn share a clock, the required width is **frequency-independent**:
`min_lanes = vector_effective_flops * DIM^2 * util / matmul_MACs`. Minimum lanes so
vector time <= matmul time (Saturn off the critical path):

| S | HW exp (cost 1) | HW exp (cost 4) | SW polynomial (cost 12) |
|---|---|---|---|
| 512  | 9  | 14 | 26 |
| 2048 | 17 | 26 | 50 |
| 4096 | 27 | 41 | 81 |
| 8192 | 44 | 69 | **137** |

**A ~128-lane Saturn keeps vector time well under matmul time at every context length**
with hardware transcendentals (vector is 7-34% of matmul time). That is a modest vector
unit next to the 16,384-MAC array (about 128x smaller).

### 3. Hardware transcendentals are the key lever
The transcendental cost dominates the sizing. With a **hardware exp/sigmoid unit**
(cost ~1-4), Saturn stays small (<=69 lanes even at S=8192). With **software polynomial**
transcendentals (cost ~12), softmax at long context (S=8192) needs ~137 lanes and vector
time reaches ~1x matmul time - a bottleneck. So **Saturn should have hardware exp/sigmoid
(and rsqrt)**; that lets a small Saturn keep up.

### 4. Decode has more slack
Decode matmuls are memory-bound (weight streaming - Phase B), so the array waits on
memory and vector work overlaps under that memory time. Prefill (compute-bound) is the
binding case for Saturn sizing, so it is what is swept here.

## Recommendation
- **Saturn width: ~128 floating-point lanes** (comfortable headroom to context 8192;
  64 lanes suffices to ~4096). Conservative - it assumes full serialization; real
  overlap of vector under matmul would need less.
- **Include hardware transcendentals** (exp, sigmoid, rsqrt) - without them, softmax at
  long context bottlenecks and Saturn would have to be ~2-3x wider.
- This closes the gap flagged in `docs/workload-characterization-review.md` (2.1).

## Decisions (2026-08-09)
- **Saturn (RISC-V Vector): IN SCOPE.** Integrate the vector unit into the SoC, sized at
  **~128 floating-point lanes**. Baseline transcendentals = **software polynomial** for
  exp/sigmoid plus the native `vfrsqrt7` for rsqrt (no custom hardware). This handles the
  full vector workload, softmax included, and covers context to ~4096 comfortably (marginal
  at 8192).
- **Dedicated exp/softmax engine: DEFERRED - a single block, later add-on.** When added it
  offloads softmax (the dominant vector op, 60-86% of vector work) from Saturn to a
  fixed-function unit (SoftEx-style, github.com/belanoa/softex), placed on the attention
  data path next to the accumulator SRAM. It is a post-baseline enhancement (better
  long-context throughput and a distinctive hardware artifact); until then Saturn does
  softmax in software. Building it as one self-contained block keeps it low-risk (no Saturn
  pipeline surgery) and independently hardenable.

## Reproduce
```
python3 run_phase_c.py    # breakdown, sequence-length sweep, Saturn-lane sizing
```

## Files
- `model.py` - the per-op vector model (FLOPs, transcendentals, bytes) + matmul MACs
- `run_phase_c.py` - the sweep + Saturn-sizing
