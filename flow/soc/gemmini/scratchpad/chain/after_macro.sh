#!/bin/bash
C=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain
until grep -qE 'ACCSUB HR BUILD DONE|STOP' $C/accsub_hr.log; do sleep 120; done
grep -q 'ACCSUB HR BUILD DONE' $C/accsub_hr.log && bash $C/real_macro_eval.sh > $C/real_macro_eval.out 2>&1
