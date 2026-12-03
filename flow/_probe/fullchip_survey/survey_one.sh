#!/bin/bash
# Boundary survey of one finished block, read only: pin map (bus, direction, edge, layer) and the
# typical-corner clock latency from the clock pin to the registers.
# Usage: survey_one.sh <block dir relative to flow/> <out dir>
set -uo pipefail
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
p=$1; OUT=$2; d=$S/flow/$p; b=$(basename "$p")
dn=$(grep -oE '^export DESIGN_NAME *= *.*' "$d/config.mk" | sed 's/.*= *//')
RES=$d/results/asap7/$dn/base
askmake(){ (cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && \
            make DESIGN_CONFIG="$d/config.mk" print-$1 2>/dev/null | tail -1 | sed 's/^[^:]*: //'); }
libs=$(askmake TT_LIB_FILES); [ -n "$libs" ] || libs=$(askmake TC_NLDM_LIB_FILES); [ -n "$libs" ] || libs=$(askmake LIB_FILES)
for lf in $(askmake ADDITIONAL_LIBS); do case " $libs " in *" $lf "*) ;; *) libs="$libs $lf";; esac; done
sdc=""; for s in 6_final 5_route 4_cts 3_place 2_floorplan 1_synth; do [ -f "$RES/$s.sdc" ] && { sdc=$RES/$s.sdc; break; }; done
T=$OUT/$b.tcl
{
  echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"
  for lf in $libs; do echo "read_liberty $lf"; done
  echo "read_db $RES/6_final.odb"
  [ -n "$sdc" ] && echo "read_sdc $sdc"
  [ -f "$RES/6_final.spef" ] && echo "read_spef $RES/6_final.spef"
  cat <<'TCL'
set blk [ord::get_db_block]; set u [[ord::get_db_tech] getDbUnitsPerMicron]; set die [$blk getDieArea]
puts [format "DIE %.2f %.2f" [expr {[$die dx]/double($u)}] [expr {[$die dy]/double($u)}]]
foreach bt [$blk getBTerms] {
  set bp [lindex [$bt getBPins] 0]; if {$bp eq ""} { puts "PIN [$bt getName] [$bt getIoType] [$bt getSigType] none none 0 0"; continue }
  set bx [lindex [$bp getBoxes] 0]; set L [[$bx getTechLayer] getName]
  set cx [expr {([$bx xMin]+[$bx xMax])/2}]; set cy [expr {([$bx yMin]+[$bx yMax])/2}]
  set dl [expr {$cx-[$die xMin]}]; set dr [expr {[$die xMax]-$cx}]; set db [expr {$cy-[$die yMin]}]; set dt [expr {[$die yMax]-$cy}]
  set m [lindex [lsort -real [list $dl $dr $db $dt]] 0]
  set e [expr {$m==$dl ? "L" : ($m==$dr ? "R" : ($m==$db ? "B" : "T"))}]
  puts [format "PIN %s %s %s %s %s %.2f %.2f" [$bt getName] [$bt getIoType] [$bt getSigType] $e $L [expr {$cx/double($u)}] [expr {$cy/double($u)}]]
}
if {[llength [all_clocks]]} {
  set_propagated_clock [all_clocks]
  foreach c [all_clocks] { puts "CLOCK [get_name $c] [get_property $c period]" }
  report_clock_latency -digits 1
} else { puts "CLOCK none" }
exit
TCL
} > $T
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 \
  bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && timeout 1800 openroad -exit -no_init -no_splash $T" > $OUT/$b.out 2>&1
echo "$b done ($(grep -c '^PIN' $OUT/$b.out) pins)"
