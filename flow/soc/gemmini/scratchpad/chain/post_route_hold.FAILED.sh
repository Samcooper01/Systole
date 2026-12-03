#!/bin/bash
# DOES NOT WORK in this OpenROAD build; kept as a record. Tested 2026-10-27 1:40 PM on DTLB_2's routed database:
#   * the repair itself is fine: margin 12 ps -> 9 hold buffers, 16 cells new or moved, 30 nets lost their wires;
#   * but detailed_route after global_route -end_incremental is not an ECO route: iteration 0 rerouted the whole block
#     (105,100 violations on a 10K-cell block) and 652 nets failed "pin not visited" against their guides; with a
#     60 ps margin it segfaulted. A post-route hold miss therefore costs a reroute: repair hold on the clock-tree
#     database with a margin sized from the routed miss, then global and detailed route again (same placement).
# 2026-10-27: hold repair at the typical corner on a DETAILED-ROUTED database, then an incremental (ECO) reroute.
# The clock-tree stage repairs hold with placement-estimated wires; wp28 went into the route at -0 ps typical hold, so
# the extracted wires of the routed shell can leave a few endpoints short of the -1 ps gate. Rebuilding for that
# would cost the whole route; this repairs in place.
# Usage: post_route_hold.sh <config dir> <in routed.odb> <in.sdc> <out.odb>
# Env: HOLD_MARGIN (ps, default 5), PERIOD (ps, default 1000), LAYERS_TCL (routing layers, e.g. chain/shell_grt_layers.tcl),
#      HRSTA_EXTRA_LIBS (macro libraries, as hold_tt.sh), HR_CLK_RC_LAYER (unused after extraction), NUM_CORES.
# Steps: typical libraries, clock at PERIOD; RCX extraction (the platform's rules); hold state; snapshot every net's
# pins and every cell's location; global_route -start_incremental (from the guides saved in the database);
# repair_timing -hold; detailed placement; destroy the wire of every net whose pins changed or whose cells moved;
# global_route -end_incremental (guides for those nets); detailed_route (routes only the nets without wires);
# fillers back; re-extract; hold and setup state; write. (Fillers are removed before the repair: the routed database
# carries them, which left no room to legalize the new buffers, DPL-0038 at 118% on the DTLB_2 test.)
D0=$1; IN=$2; SDC=$3; OUT=$4
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D0/config.mk" print-TT_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
fill=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D0/config.mk" print-FILL_CELLS 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
dont=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D0/config.mk" print-DONT_USE_CELLS 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
[ -n "$libs" ] && [ -n "$dont" ] && [ -n "$fill" ] || { echo "PRH: no library list or dont-use list"; exit 1; }
T=$(dirname $OUT)/post_route_hold_run.tcl; L=$(dirname $OUT)/post_route_hold.log
{ echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"
  for lf in $libs ${HRSTA_EXTRA_LIBS-/home/sam/eda/srams_systole/mem_ext/mem_ext.lib}; do echo "read_liberty $lf"; done
  echo "read_db $IN"; echo "read_sdc $SDC"
  echo "source $ORFS/flow/platforms/asap7/setRC.tcl"
  [ -n "$LAYERS_TCL" ] && echo "source $LAYERS_TCL"
  echo "create_clock -name core_clock -period ${PERIOD:-1000} [get_ports clock]; set_clock_uncertainty 25.0 [get_clocks core_clock]; set_clock_transition 15.0 [get_clocks core_clock]; set_propagated_clock [all_clocks]"
  echo "set_dont_use {$dont}"
  echo "set FILL_CELLS {$fill}"
  echo "set_thread_count ${NUM_CORES:-16}"
  echo "set RCX_RULES $ORFS/flow/platforms/asap7/rcx_patterns.rules; set HOLD_MARGIN ${HOLD_MARGIN:-5}"
  cat <<'TCL'
proc ps {s} { return [format %.0f [expr {abs($s) < 1e-3 ? $s * 1e12 : $s}]] }
proc state {tag} {
  set h [find_timing_paths -path_delay min -sort_by_slack -group_path_count 1]
  set w [expr {[llength $h] ? [ps [get_property [lindex $h 0] slack]] : "none"}]
  set n [llength [find_timing_paths -path_delay min -sort_by_slack -group_path_count 100000 -endpoint_path_count 1 -slack_max 0]]
  set s [find_timing_paths -sort_by_slack -group_path_count 1]
  set sw [expr {[llength $s] ? [ps [get_property [lindex $s 0] slack]] : "none"}]
  puts "PRH $tag: hold worst $w ps over $n endpoints; setup worst $sw ps"
}
proc extract {} {
  define_process_corner -ext_model_index 0 X
  extract_parasitics -ext_model_file $::RCX_RULES
}
set block [ord::get_db_block]
if {![design_is_routed]} { puts "PRH ERROR: the input is not fully routed"; exit 1 }
extract
state "routed (extracted)"
# snapshot: pins per net, location and orientation per instance
proc netsig {net} {
  set l {}
  foreach it [$net getITerms] { lappend l "[[$it getInst] getName]/[[$it getMTerm] getName]" }
  return [lsort $l]
}
array set sig {}
foreach net [$block getNets] { if {![$net isSpecial]} { set sig([$net getName]) [netsig $net] } }
array set loc {}
foreach inst [$block getInsts] { set loc([$inst getName]) "[$inst getLocation] [$inst getOrient]" }
puts "PRH snapshot: [array size sig] nets, [array size loc] instances"
# the routed database carries the filler cells (inserted after detailed route); legalizing new buffers needs the room
remove_fillers
global_route -start_incremental -allow_congestion
repair_timing -hold -hold_margin $HOLD_MARGIN -verbose
set_placement_padding -global -left 0 -right 0
detailed_placement -incremental
check_placement -verbose
# nets whose pins changed or whose cells moved lose their wires; new nets have none
set moved {}
foreach inst [$block getInsts] {
  set n [$inst getName]
  if {![info exists loc($n)] || $loc($n) ne "[$inst getLocation] [$inst getOrient]"} { lappend moved $inst }
}
set dirty 0; set new 0; array set done {}
foreach net [$block getNets] {
  if {[$net isSpecial]} continue
  set n [$net getName]
  if {![info exists sig($n)]} { incr new; continue }
  if {$sig($n) ne [netsig $net] && [$net getWire] ne "NULL"} { odb::dbWire_destroy [$net getWire]; set done($n) 1; incr dirty }
}
foreach inst $moved {
  foreach it [$inst getITerms] {
    set net [$it getNet]
    if {$net eq "NULL" || [$net isSpecial] || [info exists done([$net getName])]} continue
    if {[$net getWire] ne "NULL"} { odb::dbWire_destroy [$net getWire] }
    set done([$net getName]) 1; incr dirty
  }
}
puts "PRH ECO: [llength $moved] instances new or moved, $new new nets, $dirty nets lost their wires"
global_route -end_incremental -allow_congestion
detailed_route -verbose 1
set drvs [detailed_route_num_drvs]
puts "PRH ECO route violations: $drvs"
if {![design_is_routed]} { puts "PRH ERROR: unrouted nets after the ECO route"; exit 1 }
filler_placement $FILL_CELLS
check_placement -verbose
extract
state "after repair (extracted)"
TCL
  echo "write_db $OUT"; echo "exit"; } > $T
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout ${PRH_TIMEOUT:-21600} openroad -exit -no_init -no_splash $T" > $L 2>&1
grep -E '^PRH|RSZ-00(32|46|60|62)|DPL-0036|GRT-0|Error|ERROR' $L | grep -v 'GRT-0018\|GRT-0096' | head -16
[ -f $OUT ] || { echo "PRH: no output database"; exit 1; }
