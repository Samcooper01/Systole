#!/bin/bash
# 2026-10-05 night: once the all-changes check model (patches 0011-0014 + read-out scaler latency 5)
# prints the same words as stock on BOTH programs, enable the changes in the flagship configuration,
# regenerate + repartition, and launch the gated macro chain. Stops and says why otherwise.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P14=$S/rtl/patches/0014-acc-adder-input-registered
L=$P14/proofs/build_and_check_all.log
until grep -q 'ALL CHECK DONE\|no simulator' $L 2>/dev/null; do sleep 120; done
if [ $(grep -c 'ALL vs STOCK IDENTICAL' $L) -ne 2 ]; then echo "AFTER_VERIFY: verification did not pass twice; not building"; grep -E 'IDENTICAL|DIFFER|CHECK DONE' $L; exit 1; fi
echo "AFTER_VERIFY: verified $(date)"
python3 - <<'PY'
import re
p='/home/sam/chipyard-saturn/generators/chipyard/src/main/scala/config/SystoleConfigs.scala'; t=open(p).read()
n=0
for name in ['SystoleGemmini','SystoleGemminiHier']:
    i=t.index('object '+name+' {'); j=t.index('\n}', i); blk=t[i:j]
    assert blk.count('acc_latency = 4,')==1 and blk.count('staged_float_scale = true,')==1, name
    blk=blk.replace('acc_latency = 4,', '// Systole (patch 0014): the accumulate adder\'s operands are registered after the SRAM read,\n    // so the read-modify-write latency is 5 (patch 0011 made it 4 for the pipelined add).\n    acc_latency = 5,\n    acc_adder_input_registered = true,')
    blk=blk.replace('staged_float_scale = true,', 'staged_float_scale = true,\n    // the read-out scaler at latency 5: the scale factor\'s resize gets a stage of its own (2026-10-05)\n    acc_scale_args = Some(GemminiFPConfigs.FP16DefaultConfig.acc_scale_args.get.copy(latency = 5)),')
    t=t[:i]+blk+t[j:]; n+=1
open(p,'w').write(t); print("flagship configs: patch 0014 + scaler latency 5 enabled in", n, "objects")
PY
[ $? -eq 0 ] || { echo "AFTER_VERIFY: config edit failed"; exit 1; }
bash $C/partition_v2.sh > $C/partition_v2.log 2>&1; grep -q 'PARTITION V2 END' $C/partition_v2.log || { echo "AFTER_VERIFY: partition failed"; tail -5 $C/partition_v2.log; exit 1; }
grep -E 'FLAGSHIP ELAB END|ports|closure' $C/partition_v2.log
G=/home/sam/chipyard-saturn/sims/verilator/generated-src/chipyard.harness.TestHarness.SystoleFP8SaturnHierConfig/gen-collateral
grep -q 'RegNext\|io_adder_op1' $G/AccumulatorMem.sv || echo "WARNING: check AccumulatorMem.sv for the registered adder operands"
echo "AFTER_VERIFY: launching the macro chain $(date)"
PARK_TAG=1005_v2_841 NEED_MB=15000 CHAIN=accsub_v2_chain.sh bash $C/run_when_memory.sh
