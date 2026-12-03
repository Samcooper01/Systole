# Phase B: memory subsystem sizing (decode, Tier 1)

The decode-regime analysis that sizes the **memory subsystem** (bandwidth and scratchpad). Companion to Phase A (which sized the array for prefill). See [../../../docs/scale-sim-sweep.md](../../../docs/scale-sim-sweep.md).

## Findings (the answer)
1. **Decode is deeply memory-bound.** Arithmetic intensity is about **1.06 multiply-accumulates per byte** (2048 context), versus a roofline ridge point of 16 for a 128x128 array at 1 GHz and 1 TB/s: **memory-bound by ~15x**. Bigger arrays raise the ridge, so decode is memory-bound at every array size.
2. **Bandwidth is the lever.** Decode tokens-per-second scales **linearly** with Dynamic Random-Access Memory bandwidth. This sizes the memory subsystem to a target throughput.
3. **Weights dominate the traffic.** 6.98 GB of weights are read per token (every layer's weights, each once, no reuse), versus only 0.13 GB of Key/Value cache at 2048 context (0.54 GB at 8192). So decode is essentially **weight-streaming bound**.
4. **Scratchpad is not a lever.** Decode throughput is identical at 64 KB or 4 MB of scratchpad, because **weights have no reuse in decode** (each is read once per token). The scratchpad only needs to double-buffer the streamed tiles; minimum useful size is about **560 KB** (a double-buffered 128x128 weight tile plus one Key/Value tile).
5. **Array size is irrelevant to decode** (memory-bound), which confirms why Phase A deferred the array dimension: prefill wants a bigger array, decode does not care, so the size is a mix-weighted compromise decided with Tier 2 area.

## Why memory, not compute (the roofline)
Decode processes one token at a time (M = 1), so every weight is fetched from memory and used **once**. That gives a tiny arithmetic intensity:
```
intensity = multiply-accumulates / bytes moved  ~=  1.06  (8-bit, 2048 context)
ridge     = array peak throughput / bandwidth   ~=  16    (128x128 @ 1 GHz, 1 TB/s)
intensity << ridge  ->  memory-bound
```

## The decode memory model ([model_mem.py](model_mem.py))
Per token, per layer:
```
weights read = all projection + feed-forward weights (each once)  ~= 218 M elements
Key/Value read = 2 (K and V) x 8 heads x 128 x context_T          (Grouped-Query Attention)
bytes/token  = (weights + Key/Value) x precision_bytes x 32 layers
tokens/sec   = bandwidth / bytes_per_token          (memory-bound)
```
(The token embedding is a lookup, negligible; the final language-model-head projection adds about 0.5 GB per token, a small extra term that does not change the memory-bound conclusion.)

## Results ([results_summary.csv](results_summary.csv))

Bandwidth sweep, 8-bit, full 32-layer model:

| Bandwidth | tokens/sec (2048 ctx) | tokens/sec (8192 ctx) |
|---|---|---|
| 256 GB/s | 36.0 | 34.1 |
| 512 GB/s | 72.0 | 68.1 |
| 1024 GB/s (1 TB/s) | **144.0** | 136.2 |
| 2048 GB/s | 287.9 | 272.5 |
| 4096 GB/s | 575.8 | 545.0 |

Scratchpad has **no effect** on decode throughput (144 tokens/sec at 1 TB/s for every size); the minimum useful size is ~560 KB.

## Design implication (sizing the memory)
To hit a target decode rate, size the bandwidth:
- Interactive single-stream (about 50-100 tokens/sec): ~350-700 GB/s.
- Higher throughput: High Bandwidth Memory (1-3 TB/s) gives ~144-432 tokens/sec.

So the **memory subsystem is bandwidth-first**: pick the Dynamic Random-Access Memory bandwidth for the target tokens-per-second, and keep the scratchpad small (just enough to double-buffer).

## Batching: the efficiency lever, and the bandwidth actually needed ([run_phase_b_batch.py](run_phase_b_batch.py))
The single-stream numbers above are the worst case. **Batching amortizes the weight reads**: in a batch of B requests the weights are read once and reused for all B tokens, so per-token bytes = weights/B + Key-Value cache. As B grows, weight traffic vanishes and decode moves from **memory-bound to compute-bound**.

Precision comparison (single stream, 2048 context): brain-float-16 = 14.23 GB/token, **8-bit = 7.11**, 4-bit = 3.56. So 8-bit already halves the brain-float-16 traffic; the whole analysis uses 8-bit.

Batching sweep (128x128 array at 1 GHz, 1 TB/s, 8-bit):

| Batch | GB/token | Bound | Tokens/sec (aggregate) |
|---|---|---|---|
| 1 | 7.11 | memory | 144 |
| 8 | 1.01 | memory | 1,017 |
| 16 | 0.57 | memory | 1,795 |
| **32** | **0.35** | **compute** | **2,180** (ceiling) |
| 64+ | 0.24 | compute | 2,180 |

**Decode becomes compute-bound at batch ~32**, at the compute ceiling of 2,180 tokens/sec.

The bandwidth actually needed (to reach the compute ceiling):

| Batch | Bandwidth needed |
|---|---|
| 1 (single stream) | 15,506 GB/s (infeasible - stuck memory-bound) |
| 8 | 2,194 GB/s |
| **32** | **768 GB/s** |
| 64 | 530 GB/s |

**So do not maximize bandwidth. Batch first (to ~32), then a modest ~768 GB/s suffices** to hit the compute ceiling - versus an impossible 15.5 TB/s to make single-stream compute-bound. 8-bit halves that requirement again versus brain-float-16.

**Important nuance:** once batched, decode is **compute-bound**, so **array size matters for decode too**. The earlier "array is decode-irrelevant" holds only for **single-stream** (memory-bound). For **batched serving**, a bigger array raises the decode compute ceiling, so batched decode joins prefill in favoring a bigger array. This tightens the array decision toward bigger, for a batched target.

## Reproduce
```
python3 run_phase_b.py         # single-stream: roofline, bandwidth sweep, scratchpad check
python3 run_phase_b_batch.py   # batching: precision comparison, batch sweep, bandwidth needed
```

## Files
- `model_mem.py` - the decode memory / roofline model
- `run_phase_b.py` - the bandwidth x scratchpad sweep + roofline
- `results_summary.csv` - the bandwidth-to-tokens-per-second table

## Hand-off
- **Array dimension** (shortlist from Phase A) is confirmed **decode-independent**; it is finalized by prefill throughput + Tier 2 area, weighted by the prefill-to-decode mix.
- **Memory subsystem** is bandwidth-driven: size the Dynamic Random-Access Memory bandwidth to the target tokens-per-second; scratchpad stays small.
