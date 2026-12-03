#!/bin/bash
# 2026-10-06: once the third re-carve has exported, run the geometric pre-check (advisory, logged) and
# launch the shell chain; the router's own pin gate inside shell_build.sh is the verdict that counts.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem
until grep -qE 'exported:|REFUSED|FAILED' $C/recarve3.log 2>/dev/null; do sleep 15; done
grep -q 'exported:' $C/recarve3.log || { echo "AFTER_RECARVE: export failed"; tail -3 $C/recarve3.log; exit 1; }
OLD=$S/flow/_superseded/Scratchpad_1006_pingate1_shell
bash $S/flow/common/pin_gate.sh $OLD Scratchpad $A/results/asap7/AccumulatorSubsystem/base/AccumulatorSubsystem_coarse.lef AccumulatorSubsystem > $C/shell_pin_gate_recarve3.txt 2>&1
echo "AFTER_RECARVE: geometric pre-check $(grep -cE 'FAIL' $C/shell_pin_gate_recarve3.txt) FAIL (advisory) $(date)"
PARK_TAG=1006_recarve3 bash $C/shell_only_chain.sh
