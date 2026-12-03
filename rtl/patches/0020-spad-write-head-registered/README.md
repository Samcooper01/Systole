# 0020: the pixel repeater queues keep their head in a plain register

## Why

Scratchpad shell placement probe wp3 of 2026-10-21: after patch 0018 the worst path (-1994 ps, slow
corner, placed) started at the move-in queue's read pointer (`mvin_rep_out_deq_ptr`) and ended at the
write data of scratchpad SRAM bank 0. 1527 of the 2951 endpoints beyond the -900 ps gate ended at SRAM
pins. Each had only 5 or 6 logic gates (140 to 200 ps) but 29 to 42 buffers (1.4 to 2.3 ns): one
read-pointer register selected all 1176 bits of the queue's two entries, and the selected bits then
fanned out to the write data of four banks whose pins run along two 300 um gaps 365 um apart.

## What it does

`Util.scala`: `headRegQueue2`, a two-entry queue whose head is a plain register and whose second slot
is a tail register, with the behaviour of `chisel3.util.Queue(_, 2)` (enqueue ready is "not full",
dequeue valid is "not empty", no flow-through; the tail is valid only if the head is). The dequeue
data leaves straight from flops; the select is on the head's input, inside the queue, next to the
repeater. `Scratchpad.scala`: with `spad_write_head_registered` (new `GemminiArrayConfig` field,
default off) both pixel repeater queues of patch 0018 use it (otherwise `Util.regQueue2`, which 0018's
local helper moved into).

No timing change for any write: the same two-entry FIFO, the same cycle. This is the safe part of the
SRAM write fix; the per-bank write register (a write one cycle later, with the read-after-write and
single-ported-bank consequences that brings) is kept for if the probe still needs it.

**Changes the ISA:** no. Values: none.

## Evidence

Verified together with patch 0019 (see `../0019-dma-reader-beat-registered/proofs/`): both check
programs identical to the stock words (3116 and 1548), 2026-10-21.

## Numbers

Shell probe wp4 (2026-10-21): it did not fix the SRAM write data (worst -2061 ps, 720 endpoints, the
per-bank select fan-out stayed) and it created a new wall: the head and tail registers reload on every
dequeue, and the dequeue decision depends on the accumulator's write ready from the macro's far (left)
edge, which then drove 2352 register selects (about 2300 endpoints, -1.2 ns). **Off since wp4**
(`spad_write_head_registered = false` in the Systole configs); patch 0021 (the per-bank write register)
fixes the scratchpad writes instead. The code stays behind its flag.
