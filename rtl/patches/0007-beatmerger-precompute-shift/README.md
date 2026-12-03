# Patch 0007: precompute BeatMerger's buffer shift amounts one cycle early

**File:** `soc/gemmini/dma/BeatMerger.sv` (used only by StreamReader, and only inside Gemmini's DMA).

## Why

BeatMerger merges 16-byte DMA (Direct Memory Access) beats into a 2048-bit row buffer. Every
accepted beat is barrel-shifted into place by amounts computed the same cycle from three registers
(`req_bits_shift`, `bytesRead`, `req_bits_bytes_to_read`). At 900 ps all 1144 failing endpoints
(893.4 MHz typical) were buffer bits, fed by that shift arithmetic.

## What it does (`apply.py`)

When no request is accepted this cycle, the right shift, left shift and buffer-write condition
depend only on those three registers. A register pair (`bm_rshift_r`, `bm_lshift_r`) holds that
arithmetic applied to the registers' NEXT values, loaded every clock edge, so it always equals the
arithmetic on their CURRENT values. The same-cycle-request case (right shift = `io_req_bits_shift`,
left shift = 0) is unchanged. Cycle behaviour is identical.

The next values depend on whether a request is accepted this cycle (which comes from `bytesSent`),
so the arithmetic is computed for BOTH accept outcomes in parallel and the accept signal selects
between two finished results, keeping it off the buffer's critical path.

## Evidence (`proofs/verify.sh`)

- **Formal (Yosys temporal induction):** `bm_rshift_r`/`bm_lshift_r` equal the original expressions
  on the current registers, at every step after the first clock edge; a broken next-value fails it.
- **Co-simulation:** original vs patched on the same clock, random legal requests / beats /
  backpressure, every output every cycle; a mutant using the stale (previous-cycle) values fails.

Synthesis probe (slow corner): buffer worst slack -989 -> -579 ps; the limiter moves off the
buffer onto the `bytesRead`/`bytesSent` counter control path (a handshake-gated loop this patch
does not touch). Routed result pending.
