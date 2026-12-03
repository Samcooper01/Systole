# 0016: the accumulator's read request behind a two-entry queue (registered ready)

## Why

The Scratchpad shell's placement probe of 2026-10-07 (patch 0015 applied, fake abstract of the
AccumulatorSubsystem macro with its pins grouped per edge) had 177 of its 300 worst paths on one
loop, 6.3 ns at the slow corner against a 900 ps clock:

    macro: read_resp_valid (clock to output 247 ps)
      -> shell: the response-accept glue (write_norm_q head decode, normalizer ready)
      -> macro: norm_unit_passthru_q_io_enq_valid (the shell's resp.ready in disguise)
      -> macro, combinational, 480 to 656 ps: q_count_next = count + enq - deq, then
         io.read.req.ready := q_will_be_empty && !(write.valid && write.bits.acc) && !hazard
      -> shell: dmawrite fire -> write_norm_q.io.enq.valid -> 600 queue flops' enables

The macro's `read_req_ready` output had combinational arcs from four inputs (the response accept,
the request valid n17, the request address n10[*], the write valid n149), measured in the routed
macro's timing model at 415 to 656 ps each. The shell closed a loop through the longest one, and
the pins the loop passes through sat 640 um apart on two different edges (the `n*` pattern of the
pin constraints had caught `norm_unit_passthru_q_io_enq_valid` and the read address). 5 ns of the
6.3 were shell wire around the macro; the arc and the pin split are what this patch and the v3 pin
plan remove.

## What it does

`AccumulatorMem.scala`: with `read_req_registered` (new parameter, default off) the read request
enters a two-entry `Queue` at the module boundary; every use of `io.read.req` in the module
(the SRAM issue, the response queue's side-band registers, the issue rule, the hazard checks, the
asserts) becomes the queue's head `read_req`. `io.read.req.ready` is the queue's not-full flag,
a register, with no arc from any input. Reads take one cycle longer; the issue rule, the response
queue accounting (patch 0013) and the write-side hazards are unchanged.

`GemminiConfigs.scala`: `acc_read_req_registered: Boolean = false`. `Scratchpad.scala` passes it to
every `AccumulatorMem`. `SystoleConfigs.scala`: on in `SystoleGemmini.fp8` and
`SystoleGemminiHier.fp8`; `SystoleAccCheckBoundaryConfig` is the 16x16 check model with patches
0011 to 0017.

**Changes the ISA:** no. Values: none (the queue carries the request unchanged).

## Evidence (`proofs/`)

Both check programs (scale_check, three scale paths, 3116 words; acc_accumulate_check, 1548
words) on `SystoleAccCheckBoundaryConfig` against the stock model's words: see `verify.log`.

## Numbers

Macro and shell numbers land here when built (the macro's pin plan v3 and this patch go into the
same rebuild; the shell's floorplan v3 and patch 0017 into the same probe).
