# Runs - the architecture-run journal

This folder is the **journal of every architecture exploration run** for Systole. It is the reproducible source of truth that the design-space-exploration harness aggregates and that the final project report is written from. Nothing measured lives only in a terminal scrollback; it lands here.

## How the journal is organized

```
runs/
  README.md                     <- this master journal (chronological table of every run)
  TEMPLATE/                     <- copy these when starting a new run
    metrics.json                <- structured metrics (machine-readable, mirrors config-optimization-plan.md Section 1)
    notes.md                    <- the human journal entry
  NN-<campaign>/                <- a campaign = one coherent sweep or milestone
    README.md                   <- campaign journal: hypothesis, the knob swept, per-point table, conclusion
    <point-slug>/               <- one evaluated config point
      metrics.json
      notes.md
      logs/                     <- raw tool outputs, or pointers to large artifacts
```

- **Campaign** = a coherent group of runs (for example `01-rocket-trim`, `02-array-dim-sweep`, `03-fp8-vs-int8`, `04-memory-tune`). Numbered `NN-` so they sort in order.
- **Point** = one config actually evaluated (config -> simulate -> synthesize -> place-and-route -> metrics).
- **`metrics.json`** is structured so runs can be aggregated and plotted (Pareto fronts) without re-reading prose.
- **`notes.md`** is the story: what this run tested, what happened, the keep/back-off decision, and what we learned.

## Conventions

- **Reproducibility (config-optimization-plan.md Section 4):** every point records its exact config delta, a fixed seed, the Chipyard version, and the repo commit, so any number can be regenerated.
- **Functional gate first:** a point is not trusted until its `functional.result` is PASS against the golden reference (Section 3).
- **Honest nulls:** a field that has not been measured yet is `null` (or `"TODO"`), never a guess.
- **Regime split:** performance, latency, efficiency, and utilization are recorded separately for prefill and decode where they apply.
- **Baseline first, then beat it:** the first point of a campaign is a **full characterization** of the default (every gate plus the objective), recorded as the baseline. `baseline_ref` in each later point names the baseline it is gated against; the baseline itself uses `"self"`. A trim/sweep point is kept only if the `gates` rollup is all PASS and the objective improved.
- **Gates rollup:** `metrics.json` carries a `gates` object (functional, software-runs-on-Instruction-Set-Architecture, no-hang, cycles-not-worse, utilization-held, bandwidth-held, Fmax-closes-target) so a run's health is readable at a glance without parsing the detailed numbers.
- **Stage timing (experiment metadata):** each stage's `commands.sh` writes its wall-clock to a `duration.txt`, rolled into `durations_sec` in `metrics.json`. This is **tool / development cost, not chip performance** (do not confuse it with cycles or latency). It quantifies the fast-vs-slow flow tiering and lets a sweep be budgeted (points x cost = hours).

## Per-point artifacts (what each run saves)

Each point preserves the full output of every step, so a run can be inspected or reproduced later without re-running it:

```
runs/NN-<campaign>/<point>/
  metrics.json            <- structured metrics (the numbers)
  notes.md                <- the journal entry (the story)
  config/
    delta.diff            <- the config change vs the previous point
    elaborated.txt        <- the elaborated config dump (tools/config-view.sh)
    commands.sh           <- exact commands to apply the config
  build/
    build.log             <- Verilator build log
    checksums.txt         <- sha256 of the built simulator (binary itself not committed; see policy)
    commands.sh           <- exact build command
  sim/
    matmul.out            <- the matmul test output (result + cycle count)
    matmul.log            <- full simulation log
    utilization.txt       <- extracted array utilization
    commands.sh           <- exact run command
  synth/
    synth.log             <- synthesis log
    area.rpt              <- area report (hierarchical, per module)
    power.rpt             <- power report (estimate)
    timing.rpt            <- timing report (maximum clock frequency)
    derivation.md         <- how core area and power share were computed from the reports
    commands.sh           <- exact synthesis command
```

Copy `TEMPLATE/` to get this skeleton. The `commands.sh` in each step folder is the exact, re-runnable recipe for that step.

## What we commit vs regenerate (git policy)

Commit the small, human-readable, decision-relevant artifacts: config diffs, logs, reports, commands, checksums, and the extracted metrics. Do **not** commit large regenerable binaries (the Verilator simulator executable, waveforms, synthesis / place-and-route netlists and layout databases). They bloat the repo and exceed GitHub's 100 MB file limit. They are git-ignored (see `runs/.gitignore`); the committed recipe (config + commands + tool versions) plus the checksum is enough to regenerate the exact artifact. If a specific binary must be versioned, keep it locally or use Git Large File Storage (LFS).

## Deriving core area and power share

Synthesis emits a hierarchical report (area, and estimated power, per module). From it:
- **Total** = the top-level design's area (or power).
- **Core** = the sum of the Rocket core's modules (the tile's core, its Level-1 caches, and the Floating-Point Unit), excluding the Gemmini accelerator and shared uncore.
- **Share (percent)** = Core / Total x 100.

The exact module-path filter and the arithmetic are recorded in each point's `synth/derivation.md`, so the share is reproducible. **Area share is the trimming decision metric.** Power share per trim step is a **directional synthesis estimate only**; accurate power share is computed once at the endpoints (fat baseline and lean final) from the physical flow, because accurate power needs place-and-route with real activity.

## Master run log (chronological)

| Run | Date | Stage | Campaign | Config | Functional | Headline | Decision |
|---|---|---|---|---|---|---|---|
| [00 rocketconfig](00-rocketconfig-baseline/rocketconfig/) | 2026-08-08 | A | rocketconfig-baseline | RocketConfig (WithNBigCores(1), no accelerator) | riscv-test PASS | sim bring-up verified; PPA pending | keep (origin) |
| [01 default](01-rocket-trim/00-default/) | 2026-08-08 | A | rocket-trim | SystoleConfig: Rocket (fat) + Gemmini 16x16 int8 | matmul PASS | 128x256x256 int8: 37491 cyc, 87% util; PPA pending | keep (baseline) |

(New rows are appended as runs complete. The most valuable entries are those with quantified PPA (Power, Performance, Area) and figure-of-merit deltas.)

## Adding a run

1. Create `NN-<campaign>/` (or reuse an existing campaign) and a `<point-slug>/` inside it.
2. Copy `TEMPLATE/metrics.json` and `TEMPLATE/notes.md` into the point folder and fill them in.
3. Run the point (build, simulate, synthesize, and place-and-route as far as the tier requires).
4. Record the numbers in `metrics.json`, write the story in `notes.md`, and append a row to the master table above and to the campaign `README.md`.
