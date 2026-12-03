# Patch 0028: each scratchpad bank's move-in decision from bank-local registers

Flag `hr_mvin_bank_local` (GemminiConfigs, default off, needs `hr_bank_local`; on in `SystoleGemmini.fp8` and
`SystoleGemminiHier.fp8`). Check config `SystoleAccCheckMvinBankConfig` (patches 0011 to 0019 and 0021 to 0028).
Chisel in `rtl/patches/chisel/gemmini.diff` (every Systole patch), configs in `rtl/patches/chisel/untracked/`.

## Why

After patch 0027 the Scratchpad shell's clock-tree stage (wp21, fake macro v7, typical corner at 1 GHz, after the
typical-corner hold repair) had hold clean and 8 setup endpoints failing, worst -120 ps:

| start | end | slack | cause |
|---|---|---|---|
| `zero_writer_rep_out_deq_ptr_2` | bank 3 SRAM (Static Random-Access Memory) write and chip enable, `mvr_valid_3` | -120, -94, -18 | A |
| `mvin_rep_out_deq_ptr_18` | bank 2 SRAM (Static Random-Access Memory) write and chip enable | -44, -24 | A |
| `spad_mems_1.q/full` | `mvr_valid_1`, bank 1 SRAM (Static Random-Access Memory) write and chip enable | -41, -32, -14 | B |

A. A repeater queue's read pointer selects the head's address, the head's bank is compared with each bank, that gives
the bank's write decision, and patch 0021 refuses a read in the cycle a write is decided; the refusal gates the bank's
read request and so the SRAM (Static Random-Access Memory) enables. The repeaters sit far from banks 2 and 3: about 1 ns of logic and buffered wire.

B. Each bank's one-entry response queue keeps its occupancy in one register, which also loads the queue's 1024 data
bits; the bank's control (read ready, `read_idle`) read it through that register's 220 ps buffer tree, then crossed to
the move-out request register (`mvr_valid_1`, about 700 um from the bank's SRAM (Static Random-Access Memory)).

## What changes (flag on)

1. For each bank, "the move-in queue's head writes this bank" and "the zero writer queue's head writes this bank" come
   from registers (`hr_mvin_head_sp<i>`, `hr_zw_head_sp<i>`) loaded every cycle from the queues' ungated views
   (`hrRawOf`) and used only with the bank's own phase copy (`hr_phase_mvin_sp<i>`, `hr_phase_zw_sp<i>`). This is
   patch 0026's `mvin_last` argument: both queues are half-rate region queues whose heads change only at the end of an
   on-phase cycle, so the head seen in the off phase is the head of the next on phase, and the phase copy is zero in
   the off phase. The term equals the gated valid's term in every cycle.
2. `ScratchpadBank` (`occ_shadow`): the bank's control reads its own copy of the response queue's occupancy
   (`q_occ_shadow`). The copy follows the queue's rule (one entry, pipe and flow): it enqueues when empty or dequeuing
   and dequeues when holding an entry or passing one through. A simulation assertion checks it against the queue's
   count every cycle.

No latency or throughput change; the macro is unchanged (re-partition 2026-10-24 9:16 AM: `MACRO SAME`, all 2001
boundary internal pins identical).

## Evidence

- Proof (chain/verify_0028.sh, 2026-10-24 10:09 AM): both check programs identical to the stock words, scale_check
  3116 words and acc_accumulate_check 1548 words; no assertion fired (including the occupancy copy's).
- Shell recheck (chain/wp22_chain.sh, fake macro v8, 2026-10-24 11:23 AM), clock-tree stage after the typical-corner
  hold repair, every endpoint: typical corner at 1 GHz setup worst +108 ps, 0 endpoints failing (wp21: -120 ps, 8);
  hold 17 endpoints below 0 by less than 1 ps; slow corner at 900 ps setup worst -237 ps (wp21: -486), hold clean.
  Placed (ideal clock): typical +126 ps, 0 failing (wp21: -235 ps, 2011).
