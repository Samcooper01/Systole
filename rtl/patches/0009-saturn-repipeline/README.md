# Patch 0009: Saturn re-pipelined for the 1 GHz core clock

**Effect (probes on the regenerated files, register-to-register on the routed netlist):**
VectorMemUnit 810.0 -> **1018.5 MHz** typical (592.0 -> 740.4 slow) at 65% density, 0 routed
violations, canonical build `flow/soc/core/vector/VectorMemUnit` (2026-09-23);
VectorBackend 613.0 -> **757.3 MHz** typical (450.2 -> 553.3 slow), 0 routed violations, canonical build
`flow/soc/core/vector/VectorBackend` at 40% density: better by a quarter, not closed. See "Numbers" at the end.

**Files (all generated; `original/` holds the pre-patch versions):** `soc/core/vector/`:
`ExecutionUnitfp_int.sv`, `VectorBackend.sv`, `ExecuteSequencer.sv`, `PipeScheduler.sv`,
`PipeScheduler_1.sv`, `ElementwiseMultiplyPipe.sv`, `FPDivSqrt.sv`, `MaskUnit.sv`, `RegisterFile.sv`,
`RegisterFileBank.sv`, `RegisterAccess.sv`, `VectorMemUnit.sv`, `AddrGen.sv`, `LoadSegmenter.sv`,
`StoreSegmenter.sv`.
The two hardened blocks build from `sv2v_VectorBackend.v` / `sv2v_VectorMemUnit.v`, regenerated from
these closures.

## Why

After patch 0008 the two Saturn blocks were the last measured blocks under 1 GHz, and the earlier
diagnosis had filed both under "needs a slower clock domain". Grouping every failing
register-to-register endpoint by the unit it ends in (slow corner, 900 ps target; the 1 GHz-typical
line sits near -470 ps of slack) said something more specific:

- **VectorBackend** (13408 endpoints below -300 ps): the five worst groups all START at the same
  register, `vxufp_int.pipe_valids_0`, the stage-0 valid of the execution unit. It was ANDed into the
  operand gating of every functional unit (`Mux(pipe_valids && fu_sel, bits, 0)`), so one flop with a
  fanout of every operand bit of every unit sat at the head of every datapath. Behind that: the
  register-file write at -1321 ps (8746 endpoints: units that write in their first stage, the
  write-select mux and the register-file write in one cycle), the FP divider's first step at -1219,
  the 64x64 integer multiplier at -1213 (the whole multiply in one stage, as in the FPU), the
  reduction accumulator at -1175, the FP compare at -949.
- **VectorMemUnit** (1988 endpoints below -100 ps): the load address generator's one-cycle loop,
  `liq_las_ptr` -> queue-entry select mux -> the first-beat multiplies (`vstart * stride`,
  `vl * (nf + 1)`) -> element-count min and address adds -> `done` -> `liq_las_ptr`, at -790 ps, with
  the store side, the in-flight-queue tails and the store request queue on the same structure.

## What it does (Chisel, `chisel/saturn.patch`, nine files)

1. **Write-back stage (`exu/ExecutionUnit.scala`).** Every pipelined unit's write is registered,
   together with the selection made at the unit's own write stage (`wb_valid`, `wb_fu_sel`, acc,
   tail, vat), and the register-file write, the accumulator write and the completion signal are
   driven from those registers. The units are untouched and see exactly the stages they always saw
   (a first version that advanced the micro-op one more stage broke the mixed-depth units'
   assumptions; `IntegerPipe` asserts that a non-saturating op never reaches its stage 1). The stage
   carries its own hazard entry (`pipe_hazards(fuMaxDepth)`, naming the element group of the
   registered write), and `ExecuteSequencer` reserves the register-file port one cycle later
   (`pipe_depth + 1`). Cost: one cycle of latency on every pipelined vector op.
2. **No operand gating.** `fu.io.pipe(i).bits := pipe_bits(i)`: the stage's micro-op is presented
   to every unit as it is and only `valid` selects the unit. The gating mux
   (`Mux(pipe_valids && fu_sel(j), bits, 0)`) put a one-bit register with a fanout of every operand
   bit of every unit at the head of every datapath, about 400 ps of buffering at the slow corner. An
   intermediate version gated on `fu_sel(j)` alone and measured 641.7 MHz (batch 2). Every unit
   qualifies its state on `valid`; the one that did not was `MaskUnit`'s stall
   (`io.stall := scalar_wb_busy || io.pipe(0).bits.tail`), which the zeroing had kept low while the
   unit was idle and which now reads `io.pipe(0).valid && io.pipe(0).bits.tail`. Without that fix a
   second mask op (`vfirst` after `vcpop`) never issued; a 12-line program and the stock simulator
   as control found it, and the integer regression now includes the mask, permute, slide, compress
   and reduction ops.
3. **Split integer multiplier (`exu/int/ElementwiseMultiplyPipe.scala`).** The 65x65 signed multiply
   (operands are 65 bits: sign-extended when signed, zero-extended when not) becomes partial-product
   rows reduced to carry-save form with no carry propagation, registered, then one carry-propagate
   add, using the same compressor tree as patch 0008. The 130-bit product is formed modulo 2^130 from
   both operands sign-extended to 130 bits: rows `b(i) ? a_ext << i`, plus, when `b` is negative, the
   two's-complement pair `(~(a_ext << 65), 1)` standing in for the sign rows. Exact. The product is
   ready one stage later, and `depth - 3` pipe registers follow instead of `depth - 2`
   (`imaPipeDepth` is 4). A first version used 64-bit operands and broke `vmulhu` at SEW 64; the
   integer regression caught it.
4. **Divider inputs registered (`exu/fp/FPDiv.scala`).** hardfloat's iterative divider takes its
   first step in the cycle `inValid` is high, so the recode, the operand swap and that step were one
   path; the operands and `inValid` are now registered one more cycle (the unit is busy from issue,
   so the op is stable). One more cycle per divide or square root.
5. **Address generator from registered queue entries (`mem/Mem.scala`).** The load and store address
   generators run one cycle behind the queue pointers, from registered copies of the selected entry
   (`RegNext(liq(liq_las_ptr))`); the valid is masked the cycle after `done`, so the generator cannot
   restart the instruction it just finished while the pointer advances (one idle cycle per vector
   memory instruction). The ordering blocks it sees are one cycle stale, which is conservative: an
   older store can only stop blocking, never start.
6. **Segmenters from registered queue entries (`mem/Mem.scala`).** The load and store segmenters
   get the same treatment as the address generators (5); the last VectorMemUnit wall at 995.6 MHz
   was the load segmenter's pop-count arithmetic fed straight from the queue pointer into the load
   compactor's count. One idle cycle per instruction on the data side.
7. **Late writes through the buffer register (`backend/RegisterFile.scala`).** A load or iterative
   write into a register-file bank always passes through the existing hiccup-buffer register and
   lands one cycle later; it used to be written straight from the load sequencer's combinational
   path whenever no pipelined write was pending. The read ports already stall on the element group
   the buffer holds, so ordering is unchanged. After the write-back stage this load-write path was
   the top wall (-1207 ps, 8720 endpoints).
8. **FP divide unit results and operands registered (`exu/fp/FPDiv.scala`).** The class and
   reciprocal-estimate (`vfclass`, `vfrec7`, `vfrsqrt7`) results are registered and written one cycle
   later (they went from the operand register through the estimate tables into the register-file
   write buffer and the reduction accumulator, the top wall after 7), and the divider's operands get
   two register stages (recode, then swap) before the first iteration. `MaskUnit`'s stall is
   qualified on `valid` (see 2).
9. **Integer divider request registered (`exu/int/IntegerDivide.scala`).** The sign-extension muxes
   on the issued operands fed the divider's first cycle; the request is now registered one cycle
   after issue (the unit stalls further issue until the op finishes, so the divider is idle when it
   arrives).
10. **First-beat constants precomputed at enqueue (`mem/AddrGen.scala`, `AddrGenPre`).**
   `fast_segmented`, the first element index (`vstart * (nf + 1)`), the start address
   (`base + vstart * stride + segstart << size`) and the element limit (`vl * (nf + 1)`) are computed
   once when the instruction enters the queue and held in the entry; the per-beat loop reads them.
   The expressions are the ones the generator used to evaluate every beat.
11. **Iterative units capture their micro-op while idle (`exu/FunctionalUnit.scala`,
   `exu/int/IntegerDivide.scala`, `exu/fp/FPDiv.scala`).** `IterativeFunctionalUnit` loads its
   operation register whenever it is idle instead of on the issue valid, so the issue decision no
   longer gates the 64-bit operand captures; the integer divider stalls issue while busy and takes
   its request over two register stages (issued operands first, the sign-extension muxes second).
   `FPComp` (compare, min / max, sign injection, classify) runs in three stages with the recodes
   registered in the first.
12. **Sequencer decodes registered at dispatch (`backend/ExecuteSequencer.scala`).** `compress`,
   the unsigned and signed scalar operands and the three `rgather` forms are decoded once when the
   instruction is dispatched and held in registers; they select the register-file element groups,
   so the decode sat at the head of the read path.
13. **Dedicated register-file read ports for the execute sequencer (`backend/RegisterAccess.scala`).**
   The execute sequencer's three data reads and its mask read get their own bank ports; the permute
   sequencer, the frontend's index and mask reads, the store-data read and the load mask read share
   three more data ports and one mask port. The banks used to arbitrate each execute read against
   one of those requesters, whose request is decoded late in the cycle, so the execute sequencer's
   grant (and its whole operand read into the unit's stage-0 register) waited for it. Three more
   32:1 read muxes per bank; no protocol change.
14. **Element-group ids registered (`backend/ExecuteSequencer.scala`, `backend/GatherUnit.scala`,
   `common/Compactor.scala`).** The element groups of the four operand reads and of the destination
   write are pure functions of the sequencer state, so they are computed for the next element group
   when the state advances (at dispatch and at each issue, from `next_eidx`) and held in registers,
   instead of being derived from the element index every cycle (shift by the element width, add,
   one-hot decode, hazard AND / OR-reduce: 765 ps at the slow corner before the issue decision even
   started). The vector-indexed gather's element group is computed once in the gather unit and
   carried through the index buffer next to the index (`GatherIndex`; `SpecialMicroOp.gather_vreg`
   names the data register). Simulation-only assertions check every registered id against the
   per-cycle derivation. The slide buffer (`Compactor`) computes its ready signals and its next
   count for each combination of push and pop first and lets the late pop valid and the fires pick
   the result, instead of feeding them into the adders.

**Changes the ISA:** no. Every vector instruction completes one to two cycles later than before.

## Evidence (`proofs/`)

All on the Verilator model of `SystoleFPUCheckConfig` (Rocket + Saturn, the flagship's parameters),
run by invoking the simulator directly (`run_checks.sh`; `make run-binary` silently re-elaborates
and rebuilds the model when a Chisel source changed, which corrupted two earlier test rounds):

- riscv-tests rv64uf and rv64ud: 23 of 23.
- `vfma_check.c` (vector FMA through the shared FPU, FP64 / FP32 / FP16, dependent chains with and
  without interleaved scalar FMAs): 4640 checks, 0 errors.
- `vint_check.c` (vmul / vmulh / vmulhu / vmacc at SEW 8..64, vwmul, add / sub / min / max, shifts,
  bitwise, vmseq + vmerge, vredsum, a 12-deep multiply-accumulate chain, then vrgather, vslideup,
  vslidedown, vcompress, vcpop, vfirst, vmsbf, vwadd): 10776 checks, 0 errors. The first 8454-check
  version on the stock simulator: 8454 / 0, so the reference is right. Two sections were dropped
  because the STOCK design fails them identically (an exit at `vredmax`, an illegal-instruction trap
  on `vnsra.wi`): this Saturn configuration does not support those forms.
- `vmem_check.c` (unit-stride, strided positive and negative, indexed gather and scatter, masked
  loads and stores, 2- and 3-field segments, short vectors, accesses across a page boundary,
  scalar-store-then-vector-load and vector-store-then-scalar-load back to back): 5488 checks,
  0 errors.
- `vdiv_check.c` (vdiv / vdivu / vrem / vremu at SEW 64 and 32 including divide by zero and
  INT_MIN / -1, vfdiv, vfsqrt, vfclass against scalar `fdiv.d` / `fsqrt.d` / `fclass.d`, and a
  checksum over vfrec7 / vfrsqrt7 outputs that must equal the stock design's): 768 checks, 0 errors,
  checksums identical on both designs.
- `vcpop_mini.c`: the 12-line program that exposed the mask-unit stall.
- `vperm_check.c` (vrgather.vv at SEW 8 LMUL 4, SEW 32 LMUL 2 and SEW 64, vrgather.vx and
  vrgatherei16.vv with in-range and out-of-range indices, vslideup / vslidedown by 0, 1, 3, 7 and 33
  at two widths, vslide1up / vslide1down, mask registers spanning two element groups through vmseq /
  vmsne / vmand / vmerge, and vwredsum): 11380 checks, 0 errors; the same on the batch-18 simulator
  before the element-group registers went in, so the reference is right.
- `vsat_check.c` (the integer pipe: vsadd / vssub / vsaddu / vssubu, vaadd / vasub / vaaddu under all
  four rounding modes, vadc / vmadc / vsbc / vmsbc, compares into mask registers, vmin / vmax /
  vmaxu, vmerge, vsext / vzext, vwsub / vwadd.wv / vwaddu, vredmin / vredmaxu / vredsum): 7916
  checks, 0 errors. The widening sections are inline assembly: GCC 13.2 dropped the vector
  configuration change between a load and a widening intrinsic, so the compiled vsext.vf2 ran at
  the load's element width (identical failure on the batch-18 model, so the design was never
  wrong).

## Numbers

| build | typical MHz | slow MHz | violations | notes |
|---|---|---|---|---|
| VectorMemUnit before (canonical, 2026-09-21) | 810.0 | 592.0 | 0 | 55% density, post-route repair off |
| VectorMemUnit, repair on, no RTL change | 812.0 | 591.2 | 0 | `repair_retry/VectorMemUnit_repair` |
| VectorMemUnit + 5 (address generators), 6, at 45 / 55 / 65 / 70% | 987.8 / 988.4 / 995.6 / 987.6 | 721.4 / 724.2 / 727.6 / 722.1 | 0 | `repair_retry/VectorMemUnit_batch3*` |
| VectorMemUnit + 5 (generators AND segmenters), 6, at 65% | **1018.5** | 740.4 | 0 | probe `repair_retry/VectorMemUnit_batch5_u65`, then the canonical build, identical |
| VectorMemUnit canonical rebuilt with the batch-19 RTL (compactor restructure, 14) | **1087.2** | 794.5 | 0 | `flow/soc/core/vector/VectorMemUnit`, 23 min: the load segmenter's pop count into the compactor's counter was its last wall; the 1018.5 build is in `flow/_superseded/VectorMemUnit_0923_batch5_1018` |
| VectorBackend before (canonical, 2026-09-21) | 613.0 | 450.2 | 0 | 45% density |
| VectorBackend + 1, 3, 4 and gating on `fu_sel` only | 641.7 | 474.6 | 0 | `repair_retry/VectorBackend_batch2`, 141 min |
| VectorBackend + 1, 2, 3, 4, 7 | **727.2** | 526.5 | 0 | `repair_retry/VectorBackend_batch6`, 106 min |
| VectorBackend + 1, 2, 3, 4, 7, 8, 9 at 45% | (global routing overflowed, GRT-0116) | | | `repair_retry/VectorBackend_batch8` |
| VectorBackend + 1, 2, 3, 4, 7, 8, 9 at 40% (canonical) | **757.3** | 553.3 | 0 | `flow/soc/core/vector/VectorBackend`, 92 min |
| VectorBackend + estimate results captured over two cycles (multicycle exception) | **945.9** | 699.3 | 0 | `repair_retry/VectorBackend_batch9`, 103 min |
| + FP compare in three stages, stage registers capturing unconditionally | 890.0 | 653.2 | 0 | `repair_retry/VectorBackend_batch10`, 98 min: worse, see the wall analysis |
| + iterative units capture their micro-op while idle, divider request in two stages | 925.4 | 685.9 | 0 | `repair_retry/VectorBackend_batch11`, 98 min |
| + integer pipe issue captures unconditional (batch 12: placement crash) + multiplier in three stages | 864.3 | 629.0 | 0 | `repair_retry/VectorBackend_batch13`, 92 min: the three-stage multiplier put the final adder in the post-processing stage (-690 ps), the new top wall |
| + sequencer static decodes registered at dispatch | 868.7 | 628.4 | 0 | `repair_retry/VectorBackend_batch14`, 94 min (same top wall) |
| + conditional stage captures restored, multiplier adder registered with post-processing in its last stage | 932.6 | 683.5 | 0 | `repair_retry/VectorBackend_batch16`, 97 min |
| the same RTL at 42% density | 969.1 | 713.7 | 0 | `repair_retry/VectorBackend_batch16_u42`, 101 min: the smaller die is 37 MHz faster (an earlier note read the columns in the wrong order) |
| + iterative units capture on idle only (17) + dedicated register-file read ports for the execute sequencer (18) | (OpenROAD segmentation fault in global routing's congestion iterations, `getPinGridPositions`) | | | `repair_retry/VectorBackend_batch18`, 39 min; 45% utilization after CTS |
| + element-group ids registered, gather buffer element group, compactor restructure (19), at 40% | **1011.8** | 733.8 | 0 | `repair_retry/VectorBackend_batch19`, 115 min: the block clears 1 GHz typical |
| VectorBackend canonical (batches 1-19, flagship-regenerated netlist, 40%, `vb_multicycle.sdc`) | **1011.8** | 733.8 | 0 | `flow/soc/core/vector/VectorBackend`, 118 min: identical to the probe; the 757.3 MHz batch-8 build is in `flow/_superseded/VectorBackend_0923_batch8_757` |
| + integer pipe as a uniform two-stage unit (batch 20, verified 8 of 8, NOT adopted) | 1006.7 | 736.0 | 0 | `repair_retry/VectorBackend_batch20`, 129 min: the integer pipe's stage-0 datapath was the top wall after 19, but moving it gained nothing (the next walls sit at the same slack) for one more cycle on every integer op |

## Regenerating

Apply `chisel/saturn.patch` in `generators/saturn` of the Chipyard checkout (on top of patch 0008's
edits), `make CONFIG=SystoleFP8SaturnHierConfig verilog`, copy the nine files above from
`gen-collateral/`, and regenerate the two `sv2v_*.v` closures with `tools/gen_filelist.py` and
`sv2v -DSYNTHESIS`.
