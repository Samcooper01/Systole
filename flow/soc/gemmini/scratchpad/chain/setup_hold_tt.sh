#!/bin/bash
# setup_hold_tt.sh (2026-10-27 3:45 PM): hold_tt.sh with a typical-corner SETUP repair first. wp29 (floorplan v7) left
# typical setup at -184 ps over 240 endpoints after the clock tree stage (whose own repair targets the slow corner):
# one-flop-to-whole-queue enable nets (reader TLB queue, scratchpad bank queues) buffered as long chains. Setup repair
# at 1000 ps typical (margin 10 ps), then the hold repair as in hold_tt.sh, then detailed placement.
# (hold_tt.sh header follows)
# 2026-10-23: hold repair at the typical corner on a clock-tree database (the target is 1 GHz typical; the flow's own
# repair works only at its slow corner, which left 4012 typical-corner hold endpoints at -96 ps on wp17).
# Usage: hold_tt.sh <work dir> <in.odb> <in.sdc> <out.odb>
# Typical libraries, the clock redefined at 1000 ps (as chain/hr_corner_sta.sh), the clock tree's wire model on M7
# when HR_CLK_RC_LAYER is set, the flow's dont-use cells; then repair_timing -hold, detailed placement, check.
W=$1; IN=$2; SDC=$3; OUT=$4
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D0=${HRSTA_CFG:-$S/flow/_probe/Scratchpad_fake}
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D0/config.mk" print-TT_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
dont=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D0/config.mk" print-DONT_USE_CELLS 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
[ -n "$libs" ] && [ -n "$dont" ] || { echo "SETUP_HOLD_TT: no library list or dont-use list"; exit 1; }
T=$(dirname $OUT)/setup_hold_tt_run.tcl
{ echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"
  for lf in $libs ${HRSTA_EXTRA_LIBS-/home/sam/eda/srams_systole/mem_ext/mem_ext.lib}; do echo "read_liberty $lf"; done
  echo "read_db $IN"; echo "read_sdc $SDC"
  echo "source $ORFS/flow/platforms/asap7/setRC.tcl"
  [ -n "$HR_CLK_RC_LAYER" ] && echo "set_wire_rc -clock -layer $HR_CLK_RC_LAYER"
  echo "create_clock -name core_clock -period 1000 [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; set_propagated_clock [all_clocks]"
  echo "set_dont_use {$dont}"
  echo "estimate_parasitics -placement"
  cat <<'TCL'
proc ps {s} { return [format %.0f [expr {abs($s) < 1e-3 ? $s * 1e12 : $s}]] }
# (path objects from one find_timing_paths call are freed by the next: read each result before searching again;
# reading after the next search crashed this step on 2026-10-23 6:05 PM)
proc hold_state {tag} {
  set h [find_timing_paths -path_delay min -sort_by_slack -group_path_count 1]
  set w [expr {[llength $h] ? [ps [get_property [lindex $h 0] slack]] : "none"}]
  set n [llength [find_timing_paths -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]
  set s [find_timing_paths -sort_by_slack -group_path_count 1]
  set sw [expr {[llength $s] ? [ps [get_property [lindex $s 0] slack]] : "none"}]
  puts "SETUP_HOLD_TT $tag: hold worst $w ps over $n endpoints; setup worst $sw ps"
}
hold_state before
repair_timing -setup -setup_margin 10 -verbose
estimate_parasitics -placement
hold_state "after setup repair"
repair_timing -hold -hold_margin 0 -max_passes 100000 -verbose
set_placement_padding -global -left 0 -right 0
detailed_placement
check_placement -verbose
estimate_parasitics -placement
hold_state after
TCL
  echo "write_db $OUT"; echo "exit"; } > $T
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout 14400 openroad -exit -no_init -no_splash $T" > $(dirname $OUT)/setup_hold_tt.log 2>&1
grep -E '^SETUP_HOLD_TT|RSZ-00(32|46|60|62)|DPL-0036|Error|ERROR' $(dirname $OUT)/setup_hold_tt.log | head -8
[ -f $OUT ] || { echo "SETUP_HOLD_TT: no output database"; exit 1; }
