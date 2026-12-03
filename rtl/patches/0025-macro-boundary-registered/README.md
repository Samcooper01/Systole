# Patch 0025: the accumulator macro's handshakes registered at its boundary

Flag `macro_boundary_registered` (GemminiConfigs, default off; on in `SystoleGemmini.fp8` and
`SystoleGemminiHier.fp8`). Check config `SystoleAccCheckMacroBoundaryConfig` (patches 0011 to 0019 and 0021 to 0025).
Chisel in `rtl/patches/chisel/gemmini.diff` (every Systole patch), configs in `rtl/patches/chisel/untracked/`.

## Why

After the Scratchpad shell's clock tree was moved onto upper metal (2026-10-23), its typical-corner setup failures at
1 GHz were down to 8 endpoints, all on pins of the AccumulatorSubsystem macro. Tracing those pins inside the macro
(on the current RTL, the 2026-10-22 rebuild's clock-tree database) showed the macro had never had a timed boundary:
it was built against one flat constraint (input delay 70 ps, output delay 30 ps from an ideal clock at its port) while
its registers clock about 850 ps after the port, so input paths got almost two periods and outputs were not checked.

| pin | inside the macro |
|---|---|
| `n223`, `n220` (multiplier response ready) | the pipeline stall chain over four stages' enables (about 2200 registers each) to the request register: 18 to 20 cells |
| `n208` (scaler output ready) | straight through to the scaler's `io_in_ready` output pin |
| `n219` (accumulator write valid) | the read-modify-write read enable of every SRAM bank, across the macro: 24 cells |
| `n221`, `n222` (multiplier request queue valids) | the load enable of both 2400-bit queue entries: 16 cells |
| passthrough queue valid (merged with the memory's response ready) | the read-issue rule's dequeue term, then every SRAM bank's read enable: 24 cells |

With pin-to-pin paths, one ready signal crossed macro, shell, macro, shell in one cycle; no budget split closes that.
It also broke the first hierarchy rule (registered boundaries) that every other Systole macro follows.

## What changes (flag on)

1. `VectorScalarMultiplier`: the response leaves through a two-entry register queue (`Util.regQueue2`, free capture).
2. The multipliers' request queues (`vsm_in_q`, `vsm_in_q_1`) are `Util.RegQueue` with free capture.
3. `AccumulatorScale`: the result leaves through a two-entry register queue.
4. The normalizer's passthrough queue (`norm_unit_passthru_q`) is `Util.RegQueue` with free capture.
5. `AccumulatorMem`: the accumulate's SRAM read is issued one cycle after the write is accepted, from
   `pipelined_writes(0)`; the adder's operands come from `pipelined_writes(1)`; the shared adder keeps its depth and
   `acc_latency` is one deeper (6 to 7). Reads compete for the read port with `pipelined_writes(0)`.
6. `AccumulatorMem`: the read-issue rule no longer uses this cycle's response dequeue (whose ready comes from the
   macro's pin); the response queue has three entries, so a request still issues every cycle in steady state.

Queue instances keep their names (`chisel3.experimental.noPrefix` + `suggestName`): the partition selects the macro's
contents by instance name, and a first build named them `vsm_in_q_io_vsm_in_q`, which would have moved them into the
shell. The repartition removes five unread boundary ports (the passthrough queue's len, stats id and command, two
multiplier tag fields): the register queues let the compiler drop unread fields.

## Evidence

- Proof (chain/verify_0025.sh, 2026-10-23 4:48 PM): both check programs identical to the stock words, scale_check
  3116 words and acc_accumulate_check 1548 words; no assertion fired (including "Execute controller write to
  AccumulatorMem was skipped" and "reading from and writing to same address").
- Partition (3:45 PM): 1596 ports (was 1601); the three queues inside the macro; 525 renumbered ports all mapped by
  internal connection (tools/rename_lib_pins.py).

## Budgets

`tools/macro_budget.py` gives every macro pin one number both sides are held to (input: latest arrival after the
macro's clock-pin edge; output: output delay), converged against the shell in four passes
(chain/budget/iterate.sh). Results in `flow/_probe/accsub_fake_abs_v4/`: `macro_budget.sdc` (the rebuild's per-pin
constraints, with the half-rate two-cycle exception on 661 data pins) and the budgeted fake timing models.

## Revision (2026-10-23 night): read-pointer copies

The macro rebuild's clock-tree stage showed each new response queue's single read pointer fanning out over 2346 bits
(300 ps of buffers before the select; -774 ps at the slow corner at the output pins). The multipliers' response queues
and the scaler's output queue now use `Util.regQueue2(..., sliceBits = 128)` (pointer copies, each selecting about
128 bits), as the Scratchpad shell's queues already did. Ports unchanged (1596). Proof of the final RTL (0025 revised +
0026), 9:44 PM: both check programs identical to the stock words.
