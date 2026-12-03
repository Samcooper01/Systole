# Config Optimization Plan

How Systole's configuration is explored, verified, and chosen. A two-tier methodology (abstract modeling, then RTL (Register-Transfer Level) plus physical design), with functional verification, mirroring how industry accelerator teams work, scaled to an open, reproducible, single-maintainer project.

## Status legend
`[done]` `[todo]` `[in progress]`

---

## 0. Target application (the workload we measure against)
Metrics only mean something relative to a workload, so this is defined first.

- `[done]` **Workload locked: Llama-3-8B inference.** Full dimensions, the exact matmul shapes, the two regimes, the memory footprint, the precisions, and the scaled bring-up proxy are specified in [workload.md](workload.md).
- `[done]` Representative **matmul kernels** from a transformer layer (Query/Key/Value projections, attention scores, output projection, feed-forward), at the real Llama-3-8B dimensions (see workload.md Section 2).
- `[done]` Evaluate **both regimes**, which stress the chip oppositely (workload.md Section 3):
  - **Prefill** - large matmuls, compute-bound. Points: sequence length 128, 512, 2048.
  - **Decode** - skinny matmul plus a Key/Value-cache read, memory-bound. Points: context length 512, 2048, 8192.
- Start with a **single matmul**, grow to a **full transformer layer** (the bring-up ladder is workload.md Section 6).

## 1. Metrics and figure of merit
Large Language Model (LLM) inference has its own metric vocabulary, because the workload is unusual (the prefill / decode split, the memory wall, interactive serving). Every performance, latency, efficiency, and utilization metric below is reported **separately for prefill and decode**, since the two regimes sit on opposite sides of the roofline (prefill is compute-bound, decode is memory-bound).

### Where each metric comes from
Metrics are produced by three tools, and no single tool yields the figure of merit alone.
- **Performance** (from simulation): cycles, throughput, utilization.
- **Area and timing** (from synthesis): area, maximum clock frequency (Fmax (maximum clock frequency)).
- **Power** (from the physical flow with real switching activity).

### Throughput (work per unit time)
- **Tokens per second** - the headline Large Language Model (LLM) inference metric, reported separately as **prefill tokens per second** (prompt ingestion) and **decode tokens per second** (generation).
- **Batch-size dependence** - tokens per second rises with batching, so it is always quoted **with the batch size** (batch 1 for latency, large batch for throughput). A tokens-per-second number without a stated batch size is meaningless.
- **TOPS (Tera-Operations Per Second)** - raw compute throughput, peak and achieved. A hardware-datasheet number, not user-facing on its own (a chip can have high TOPS (Tera-Operations Per Second) and still generate tokens slowly if memory-starved, which is the decode problem).

### Latency (time for one request) - the interactive-serving metrics
- **TTFT (Time To First Token)** - from prompt submission to the first generated token. Dominated by **prefill**. This is perceived responsiveness.
- **TPOT (Time Per Output Token)**, also called inter-token latency - the gap between successive generated tokens. Dominated by **decode**, and therefore essentially set by memory bandwidth. This is the streaming speed.
- **End-to-end latency** = TTFT (Time To First Token) + TPOT (Time Per Output Token) x (number of generated tokens).
- Core tension to surface: **batching improves throughput but worsens latency.** A serving design is always trading these off.

### Efficiency (work per resource) - the figure-of-merit family
- **TOPS/W (Tera-Operations Per Second per Watt)** - compute energy efficiency. The generic hardware figure.
- **Tokens per second per Watt** - the Large Language Model (LLM)-native efficiency metric; performance per watt at the token level, which is what a datacenter actually optimizes since power is the binding constraint.
- **Energy per token (Joules per token)** - the per-token energy cost; ties directly to the electricity bill. Increasingly the headline cost metric.
- **Throughput per area** (tokens per second per mm-squared, or TOPS (Tera-Operations Per Second) per mm-squared) - area efficiency, which maps to silicon cost.
- **Tokens per second per dollar** - the business-level figure (folds in total cost of ownership); reported qualitatively only, since it needs cost data this project does not have.

### Memory - the metrics that decide decode
Because decode is memory-bound, these are first-class here in a way they are not for compute-bound chips.
- **Memory bandwidth** (gigabytes per second) - often the single most important spec for decode; largely sets decode tokens per second.
- **Memory capacity** (gigabytes) - must hold the weights plus the Key/Value (KV) cache; caps the servable model size and context length.
- **MBU (Model Bandwidth Utilization)** - achieved memory bandwidth divided by peak. The decode analogue of array utilization ("am I using the bandwidth I paid for?"). The key decode quality-of-implementation number.

### Utilization - quality of implementation
- **MFU (Model FLOPs (Floating-Point Operations) Utilization)** - achieved operations divided by peak, on the **real model**. High in prefill, inherently low in decode (the array is starved). Report both; the pair tells the honest story.
- **Array (multiply-accumulate) utilization** - the lower-level version, tied to the prefill weight-load amortization curve (a weight-stationary array amortizes its fixed weight-load cost over the sequence length; see Section 0's prefill operating points).

### Numerics - accuracy at reduced precision
- **Accuracy at reduced precision** - perplexity or downstream task accuracy at 8-bit floating-point (FP8) / 8-bit integer (int8) versus the full-precision baseline. Not a speed metric, but reported alongside, because a fast wrong answer is worthless. This **is** the verification of the 8-bit floating-point (FP8) contribution (fast and still correct). See Section 3.

### The figure of merit
- `[todo]` **Primary figure of merit:** TOPS/W (Tera-Operations Per Second per Watt) at a target Fmax (maximum clock frequency), defined explicitly up front. A figure of merit is a single number (usually a ratio, so it rewards efficiency rather than just spending more area or power) that collapses the competing metrics into one score to rank and optimize by.
- `[todo]` **Large Language Model (LLM)-native companions, reported alongside:** tokens per second per Watt and energy per token (the efficiency story); TTFT (Time To First Token) and TPOT (Time Per Output Token) split by regime (the latency story); and MFU (Model FLOPs (Floating-Point Operations) Utilization) versus MBU (Model Bandwidth Utilization) (the prefill-compute versus decode-memory story). These are the language the field uses.
- `[todo]` Report the **Pareto front** of the design space, not a single cherry-picked point. A design is on the front if no other design beats it on every objective at once (nothing **dominates** it); dominated designs are strictly worse and discarded. The figure of merit **chooses one point** on the front; the front itself **shows the trade space**, which is the honest picture.

### What this project can produce (measured / derived / modeled)
| Metric | How we get it |
|---|---|
| TOPS (Tera-Operations Per Second), TOPS/W (Tera-Operations Per Second per Watt) | measured directly (simulation + synthesis + physical) |
| Array utilization, MFU (Model FLOPs (Floating-Point Operations) Utilization) | measured (simulation) |
| Tokens per second (per regime) | derived (cycles-per-token x frequency) |
| Tokens per second per Watt, energy per token | derived (above + power) |
| TTFT (Time To First Token), TPOT (Time Per Output Token) | modeled (per-layer cycles extrapolated over 32 layers) |
| Memory bandwidth, MBU (Model Bandwidth Utilization) | measured for decode (the memory subsystem we configure) |
| Accuracy at 8-bit floating-point (FP8) | measured (functional verification, Section 3) |

## 2. Two-tier exploration

### Tier 1 - Abstract modeling (fast, broad), for the accelerator's matmul knobs
Tools: [SCALE-Sim](https://github.com/scalesim-project/SCALE-Sim) (systolic-array simulator), optionally [Timeloop](https://timeloop.csail.mit.edu/) plus [Accelergy](https://accelergy.mit.edu/) (mapping and energy).
- `[todo]` Sweep, in seconds per point, the **matmul datapath and its memory behavior**:
  - array dimensions (16x16 to 128x128)
  - dataflow (weight-stationary vs output-stationary)
  - on-chip scratchpad and accumulator sizes
  - datatype (int8 (8-bit integer), bf16 (brain floating-point 16), FP8 (8-bit floating-point))
- Outputs: cycles, utilization, SRAM (Static Random-Access Memory) and DRAM (Dynamic Random-Access Memory) accesses, bandwidth, energy estimate.
- Purpose: **narrow the space cheaply**, then pass a few finalists to Tier 2.
- Scope note: this covers the array, its buffers, and its memory traffic. It does **not** cover the control core, interconnect, cache coherence, the vector unit (softmax/normalization), or real area/timing/power.

### Tier 2 - RTL (Register-Transfer Level) plus synthesis (accurate, whole chip)
Tools: Chipyard (Gemmini, Rocket, Saturn), Verilator, the OpenROAD physical-design flow.
- `[todo]` Instantiate the finalist configs in **Gemmini**; build the **whole System-on-Chip** (Rocket + Gemmini + Saturn + memory).
- `[todo]` **RTL (Register-Transfer Level) simulation** -> accurate cycles for the integrated system (includes everything the abstract model idealized: interconnect, caches, control overhead).
- `[todo]` **Synthesis** -> area and Fmax (maximum clock frequency); **place-and-route** -> physical area, timing, and (with activity) power.
- Purpose: **validate and produce the real physical result** (where the project's value lives).

The Tier 1 abstract exploration has its own detailed page: **[scale-sim-sweep.md](scale-sim-sweep.md)**. It covers what SCALE-Sim is, what one iteration does, and the effective coverage strategy (factor the sweep by which knobs interact, use representative workloads, coarse-to-fine, anchored to the 16x16 baseline) plus the concrete phased sweep plan.

## 3. Functional verification (correctness) - mandatory before trusting any metric
Performance and area are meaningless if the result is wrong. Verify at the **kernel level** (a single matmul), not by comparing final generated tokens (too loose).

- `[todo]` **Golden reference** that reproduces the hardware's exact arithmetic:
  - the **Gemmini functional model** (Spike / C reference), bit-exact by construction, including quantization;
  - for the custom **FP8 (8-bit floating-point) datapath**, a small **Python model** replicating the exact quantize / accumulate / requantize. Comparing RTL (Register-Transfer Level) against it **is** the verification of the FP8 (8-bit floating-point) contribution.
- **Comparison modes:**
  - **Bit-exact** for int8 (8-bit integer) (integer arithmetic is exact) and for the FP8 (8-bit floating-point) requantize (against a matching reference).
  - **Within-tolerance** for floating-point cross-checks (numpy, or the laptop GPU (Graphics Processing Unit)) - a sanity check only, because floating-point is not bit-identical across different hardware (accumulation order and rounding differ).
- The GPU (Graphics Processing Unit) is a convenient **sanity check**, not the bit-exact authority.

## 4. Rigor additions
- `[todo]` **Cross-validate** the abstract model against RTL (Register-Transfer Level): SCALE-Sim predicted cycles vs Gemmini's actual cycles, for a few points, to calibrate trust in Tier 1.
- `[todo]` **Activity-based power**: capture switching activity from a workload run (a Value Change Dump / Switching Activity Interchange Format file) and feed a power tool, rather than relying on Accelergy's estimate alone.
- `[todo]` **Both workload regimes** (prefill and decode) reported separately.
- `[todo]` **Reference comparison** to contextualize numbers (published TPU (Tensor Processing Unit) v1 figures, Gemmini's published results, or a CPU (Central Processing Unit) / GPU (Graphics Processing Unit) baseline).
- `[todo]` **Reproducibility**: scripts, documented configs, fixed seeds, so every number can be regenerated. (Also serves the open-source-organization goal.)

## 5. The optimization loop (one iteration)
```
1. pick a config point (parameters)
2. if it is an accelerator-matmul knob -> abstract-model it (Tier 1)
3. build it in RTL (Tier 2)
4. verify functionally against the golden reference (Section 3)   <- gate: must pass
5. measure performance (sim) and PPA (synthesis / place-and-route)
6. compute the figure of merit
7. compare, update the Pareto front, choose the next point
```

## 6. Block-by-block config growth (the ladder)
Change one block or knob per step, so failures are localizable.
- `[done]` **RocketConfig** baseline (built and verified in Verilator).
- `[todo]` **Trim Rocket** (smaller core, drop the FPU (Floating-Point Unit) via ISA (Instruction Set Architecture)).
- `[todo]` **Add Gemmini** (DefaultGemminiConfig, then tune array / datatype / dataflow / scratchpad; FP8 (8-bit floating-point) is a datatype plus datapath change).
- `[todo]` **Add Saturn** (the vector unit; note: not in the default 1.11.0 generators, must be added).
- `[todo]` **Tune the L2 (Level-2) cache and memory** (sizes, banks, bandwidth).
- `[todo]` **SystoleConfig** - the tuned result.

## 7. Tooling
- `[done]` `runs/` - the **architecture-run journal**: campaigns -> config points, each a structured `metrics.json` plus a human `notes.md`, with a master chronological table in `runs/README.md`. The reproducible record every logged number comes from, and the raw material for the final report.
- `[done]` `tools/config-view.sh` - flat one-screen view of an elaborated config.
- `[todo]` **SCALE-Sim / Timeloop** setup (Tier 1 abstract sweep).
- `[todo]` **Golden-reference verification** scripts (Section 3).
- `[todo]` **Design-space-exploration harness**: generate config -> simulate -> synthesize -> collect -> figure of merit, over a parameter sweep.

## 8. Execution roadmap (the order of work)
The paper foundation is complete: the workload (Section 0) and the metrics and figure of merit (Section 1) are locked, and the methodology (Sections 2-7) is specified. What remains is execution. The bottleneck now is having real hardware to measure, so the sequence below turns the topical sections above into an ordered plan. It runs in three stages: bring up the array, stand up the measurement harness, then run the optimization loop.

**How the work parallelizes** (what can run at the same time, what must be serial, and what runs locally vs wants many cores) is in a dedicated companion page: [parallelism.md](parallelism.md). Key point: synthesis is an independent branch from simulation (it does not need the Verilator build), trim points are independent of each other, and the three workstreams (trim campaign, SCALE-Sim sweep, baseline place-and-route) all run concurrently.

### Stage A - Bring up the array (get something measurable)
1. `[todo]` **Build `SystoleConfig` (Rocket + Gemmini).** A config change plus a Verilator rebuild; Gemmini is already installed. See Section 6.
2. `[todo]` **Run Gemmini's built-in matmul test.** Confirm it elaborates and computes correctly. This produces the **first cycle count** of the project, the first real entry in the Section 1 metrics.
3. `[todo]` **Trim Rocket** to a lean control core (it only orchestrates), so the baseline does not carry a fat unused core. This is a small measured sub-sweep, not a one-shot change; the full iteration method is in **"Trimming Rocket (Stage A step 3, in detail)"** below. See also Section 6.

### Stage B - Stand up the measurement harness (the infrastructure the loop runs on)
4. `[todo]` **Baseline flow bring-up:** push the array through **synthesis** (fast, for area and maximum clock frequency) and **one full whole-System-on-Chip place-and-route** (the baseline power and area, and the calibration of synthesis-estimated power against measured power). This is also the "before" reference the final design must beat on the figure of merit. See Section 2 (Tier 2).
5. `[todo]` **Golden-reference verification script** so correctness is a gate before any metric is trusted. See Section 3.
6. `[todo]` **SCALE-Sim setup** for the fast Tier-1 abstract array sweep. See Section 2 (Tier 1) and Section 7.
7. `[todo]` **Design-space-exploration harness:** generate config -> simulate -> synthesize -> collect -> compute the figure of merit, over a sweep. This is what makes the loop turn. See Section 7.

### Stage C - Run the optimization loop (iterate to the result)
8. `[todo]` **Sweep the array knobs** (array dimension, dataflow, scratchpad size, then the 8-bit floating-point (FP8) datapath) on the fast tier, ranked by **constrained Tera-Operations Per Second per Watt (TOPS/W)** in the prefill regime (maximize TOPS/W (Tera-Operations Per Second per Watt) subject to closing timing at the target frequency and fitting the area budget). See Sections 5 and 6.
9. `[todo]` **Add Saturn** (the vector unit) for the non-matmul operations: normalization, softmax, Rotary Position Embedding (RoPE), activation. See Section 6.
10. `[todo]` **Tune the memory subsystem** for decode, ranked by **decode energy per token** (the regime memory owns). See Section 6.
11. `[todo]` **Re-validate the Rocket trim against the final config.** The Rocket trim (Stage A step 3) was done early against the default array, so once the array and memory are finalized, re-run the trimmed core's full gate set against the final array + memory. If any gate regressed (for example, a larger final array now starves the trimmed core), re-provision the core. This closes the block-coupling gap: the core is trimmed early for a clean baseline, then confirmed against the array it actually ships with.
12. `[todo]` **Take the finalists through full place-and-route** for the defensible numbers, and report the headline **energy per token** (Joules per token) on a representative prefill-to-decode mix, which must beat the Stage B baseline. See Section 5.

### Ranking rule (which figure of merit picks which block)
Each block is judged by the regime it owns, since no single scalar serves both (Section 1): the **array / compute datapath** is ranked by **prefill Tera-Operations Per Second per Watt (TOPS/W)** (constrained), and the **memory subsystem** by **decode energy per token**. The whole-chip headline and the "beat the baseline" target is **energy per token**, which folds in both regimes.

### Trimming Rocket (Stage A step 3, in detail)
Rocket only **orchestrates**: it issues the accelerator's custom instructions, sets up data movement, and runs the control loop. It does **not** do the math (Gemmini does). So every gate spent on a full general-purpose core is silicon not doing accelerator work. The goal of trimming is to **shrink the core's area and power share until the array dominates the chip**, which is the balance an accelerator should have (and what a physical-design reviewer expects to see). Trimming is done by composing config fragments into `SystoleConfig`, the same mechanism used to add Gemmini.

**The iteration loop.** First fully characterize the **default** config across every gate and the objective; that is the baseline row every trim is measured against. Then iterate:
```
0. BASELINE: characterize the DEFAULT config (all gates + the objective) -> reference row
   then, per trim:
a. apply one trim (a smaller core preset, or a single fragment)
b. rebuild in Verilator
c. run the functional suite        <- gate: correctness, broad (not one matmul), Section 3
d. confirm the run completed       <- gate: no hang / timeout
e. measure total cycles            <- gate: not worse than baseline
f. measure array utilization       <- gate: not below baseline (core keeps the array fed)
g. measure sustained bandwidth     <- gate: not below baseline
   >> EARLY EXIT: if any sim gate (c-g) fails, back off now; do NOT synthesize (save the cost)
h. synthesize -> maximum frequency <- gate: still closes the target
i. synthesize -> core area share   <- the OBJECTIVE: should fall
j. decide: all gates hold AND core area share dropped -> keep; else back off
k. LOG the point either way -> a backed-off trim marks the boundary and is report evidence
```
The final config must **beat the baseline on the objective** (lower core area share) **with every gate held**. Each stage's wall-clock time is recorded (`durations_sec` in `metrics.json`) as experiment metadata: it is tool / development cost (not chip performance), and it quantifies the fast-vs-slow tiering and lets a sweep be budgeted.

**The knobs, ranked by area impact:**
| Knob | What it removes | Area impact | Caveat |
|---|---|---|---|
| Floating-Point Unit (FPU) | the float datapath | large | only if the control software and Gemmini need no floating point |
| Level-1 caches (instruction + data) | Static Random-Access Memory (SRAM) | large | shrink to the small control-loop footprint |
| Branch predictor (Branch Target Buffer) | prediction tables | moderate | the control loop is short and predictable |
| Translation Lookaside Buffer (TLB) | address-translation entries | small | bare-metal needs little |
| Multiplier (fast vs iterative) | a fast multiply array | small-moderate | trades area for a few cycles of latency |

**Two approaches (start holistic, then surgical):**
- **Preset swap (quick, first move):** replace `WithNBigCores(1)` with `WithNMedCores(1)` or `WithNSmallCores(1)`. The smaller presets already drop the Floating-Point Unit (FPU), shrink the Level-1 caches, and simplify the branch predictor in one move. Measure the drop. (Exact fragment names are confirmed against the installed rocket-chip tree at build time.)
- **Surgical fragments (precise, second move):** keep a bigger core and apply individual fragments (drop the Floating-Point Unit (FPU), shrink the Level-1 data and instruction caches, reduce the branch predictor and Translation Lookaside Buffer) to tune an exact point, or to re-add one resource the array turned out to need (for example a slightly larger data cache).

**The gates (trimming is bounded).** Smaller is not always better. A trim is kept only if **every** gate holds relative to the baseline, not just utilization:
- **Functional correctness, broad** - the full suite passes (multiple Gemmini dataflows / sizes / quantization, the riscv-tests, eventually a representative layer), not just one matmul. Especially important for the Floating-Point Unit (FPU) drop, which can pass an integer matmul while breaking a floating-point scale-factor path.
- **Software runs on the trimmed Instruction Set Architecture (ISA)** - no illegal-instruction fault (if floating point is dropped from the ISA (Instruction Set Architecture), confirm the driver and control code still run).
- **No hang / timeout** - over-trimming can deadlock rather than fail cleanly.
- **Total cycles not worse** - the core must not slow the orchestration and glue between matmuls (utilization is a ratio; total cycles is the truth).
- **Array utilization held** - the core keeps the array fed.
- **Sustained bandwidth held** - a too-small data cache must not throttle feeding the scratchpad.
- **Maximum clock frequency (Fmax) still closes the target** - trimming usually helps timing, but confirm it did not move the critical path somewhere worse.

The objective (minimize) is **core area share**; the gates above are the **fences**. The real target is the **smallest core that holds every fence.**

**Floating-Point Unit (FPU) caveat:** dropping it is the single biggest area win but is a candidate pending a check, because some Gemmini configurations use floating point for quantization scale factors. If the software needs float, keep the control core integer-only and let the vector unit (Saturn) handle floating-point special functions later, so the control core still needs no Floating-Point Unit (FPU) of its own. Confirm this empirically, not by assumption.

**What we measure:** the baseline run is a **full characterization** of the default (every gate and the objective recorded, not just a pass). Each trim is then measured on the same set and gated against that baseline. Across the sweep the core's area (and power) share should **fall** while every gate **holds**. That is the whole trim: a localized shrink that makes the accelerator the dominant block without regressing correctness, speed, timing, or the array's feed.

**What we log along the way (one row per trim step).** Every trim step is a config point under `runs/01-rocket-trim/` in the architecture-run journal (see `runs/README.md` for the convention: a `metrics.json` plus a `notes.md` per point, aggregated into a campaign table). The trajectory is reproducible (Section 4) and the distilled deltas feed the project's report. Logged fields (also the `metrics.json` schema):
- **Trim applied** - the exact config delta (preset or fragment plus parameters), so the step can be regenerated.
- **Gates rollup** - a PASS / FAIL for each gate at a glance: functional (broad), no-hang, total-cycles-not-worse, utilization-held, bandwidth-held, Fmax-closes.
- **Functional suite** - which tests ran and how many passed (breadth, not one matmul), against which golden reference.
- **Total cycles** - the full workload cycle count, versus the baseline.
- **Array utilization** - versus the baseline (must not drop).
- **Sustained bandwidth** - versus the baseline (must not drop).
- **Maximum clock frequency (Fmax)** - and whether it still closes the target.
- **Core area** - absolute, and as a share (percent) of total chip area. **This is the objective / trim decision metric** (cheap, from synthesis).
- **Core power** - a **directional synthesis-estimated share** per trim step (a near-free byproduct of synthesis; not gated on, since area is the decision metric). **Accurate** power share is computed once at the endpoints (fat baseline and lean final) from the physical flow with real activity.
- **Decision** - keep or back off, with a one-line rationale.

**The trajectory this produces (the headline result).** The sequence of rows shows the control core's area and power **share falling** from the fat baseline to the lean final, while array utilization and correctness **hold**. The distilled delta (for example, "cut control-core area share from X percent to Y percent with no loss of array utilization, at the same Fmax (maximum clock frequency)") is a quantified, defensible result: exactly the kind of number that belongs in the final report. Each config point is kept with a fixed seed and documented parameters so every logged number can be regenerated.

**Combining trims (integration test).** Trims are explored individually (each candidate is built and gated **alone against the baseline**, in parallel; see [parallelism.md](parallelism.md)). Independent passes do **not** guarantee the combination passes, because trims can interact (a resource one relied on that another removed, two config fragments touching the same parameter, a changed code path stressing a shrunk cache). So the surviving trims are **merged into one config and given a full integration test**: built and run through **every** gate as a unit. If a gate fails, back off a conflicting trim and re-test. This is the composition guarantee a strict greedy hill-climb gets for free (each trim tested on top of the prior winners); batch exploration trades it away for parallelism and buys it back with one integration test. The merged config then goes on to the re-validation and full place-and-route below.

**Coupling to the array (why trim early, and the re-validation).** The Rocket core is an **orchestrator**: it issues Gemmini's instructions and runs the tiling loop, but the matrix data is moved by **Gemmini's Direct Memory Access engine** directly between the memory system and the scratchpad, **bypassing the core's Level-1 data cache**. So trimming the core (Floating-Point Unit (FPU), Level-1 caches, branch predictor) is largely **orthogonal** to the array knobs (dimension, dataflow, 8-bit floating-point (FP8)): a bigger array does not need a bigger core Floating-Point Unit (FPU) or Level-1 cache. The block that **is** coupled to array size is the **memory subsystem**, which is tuned later, with the array (Stage C step 10). Because the core-to-array coupling is weak, the trim is done early (Stage A) for a clean, lean baseline to sweep the array against. To close the residual gap, the trim is **re-validated against the final array + memory config at the end of Stage C (step 11)**: if any gate regressed, the core is re-provisioned. So the core is trimmed early but confirmed against the array it actually ships with, never frozen without a recheck.

## Honest scope
This is a faithful, scaled-down, open-tool instance of the industry methodology. It matches industry on **method** (two-tier exploration, functional verification, physical PPA (Power, Performance, Area), workload-driven, Pareto-based) and on **physical-design depth**. It diverges on **scale** (single maintainer, generators instead of full custom RTL (Register-Transfer Level)), **tools** (open vs commercial, predictive node), and **verification breadth** (functional and kernel-level, not the formal / coverage / multi-corner rigor of a production tape-out). Those limits are stated, not hidden.
