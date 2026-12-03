# Patch 0030: the top's memories are written only in whole words (read-modify-write)

Sam, 2026-11-15 evening: the memory macros on the full-chip top (FakeRAM (fake random-access memory) macros) have no
write mask; serve the two masked memories with read-modify-write in the glue rather than new masked macros.
Configuration `SystoleFP8SaturnMesh1L0TwoClockConfig` (fragments `WithSystoleDirectoryRMW` and
`testchipip.soc.WithScratchpadFullWordWrites`). Chisel in `rtl/patches/chisel/inclusive-cache.diff` and
`rtl/patches/chisel/testchipip.diff`; both flags default off, so every other configuration elaborates as before.

## L2 (level 2 cache) directory: `cc_dir_ext`, 1024 sets x 8 ways x 17 bits

Before: every directory update wrote one 17-bit way through an 8-bit way mask (`RW0_wmask`).
After (`Directory`, flag `dirRMW`): a pending write (held in the directory's one-entry write queue) reads its own set
in a cycle with no tag lookup, keeps the 136-bit row in a register, and writes the whole row with its one way replaced
in a later cycle with no tag lookup; only then does it leave the queue. Tag lookups (`io.read`, valid-only) keep
priority as before. Exact because:
- after the reset wipe only this queue writes the memory, so the held row cannot go stale between the read and the
  write;
- the write stays in the queue until it commits, so the existing bypass (a lookup that sees a pending write) covers
  it exactly as before;
- the reset wipe writes whole rows of zeros, unchanged.
The single memory port is kept (the write is enabled only when the memory read enable is low, the form the memory
compiler maps to one read/write port). Cost: a directory update needs two idle cycles instead of one.
Generated: `cc_dir_ext(RW0_addr[9:0], RW0_clk, RW0_wdata[135:0], RW0_rdata[135:0], RW0_en, RW0_wmode)`, no mask.

## On-chip scratchpad RAM: was `mem_1_ext`, now `mem_0_0_ext`, 8192 x 64 (the 64 KiB at 0x08000000)

Before: the testchipip `ScratchpadBank` TLRAM wrote byte lanes through an 8-bit byte mask.
After (`BankedScratchpadParams.fullWordWrites`): the TLRAM is built with rocket-chip's own ECC (error-correcting code)
granule set to the whole 8-byte beat and the identity code (no check bits). The TLRAM's existing granule logic then
turns any write smaller than 8 bytes into its built-in read-modify-write (read the old beat, merge the new bytes, write
the full beat), and the memory has a single 64-bit lane. firtool folds the one-lane mask into the write mode:
`RW0_wmode = (d_wb ? |d_mask : |a_mask) & wen`. A write whose mask is all zero becomes a harmless read. Generated:
`mem_0_0_ext(RW0_addr[12:0], RW0_clk, RW0_wdata[63:0], RW0_rdata[63:0], RW0_en, RW0_wmode)`, no mask.
NOTE for the physical side: the memory's module name changed from `mem_1_ext` to `mem_0_0_ext` (same shape:
8192 x 64, single port, so the existing FakeRAM `mem_1_ext` macro serves it under the new name).

In this system the scratchpad RAM sits behind the L2 and its cork, which issue only Get and full-beat PutFullData, so
the read-modify-write path is not normally exercised; the change makes the no-mask property structural rather than
dependent on that traffic.

## Evidence

See the configuration's verification in rtl/fullchip/SystoleFP8SaturnMesh1L0TwoClockConfig/VERIFY.md (full-chip
simulation: Rocket program, Gemmini matrix multiply, and tests/fullchip_memtest.c with byte, halfword, word and
doubleword stores into the scratchpad RAM plus 64 conflicting lines per L2 set forcing multi-way directory writes,
evictions and refills).
