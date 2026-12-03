# 0018: each pixel repeater's response behind a two-entry register queue

## Why

Scratchpad shell placement probe wp2 of 2026-10-21 (fake AccumulatorSubsystem macro, pin map wp2,
channel fences): the worst slow-corner register-to-register path, -2040 ps against a 900 ps clock,
started in `mvin_scale_pixel_repeater` and had 899 ps of logic gates on its own (21 gates, before any
wire). The repeater's own storage paths had 951 ps of logic. No placement can close a path whose
logic alone is a full clock cycle at the slow corner.

The logic is the repeater's per-cycle arithmetic on its request register (`PixelRepeater.scala`):
`out_shift = pixel_repeats * len` (a multiply), the data output shifted by that amount across all
1024 bits (a barrel shift), and `laddr.floorSub(pixel_repeats)` for the address and the underflow
check (a subtract). Its response valid and data fed the scratchpad and accumulator write paths
directly, and its ready went back into the macro (`vsm.io_resp_ready`), all in the same cycle.

## What it does

`Scratchpad.scala`: with `pixel_repeater_resp_registered` (new `GemminiArrayConfig` field, default
off) the responses of `mvin_scale_pixel_repeater` and `zero_writer_pixel_repeater` each go through a
two-entry queue. Every consumer (the scratchpad bank writes, the accumulator bank writes, the
`mvin_scale_finished` / `zero_writer_finished` signals and the DMA read response fields) reads the
queue's dequeue side, so a move-in is reported finished when its write happens. A move-in takes one
cycle longer; the order of the writes is unchanged.

The queue is built from registers inside the Scratchpad module (`regQueue2`), with the behaviour of
`chisel3.util.Queue(_, 2)`: enqueue ready is "not full", dequeue valid is "not empty", no
flow-through. The first version used `Queue` itself, whose entries live in a memory: the compiler
narrowed the memory to the fields consumers read, but only after deciding which ports were live, so
the unread 2048-bit `tag.data` (the reader's data, carried in the move-in tag) stayed alive back
through the macro's scaler. The macro grew from 1601 to 1735 boundary ports and its scaler input
queue to a 2 x 3458-bit memory. In registers every unread bit is removed: after regeneration the
macro is unchanged (1601 ports, `VectorScalarMultiplier.sv`, `Pipeline.sv` and
`Queue2_VectorScalarMultiplierReq.sv` byte-identical to the committed versions, same 8 instances and
2147 internal boundary pins; only yosys renumbered 392 boundary net names).

`GemminiConfigs.scala`: `pixel_repeater_resp_registered: Boolean = false`. `SystoleConfigs.scala`:
on in `SystoleGemmini.fp8` and `SystoleGemminiHier.fp8`; `SystoleAccCheckRepConfig` is the 16x16
check model with patches 0011 to 0018 and accumulator latency 6.

**Changes the ISA:** no. Values: none (the queue carries the response unchanged).

## Evidence (`proofs/`)

Both check programs on `SystoleAccCheckRepConfig` against the stock words
(`chain/verify_0018.sh`, log `chain/patch0018.log`), 2026-10-21:

    VERIFY 0018 scale_check: IDENTICAL to stock (3116 words)
    VERIFY 0018 acc_accumulate_check: IDENTICAL to stock (1548 words)
    VERIFY 0018 PASSED

`proofs/pre/` holds the Chisel sources before the patch; `proofs/pre_partition/` the partition
outputs before the regeneration (the macro comparison above was made against them and against git).

## Numbers

Shell probe wp3 (fake macro, pin map wp3, four fences; slow corner, register to register, placed),
2026-10-21, against wp2 (the same probe before this patch and the TileLink move):

| path | wp2 | wp3 |
|---|---|---|
| pixel repeater storage | -1221 ps (951 ps of logic) | +136 ps |
| worst into the macro's move-in ready (`vsm.io_resp_ready`) | -2040 ps | gone from the failing list |
| SRAM write data, banks 0 to 3 | -1228 to -1798 ps | -1072 to -1994 ps (now from the queue's read pointer) |

The repeater's own logic no longer limits anything. The SRAM write data still fails: the queue's
read pointer selects all 1176 bits of its head entry, and each bank then applies a 1024-bit write
select, into write pins spread along two 300 um gaps (140 to 200 ps of logic, 1.4 to 2.3 ns of
buffers). That is the next wall, not this patch's.
