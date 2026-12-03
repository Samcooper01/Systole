# 0017: the DMA writer's request behind a two-entry queue

## Why

Second wall of the Scratchpad shell's placement probe of 2026-10-07 (109 of the 300 worst paths,
6.2 ns slow): the accumulator read-out's `fromDMA` flag (a macro output on its top edge) qualifies
`writeData.valid`, which with the writer's ready forms `writer.io.req.valid`, which loads the
writer's 2048-bit `data_single_block`. The writer sat below the macro, next to the SRAMs it also
reads for scratchpad stores, 1.5 mm of wire around the macro from the read-out pins; the read-out
data itself (3072 bits) takes the same trip. Patch 0015 had removed the writer's early-ready term
from this path; the merge point itself was still at the far end of the die.

## What it does

`Scratchpad.scala`: with `dma_writer_req_registered` (new `GemminiArrayConfig` field, default
off) the writer request that the Scratchpad merges (data from the accumulator read-out, the
scratchpad read pipes or zeros; address, length, flags from `write_issue_q`) goes through a
two-entry `Queue` before `writer.module.io.req`. The merge logic and the scratchpad read pipes see
the queue's ready (a register) instead of the writer's. A store takes one cycle longer.

With it the shell's floorplan v3 (tools/gen_shell_floorplan_v3.py) can put the writer and the
merge in the band above the macro's top edge, where the read-out pins are, while the scratchpad
read data arrives through its own pipe (`dma_read_pipe`, stock) from the SRAM row below.

**Changes the ISA:** no. Values: none.

## Evidence (`proofs/`)

Both check programs on `SystoleAccCheckBoundaryConfig` (patches 0011 to 0017) against the stock
words; the words and the verdict are copied here from patch 0016's proofs.

## Numbers

Shell probe and build numbers land here.
