# Workload Characterization Review - SoC (System on Chip) config rigor

**Purpose:** an honest assessment of whether we have done enough workload
characterization to justify the configuration choices we have locked for the Systole
SoC (System on Chip), before committing to Saturn (RISC-V Vector) integration and the
full-chip PD (Physical Design). Written for manual review.

**Date:** 2026-08-09

---

## Verdict (one paragraph)

The **matmul engine is well-characterized and I would defend those numbers**: array
size, dataflow, memory bandwidth, scratchpad sizing, and the multiply-accumulate
datapath were all chosen against the real Llama-3-8B (Large Language Model) matmuls
with real cycle/utilization/area data. The **full SoC (System on Chip) is not yet
adequately characterized**, and one gap lands directly on the next step: the **vector
workload that Saturn (RISC-V Vector) exists to run has not been measured at all**, so
Saturn cannot be sized rigorously. Two accuracy claims (FP16 - 16-bit floating point -
accumulate, and FP8 - 8-bit floating point - versus int8 - 8-bit integer) were made on
power/performance/area grounds without measuring accuracy.

---

## Part 1 - What IS rigorously characterized (the matmul engine)

### 1.1 Array size: 128x128, output-stationary
- **Evidence:** `sweeps/scale-sim/phase-a`, `runs/02-array-size`.
- **Method:** swept array dimensions {16, 32, 64, 128} x dataflows {weight-stationary,
  output-stationary} against the real Llama-3-8B matmuls (Q/K/V/O projections, FFN -
  Feed-Forward Network - gate/up/down, attention score/context), computing weighted-total
  prefill cycles and per-matmul utilization. Calibrated the analytical model to SCALE-Sim
  (Systolic CNN Accelerator Simulator) at 0.03% error.
- **Result:** output-stationary wins at every size; 128 is the utilization knee (89.2%,
  because attention's 128-deep matmuls fit a 128-wide array). Figure of merit
  (throughput / area) is flat across sizes, so absolute throughput and prefill latency
  favor going big.
- **Confidence:** HIGH. Real workload, real per-matmul data.

### 1.2 Memory subsystem: ~768 GB/s bandwidth, ~1 MB scratchpad, 128 KB accumulator
- **Evidence:** `sweeps/scale-sim/phase-b`, `runs/04-memory-sizing`.
- **Method:** decode-regime roofline + bandwidth sweep + batching sweep on the real
  per-token weight and Key/Value-cache traffic.
- **Result:** decode is memory-bound single-stream; batching to ~32 makes it
  compute-bound needing a modest ~768 GB/s (Gigabytes per second); scratchpad ~1 MB is
  the sweet spot (bigger buys nothing for decode); accumulator 128 KB = 4x the 32 KB
  output tile.
- **Confidence:** HIGH for the sizing logic. (See caveat 4.4 on integration.)

### 1.3 Datapath: FP8 (8-bit floating point) E4M3 in, FP16 (16-bit floating point) accumulate
- **Evidence:** `runs/02-array-size` (datapath trade study), `runs/03-fp8-verify/debug/macunit_tb`.
- **Method:** synthesized int8 (8-bit integer), FP8/FP32-accumulate, and FP8/FP16-accumulate
  processing elements to ASAP7; compared area/frequency/throughput. Verified the FP8
  multiply-accumulate functionally with a standalone testbench.
- **Result:** FP8 with FP16 accumulate = 197.84 um^2 per processing element @ 2.70 GHz,
  3.24 mm^2 mesh, ~79 TOPS (Tera-Operations Per Second). The "FP8 tax" versus int8 is
  ~1.5x area at near-parity throughput once the accumulator is FP16. Functional
  verification: all 14 multiply-accumulate vectors bit-exact.
- **Confidence:** HIGH for the power/performance/area and functional correctness.
  (See gaps 2.2 and 2.3 on accuracy.)

### 1.4 Target operating point
- Batch ~32, balanced prefill/decode, 8-bit. This is the operating point the figure of
  merit and memory sizing were weighted against.

---

## Part 2 - The GAPS (what is NOT adequately characterized)

### 2.1 The vector workload is completely uncharacterized [SEVERITY: HIGH - blocks Saturn sizing]
Everything we swept is **matmuls**. A real Large Language Model layer is matmuls **plus**
substantial vector work that Saturn (RISC-V Vector) is meant to run:
- softmax (in attention)
- SwiGLU (Swish-Gated Linear Unit) / GELU (Gaussian Error Linear Unit) (in the feed-forward)
- RMSNorm (Root Mean Square Normalization)
- RoPE (Rotary Position Embedding)
- residual additions

**We have measured none of it.** We do not know the vector fraction of a layer, so we
cannot size Saturn's lanes rigorously. This matters because of Amdahl's law: a 79-TOPS
(Tera-Operations Per Second) matmul engine gains nothing if the vector glue between
matmuls is the bottleneck. Sizing Saturn without this is a guess.

**What is needed:** per layer, the vector-op FLOP (Floating-Point Operation) count
(softmax, SwiGLU, norm, RoPE, residual) versus the matmul FLOP count, and how they
interleave (serial dependency versus overlap with matmuls). That sets the minimum
Saturn width so it does not bottleneck the array.

### 2.2 FP16 (16-bit floating point) accumulate accuracy is unvalidated [SEVERITY: MEDIUM-HIGH]
We chose FP16 accumulate for frequency and flagged the risk, but never measured it. In
output-stationary the accumulator sums reductions up to ~14,336 deep in FP16 (10 mantissa
bits, 5-bit exponent, max ~65,504), which is exactly where floating-point swamping
(small terms lost) and overflow bite. Real accelerators often accumulate in FP32
(32-bit floating point) for this reason. We picked FP16 on power/performance/area grounds
without confirming the model still produces correct outputs.

**What is needed:** a numerical check - run the model's matmuls with an FP16-accumulate
model versus an FP32-accumulate/reference and measure the error (perplexity or task
accuracy), for the deepest reductions. Decide if FP16 accumulate is acceptable or if a
wider accumulator (e.g. Float(8,16)) is warranted.

### 2.3 FP8 (8-bit floating point) versus int8 (8-bit integer) accuracy was asserted, not measured [SEVERITY: MEDIUM]
We chose FP8 partly for its dynamic-range accuracy benefit, citing it as the industry
standard - but never ran the Llama workload to confirm FP8 actually preserves accuracy
better on **our** model. The power/performance/area trade is measured; the accuracy side
of that trade is assumed.

### 2.4 Fixed assumptions / no end-to-end model [SEVERITY: LOW-MEDIUM]
- Prefill was characterized at a **single sequence length (S = 2048)**; sequence length
  was not swept, so the array-size/utilization conclusions are anchored to one point.
- Prefill (Phase A) and decode (Phase B) were analyzed **separately**. We do not have one
  integrated end-to-end throughput/latency number that includes the vector ops, the
  Key/Value-cache growth, and the prefill-to-decode transition.

### 2.5 Control-core / command-issue overhead unmodeled [SEVERITY: LOW]
We assumed Rocket is negligible in area (true, <1.5%), but did not characterize whether
the control core can issue Gemmini commands fast enough to keep a 128x128 array fed
(instruction issue, address generation). Likely fine, but unverified.

---

## Part 3 - Recommendation and decisions needed

### Priority order
1. **Characterize the vector workload (gap 2.1)** before sizing/integrating Saturn. This
   is the gap that lands on the immediate next step. Deliverable: a per-layer
   vector-FLOP-versus-matmul-FLOP breakdown for Llama-3-8B, plus an interleave model, to
   set Saturn's width.
2. **Validate FP16 (16-bit floating point) accumulate accuracy (gap 2.2)** - a numerical
   check, cheap relative to a rebuild, that de-risks the datapath choice.
3. (Optional) **Measure FP8-versus-int8 accuracy (gap 2.3)** on the real model.
4. (Optional) **Sequence-length sweep and an end-to-end integrated model (gap 2.4)** for a
   defensible single performance figure.

### The honest bottom line
The matmul core is defensible. But we should **not** size Saturn or claim a fully
characterized SoC (System on Chip) until the vector workload (2.1) is measured, and we
should decide whether the FP16-accumulate accuracy (2.2) needs validation before the
datapath is locked for physical design.

---

## Appendix - evidence index
| Decision | Run / doc | Key number |
|---|---|---|
| Array 128x128, output-stationary | `sweeps/scale-sim/phase-a`, `runs/02-array-size` | 89.2% util, figure of merit flat |
| Memory bandwidth / scratchpad | `sweeps/scale-sim/phase-b` | 768 GB/s, 1 MB scratchpad |
| SRAM macros | `runs/04-memory-sizing` | scratchpad 0.35 mm^2, accumulator 0.04 mm^2 |
| Datapath trade study | `runs/02-array-size/datapath_compare.py` | FP8/FP16-acc: 197.8 um^2 @ 2.70 GHz |
| Datapath functional verify | `runs/03-fp8-verify/debug/macunit_tb` | 14/14 vectors bit-exact |
| Full-SoC DMA hang (open issue) | `runs/03-fp8-verify/debug/FINDINGS.md` | FP-Gemmini DMA integration, not datapath |
