# 0022: the move-in path crosses the accumulator macro through register queues

## Why

Scratchpad shell placement probe wp5 of 2026-10-21 (fake AccumulatorSubsystem macro, slow corner,
register to register, placed): two combinational round trips through the macro boundary were left on
the move-in path.

- **Accumulator scaler output, -1601 ps (the worst path).** From the macro's `vsm_1` response row (an
  output on its left edge) through the shell's accumulator address and bank logic (an adder and
  comparators), into the macro's accumulator write input, through the macro's write-valid-to-ready arc,
  out as the accumulator write ready, and into `vsm_1`'s response ready: three boundary crossings and
  812 ps of logic in one cycle.
- **Reader response, about 2078 endpoints, -1084 to -1352 ps.** The DMA reader's beat packer computes
  its output valid from its byte counters (compare and subtract, 38 to 49 gates), which drives the
  macro's reader-response inputs, and the macro's ready comes back into the packer's counter updates:
  the handshake loop patch 0007 leaves alone.

## What it does

`Scratchpad.scala`: with `mvin_boundary_registered` (new `GemminiArrayConfig` field, default off) two
two-entry register queues (`Util.regQueue2`) sit on the move-in path, both in the shell:

- the reader's response (`reader_resp`), before it enters the move-in scalers inside the macro: the macro
  sees a registered valid and data, the beat packer sees a registered ready;
- the accumulator scaler's response (`mvin_scale_acc_out`, from `vsm_1`), before the accumulator write
  logic: `vsm_1`'s ready is a register, which cuts the round trip through the accumulator's write-ready arc.

Every use of either response reads the queue's dequeue side. A move-in takes one cycle longer at each
queue; one row per cycle as before. The macro is unchanged (the queues are in the shell).

`SystoleConfigs.scala`: on in `SystoleGemmini.fp8` and `SystoleGemminiHier.fp8`;
`SystoleAccCheckMvinConfig` is the 16x16 check model with patches 0011 to 0019, 0021 and 0022.

**Changes the ISA:** no. Values: none.

## Evidence (`proofs/`)

Both check programs on `SystoleAccCheckMvinConfig` against the stock words (`chain/verify_0022.sh`,
log `chain/patch0022.log`), 2026-10-22:

    VERIFY 0022 scale_check: IDENTICAL to stock (3116 words)
    VERIFY 0022 acc_accumulate_check: IDENTICAL to stock (1548 words)
    VERIFY 0022 PASSED

Both queues are in the generated RTL (`reader_resp_*`, `mvin_scale_acc_out_*` registers). The macro is
unchanged by the regeneration (`chain/wp6_chain.log`).

## Numbers

Shell probe wp6 (2026-10-22; fake macro, slow corner, register to register, placed; with the accumulator
write pins moved to the bottom of the macro's left edge): the worst path went from -1601 to -1246 ps and the
endpoints beyond the -900 ps gate from 2432 to 1624. The macro round trip through the accumulator's
write-ready arc is gone; the beat packer's worst is -1006 ps (into the reader-response queue, from -1352).
The new worst is the writer request queue's write enable fanning out over its ~2100 registers per entry
(7 logic gates, 48 buffers): a placement matter (probe wp7).
