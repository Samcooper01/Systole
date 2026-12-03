# 0019: the DMA reader registers each beat with its transaction entry

## Why

Scratchpad shell placement probe wp3 of 2026-10-21 (fake AccumulatorSubsystem macro, pin map wp3, four
fences): 1169 of the 2951 endpoints beyond the -900 ps gate (slow corner, register to register,
placed) were one loop in the DMA (Direct Memory Access) reader, worst -1547 ps. The path was compact
(the reader fenced in one strip, about 90 um wide) but had 57 logic gates, 1512 ps of logic, more
than the 900 ps clock: it is logic depth, not distance.

The loop (`DMA.scala` StreamReader, `BeatMerger.scala`, `XactTracker.scala`): when the beat packer
finishes a transaction it can accept the next transaction's request in the same cycle, and take that
request's first beat in the same cycle too. So in one cycle the old request's byte counters
(`bytesRead`, `bytesSent`, the shift arithmetic) decide it is finishing, which makes the packer ready,
which fires the new request, which (through `RegEnableThru` on the tracker's lookup id) selects the
new transaction's entry from the tracker's 16 entries, whose `shift` drives the barrel shift and mask
of the incoming beat into the packer's 2048-bit buffer.

## What it does

`DMA.scala`: with `dma_reader_beat_registered` (new `GemminiArrayConfig` field, default off) each beat
from TileLink is registered in a two-entry register queue (`Util.regQueue2`) together with its
transaction entry, looked up from the beat's own transaction id when it arrives. The tracker entry is
released when the transaction's last beat enters that stage (the beat carries its entry from then on).
The beat packer's request and data come from the queue's dequeue side, and the response fields the
reader latches at a request (`scale`, `repeats`, `pixel_repeats`, `len`, `cmd_id`, `bytes_read`) come
from the registered entry. The reader stays busy while a beat is in the stage. The queue's ready is
"not full", a register, so the TileLink ready no longer depends on the packer either.

A move-in takes one cycle longer; the reader still takes one beat per cycle (no bubble between
transactions, unlike the simpler cut of refusing a first beat in its request's cycle).

**Changes the ISA:** no. Values: none.

## Evidence (`proofs/`)

Both check programs on `SystoleAccCheckReaderConfig` (patches 0011 to 0020, accumulator latency 6)
against the stock words (`chain/verify_0019.sh`, log `chain/patch0019.log`), 2026-10-21:

    VERIFY 0019+0020 scale_check: IDENTICAL to stock (3116 words)
    VERIFY 0019+0020 acc_accumulate_check: IDENTICAL to stock (1548 words)
    VERIFY 0019+0020 PASSED

The macro is unchanged by the regeneration (no macro-closure RTL file rewritten, 1601 boundary ports,
same 8 instances and 2147 internal boundary pins; `chain/wp4_chain.log`). `proofs/pre/` holds the
Chisel sources before 0019 and 0020; `proofs/pre_partition/` the partition outputs before.

## Numbers

Shell probe wp4 (2026-10-21, with 0020; slow corner, placed): the worst beat-packer path no longer
passes through the transaction tracker; what remained was the beat packer's own path (49 gates, about
2 ns of logic, -2549 ps): the shift arithmetic into the 2048-bit buffer that RTL patch 0007 precomputes.
The shell's `BeatMerger.sv` had lost patch 0007 (the partition's refresh overwrote it with the
collateral's unpatched copy, since 2026-09-26); it is re-applied and re-proven now, and
`chain/partition_v2.sh` re-applies it on every regeneration. Shell probe wp5 (with 0007 back): the beat packer's worst is -1352 ps (to the macro's reader-response
pins) and -1084 ps on its buffer (from -2549), now limited by its byte counters' handshake loop through
the macro's ready, which patch 0022 registers.
