#!/bin/bash
# exp.sh <tag> <lef>: pin access check of macro <tag> (pa/one_<tag>.def) with abstract <lef>. One line of result.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/env.sh >/dev/null 2>&1
EXP_LEF=$2 EXP_DEF=$P/pa/one_$1.def timeout 600 openroad -exit -no_init -no_splash -threads 8 $P/pa/exp.tcl > $P/pa/exp_$1.log 2>&1
echo "$1: $(grep -E '^PA (OK|FAILED)' $P/pa/exp_$1.log) $(grep 'ERROR DRT-0073' $P/pa/exp_$1.log | sed 's/.*rockettile\.//' | tr '\n' ' ')"
