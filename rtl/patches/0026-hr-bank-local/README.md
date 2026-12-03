# Patch 0026: the scratchpad banks' half-rate inputs registered or gated at each bank

Flag `hr_bank_local` (GemminiConfigs, default off, needs `dma_half_rate`; on in `SystoleGemmini.fp8` and
`SystoleGemminiHier.fp8`). Check config `SystoleAccCheckBankLocalConfig` (patches 0011 to 0019, 0021 to 0026).
Chisel in `rtl/patches/chisel/gemmini.diff`. Shell-only: the accumulator macro is unchanged by it.

## Why

After patch 0025 the shell's clock-tree stage (wp18, 1 GHz typical) had 9 failing endpoints, two structures:
1. -136 / -116 / -81 ps: "a move-in delivers its last beat" (the zero writer must not finish a DMA read in the same
   cycle) read live from the move-in queues' heads, through the bank's write decision and patch 0021's read refusal,
   ~780 ps of logic and cross-die wire to the far SRAMs' enables.
2. -65 / -60 ps: the write dispatch queue's valid gated with its phase bit at the queue, then sent across the die to
   every bank and back.

## What changes (flag on)

1. The last-beat term comes from a register (`hr_mvin_last_r`) loaded from the move-in queues' ungated heads. Exact:
   both are half-rate region queues whose heads change only at the end of an on-phase cycle (free capture writes only
   the empty slot), so the off-phase value equals the next on-phase value; the term is only used ANDed with the zero
   writer's gated valid (zero in the off phase). The ungated views come from `hrRawOf`, a Scala-side table filled by
   `hrX` (no hardware, no name changes).
2. Each bank gates the dispatch queue's ungated valid with its own phase copy (`hr_phase_wd_sp<i>`, `wd_acc<i>`). All
   phase copies reset together and toggle every cycle, so the gated valid is the same signal; the long wire now carries
   a half-rate (two-cycle) signal.

## Evidence

- Proof 8:34 PM (chain/verify_0026.sh): both check programs identical to stock (3116 and 1548 words). A first run
  stopped at its 15-minute silence limit: the accumulate check's opening compute phase exceeds 15 minutes on a loaded
  machine (the 0025 simulator, run alongside, printed 0 words in its first 15 minutes too); the limit is now 35 minutes.
- Proof of the final RTL with 0025's revision, 9:44 PM: identical.
