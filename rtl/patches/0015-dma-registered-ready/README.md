# Patch 0015: the DMA engines signal ready from their idle state only

## Why

The Scratchpad shell, probed on a fake abstract of the closed macro with its pins grouped per
interface (2026-10-06), stopped at the placement timing gate with every one of its 700 worst paths
ending at the DMA (Direct Memory Access) writer's 2048-bit data register: -8.4 ns at the slow corner
from the writer's own byte counter, -6.3 ns from the macro's read-out "from DMA" flag. The register
loads on the request handshake, and the handshake's ready is a same-cycle "early ready" that the
writer (and the reader) assert from the byte counters when the last beat completes: a subtract and a
compare, 2.3 ns of logic, in front of a load enable that fans out to 2048 flops spread between the
SRAM channels and the accumulator read-out (7 ns of buffering on that placement).

## What

`GemminiArrayConfig.dma_registered_ready` (default false). When set, `StreamReaderCore` and
`StreamWriter` keep `io.req.ready := state === s_idle` only: the early-ready assignments are
compiled out, so the request handshake depends on a state register, not on the counters. Cost: one
idle cycle between consecutive DMA requests. The values and the ISA do not change.

Set in `SystoleGemmini.fp8` and `SystoleGemminiHier.fp8`. The writer is in the shell, not the
macro, so the macro built with patches 0011 to 0014 and grouped pins is unaffected.

## Verification (`proofs/`)

`SystoleAccCheckWriterConfig` (patches 0011 to 0015) against the stock model on `scale_check` and
`acc_accumulate_check`, both of which carry every word through the DMA reader and writer. Run by
`flow/soc/gemmini/scratchpad/chain/overnight_writer.sh` on the night of 2026-10-06; results in
`overnight_writer.log` and the `.words` files here.

## Numbers

| build | typical MHz | slow MHz | violations | notes |
|---|---|---|---|---|
| Scratchpad shell, fake-abstract probe, patches 0011 to 0014 | (placement: worst reg-to-reg -8444 ps slow) | | | stopped at the placement gate |
| Scratchpad shell, this patch | | | | pending |
