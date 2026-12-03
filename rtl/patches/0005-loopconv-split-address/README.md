# Patch 0005: split LoopConv's longest address sums across the command pipeline (needs 0002)

**Files:** `soc/gemmini/loop/{LoopConvExecute,LoopConvLdWeight,LoopConvSt,Pipeline_5,Pipeline_6,Pipeline_7}.sv`.
**Fields split:** Execute `b_addr`, `a_addr`; LdWeight `spad_addr`, `dram_addr`; St `dram_addr`, `pool_dram_addr`.

## Why

With half rate (0002) LoopConv reached 942.4 MHz typical: 6% short. The limiting paths were these
address fields, each `sel ? (t1 + t2 + ...) : (u1 + u2 + ...)` with chains of 16-bit multiplies as
terms, all computed in front of stage 0 of the sub-unit's two-stage `command_p`, while the stage
0 -> stage 1 path was empty (and, at half rate, also has two clocks).

## What it does (`split_address.py`)

Stage 0 captures every term of the sum (products, counters, named values and the select), each at
exactly the width Verilog evaluates it at in the original expression (a small parser implements
the IEEE 1364 width rules). The mux and the additions run between stage 0 and stage 1. Stage 1
holds what it held before, loaded on the same cycles: no cycle behaviour changes. Identical terms
are captured once. Cost: 1,591 extra flip-flops across three sub-units.

## Evidence

- `proofs/comb_equiv.py` + Yosys SAT: for every split field, recombined == original for ALL inputs
  (6/6 proven); a deliberately narrowed term fails the proof (the proof can fail).
- The co-simulation of 0002 (`../0002-loopconv-half-rate/proofs/verify.sh`) against the original,
  full-rate LoopConv covers the in-tree result of 0002 + 0005 + 0006.

Synthesis level (slow corner, equivalent 2-cycle period): Execute b_addr 1511 -> under 1240 ps,
LdWeight spad_addr 1502 -> 1237, St dram_addr 1394 -> 1284.
