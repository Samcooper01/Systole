# Patch 0027: the move-out request registered between the write dispatch queue and the banks

Flag `hr_mvout_req_registered` (GemminiConfigs, default off, needs `dma_half_rate`; on in `SystoleGemmini.fp8` and
`SystoleGemminiHier.fp8`). Check config `SystoleAccCheckMvoutRegConfig` (patches 0011 to 0019 and 0021 to 0027).
Chisel in `rtl/patches/chisel/gemmini.diff` (every Systole patch), configs in `rtl/patches/chisel/untracked/`.

## Why

After patch 0026 the Scratchpad shell's clock-tree stage (wp20, typical corner at 1 GHz) had 34 setup endpoints
failing, worst -331 ps, all one round trip: the write dispatch queue's head was decoded at every bank, a bank's
decision (its response queue full, its read port free) came back to the queue's dequeue, and the queue's
`maybe_full` and pointers took it in the same cycle, about 1.2 ns across the die and back.

## What changes (flag on)

1. A move-out request register between the write dispatch queue and the banks: one valid bit per bank
   (`mvr_valid_<k>`, the scratchpad banks then the accumulator banks) and one shared copy of the request
   (`mvr_bits`), which captures the queue's head while the register is empty (free capture).
2. The queue pops when the register is empty (and the normalizer's queue can take the request, which is enqueued at
   the pop); the pop sets the valid bit of the bank the request is for.
3. Each bank fires its read from its own valid bit and clears it when the read is accepted; the DMA (Direct Memory
   Access) write response that used to leave at the dequeue leaves at that fire, with the register's command id.
4. A garbage request (no bank) waits until the register is empty, so responses stay in order.

The dispatch-to-bank path is now register to register in both directions; a move-out takes one cycle more, and the
DMA side is at half rate (patch 0024), so throughput is unchanged.

## Evidence

- Proof (chain/verify_0027.sh, 2026-10-23 11:49 PM): both check programs identical to the stock words, scale_check
  3116 words and acc_accumulate_check 1548 words.
- Partition: the macro unchanged (chain/macro_same.py: `MACRO SAME`), its ports renumbered by the shell change; fake
  macro v7 made for the new names (chain/boundary_refresh.sh).
- Shell recheck (chain/wp21_chain.sh, fake macro v7), clock-tree stage after the typical-corner hold repair: typical
  setup worst -120 ps over 8 endpoints (wp20: -331 ps over 34), hold clean. The 8 left are patch 0028's.
