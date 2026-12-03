#!/bin/bash
# enum.sh <instance name> <tag>: repeat the router's pin access check on one macro alone, disconnecting each refused
# pin and trying again (on pa/one_<tag>.odb, made by pa/one.tcl), until the check passes. Writes pa/refused_<tag>.txt ("instance pin" per line).
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; I=$1; T=$2; S=$P/pa/refused_$T.txt; : > $S
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/env.sh >/dev/null 2>&1
for k in $(seq 1 ${MAXIT:-400}); do
  PA_ODB=$P/pa/one_$T.odb PA_NOPDN=${NOPDN:-1} PA_SKIP=$S timeout 900 openroad -exit -no_init -no_splash -threads 8 $P/pa/pa.tcl > $P/pa/enum_$T.log 2>&1
  if grep -q '^PA OK' $P/pa/enum_$T.log; then echo "ENUM $T: OK after $(wc -l < $S) refused pins, $((k-1)) repeats"; exit 0; fi
  n=$(grep -c 'ERROR DRT-0073' $P/pa/enum_$T.log); [ "$n" -gt 0 ] || { echo "ENUM $T: stopped without a refusal (see pa/enum_$T.log)"; exit 1; }
  grep 'ERROR DRT-0073' $P/pa/enum_$T.log | sed 's/.*No access point for //; s/ (.*//' | awk -v i="$I" '{print i, substr($0, length(i) + 2)}' >> $S
done
echo "ENUM $T: still refusing after $(wc -l < $S) pins"; exit 2
