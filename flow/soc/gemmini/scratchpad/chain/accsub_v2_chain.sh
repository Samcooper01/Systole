#!/bin/bash
# Patch 0012 + partition v2 chain: park the patch-0011 macro build, install the v2 closures, build the
# macro (SKIP_INCREMENTAL_REPAIR now set), export it, park the previous shell results, regenerate the
# shell floorplan from the new abstract, gated shell build. Run only after partition_v2.sh printed
# "PARTITION V2 END" and after run_when_memory.sh's gate (this script is what it should run next).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem; D=$S/flow/soc/gemmini/scratchpad/Scratchpad
[ -s $C/accsub_files_v2.f ] && [ -s $C/shell_files_v2.f ] || { echo "v2 closures missing (run partition_v2.sh first)"; exit 1; }
echo "CHAIN V2 START $(date)"
OLD=$S/flow/_superseded/AccumulatorSubsystem_${PARK_TAG:-$(date +%m%d_%H%M)_prev}; mkdir -p $OLD; for x in results logs reports objects run.log summary.log; do [ -e $A/$x ] && mv $A/$x $OLD/; done; cp $A/config.mk $OLD/config.mk.at_v2
cp $C/accsub_files_v2.f $A/files.f
grep -q 'partition v2' $A/config.mk || cat >> $A/config.mk <<'EOC'
# partition v2 build chain (patches 0011+): the previous build is parked in flow/_superseded/AccumulatorSubsystem_<tag>.
EOC
: > $A/run.log; $C/accsub_build.sh > $C/accsub_build_v2.log 2>&1; cat $C/accsub_build_v2.log
grep -q 'FAILED' $C/accsub_build_v2.log && { echo "macro v2 build failed"; exit 1; }
# GATE (Sam, 2026-10-05): the Scratchpad shell is not attempted until the macro is at 1 GHz typical,
# register to register, with a clean route. The result line is "<name>: <name> finish slow typical drc=N".
TYP=$(grep '^AccumulatorSubsystem:' $C/accsub_build_v2.log | tail -1 | awk '{print $5}')
DRC=$(grep '^AccumulatorSubsystem:' $C/accsub_build_v2.log | tail -1 | grep -oE 'drc=[0-9]+' | cut -d= -f2)
MIN_TYP=${MIN_TYP:-1000}
if ! awk -v t="$TYP" -v m="$MIN_TYP" 'BEGIN{exit !(t+0 >= m+0)}' || [ "${DRC:-1}" != "0" ]; then
  echo "CHAIN V2 STOPPED AT THE MACRO GATE: typical ${TYP:-?} MHz (need $MIN_TYP), violations ${DRC:-?}; shell not started"; exit 2
fi
echo "macro gate passed: typical $TYP MHz, 0 violations"
B=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext
echo "EXPORT START $(date)"; $S/tools/export_macro.sh $A $B 2>&1 | tail -2; echo "EXPORT END $(date)"
[ -f $A/results/asap7/AccumulatorSubsystem/base/AccumulatorSubsystem_coarse.lef ] || { echo "export produced no coarse abstract"; exit 1; }
OLD2=$S/flow/_superseded/Scratchpad_${PARK_TAG:-$(date +%m%d_%H%M)_prev}_shell; mkdir -p $OLD2; for x in results logs reports objects run.log; do [ -e $D/$x ] && mv $D/$x $OLD2/; done
cp $C/shell_files_v2.f $D/files.f
/usr/bin/python3 $S/tools/gen_shell_floorplan_v2.py /home/sam/eda/srams_systole/mem_ext/mem_ext.lef $A/results/asap7/AccumulatorSubsystem/base/AccumulatorSubsystem_coarse.lef $D 60
: > $D/run.log; $C/shell_build.sh > $C/shell_build_v2.log 2>&1; cat $C/shell_build_v2.log
echo "CHAIN V2 END $(date)"
