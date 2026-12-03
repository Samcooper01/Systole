#!/bin/bash
# Sam, 2026-10-06: no routing before the placed database proves the block can reach the target.
# Slow-corner reg-to-reg on 3_place.odb with the child libraries; continue into clock tree + route only
# if the worst path is within PLACE_MAX_NEG_PS of the 900 ps clock.
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; C=$S/flow/soc/gemmini/scratchpad/chain
D=${D:-$S/flow/soc/gemmini/scratchpad/Scratchpad}; R=$D/results/asap7/Scratchpad/base; PLACE_MAX_NEG_PS=${PLACE_MAX_NEG_PS:-900}
libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D/config.mk" print-SS_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
ACC=$(grep -E '^ACC_ABS *= *' $D/config.mk | tail -1 | sed 's/.*= *//'); add="/home/sam/eda/srams_systole/mem_ext/mem_ext.lib $ACC/AccumulatorSubsystem_ss.lib"
{ echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"; for lf in $libs $add; do echo "read_liberty $lf"; done
  echo "read_db $R/3_place.odb"; echo "read_sdc $R/3_place.sdc"; echo "source $ORFS/flow/platforms/asap7/setRC.tcl"; echo "estimate_parasitics -placement"
  cat <<'TCL'
# slack comes back in seconds or in library time units (ps) depending on the first library read
proc ps {s} { if {abs($s) < 1e-3} { return [format %.1f [expr {$s*1e12}]] } else { return [format %.1f $s] } }
set regs [all_registers]
set i 0
foreach p [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 8 -endpoint_path_count 1] {
  puts "PLACE_R2R [ps [get_property $p slack]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]" }
puts "PLACE CHECK DONE"
exit
TCL
} > $C/place_check.tcl
echo "PLACE CHECK START $(date)"
( env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && timeout 1800 openroad -exit -no_init -no_splash $C/place_check.tcl" > $C/place_check.log 2>&1 )
grep -E '^PLACE_R2R' $C/place_check.log | cut -c1-200
sl=$(grep -m1 '^PLACE_R2R' $C/place_check.log | awk '{print $2}')
if [ -z "$sl" ]; then echo "PLACE CHECK: no result"; grep -iE 'error' $C/place_check.log | head -3; exit 1; fi
if awk -v s="$sl" -v m="$PLACE_MAX_NEG_PS" 'BEGIN{exit !(s+0 < -m)}'; then echo "PLACE CHECK VERDICT: worst reg-to-reg ${sl} ps slow is beyond -${PLACE_MAX_NEG_PS}"; exit 2; fi
echo "PLACE CHECK VERDICT: ${sl} ps slow, within limit; continuing to clock tree and route $(date)"
exit 0
