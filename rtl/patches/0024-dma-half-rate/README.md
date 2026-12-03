# 0024: the scratchpad's DMA (Direct Memory Access) engines at half rate, same clock

Status: design (2026-10-22). Evidence and numbers are added when they exist.

## Why

Scratchpad shell probes wp3 to wp10 (fake AccumulatorSubsystem macro, slow corner, placed, counted after a
timing-repair pass against -470 ps, the slow-corner slack that corresponds to 1 GHz typical) left 7 to 13
thousand endpoints short, almost all in the move-in and move-out datapaths: 2048-bit queues whose load enables
or data come from control decided far away (the writer request queue's data path runs from the writer's merge
decision down to the DMA (Direct Memory Access) read pipes beside the SRAM (Static Random Access Memory) banks
and back up, 2422 um, 33 buffers). Patch-by-patch cuts (0018 to 0023) moved the count sideways, not down.

The DMA (Direct Memory Access) engines do not need full rate. The memory system behind them delivers at most
4 GB/s (Chipyard's default system and memory bus: 8 bytes per beat at 500 MHz, one memory channel), which is one
16-byte TileLink beat every 4 Gemmini cycles at 1 GHz. A half-rate DMA (Direct Memory Access) engine moves one
beat or one 128-byte row every 2 cycles, so it is never the bottleneck unless the memory system is widened past
8 GB/s.

What-if on probe wp9 (2-cycle paths between the region's registers, nothing else changed): 7031 endpoints short
to 2946; most of the rest started at a DMA (Direct Memory Access) read-pipe register the what-if's name patterns
missed (synthesis had renamed it), or crossed between the region and full-rate logic, which this patch
designs explicitly.

## The region

Half rate (every register updates only when `hr_en = hr_phase | reset`; `hr_phase` toggles every cycle):

- whole modules: `reader` (StreamReader: core, transaction tracker, beat packer and their queues), `writer`
  (StreamWriter), `zero_writer`, both pixel repeaters, `read_issue_q`, `write_dispatch_q`, `write_norm_q`,
  `write_scale_q`, `write_issue_q`, `writer_req_q`, the four `dma_read_pipe` queues;
- inline in the Scratchpad: the register queues `reader_resp`, `mvin_rep_out`, `zero_writer_rep_out`,
  `mvin_scale_acc_out` (gated in Chisel).

Full rate (unchanged): the scratchpad banks and their arbitration and write registers (0021), the execute
controller's read pipes, the TileLink buffers, crossbar and width widget, the accumulator macro.

## Rules

1. **Gating.** Every register in the region updates only on `hr_en`. Whole modules are gated by
   `rtl/patches/half_rate/hr_region.py` (adds a `ce` port, gates every clocked block, passes `ce` to children,
   marks the module `keep_hierarchy` so synthesis cannot rename its registers out of the instance path); the
   inline queues by `Util.regQueue2(..., en)`.
2. **Handshakes that cross the region boundary complete only on the on phase.** Every ready/valid link with
   one side in the region and the other at full rate goes through `Util.hrGate` (valid and ready both ANDed
   with `hr_phase`), and so do the pulses that leave it (`io.dma.read.resp.valid`, `io.dma.write.resp.valid`).
   Links inside the region are not gated: the phase bit must not enter the region's deep logic.
   The crossings: the load and store controllers' requests (`io.dma.read.req`, `io.dma.write.req`), the
   reader's and writer's TileLink A and D channels (inside DMA.scala, `io.hr_phase`), the bank reads and
   writes of the move-out and move-in paths, every link to and from the accumulator macro (scaler inputs and
   outputs, accumulator reads and writes, the norm-to-scale step that pops `write_scale_q`).
3. **The TLB (Translation Lookaside Buffer) response is held.** The TLB (Translation Lookaside Buffer) answers
   one cycle after a request, which is an off-phase cycle; the request is presented on the on phase only and
   the response is captured on the following off phase and held for the region's next update.
4. **Shallow crossings.** A path from a full-rate register into the region keeps one cycle, so the region's
   side of each crossing is a register or a few gates: `dma_read_pipe` becomes a non-pipe queue (its ready is
   "not full", a register, instead of a function of the writer's merge).

## Timing constraint

`flow/common/half_rate_region.sdc`: `set_multicycle_path -setup 2 / -hold 1` from region registers to region
registers, the registers taken from the region's instance paths (rule 1 keeps them there). Paths into or out of
the region keep one cycle. A two-cycle exception on a crossing (data consumed only under a phase-qualified
valid) is added only with the argument written here and a measurement that needs it.

## Evidence

2026-10-22, `flow/soc/gemmini/scratchpad/chain/verify_0024.sh` (log `chain/patch0024.log`), check model
`SystoleAccCheckHalfRateConfig` (patches 0011 to 0019 and 0021 to 0024), simulator built from the collateral after
`hr_region.py` (15 instances, 20 gated module types, 24 clocked blocks; the script stops unless Verilator's
dependency file lists the transformed files):

    VERIFY 0024 scale_check: IDENTICAL to stock (3116 words)
    VERIFY 0024 acc_accumulate_check: IDENTICAL to stock (1548 words)
    VERIFY 0024 PASSED

Wall-clock simulation time 56 and 41 minutes (the full-rate models took about 85; not a cycle-count measurement).
Regeneration: the macro is unchanged (`macro_same.py`: MACRO SAME, 1601 ports) and its three timing models match
the boundary exactly; on the shell the transform gated 20 module types, 25 clocked blocks, and the region
constraint found 34535 registers in all 19 groups.

Revision (2026-10-22, per-instance phase copies made by `hr_region.py`, a phase copy per crossing in Chisel, the
bank write registers named): re-proven, `chain/patch0024.log`, 1:48 PM:

    VERIFY 0024 scale_check: IDENTICAL to stock (3116 words)
    VERIFY 0024 acc_accumulate_check: IDENTICAL to stock (1548 words)
    VERIFY 0024 PASSED

Revision wp13 (the accumulator scaler's move-out results through a region queue at the macro's output pins;
read-pointer copies on the move-in queues, `Util.regQueue2(..., sliceBits)`, selected through one mask expression so
each field stays one net and the macro keeps its 1601 ports): re-proven 3:40 PM, both programs IDENTICAL to stock
(3116 and 1548 words), VERIFY 0024 PASSED.

Revision wp14 (free-slot data writes outside the enable, `Util.regSlot1` move-out stages, the wide queues' enable
from Chisel, the macro data-pin crossing exception): re-proven 5:34 PM, both programs IDENTICAL to stock (3116 and
1548 words), VERIFY 0024 PASSED.

Revision wp15 (move-out bank reads on `ScratchpadBank.io.read_idle`): re-proven 7:16 PM, both programs IDENTICAL
to stock (3116 and 1548 words), VERIFY 0024 PASSED; the read_idle assertion never fired.

### What the evidence covers

1. Structural: `hr_region.py` refuses unless every clocked block in the region is gated and every instance of a
   gated module type carries exactly one `ce` connection (the region's: `hr_en`; any other user: `1'b1`).
2. Both check programs (3116 and 1548 words) on a check model with this patch identical to the stock words.
3. Macro unchanged by the regeneration (the gating and the phase logic are shell glue).

## Numbers

Probe wp11 (2026-10-22; floorplan v4, fake macro, slow corner, placed, then counted after a timing-repair pass
against -470 ps, the slow-corner slack that corresponds to 1 GHz typical). Before this patch (wp9): 7031 endpoints
short, 2152 beyond -700 ps.

| run | fences | placer step | endpoints short of 1 GHz typical | beyond -700 ps |
|---|---|---|---|---|
| seeds 1, 2, 3 | yes | default | global placement diverged (GPL-0307) on all three | |
| seed 1 | yes | `MAX_PLACE_STEP_COEF` 1.03 | 49 | 16 |
| seed 2 | yes | `MAX_PLACE_STEP_COEF` 1.03 | 12275 | 99 |
| seed 1 | no | default | 3233 | 116 |
| seed 2 | no | default | 793 | 117 |

The region's own paths closed: the writer request queue's worst placed path went from -1379 to -560 ps. The
spread between seeds was one register: on seed 2, 17242 of the endpoints beyond -470 ps before repair started at
the single phase bit, whose enable tree reached all 34535 region registers; where its buffer tree landed decided
the count. Revision (probe wp12): one phase copy per region instance, inline queue and crossing, and the two-cycle
exception into the scratchpad banks' write registers (`half_rate_region.sdc`, crossing exception 1). The
accumulator macro's write pins (20 to 49 endpoints, worst -899 to -2471 ps) keep one cycle for now: AccumulatorMem
reads `io.write.bits` without `io.write.valid` in its read-modify-write blocking (AccumulatorMem.scala, the w_q
check), so an exception there needs an audit of the macro first.

| probe | change | endpoints short of 1 GHz typical, per seed | beyond -700 ps |
|---|---|---|---|
| wp12 | one phase copy per instance, inline queue and crossing; bank write register exception | 2150 / 5006 / 2277 | 16 / 1084 / 44 |
| wp13 | scaler move-out results through a region queue at the macro's pins; read-pointer copies | 1073 / 104 (third diverged, fourth timed out) | 23 / 0 |
| wp14 | free-slot data writes outside the enable; move-out stage by the writer; macro data-pin exception | 29 / 7 / 7 | 5 / 0 / 5 |

wp14's remainder on every seed: five move-out dispatch pointers (write_dispatch_q, write_norm_q) at -550 to
-840 ps, fed by the bank's same-cycle read ready (its response-queue arithmetic, by the banks, about 800 um away).
wp15: the move-out issues a bank read only when that bank's response queue is empty and no read is in flight
(`ScratchpadBank.io.read_idle`, two registers), and pops on that without the bank's ready (asserted in simulation).
The move-out response (`io.dma.write.resp`) stays at the bank read: the store controller counts it as "row read",
and completing a store before its rows are read would let a later write overwrite them.
| wp15 | read_idle bank issue | 2 / 7 / 2 | 0 / 0 / 0 |
| wp16 | write issue queue non-pipe at half rate (accumulator scale-input valid chain) | 0 / 0 | 0 / 0 |

wp16 is the first probe with every endpoint inside 1 GHz typical after the census repair, on both seeds.

### Clock tree (overnight 2026-10-22/23, fake macro, wp15 and wp16 placements)

The census assumes ideal clocks. With a real clock tree the first attempts lost 250 to 600 ps: the accumulator
macro's internal clock delay (851 ps in its model) made the tool's balancer clock the SRAMs early, the shell's
clock input sat 2300 um from the macro's clock pin, and the register tree had a late tail in the pockets between
SRAM banks. The probe flow now builds the clock tree in three steps (chain/clock_port_move.tcl, chain/clock_groups.tcl
before the tree, chain/clock_balance.tcl after it, with -no_insertion_delay): the clock input beside the macro's
clock pin, every sink group behind its own buffer, and the groups lined up by measurement (to about 15 ps) before
the flow's own repair. wp16 seed 2 after that: typical at 1 GHz worst -256 ps, 15 setup endpoints (8 are the
accumulator macro's control pins, on the fake macro's timing model), hold -216 ps over 9024 endpoints. The hold
and the cross-group setup loss come from the derate on a 2.3 to 2.8 ns clock latency, set by the macro group's
branch; feeding the macro's buffer straight from the clock input is the next step (about 370 ps less).
