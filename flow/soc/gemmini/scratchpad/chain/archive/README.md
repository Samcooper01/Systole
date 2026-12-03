# Scratchpad run archive (cleanup of 2026-11-15)

On 2026-11-15 the disk was full (16 GB free of 1.8 TB), so the large layout and database outputs of the
superseded Scratchpad runs were deleted, with Sam's approval. Everything that records the engineering was
kept in place: every log, report, config, constraint file and script, and every output file under 5 MB.
`deleted_2026-11-15.tsv` lists each deleted file with its size in bytes (306 files, 179.3 GB). Every one
is a flow output and can be rebuilt from the kept config and the committed sources.

The story of these runs is in `docs/pd-sticking-points.md` entries 43 to 45. This file maps each
directory to what it tried and what it showed.

## Kept in full (the result and its fallback)

- `accumulator/AccumulatorSubsystem_v11/results`: the v11j macro, the closed one (abstract committed in
  `accumulator/abstract_v11j/`).
- `accumulator/AccumulatorSubsystem_v11/_v11h`: v11h, the best version before v11j (route 20).
- `accumulator/AccumulatorSubsystem_0025/src_frozen`: the macro's frozen sources (the v11 `files.f`
  reads them).
- `flow/_probe/wp35e_s2` (the frozen routed shell), `wp35e_final` (the merged layout),
  `Scratchpad_fp6` (the final floorplan and configs), `accsub_real_v11` and `accsub_real_v11h`.
- `flow/_probe/Scratchpad_fake/probe_hr.sdc`: the shell's constraint file, still used by
  `Scratchpad_fp6/config_final.mk`.

## Deleted outputs, by run

### Real macro versions inside the frozen shell (entry 45, lesson 4)

Each version reused the same placed and clock-tree database and changed only what the router sees at the
edge. The detailed route counts are the router's own, pass by pass.

| Run | What it tried | What it showed |
|---|---|---|
| `_v11a` | The macro built once to the shell's pins, with no knowledge of the shell's metal | Timing closed, but the shell's real metal against the real abstract gave 13,663 violations: the shell had routed into gaps in the fake's edge band |
| `_v11b` | The shell's shapes as keep-outs | Stalled at 684: keep-outs of a pin's own signal blocked that pin |
| `_v11c` | Pins extended straight inward along their tracks | Stopped at 658: pins met the macro's own Metal 5 power straps and other shell nets head-on |
| `_v11e` | The shell's same-net wiring absorbed into each pin (after v11d's planned extension stalled at 388) | 19 left, shell timing closed again (+22 / +2 ps) |
| `_v11f` | v11e plus via-layer obstructions over the pins | About 34 left, of the pin-edge end-of-line kind |
| `_v11g` | Via blockages over the pins' outer 0.4 um, longer than some pins | 31 left including 7 Metal 5 shorts: a via blockage must never be longer than its pin |

v11h (kept) cut the blockages to the pin length: 20, 0 shorts. v11j dropped the clipped edge slivers: 5.
The `accsub_real_v11a/c/e/f/g` probe directories were each version's exported abstract and models.

### Older macro builds

| Run | What it was | Why superseded |
|---|---|---|
| `accumulator/AccumulatorSubsystem` | The 2026-10-06 build, 1015.4 MHz typical / 783.6 slow, pins scattered per bus | Built before the shell's pins were known; its abstract is committed as `accumulator/abstract_1015/` |
| `accumulator/AccumulatorSubsystem_hr` | The rebuild for the half-rate DMA (Direct Memory Access) region (patch 0024) | Its boundary had no timing budgets and pin-to-pin loops (entry 44, lesson 3) |
| `accumulator/AccumulatorSubsystem_0025` | Patch 0025 (registered macro boundary), including `_failed_first_cts`, the first clock-tree attempt | Its pins predate the final shell pin geometry; v11 rebuilt it to the shell's pins |

### Shell probes on the fake macro (entry 44)

| Run | What it tried | What it showed |
|---|---|---|
| `Scratchpad_fake` | The first fake-macro shell probe, used across many placement iterations | The early census of endpoints short of 1 GHz typical; its constraint file is still in use |
| `pin_loop` | Iterating the macro's pin positions on the fake macro (Sam, 2026-10-19), via `chain/pin_loop.sh` | Pins grouped by bus on the edge facing their partner logic |
| `wp18_s2` | The shell through the clock-tree stage after patch 0025 | 1 GHz typical short by 136 ps on 9 shell paths, hold clean; patch 0026 targeted those paths |
| `Scratchpad_fp5` | Floorplan v5 (die grown about 14%, shell signals on Metal 9) | Global route converged only after the die ports moved next to their logic; fp6 (kept) followed |
| `accsub_fake_abs_v3`, `accsub_fake_abs_v4` | Early fake macro abstracts | Replaced by the spread-pin and minimum-width-pin fakes (v5 to v11pins, kept) |
