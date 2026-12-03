#!/bin/bash
# 2026-10-07: the v3 macro build (grouped pins) routed by hand (chain/accsub_route_manual.log, done
# 23:45) while the chain's accsub_build.sh instance, launched 18:50 with the old 50000 MB default,
# sits at its detailed-route gate (48.9 GB available). This runs the tail of accsub_build.sh +
# accsub_v2_chain.sh by hand: result line, 1 GHz gate, export. The shell step is HELD anyway.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem; DN=AccumulatorSubsystem
R=$A/results/asap7/$DN/base
echo "FINISH BY HAND START $(date)"
[ -f $R/6_final.odb ] || { echo "no 6_final.odb"; exit 1; }
echo "soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem" > /tmp/.cv_accsub_hand.txt
line=$($S/tools/reg2reg_sweep.sh /tmp/.cv_accsub_hand.txt 2>/dev/null | tail -1); rm -f /tmp/.cv_accsub_hand.txt
drc=$(grep -c 'violation type' $A/reports/asap7/$DN/base/5_route_drc.rpt 2>/dev/null)
mins=$(( ( $(stat -c %Y $R/6_final.odb) - $(stat -c %Y $R/1_synth.odb) ) / 60 ))
echo "$DN: $line   drc=${drc:-?}  ${mins}m (synth start to final odb, route by hand)"
TYP=$(echo "$line" | awk '{print $4}')
if ! awk -v t="$TYP" 'BEGIN{exit !(t+0 >= 1000)}' || [ "${drc:-1}" != "0" ]; then
  echo "MACRO GATE NOT PASSED: typical ${TYP:-?} MHz, violations ${drc:-?}; no export"; exit 2
fi
echo "macro gate passed: typical $TYP MHz, 0 violations"
B=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext
echo "EXPORT START $(date)"; $S/tools/export_macro.sh $A $B 2>&1 | tail -3; echo "EXPORT END $(date)"
[ -f $R/${DN}_coarse.lef ] || { echo "export produced no coarse abstract"; exit 1; }
ls -la $R/${DN}_coarse.lef $R/${DN}_ss.lib $R/${DN}_tt.lib 2>&1
echo "FINISH BY HAND END $(date)"
