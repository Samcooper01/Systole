# Compute parallelism and dependencies

How the Systole flow parallelizes, and what runs comfortably on the local machine versus what wants many cores. Companion to [config-optimization-plan.md](config-optimization-plan.md).

The headline: much of the work is independent and can run at the same time. The only hard serial links are (1) build needs the elaborated Verilog, and (2) a greedy round's next candidates depend on this round's winner. Everything else parallelizes.

## The key independences

- **Simulation and synthesis are independent branches.** Yosys synthesis reads the elaborated Verilog directly; it does **not** need the Verilator build. So synthesis runs **at the same time** as the build-then-simulate branch. They only rejoin at the keep / back-off decision.
- **The two simulations are independent.** The functional sim and the performance sim run on the **same** built simulator binary, as two separate processes, so they run **in parallel**.
- **Trim points are independent.** Each candidate trim is a different config, so any number of them run **in parallel** (bounded only by cores and memory).
- **The three workstreams are independent.** The trim campaign, the SCALE-Sim sweep, and the one-time baseline place-and-route touch different tools and can all run **at once**.

## Dependency graph - inside one config point

```mermaid
flowchart TD
  cfg[config edit] --> elab[elaborate to Verilog]
  elab --> vb[Verilator build<br/>multi-core]
  elab --> syn[Yosys tile synthesis<br/>few cores - PARALLEL branch]
  vb --> fs[functional sim<br/>1 core]
  vb --> ps[performance sim<br/>1 core]
  fs --> sg{sim gates:<br/>correctness, cycles,<br/>utilization, bandwidth}
  ps --> sg
  syn --> ag{synthesis gates:<br/>frequency closes,<br/>core area share}
  sg --> dec[keep or back-off + LOG]
  ag --> dec
```

`elaborate` is the only serial prerequisite. After it, the **synthesis branch** (right) runs fully in parallel with the **build-then-two-sims branch** (left). The two sims are parallel to each other.

**Early-exit versus parallel synthesis (a cost choice):**
- In the **trim loop**, tile synthesis is cheap (minutes), so run it **in parallel** with the sims; the wasted synthesis on a failed trim is small, and you save its latency on every pass.
- For the **finalists' full place-and-route** (hours), do the opposite: **early-exit**. Only place-and-route points that already passed every sim gate, so you never spend hours on a design that a cheap gate would have rejected.

## The three levels of parallelism (and where our plan runs)

```mermaid
flowchart TB
  base([baseline config: default Rocket + Gemmini, no Saturn])
  subgraph L3[Level 3: three workstreams in parallel - all LOCAL]
    T[Rocket trim campaign<br/>two-phase batch]
    S[SCALE-Sim array sweep<br/>Tier 1 abstract]
    P[baseline whole-SoC<br/>place-and-route]
  end
  base --> T
  base --> S
  base --> P
  T --> M[merge trim survivors +<br/>chosen array config = tuned config]
  S --> M
  M --> SAT[add Saturn vector unit]
  SAT --> MEM[tune memory subsystem]
  MEM --> RV[final integration test +<br/>re-validate trim vs final array]
  RV --> FIN[final whole-SoC place-and-route<br/>everything incl. Saturn - LOCAL, cloud optional]
  P -. baseline before vs after .-> FIN
```

The three parallelism levels, applied to this plan:

1. **Within one config point** (per-point graph above): the synthesis branch runs parallel to the build-plus-two-sims branch. All local, single-threaded jobs.
2. **Within the trim campaign** (two-phase graph above): all candidate trims build and gate in parallel (Phase 1), then the survivors merge and integration-test (Phase 2). All local.
3. **Across workstreams** (this graph): the **Rocket trim campaign**, the **SCALE-Sim array sweep**, and the **baseline whole-System-on-Chip place-and-route** all run **at the same time** from the baseline, **all local**. They then **converge** into the sequential ladder (merge into a tuned config, add Saturn, tune memory, re-validate the trim against the final array) and the **final whole-chip place-and-route** (everything, including Saturn), which is the one run where cloud is an optional convenience.

The only hard serial part is the **ladder after convergence**: Saturn, memory tuning, the re-validation, and the final place-and-route depend on the tuned config, so they run in order. Everything **before** convergence (the three workstreams) is parallel. Nothing in the plan requires cloud; the final place-and-route is the sole candidate for offloading, and only as a convenience.

### Two phases: batch-explore individual trims, then integration-test the merged config

**Phase 1 (explore, fully parallel):** enumerate the candidate trims up front, run **every** candidate's `config edit -> elaborate -> Verilator build` chain **in parallel on separate cores**, then evaluate the gates on each and **drop the ones that fail**. Nothing waits at the build stage; all candidates build at once (bounded only by cores and memory). This finds **which individual trims are promising**.

**Phase 2 (integrate, mandatory):** the survivors were each tested **alone, from the baseline**, so their combination is a **new** config that can behave differently (trims can interact: a resource one relied on that another removed, two fragments touching the same parameter, a changed code path stressing a shrunk cache). So **merge the survivors into one config and run a full integration test** (build it and run every gate). Do **not** assume it passes because the parts did. If a gate fails, **back off** a conflicting trim and re-test.

```mermaid
flowchart TB
  enum([enumerate candidate trims])
  enum --> c1
  enum --> c2
  enum --> c3
  enum --> cN
  subgraph par[Phase 1: build ALL candidates in parallel on separate cores]
    direction TB
    c1[trim 1: config] --> e1[elaborate] --> b1[build]
    c2[trim 2: config] --> e2[elaborate] --> b2[build]
    c3[trim 3: config] --> e3[elaborate] --> b3[build]
    cN[trim N: config] --> eN[elaborate] --> bN[build]
  end
  b1 --> G{evaluate gates on each:<br/>correctness, cycles, utilization,<br/>bandwidth, frequency, core area}
  b2 --> G
  b3 --> G
  bN --> G
  G --> drop([drop the gate failures])
  G --> keep([keep the survivors])
  keep --> merge[Phase 2: merge survivors into ONE config]
  merge --> itest{integration test:<br/>build merged config, run ALL gates}
  itest -->|all gates pass| final([final trimmed config])
  itest -->|a gate fails - trims interact| backoff[back off a conflicting trim]
  backoff --> merge
```

Phase 1 maximizes parallelism (the expensive build stage runs once, concurrently, for all candidates) and tells us which trims individually help. Phase 2 is the **composition guarantee**: since Phase 1 evaluated each trim independently from the baseline, the merged config must be built and gate-tested as a unit. This is the same guarantee a strict greedy hill-climb gets for free (each trim tested on top of prior winners); the batch trades that away for parallelism and buys it back with one integration test. The final trimmed config then goes on to the end-of-Stage-C re-validation (against the final array + memory) and the final full-chip place-and-route.

## What is a hard dependency (must be serial)

- `config edit -> elaborate -> Verilator build` (the build needs the Verilog).
- `this round's winner -> next round's candidates` (greedy hill-climb). Mitigated by evaluating several candidates **per round** in parallel, so the serial chain is short (number of rounds), not the number of points.

## Local versus resource-heavy

| Task | Parallelism | Cores | Memory | Runs locally? |
|---|---|---|---|---|
| Chisel elaborate | single | 1-2 | moderate | yes |
| Verilator build | multi-core compile | many | moderate | yes |
| One simulation | single-thread | 1 | moderate | yes |
| Yosys tile synthesis | few threads | few | moderate | yes |
| Full-chip place-and-route (baseline / finalists) | mostly single | 1-few | high | yes, but slow (hours) |
| One SCALE-Sim point | single, seconds | 1 | light | yes |
| K trim points at once | K independent | K x (build + sim) | K x moderate | up to the core / memory limit |

## Practical guidance

- A **single** simulation does not speed up with more cores (Verilator is single-threaded), so one iteration is fine locally and gains nothing from cloud.
- The **whole trim sweep** is the opposite: the points are independent, so run **several in parallel** locally. On an N-core machine, roughly N/2 to N/4 concurrent points is a good start (each sim is one core, but builds spike multi-core, and **memory is usually the binding limit**).
- **Synthesis in parallel with simulation** shaves the synthesis latency off every trim for free.
- Use the `durations_sec` logged per run to turn "how long will the sweep take" into a real number, and to decide if wide cloud parallelism is worth it.
