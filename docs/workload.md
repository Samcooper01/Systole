# Workload

The reference application Systole is measured against. Metrics only mean something relative to a workload, so this is the anchor for the whole [config-optimization plan](config-optimization-plan.md) (its Section 0).

The workload is **Llama-3-8B inference**. It is chosen because it is a real, widely deployed decoder-only model, its dimensions are public, and it aligns with the target employers (it is Meta's own model, and every custom-inference-silicon team measures against models of this class). We do not need to run the full 8-billion-parameter model in Register-Transfer Level (RTL) simulation. We extract its **matmul shapes** and measure those. The full model defines the shapes. A scaled proxy is used for bring-up.

---

## 1. Reference model dimensions (Llama-3-8B)

| Parameter | Value | Notes |
|---|---|---|
| Model width (hidden size) | 4096 | the residual-stream width |
| Number of layers | 32 | identical decoder blocks |
| Query heads | 32 | |
| Key/Value (KV) heads | 8 | Grouped-Query Attention (GQA): 4 query heads share each KV head |
| Head dimension | 128 | 32 x 128 = 4096 for queries; 8 x 128 = 1024 for keys and values |
| Feed-forward inner size | 14336 | the Swish-Gated Linear Unit (SwiGLU) inner width |
| Vocabulary size | 128256 | |
| Maximum context length | 8192 | tokens |
| Normalization | Root-Mean-Square Normalization (RMSNorm) | pre-normalization, two per layer |
| Position encoding | Rotary Position Embedding (RoPE) | applied to queries and keys |
| Feed-forward activation | Swish-Gated Linear Unit (SwiGLU) | gate and up projections, then a down projection |
| Total parameters | about 8.03 billion | |

---

## 2. The matmuls in one decoder layer

These are the operations the chip actually runs. Shapes are written as `[rows x inner] . [inner x cols] -> [rows x cols]`, where `.` is a matrix multiply. `S` is the number of tokens fed in this step. `T` is the number of tokens already in the Key/Value (KV) cache (the attention context length).

The weight matrices are fixed by the model. Only `S` and `T` change between the two regimes in Section 3.

**Projections (weight-times-activation, the systolic array's bread and butter):**

| Matmul | Shape | Weight elements |
|---|---|---|
| Query projection | `[S x 4096] . [4096 x 4096] -> [S x 4096]` | 16.78 M |
| Key projection | `[S x 4096] . [4096 x 1024] -> [S x 1024]` | 4.19 M |
| Value projection | `[S x 4096] . [4096 x 1024] -> [S x 1024]` | 4.19 M |
| Output projection | `[S x 4096] . [4096 x 4096] -> [S x 4096]` | 16.78 M |
| Feed-forward gate | `[S x 4096] . [4096 x 14336] -> [S x 14336]` | 58.72 M |
| Feed-forward up | `[S x 4096] . [4096 x 14336] -> [S x 14336]` | 58.72 M |
| Feed-forward down | `[S x 14336] . [14336 x 4096] -> [S x 4096]` | 58.72 M |

Per-layer projection weights: about **218 million** elements. Times 32 layers: about **6.98 billion**, which is the bulk of the model.

**Attention (activation-times-activation, no stored weights, per query head, 32 heads):**

| Matmul | Shape (per head) | Notes |
|---|---|---|
| Attention scores | `[S x 128] . [128 x T] -> [S x T]` | query times key-transpose |
| Attention context | `[S x T] . [T x 128] -> [S x 128]` | softmax-weighted sum of values |

With Grouped-Query Attention (GQA), the 32 query heads share 8 Key/Value (KV) heads in groups of 4, so the key and value operands are reused across four query heads.

**Language-model head (only the final token matters for generation):**

| Matmul | Shape | Notes |
|---|---|---|
| Vocabulary projection | `[S x 4096] . [4096 x 128256] -> [S x 128256]` | produces one logit per vocabulary entry |

The token embedding at the input is a **table lookup**, not a matmul (see the [embed docs](block-diagrams/embed/README.md)).

---

## 3. The two regimes (they stress the chip oppositely)

The same matmuls run in both regimes, but the shapes differ, and so does the bottleneck. Both must be reported separately.

### Prefill (process the whole prompt at once) - compute-bound
- `S` = prompt length (many tokens). `T` = `S` (the cache is being filled).
- The projection matmuls are **large and dense** (`S` rows), so the systolic array runs at high utilization. This regime is limited by **compute throughput**.
- Operating points to measure: `S` = **128, 512, 2048** tokens.

### Decode (generate one token at a time) - memory-bound
- `S` = 1 (one new token per step). `T` = the growing cache length.
- The projection matmuls become **skinny** (a single row times a large weight matrix), so each weight is read from memory but used only once. This regime is limited by **memory bandwidth**, not compute. The attention step also reads the entire Key/Value (KV) cache of length `T` every step.
- Operating points to measure: cache length `T` = **512, 2048, 8192** tokens.

A rough compute figure: generating or ingesting `N` tokens costs about `2 x N x (parameter count)` floating-point operations for the linear layers. Prefilling a 2048-token prompt is therefore about `2 x 2048 x 8e9`, roughly **33 tera-operations**, which is why prefill saturates the array while single-token decode does not.

---

## 4. Memory footprint (why the memory hierarchy matters)

**Weights** (fixed, streamed from off-chip Dynamic Random-Access Memory (DRAM) each token in decode):

| Precision | Bytes per weight | Model size (about 8.03 B params) |
|---|---|---|
| brain floating-point 16 (bf16) | 2 | about 16.1 GB |
| 8-bit integer (int8) | 1 | about 8.0 GB |
| 8-bit floating-point (FP8) | 1 | about 8.0 GB |

**Key/Value (KV) cache** (grows with context; read in full every decode step). Per token it stores keys and values for all 32 layers: `2 x 8 heads x 128 x 32 layers` = **65536 elements per token**.

| Precision | Per token | At 8192-token context |
|---|---|---|
| brain floating-point 16 (bf16) | 128 KB | about 1.0 GB |
| 8-bit floating-point (FP8) | 64 KB | about 512 MB |

The Key/Value (KV) cache does not fit in on-chip Static Random-Access Memory (SRAM) at long context, so it lives in Dynamic Random-Access Memory (DRAM), and its bandwidth is a first-class decode bottleneck (this is the memory story the design has to answer).

---

## 5. Precisions to evaluate

- **8-bit floating-point (FP8)** - the headline / signature datapath. Verified bit-exact against a small Python reference model (see the plan, Section 3).
- **8-bit integer (int8)** - a well-understood baseline, exact integer arithmetic, bit-exact verification.
- **brain floating-point 16 (bf16)** - a higher-accuracy reference point for comparison.

---

## 6. Scaled proxy for bring-up (so RTL simulation is tractable)

The full model is too large to elaborate and simulate quickly. Bring-up therefore climbs a ladder, each rung validated before the next:

1. **A single matmul tile** at the array's native dimension (for example `128 x 128`), verified bit-exact against the golden reference. This is the unit of measurement.
2. **One full set of layer matmuls** at a **reduced width** (for example model width 512, feed-forward inner 2048, one layer), to exercise the whole datapath cheaply.
3. **One real Llama-3-8B layer's matmul shapes** from Section 2, one at a time, at the true dimensions, to get honest per-shape cycles and utilization.
4. **Abstract modeling** (Tier 1 of the plan) sweeps the full 32-layer sequence lengths, since it costs seconds per point and does not need RTL.

The full 32-layer end-to-end run is a **modeled** result (abstract plus measured per-shape RTL), not a single monolithic simulation. That is the honest and standard way to size a single-maintainer accelerator project.

---

## 7. What gets recorded per matmul

For each shape, in each regime, at each precision:
- cycles and array utilization (from simulation),
- area and maximum clock frequency (from synthesis),
- power (from the physical flow with real activity),
- and the derived figure of merit (Tera-Operations Per Second per Watt, TOPS/W).

These feed the Pareto front in the [config-optimization plan](config-optimization-plan.md).
