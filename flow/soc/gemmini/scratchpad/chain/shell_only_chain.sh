#!/bin/bash
# Rebuild the Scratchpad shell on the macro's CURRENT abstract (after a re-export or a re-carve):
# park the previous shell results, regenerate the floorplan from the abstract, gated shell build.
# The abstract is read when the flow writes its first database, so the shell restarts from synthesis.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem; D=$S/flow/soc/gemmini/scratchpad/Scratchpad
[ -f $A/results/asap7/AccumulatorSubsystem/base/AccumulatorSubsystem_coarse.lef ] || { echo "no coarse abstract"; exit 1; }
echo "SHELL CHAIN START $(date)"
OLD2=$S/flow/_superseded/Scratchpad_${PARK_TAG:-$(date +%m%d_%H%M)}_shell; mkdir -p $OLD2; for x in results logs reports objects run.log; do [ -e $D/$x ] && mv $D/$x $OLD2/; done
cp $C/shell_files_v2.f $D/files.f
/usr/bin/python3 $S/tools/gen_shell_floorplan_v2.py /home/sam/eda/srams_systole/mem_ext/mem_ext.lef $A/results/asap7/AccumulatorSubsystem/base/AccumulatorSubsystem_coarse.lef $D ${CHANNEL_UM:-60}
: > $D/run.log; $C/shell_build.sh > $C/shell_build_v2.log 2>&1; cat $C/shell_build_v2.log
echo "SHELL CHAIN END $(date)"
