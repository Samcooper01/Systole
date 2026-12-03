# 0023: wide queues capture into their free slot whenever they have room

## Why

Scratchpad shell probes wp6 to wp8b of 2026-10-22 (fake AccumulatorSubsystem macro, slow corner, placed; counted
after a timing-repair pass against -470 ps, the slow-corner slack that corresponds to 1 GHz typical): most of
the remaining endpoints were the data registers of wide queues, and their worst paths started at control logic,
not at data. The DMA (Direct Memory Access) reader's beat packer computes its output valid from its byte
counters; that valid becomes the reader response queue's enqueue, the enqueue is every data register's load
enable, and the enable fans out over about 4800 registers (wp6: 33 logic gates, 25 buffers, from
`reader.beatPacker/bytesRead` to `reader_resp_ram_0_data`). The writer request queue (patch 0017, about 2100
registers per entry) and `write_norm_q` had the same shape: a late valid, decided by merge or issue logic, as the
load enable of every data bit.

## What it does

`Util.scala`: `RegQueue`, an N-entry queue built from registers with the interface and behaviour of
`chisel3.util.Queue` (no pipe, no flow-through, the same `count`), and a `freeCapture` option for it and for
`Util.regQueue2`: the free slot at the write pointer takes the input every cycle the queue has room, valid or not,
and the write pointer advances only on an enqueue. When the queue is not full that slot holds nothing valid, so
nothing is overwritten; the dequeue side is unchanged. The data registers' load enable becomes "not full", which
comes from registers, instead of the input's valid.

`Scratchpad.scala`: with `queue_free_capture` (new `GemminiArrayConfig` field, default off) `write_norm_q`,
`write_scale_q` and the writer request queue (patch 0017) are `RegQueue` with free capture (built by
`mkWideQueue` under `chisel3.experimental.noPrefix`, so the instances keep their names and the macro's boundary
nets named after them do not move), and the register queues of patches 0018, 0019 and 0022 use free capture.

`SystoleConfigs.scala`: on in `SystoleGemmini.fp8` and `SystoleGemminiHier.fp8`; `SystoleAccCheckFreeCapConfig`
is the 16x16 check model with patches 0011 to 0019 and 0021 to 0023.

**Changes the ISA:** no. Values: none. Cycle behaviour: none (the same FIFOs; only which cycles write a free slot).

## Evidence (`proofs/`)

Both check programs on `SystoleAccCheckFreeCapConfig` against the stock words (`chain/verify_0023.sh`, log
`chain/patch0023.log`), 2026-10-22:

    VERIFY 0023 scale_check: IDENTICAL to stock (3116 words)
    VERIFY 0023 acc_accumulate_check: IDENTICAL to stock (1548 words)
    VERIFY 0023 PASSED

The macro is unchanged by the regeneration and its three timing models match the new boundary exactly
(`chain/wp9_chain.log`). A first version without `noPrefix` doubled three instance names, which renamed a
boundary bus; the chain's lib-pin gate stopped it before the probe.

## Numbers

Shell probe wp9 (2026-10-22; floorplan v4, fake macro, slow corner, placed, then counted after a timing-repair
pass against -470 ps), against wp8b (the same floorplan before this patch): endpoints short of 1 GHz typical
10722 to 7031. The reader response queue went from 4055 endpoints (worst -764 ps) to 1655 (-602 ps). The writer
request queue went the other way, 1892 (-701 ps) to 2048 (-1333 ps): with its load enable no longer gating, its
data path is what remains, and that path ran from the writer's merge decision down to the DMA (Direct Memory
Access) read pipes beside the SRAM (Static Random Access Memory) banks and back up (probe wp10 moves the read
pipes next to the writer).
