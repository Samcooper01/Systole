#!/bin/bash
# 2026-11-17: glue netlist of the ports chip (glue_synth6, patch 0033) -> fp6/ChipTop_glue.v. Copied from fp5/prep_netlist.sh; every fix fp1 needed, in one reproducible script:
#  1. netlist_prep.py: pad cells -> assigns, macro affinity, memory pins bound to FakeRAM names (no mask allowed: no
#     MEM_MASK_DROP), mem_0_0_ext -> mem_1_ext master;
#  2. HW_Scratchpad -> Scratchpad (the shell abstract's master name);
#  3. delete Yosys attribute lines (OpenROAD's reader rejects some);
#  4. a space before ';' after an escaped name in assigns (an escaped Verilog name ends at whitespace);
#  5. no leading backslash on macro master names.
set -e
G=/home/sam/Geetus2.0/Systole/flow/fullchip_top/glue_synth6; P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
python3 $G/netlist_prep.py $G/results/asap7/ChipTop/base/1_2_yosys.v $P/stage1.v $P/affinity.tsv | tee $P/netlist_prep.log
sed -E -e 's/^(\s*)\\?HW_Scratchpad /\1Scratchpad /' -e '/^\s*\(\*.*\*\)\s*$/d' -e 's/^(  assign [^;]*[^ ]);$/\1 ;/' \
  -e 's/^(\s+)\\(Rocket|FPU|DCache|Frontend|PTW|VectorBackend|VectorMemUnit|LoopConv|LoopMatmul|AlwaysOutTransposer|ReservationStation|DTLB_2|CLINT|TLDebugModuleInner|TLPLIC|DecoupledSerialPhy|Scratchpad|MeshInt128|cc_banks_0_ext|cc_dir_ext|mem_1_ext) /\1\2 /' \
  $P/stage1.v > $P/ChipTop_glue.v
rm $P/stage1.v
echo "macro instances by master:"; { grep -oE '^\s+(Rocket|FPU|DCache|Frontend|PTW|VectorBackend|VectorMemUnit|LoopConv|LoopMatmul|AlwaysOutTransposer|ReservationStation|DTLB_2|CLINT|TLDebugModuleInner|TLPLIC|DecoupledSerialPhy|Scratchpad|MeshInt128|cc_banks_0_ext|cc_dir_ext|mem_1_ext) ' $P/ChipTop_glue.v | sort | uniq -c; } || true
grep -cE '^\s*\(\*' $P/ChipTop_glue.v | sed 's/^/attribute lines left: /' || true
grep -c "RW0_" $P/ChipTop_glue.v | sed "s/^/RW0_ pins left: /" || true
