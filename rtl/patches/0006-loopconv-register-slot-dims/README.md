# Patch 0006: register LoopConv's per-slot "rows/columns without dilation" (needs 0002, 0005)

**File:** `soc/gemmini/loop/LoopConv.sv`.

## Why

After 0005 the limit was the derived `input_spad_stride` loaded into LdInput's and Execute's
request registers (synthesis level 1642 / 1677 ps). Its first half, rows (columns) without dilation
= output rows x stride + kernel rows + (dilation - 1) x (kernel rows - 1) - 1, reads only the loop
slot's dimensions; the flags written by the loop-start command (dilation, downsample, transpose)
come after it.

## Why a one-cycle register is exact

- A slot's dimensions are written only by configuration commands 0x10-0x13, and only while that
  slot is not configured (`_GEN_19` includes `~_GEN`, `_GEN` = that slot's configured flag).
- The loop-start command 0x0F, which sets `configured`, writes no dimension.
- A sub-unit requests a slot only while it is configured.
- The command queue delivers at most one command per (half-rate) cycle.

So a slot's dimensions stop changing at least one half-rate cycle before any sub-unit can read
them, and a per-slot register refreshed every half-rate cycle always holds the current value.

## Evidence

- `proofs/comb_equiv.py` + Yosys SAT, case-split on the slot select (select held constant so the
  multipliers fold to identical structure): select ? slot1 : slot0 == original, 8/8 cases proven; a
  swapped-slot negative test fails.
- The co-simulation now shuffles the six configuration commands (the hardware accepts any order),
  which sometimes puts a dimension write right before 0x0F: the tight case. A mutant with TWO
  cycles of lag fails it (3 of 4 seeds, in the configuration command's stride field); the real
  one-cycle design passes. Without the shuffle, the lag mutant passed: the software's usual order
  never reaches the tight case.

Synthesis level: derived stride 1677 -> 1313 ps; LoopConv worst 2-cycle path 1564 -> 1350 ps.
