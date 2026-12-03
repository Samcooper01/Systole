#!/bin/bash
# Register-to-register timing of a Scratchpad shell database at the slow and typical corners (patch 0024 probes).
# Usage: hr_corner_sta.sh <work dir> <odb> <sdc> <placement|spef:FILE> <tag>
# Typical: the clock is redefined at 1000 ps, so worst slack >= 0 means 1 GHz typical closes (the half-rate region's
# two-cycle paths keep their multicycle constraint). Slow: the constraint's own 900 ps clock, and the period the
# worst single-cycle path would allow. Clocks are propagated when the database has a clock tree.
W=$1; ODB=$2; SDC=$3; PAR=$4; TAG=$5
# HRSTA_CFG: the build config to ask for library lists (default the shell probe); HRSTA_EXTRA_LIBS: macro libraries
# the config does not list per corner (default the scratchpad SRAM).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D0=${HRSTA_CFG:-$S/flow/_probe/Scratchpad_fake}
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
for corner in SS TT; do
  libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D0/config.mk" print-${corner}_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
  [ -n "$libs" ] || { echo "HRSTA $TAG $corner: no library list"; continue; }
  # HRSTA_EXTRA_VT (e.g. "LVT RVT"): also read those threshold-voltage versions of every _SLVT_ library of this corner
  # (2026-10-29: the routed wp35e shell after the threshold-voltage hold swap, chain/wp35e_vt_hold.tcl)
  for vt in $HRSTA_EXTRA_VT; do
    for lf in $libs; do case $lf in *_SLVT_*) v=${lf/_SLVT_/_${vt}_}; [ -f $v ] && libs="$libs $v";; esac; done
  done
  case $PAR in
    placement) par="estimate_parasitics -placement";;
    spef:*) par="read_spef ${PAR#spef:}";;
  esac
  T=$C/${TAG}_sta_$corner.tcl
  { echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"
    for lf in $libs ${HRSTA_EXTRA_LIBS-/home/sam/eda/srams_systole/mem_ext/mem_ext.lib}; do echo "read_liberty $lf"; done
    echo "read_db $ODB"; echo "read_sdc $SDC"
    echo "source $ORFS/flow/platforms/asap7/setRC.tcl"
    # (the clock tree's wire model when it was built on upper metal: chain/cts_pre.tcl)
    [ -n "$HR_CLK_RC_LAYER" ] && echo "set_wire_rc -clock -layer $HR_CLK_RC_LAYER"
    echo "if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }"
    echo "$par"
    [ $corner = TT ] && echo "create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; if {[llength [get_cells -quiet -hierarchical *clkbuf*]] > 0} { set_propagated_clock [all_clocks] }"
    cat <<'TCL'
proc ps {s} { if {abs($s) < 1e-3} { return [format %.0f [expr {$s*1e12}]] } else { return [format %.0f $s] } }
set regs [all_registers]
# (path objects from one find_timing_paths call are freed by the next: read each result before searching again)
set ps_list [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 5 -endpoint_path_count 1]
if {[llength $ps_list] == 0} { puts "HRSTA_RESULT none (no register-to-register path found)"; exit }
set w [get_property [lindex $ps_list 0] slack]
set lines {}
foreach p $ps_list { lappend lines "HRSTA_PATH [ps [get_property $p slack]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]" }
set n0 [llength [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]
puts "HRSTA_RESULT worst [ps $w] ps, endpoints with negative slack $n0"
foreach l $lines { puts $l }
set hold [find_timing_paths -from $regs -to $regs -path_delay min -sort_by_slack -group_path_count 1]
if {[llength $hold]} { puts "HRSTA_HOLD worst [ps [get_property [lindex $hold 0] slack]] ps" }
# every endpoint, macro pins included (2026-10-23: the worst hold was a register fed straight from a macro output)
set ha [find_timing_paths -path_delay min -sort_by_slack -group_path_count 1]
if {[llength $ha]} { set hw [get_property [lindex $ha 0] slack]; set hn [llength [find_timing_paths -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]; puts "HRSTA_ALL hold worst [ps $hw] ps over $hn endpoints" }
set sa [find_timing_paths -sort_by_slack -group_path_count 1]
if {[llength $sa]} { set sw [get_property [lindex $sa 0] slack]; set se [get_full_name [get_property [lindex $sa 0] endpoint]]; set sn [llength [find_timing_paths -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]; puts "HRSTA_ALL setup worst [ps $sw] ps over $sn endpoints (worst at $se)" }
exit
TCL
  } > $T
  out=$(env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 3600 openroad -exit -no_init -no_splash $T" 2>&1)
  echo "$out" > $C/${TAG}_sta_$corner.log
  r=$(echo "$out" | grep '^HRSTA_RESULT' | sed 's/HRSTA_RESULT //'); h=$(echo "$out" | grep '^HRSTA_HOLD' | sed 's/HRSTA_HOLD //')
  echo "HRSTA $TAG $corner ($([ $corner = TT ] && echo 'clock 1000 ps' || echo 'clock 900 ps')): $r; hold $h"
  echo "$out" | grep '^HRSTA_PATH' | head -3 | cut -c1-170
  echo "$out" | grep '^HRSTA_ALL' | sed "s/^HRSTA_ALL/HRSTA_ALL $TAG $corner/" | cut -c1-200
done
