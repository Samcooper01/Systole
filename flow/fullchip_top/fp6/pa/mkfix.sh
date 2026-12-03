#!/bin/bash
# mkfix.sh: build the top's edited copies of five macro abstracts (pa/fix/<Macro>_pafix.lef) that clear the 12 pins the
# router's pin access refused (2026-11-17). Only obstructions change; pins, size and the macro layout are untouched.
#  - sliver pins of Frontend, LoopMatmul, AlwaysOutTransposer, Scratchpad: the pin's own wire continuing into the macro
#    was recorded as a Metal 4 obstruction butting the pin; cut it back 0.06 um (ownwire.py).
#  - Scratchpad clock: Metal 5 obstruction just above the pin opened for 0.2 x 0.1 um (real metal is 0.05 um further in).
#  - PTW (Page Table Walker), two pins: the Metal 5 band's last 0.096 um beside each pin opened.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; cd $P/pa
for t in Frontend PTW LoopMatmul AlwaysOutTransposer Scratchpad; do
  L=$(grep -o "/home[^ ]*${t}_coarse.lef" $P/macros.mk | head -1)
  case $t in
    PTW)        ops="clip:M5:139.8:112.22:140:112.45 clip:M5:139.8:112.70:140:112.93" ;;
    Scratchpad) ops="$(python3 ownwire.py $L refused_$t.txt 0.06) clip:M5:0:1463.568:0.2:1463.668" ;;
    *)          ops="$(python3 ownwire.py $L refused_$t.txt 0.06)" ;;
  esac
  python3 lefedit.py $L fix/${t}_pafix.lef $ops > /dev/null
  echo "$t: $(echo $ops | wc -w) edits; $(./exp.sh $t $P/pa/fix/${t}_pafix.lef | cut -c1-100)"
done
