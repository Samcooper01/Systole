#!/bin/bash
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain; S=/home/sam/Geetus2.0/Systole
echo "$(date +%m-%d_%H:%M) probe v3 rerun start (pin plan from the netlist)" >> $C/boundary_chain.log
bash $C/shell_probe_fake.sh > $C/shell_probe_fake_v3.log 2>&1
grep -E 'VERDICT|PLACE_R2R|failed' $C/shell_probe_fake_v3.log | head -6 | cut -c1-200 >> $C/boundary_chain.log
grep -q 'within limit' $C/shell_probe_fake_v3.log && echo "$(date +%m-%d_%H:%M) PROBE PASSED: shell placement within the limit" >> $C/boundary_chain.log || echo "$(date +%m-%d_%H:%M) PROBE STOP: see shell_probe_fake_v3.log" >> $C/boundary_chain.log
