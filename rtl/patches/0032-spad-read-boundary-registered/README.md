# Patch 0032: the Scratchpad's read ports registered in the Controller (outside the frozen macro)

Flag `spad_read_boundary_registered` (GemminiConfigs, default off). Configuration
`SystoleFP8SaturnMesh1L0TwoClockSpadRdConfig` (the two-clock chip with the flag on). Chisel in
`rtl/patches/chisel/gemmini.diff`; the four files before the patch are in `pre/`.

## Why

The full chip's top level (fp3, 2026-11-16) was timed against a re-exported model of the frozen Scratchpad macro
whose boundary arcs had never been timed (the shell's constraint had false-pathed its IO (input and output)). An exact
check of every register loop (clock skew scheduling: the best worst slack any clock tree can give equals the minimum
mean slack over loops; `flow/fullchip_top/clocktree/sched/mincycle.cpp` on `fp3/plan/edges.tsv`) found a loop through
the macro: `ex_controller.cmd_q.raddr[0]` to the Scratchpad and back, total -1794 to -2137 ps, so no clock schedule
reaches 1 GHz (best worst slack -897 to -1068 ps, typical corner, ideal clocks, no wires). Sam: no Scratchpad
respin, keep 1 GHz, fix it in the RTL (Register Transfer Level) outside the macro.

## Which ports (what-if runs, fp3, typical corner, ideal clocks; a flop inserted in memory on each named pin)

| left direct (not registered) | best worst slack |
|---|---|
| nothing (every signal pin registered) | -4.9 ps |
| TLB (Translation Lookaside Buffer), busy, counters, flush, TileLink | -4.9 ps |
| the above + scratchpad bank writes | -4.9 ps |
| the above + accumulator write + DMA (Direct Memory Access) | -4.9 ps |
| the above + reset | -4.9 ps |
| ... + accumulator reads | -79.7 ps |
| ... + scratchpad bank reads | -988.8 ps |
| read requests registered, responses direct | -1068.5 ps |
| read responses registered, requests direct | -124.9 ps |

So only the read ports need registers, in both directions. The remaining -4.7 ps is a self-loop on
`cmd_q.raddr[0]` in the glue (sizing). The write ports staying direct also avoids any read-overtakes-write risk.

## What changes (flag on)

1. `Controller.scala`: each scratchpad bank's read request (after the execute/im2col arbiter) and response, and the
   accumulator's read request and response, pass through `Util.regQueue2(freeCapture = true)`: ready, valid and data
   leave registers on both sides; responses use `sliceBits = 128` (read-pointer copies over the 1024- and 2048-bit
   data). Full throughput (two entries).
2. `ExecuteController.scala` `mesh_cntl_signals_q` and `Im2Col.scala` `sram_read_signals_q`: two entries deeper (two
   more cycles per read round trip), so reads in flight are not throttled.

## Evidence

- Elaboration, full-chip RTL build (the Scratchpad import accepted the ports unchanged) and simulator build,
  2026-11-16 6:22 to 6:33 PM (`flow/fullchip/spadrd_chain.sh`).
- The three full-chip tests on the patched simulator (outputs `*.spadrd.out`), 6:57 PM: ROCKET CHECK PASS (0
  failures); FULLCHIP MATMUL PASS (C1 and C2, 0 of 16384 FP16 results differ); MEMTEST PASS (0 failures). No assertion.
- Accumulator reads into the array (not covered by those tests): `tests/fullchip_accread.c`, run on the stock and the
  patched simulators, result hashes compared (see below).

## Result on the real netlist (fp4: glue_synth4 through prep, floorplan and power grid; 2026-11-16 8:23 PM)

Exact loop check (`flow/fullchip_top/fp4/plan/edges.tsv`, `mincycle.log`; typical corner, ideal clocks, no wires,
setup only): best worst slack -93.8 ps (fp3, before the patch: -1068.5 ps). The Scratchpad loop is gone. The binding
item is a self-loop on `ex_controller.cmd_q.raddr[0]` (-93.7 ps), 305 ps of which is a chain of 15 BUFx2 the synthesis
put on that register's fanout (`fp4/plan/self_loop.log`); global placement removes synthesis buffers
(GPL_TIMING_DRIVEN: remove_buffers) and the resizer rebuilds the net as a tree. With self-loops set aside the bound
is +281.6 ps (`mincycle_noself.log`).

## Accumulator reads into the array (open, not caused by this patch)

`flow/fullchip/tests/fullchip_accprobe.c`: move-in, a compute from the scratchpad and a move-out of the accumulator
complete; the first compute that reads its A operand from the accumulator stalls (reservation station "pipeline
stall"), at the same cycle (904133000 ps) on the stock two-clock chip and on this one. The execute side's
accumulator read path through the frozen Scratchpad was never exercised by its proofs (move-out reads only). The new
accumulator read queues are therefore checked for timing and elaboration only, not functionally.

## Revision 2 (2026-11-16 night): go-back-N replay on the bank reads, and the execute controller's all-operands rule

The "-93.8 ps / +281.6 ps" result above was an upper bound only: `edges.tsv` keeps endpoints with slack at or below 400
ps, and the queue pointer to the Scratchpad's request pins (+506 ps) was dropped. With every macro boundary path at any
slack (`fp4/plan/edges_mac.tcl`), the bound was -474.9 ps: the frozen Scratchpad's bank read ready leaves the macro
2397.6 ps after its clock pin (its outputs are 1.6 to 3.4 ns; its IO was never timed when it was built), and a register
queue's read pointer captures that ready and drives the next request back into the macro (two registers, -949.7 ps).
Only the four bank read-request handshakes have such loops (banks 2 and 3 about -400 to -475 ps mean, banks 0 and 1
about 0); the accumulator read handshake (+370) and all responses are fine. The bank refuses an execute read while a
write to it is in flight (including internal move-in writes) or its one-entry response queue is not draining, so no
outside credit model can predict ready.

1. `Util.scala` `LateReadyReadPort` (each bank's read, in `Controller.scala`): requests leave one per cycle from an
   eight-entry buffer without looking at ready; ready is registered twice with a record of what was sent; an accepted
   head retires, a refused head rewinds the send pointer, and an entry accepted after a refusal is speculative and its
   answer is dropped through a keep/discard FIFO. A loop through ready now crosses at least four registers.
2. `ExecuteController.scala`: an entry's operands reach the array together, only when every operand it fired is valid.
   Behind the replay ports the banks answer at different times; the stock rule (each operand as soon as its own data
   is valid) let the array take A twice and drop the next A (wrong data and an orphan answer that blocked the bank).
   Under stock timing the two rules agree.
3. The read-tracking queues are four entries deeper (not two).

Simulation (2026-11-16 11:17 PM, `flow/fullchip/spadrd3_chain.sh`, outputs `*.spadrd3.out`): ROCKET CHECK PASS (0
failures); FULLCHIP MATMUL PASS (C1, C2: 0 of 16384 FP16 results differ); MEMTEST PASS (0 failures);
`fullchip_replay.c` (move-ins into the banks being read, so execute reads are refused and replayed; refusals are
routine, tens of thousands per run) prints the stock chip's exact hashes (R0 fc9c5ef9, R1 c3a20668). The accumulator
reads into the array still stall on both chips (`fullchip_accprobe.c` step 3, `fullchip_accread.c`): a separate,
pre-existing fault.

Debug `printf`s (simulation only, shown with `+verbose`): the replay port's rewinds and state, `SYSTOLE DBG` in
`Controller.scala`, `SYSTOLE EXDBG` in `ExecuteController.scala`.
