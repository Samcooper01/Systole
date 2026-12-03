# 0021: each scratchpad bank's write registered before the SRAM

## Why

Scratchpad shell placement probes wp3 and wp4 of 2026-10-21 (fake AccumulatorSubsystem macro, slow
corner, register to register, placed): 720 to 1527 endpoints beyond the -900 ps gate ended at the
scratchpad SRAMs' write pins, worst -1994 to -2061 ps. Each path had only 5 or 6 logic gates (140 to 200
ps) and 29 to 45 buffers (1.4 to 2.3 ns). Each bank's write data is a 1024-bit, 3-way select (execute
write, move-in write, zero write) whose select is decoded from the move-in and zero queue heads, and the
SRAM write pins of the four banks run along two 300 um gaps 365 um apart. The select fan-out crossed the
SRAM row in the same cycle as the write. Patch 0020 (the queue's head in a plain register) did not help:
the per-bank select stayed.

## What it does

`Scratchpad.scala`: with `spad_write_registered` (new `GemminiArrayConfig` field, default off) each bank's
arbitrated write (the same execute / move-in / zero arbitration, unchanged: valid, address, data, mask)
goes through plain registers loaded every cycle, with no enable, and reaches the SRAM one cycle later. The
select-and-mux cells can now sit next to their source and each bit makes one short hop to its bank's
register, which sits by the SRAM pins; the write valid never fans out over the data.

Reads stay exact. A bank refuses reads in the cycle its write is decided as well as in the cycle the
registered write lands (before: only the cycle the write fired, single-ported banks), for the execute
controller's reads and the DMA writer's reads alike. So a read issued in the same cycle as a write to the
same row still returns the new value, one cycle later at most, and the move-in "finished" report (sent in
the decide cycle) can never let a dependent read see the old row: that read is refused in the land cycle.

`SystoleConfigs.scala`: on in `SystoleGemmini.fp8` and `SystoleGemminiHier.fp8`, with patch 0020 turned off;
`SystoleAccCheckWriteRegConfig` is the 16x16 check model with patches 0011 to 0019 and 0021.

**Changes the ISA:** no. Values: none. Cost: a scratchpad write lands one cycle later, and an isolated
write blocks its bank's reads for two cycles instead of one.

## Evidence (`proofs/`)

Both check programs on `SystoleAccCheckWriteRegConfig` against the stock words (`chain/verify_0021.sh`,
log `chain/patch0021.log`), 2026-10-21:

    VERIFY 0021 scale_check: IDENTICAL to stock (3116 words)
    VERIFY 0021 acc_accumulate_check: IDENTICAL to stock (1548 words)
    VERIFY 0021 PASSED

The registers are in the generated RTL (`bank_ios_N_write_{valid,addr,data,mask}_REG`, 1024-bit data per
bank in the flagship). The macro is unchanged by the regeneration (`chain/wp5_chain.log`). `proofs/pre/`
holds the Chisel sources before; `proofs/pre_partition/` the partition outputs before.

## Numbers

Shell probe wp5 (2026-10-21; fake macro, slow corner, register to register, placed; with patch 0007
re-applied to the shell's BeatMerger and the zero-writer fences split): no endpoint at an SRAM pin is
beyond the -900 ps gate any more (wp4: 720, worst -2061 ps). The worst path overall went from -3216 to
-1601 ps (a macro round trip on the accumulator write path, patch 0022's target); die congestion hot
bins 58 to 26.
