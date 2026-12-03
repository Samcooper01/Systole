# Patch 0002: LoopConv at half rate

**Files edited in place:** `soc/gemmini/loop/{LoopConv,LoopConvLdBias,LoopConvLdInput,LoopConvLdWeight,LoopConvExecute,LoopConvSt,Pipeline_3..7}.sv`
(11 files, all instantiated only inside LoopConv; `half_rate.py` checks this and refuses otherwise).
**Private copies added:** `soc/gemmini/loop/{Queue2_GemminiCmd_hr,ram_2x274_hr}.sv`. The command queue
and its memory are shared with `Gemmini.sv`, `StoreController.sv` and LoopMatmul, so LoopConv gets
its own half-rate copies and the shared originals in `soc/gemmini/dma/` are untouched. (The first
version of this patch edited the shared files in place; that would have left the enable unconnected
in every other user of the queue. Found and fixed the same day, before anything was committed.)
**Timing constraint that goes with it:** `flow/common/half_rate.sdc` (shared with patch 0003).
**Tooling (shared with 0003):** `../half_rate/half_rate.py` (the transform), `../half_rate/gen_cosim_tb.py`
and `../half_rate/verify_half_rate.sh` (the evidence).

## Why

LoopConv is Gemmini's convolution loop unroller. It turns one "run this convolution" instruction
into the stream of load / compute / store commands that the rest of Gemmini executes. Its command
addresses and loop bounds are chains of 16-bit multiplies of the loop counters and the loop's
parameters: about 3 ns of logic at the slow corner, against about 1.3 ns available at 1 GHz typical.
Those chains sit in five sub-units plus the parent, and shortening them at full rate means
redesigning all of them.

LoopConv does not need full rate. Each command it emits keeps the DMA (Direct Memory Access) engine
or the systolic array busy for many cycles, so issuing one command every two cycles instead of every
cycle is expected to cost little or nothing (not yet measured in a system simulation).

## What the patch does (`apply.sh` -> `../half_rate/half_rate.py`)

Same clock, no clock-domain crossing:

1. `hr_phase` toggles every cycle; `hr_en = hr_phase | reset`. Every register block in the 13 files,
   and the command queue's memory, is gated by `hr_en`, so outside reset nothing inside LoopConv can
   change on two consecutive clock edges. Reset still acts every cycle, exactly as before.
2. `io_in_ready` and `io_out_valid` are forced low on the off phase, so a handshake only completes on
   the cycle where LoopConv's registers update.
3. `io_{ld,st,ex}_completed` are per-cycle completion **counts** (pulses). A count arriving on the off
   phase is held in a full-rate accumulator and added to the next on-phase count, so the in-flight
   tallies never lose a completion.

Because of (1), a path between two gated registers has two clock periods to settle, which is what
`half_rate.sdc` tells the timing tools (`set_multicycle_path -setup 2` / `-hold 1`).

Side effect: non-loop commands that pass through LoopConv also move at most one per two cycles.

## Evidence (`proofs/verify.sh`)

This is evidence by construction plus random co-simulation, **not** a formal equivalence proof.

1. **Structural:** every register block in the hierarchy is gated, except the patch's own
   phase/accumulator block.
2. **The testbench can see bugs:** three deliberate mutants (accumulator removed, output valid not
   gated, one pipeline left ungated) must each fail.
3. **Co-simulation** (`../half_rate/gen_cosim_tb.py`): the original LoopConv (`original/`) takes one step per clock;
   the patched one takes two clocks per step, sees random junk on its off-phase clock, and gets each
   step's completion counts split randomly across both clocks. The stimulus is legal convolution
   loops packed exactly as Gemmini's software packs them (`gemmini_loop_conv_ws` in
   [gemmini.h](https://github.com/ucb-bar/gemmini-rocc-tests/blob/dev/include/gemmini.h)), plus
   pass-through commands. Every step, the handshakes must match, and the command bits must match
   whenever a command is offered.

Both versions go through sv2v and start from the same all-zero register state (the generated code's
own `RANDOMIZE_REG_INIT` hook with `RANDOM=0`): registers without reset are X in simulation, and an X
reaching a valid or a tally stalls the run. A mutant only counts as caught if its simulation ran and
reported a mismatch; a compile failure is a FAIL.

Result when written (2026-09-21): 16 seeds x 200,000 steps, about 900 distinct loops and 2.0 million
generated commands, 0 mismatches; all three mutants caught within 30 steps.

## Measuring it

OpenSTA's `find_clk_min_period` **skips** every path under a multicycle exception. Measured that way,
this block reports 285 ps (a fake 3.5 GHz). `tools/reg2reg_sweep.sh` therefore also times the
2-cycle paths (equivalent period = current period - slack / 2) whenever the block's constraints
contain a multicycle rule, and reports the worse of the two.

## Re-applying after a regeneration

`./apply.sh` (refuses to run twice), then `proofs/verify.sh`. LoopConv's `files.f` must list the
private copies in `soc/gemmini/loop/`, not the shared ones in `soc/gemmini/dma/`. The unified diff
`../0002-loopconv-half-rate.patch` is the same change for review.
