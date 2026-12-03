#!/bin/bash
# Patch-0011 chain: macro build (ORFS make resumes at the first missing stage: after the 2026-09-27
# out-of-memory kill that is detailed route, from 5_1_grt.odb), export, park the 2026-09-26 shell
# results, regenerate the shell floorplan from the new abstract, gated shell build.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem; D=$S/flow/soc/gemmini/scratchpad/Scratchpad
echo "CHAIN 0011 START $(date)"
$C/accsub_build.sh > $C/accsub_build_0011.log 2>&1; cat $C/accsub_build_0011.log
grep -q 'FAILED' $C/accsub_build_0011.log && { echo "macro rebuild failed"; exit 1; }
B=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext
echo "EXPORT START $(date)"; $S/tools/export_macro.sh $A $B 2>&1 | tail -2; echo "EXPORT END $(date)"
[ -f $A/results/asap7/AccumulatorSubsystem/base/AccumulatorSubsystem_coarse.lef ] || { echo "export produced no coarse abstract"; exit 1; }
OLD2=$S/flow/_superseded/Scratchpad_0926_shell_acc496; mkdir -p $OLD2; for x in results logs reports objects run.log; do [ -e $D/$x ] && mv $D/$x $OLD2/; done
/usr/bin/python3 $S/tools/gen_shell_floorplan.py /home/sam/eda/srams_systole/mem_ext/mem_ext.lef $A/results/asap7/AccumulatorSubsystem/base/AccumulatorSubsystem_coarse.lef $D 0.40
: > $D/run.log; $C/shell_build.sh > $C/shell_build_0011.log 2>&1; cat $C/shell_build_0011.log
echo "CHAIN 0011 END $(date)"
