#!/bin/bash
# Partition v2 (patch 0010 + 0012, 2026-09-27): regenerate the flagship with patch 0012, refresh the
# Scratchpad's RTL files from its collateral, rerun the partition with the three queues that sat
# between the shell and the macro's scalers moved INTO the macro (norm_unit_passthru_q, vsm_in_q,
# vsm_in_q_1), split, and derive the macro and shell closures.
# GATE: refuses to run while the current shell build has not finished synthesis (it reads these files).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
G=/home/sam/chipyard-saturn/sims/verilator/generated-src/chipyard.harness.TestHarness.SystoleFP8SaturnHierConfig/gen-collateral
SPD=$S/rtl/soc/gemmini/scratchpad; ACC=$SPD/accumulator
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem; D=$S/flow/soc/gemmini/scratchpad/Scratchpad
FULL=$C/scratchpad_full_files.f        # the full (flat) Scratchpad file list the partition reads
SHELL_ODB=$D/results/asap7/Scratchpad/base/1_synth.odb
if pgrep -f 'yosys.*Scratchpa[d]' >/dev/null || { [ -f $D/run.log ] && [ ! -f $SHELL_ODB ] && pgrep -f "WORK_HOME=$D" >/dev/null; }; then echo "REFUSED: the shell is still synthesizing (it reads the partition files)"; exit 1; fi
echo "PARTITION V2 START $(date)"
# SKIP_REGEN=1 reuses the collateral already generated
[ "${SKIP_REGEN:-0}" = 1 ] || $C/gen_flagship.sh || exit 1
grep -q 'staged_float_scale\|scale_rec' $G/AccumulatorScale.sv || { echo "flagship collateral lacks the staged scaler"; exit 1; }
# full Scratchpad closure straight from the collateral; refresh every file, add new ones
(cd $S && RTL_DIR=$G python3 tools/gen_filelist.py Scratchpad > $C/spad_closure_collateral.f 2>/dev/null); echo "collateral closure: $(wc -l < $C/spad_closure_collateral.f) files"
[ -f $FULL ] || { for f in $SPD/*.sv $ACC/*.sv; do echo $f; done > $FULL; }
n=0; a=0
for f in $(cat $C/spad_closure_collateral.f); do b=$(basename $f)
  # the generated behavioural memories (top.mems.v defines mem_ext / mem_0_ext) are replaced by the
  # SRAM wrappers the partition script reads; taking them redefines those modules (2026-10-05)
  case $b in *.mems.v|mem_ext.sv|mem_0_ext.sv) continue;; esac
  dst=$(grep -m1 "/$b$" $FULL)
  if [ -n "$dst" ]; then if ! cmp -s $f $dst; then cp $f $dst; n=$((n+1)); fi
  else case $b in AccPipe*|Acc*|VectorScalarMultiplier*|mem_0*|TwoPortSyncMem*|MulAddRecFNPipe*|Pipeline*|Queue1_AccumulatorReadResp*|MulFullRawFN*|RoundRawFNToRecFN*|RecFNToRecFN*) d=$ACC;; *) d=$SPD;; esac
    cp $f $d/$b; echo "$d/$b" >> $FULL; echo "added $d/$b"; a=$((a+1)); fi
done
echo "$n refreshed, $a added; full list $(grep -c '' $FULL) files"
# RTL-level patch 0007 (BeatMerger shift precompute) lives in the generated BeatMerger.sv, which the refresh
# above overwrites with the collateral's unpatched copy whenever they differ; the shell then silently lost it
# (since 2026-09-26; found 2026-10-21 as a 49-gate, 2 ns beat-packer path). Re-apply and re-prove it every time.
BM=$S/rtl/soc/gemmini/dma/BeatMerger.sv
if ! grep -q 'bm0_br_next' $BM; then
  bash $S/rtl/patches/0007-beatmerger-precompute-shift/apply.sh || { echo "PARTITION FAILED: patch 0007 did not apply"; exit 1; }
  bash $S/rtl/patches/0007-beatmerger-precompute-shift/proofs/verify.sh 4 100000 > $C/verify_0007_partition.log 2>&1
  grep -q '^FAIL' $C/verify_0007_partition.log && { echo "PARTITION FAILED: patch 0007 proof failed"; exit 1; }
  echo "patch 0007 re-applied to BeatMerger.sv and re-proven"
fi
# partition script: read list from the full list, submod set with the three queues
{ for f in $(cat $FULL) /home/sam/eda/srams_systole/_wrappers/mem_ext.v /home/sam/eda/srams_systole/_wrappers/mem_0_ext_banked.v $P10/yosys/mem_ext_phys_bb.sv $P10/yosys/mem_0_bank_ext_phys_bb.sv; do echo "read_verilog -sv $f"; done
  sed -n '/^hierarchy -check -top Scratchpad/,$p' $P10/yosys/partition.ys; } > $P10/yosys/partition.ys.new
sed -i 's#^setattr -set submod "AccumulatorSubsystem" .*#setattr -set submod "AccumulatorSubsystem" Scratchpad/c:acc_mems_0 Scratchpad/c:acc_adders Scratchpad/c:acc_scale_unit Scratchpad/c:vsm Scratchpad/c:vsm_1 Scratchpad/c:norm_unit_passthru_q Scratchpad/c:vsm_in_q Scratchpad/c:vsm_in_q_1#' $P10/yosys/partition.ys.new
mv $P10/yosys/partition.ys.new $P10/yosys/partition.ys; grep -c '^read_verilog' $P10/yosys/partition.ys; grep '^setattr' $P10/yosys/partition.ys | cut -c1-200
# a failed partition must not be masked by the previous run's output
rm -f $P10/Scratchpad_partitioned.v
(source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/env.sh >/dev/null 2>&1; cd $P10/yosys && timeout 3600 yosys -q -l partition.log partition.ys > /dev/null 2>&1; echo "partition yosys rc=$?")
grep -E 'ERROR' $P10/yosys/partition.log | head -2 | cut -c1-200
[ -s $P10/Scratchpad_partitioned.v ] || { echo "PARTITION FAILED: no output"; exit 1; }
python3 $S/tools/split_partition.py $P10 || exit 1
# closures
T=$C/rtl_view_macro; rm -rf $T; mkdir -p $T; for f in $(grep -v plusarg_reader $FULL); do ln -sf $f $T/$(basename $f); done; rm -f $T/Scratchpad.sv; ln -sf $P10/Scratchpad_partitioned.v $T/Scratchpad_partitioned.v
(cd $S && RTL_DIR=$T python3 tools/gen_filelist.py AccumulatorSubsystem 2>/dev/null | while read f; do readlink -f $f; done > $C/accsub_files_v2.f); echo "macro closure: $(wc -l < $C/accsub_files_v2.f) files; staged pieces: $(grep -cE 'MulFullRawFN|RoundRawFNToRecFN' $C/accsub_files_v2.f)"
T2=$C/rtl_view_shell; rm -rf $T2; mkdir -p $T2; for f in $(grep -v plusarg_reader $FULL); do ln -sf $f $T2/$(basename $f); done; rm -f $T2/Scratchpad.sv; ln -sf $P10/Scratchpad_shell.v $T2/Scratchpad_shell.v
(cd $S && RTL_DIR=$T2 python3 tools/gen_filelist.py Scratchpad 2>/dev/null | while read f; do readlink -f $f; done > $C/shell_files_v2.f); echo "$S/rtl/sim/plusarg_reader.v" >> $C/shell_files_v2.f
echo "shell closure: $(wc -l < $C/shell_files_v2.f) files; queues left in shell: $(grep -cE 'Queue2_NormalizedInput|Queue2_VectorScalarMultiplierReq' $C/shell_files_v2.f)"
for q in norm_unit_passthru_q vsm_in_q vsm_in_q_1; do echo "$q: shell=$(grep -cE "^\s+\S+\s+$q\s*\(" $P10/Scratchpad_shell.v) macro=$(grep -cE "^\s+\S+\s+$q\s*\(" $P10/AccumulatorSubsystem.v)"; done
echo "PARTITION V2 END $(date)"
