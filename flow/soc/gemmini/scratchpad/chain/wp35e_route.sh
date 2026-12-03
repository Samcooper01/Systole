#!/bin/bash
# wp35e route (copied from wp28_route.sh 2026-10-27) on Metal 9 (2026-10-25 ~5 AM): the shell route with signals allowed on Metal 9 (MAX_ROUTING_LAYER=M9 for
# the route stages only). The Metal 8 route overflowed in the 120 um channel left of the macro and over its lower-left
# corner (the macro abstract leaves zero capacity below Metal 9); Metal 9 is vertical, the direction those wires need.
# Cost: the parent can route over the Scratchpad less (layer ladder), noted for the top-level assembly.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
D=$S/flow/_probe/Scratchpad_fp6; N=$S/flow/_probe/accsub_fake_v11pins; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R0=$D/results/asap7/Scratchpad/base; W=$S/flow/_probe/wp35e_s2; R=$W/results/asap7/Scratchpad/base; LG=$W/logs/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp35e_chain.log; RUN=$C/wp35e_run.log
export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ local wh=$1; shift; env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config_wp35e.mk WORK_HOME=$wh PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
[ -f $R/4_cts_tthold.odb ] || { say "STOP: no hold-repaired clock-tree database to route"; exit 1; }
# ---- 6. the route (Sam 2026-10-23: no routing unless the clock-tree stage is clean)
sw=$(grep -h 'HRSTA_ALL wp35e_final TT setup' $LOG | tail -1 | grep -oE 'worst -?[0-9]+' | awk '{print $2}')
hw=$(grep -h 'HRSTA_ALL wp35e_final TT hold' $LOG | tail -1 | grep -oE 'worst -?[0-9]+' | awk '{print $2}')
[ -n "$sw" ] && [ "$sw" -ge 0 ] && [ -n "$hw" ] && [ "$hw" -ge -1 ] || { say "STOP: clock-tree stage not clean (typical setup ${sw:-none} ps, hold ${hw:-none} ps); no route"; exit 2; }
say "clock-tree stage clean (typical setup $sw ps, hold $hw ps); the hold-repaired database becomes the clock-tree result for the route"
if [ -f $R/6_final.odb ] && [ $R/6_final.odb -nt $R/4_cts_tthold.odb ]; then
  say "the shell is already routed; re-timing it against the current macro models"
else
  [ -f $R/4_cts.flow.odb ] || cp -p $R/4_cts.odb $R/4_cts.flow.odb; cp $R/4_cts_tthold.odb $R/4_cts.odb; touch $R/4_cts.odb; rm -f $R/5_* $LG/5_*
  memgate(){ while pgrep -f 'detailed_route.tcl|global_route.tcl' >/dev/null || [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
  memgate 30; say "global route"
  # 2026-10-29 10:15 AM: the first wp35e global route stopped on an internal FastRoute error (GRT-0183, heap underflow in
# 3D maze routing on net579051, an ordinary 3-pin net among the memories) in its third round of congestion
# iterations; FastRoute is deterministic. 8 iterations a round crashed the same way (10:59 AM), right after the same mid-run
# rule drop; the third try clears the clock non-default rules first (chain/shell_grt_layers_nondr.tcl), 10 iterations.
  mk $W 43200 "$R/5_1_grt.odb MAX_ROUTING_LAYER=M9 PRE_GLOBAL_ROUTE_TCL=$C/shell_grt_layers_nondr.tcl"; [ -f $R/5_1_grt.odb ] || { say "STOP: global route failed"; err; exit 1; }
  grep -E 'GRT-0096|overflow|Total wirelength' $LG/5_1_grt.log | tail -3 | tee -a $LOG
  # v7 gate (2026-10-27): wp27/wp28 left 96-98% of their global route overflow at the macro's bottom-right corner and
  # their detailed routes stalled there; do not spend a detailed route on the same jam.
  python3 $C/corner_congestion.py $W/reports/asap7/Scratchpad/base/congestion.rpt | tee -a $LOG
  cc=$(grep -h '^CORNER CONGESTION' $LOG | tail -1 | awk '{print $3}')
  [ -n "$cc" ] && [ "$cc" -le 200 ] || { say "STOP: ${cc:-unknown} global route congestion entries still at the macro's bottom-right corner (wp28: 941); no detailed route"; exit 1; }
  memgate 44; say "detailed route ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB available)"
  mk $W 43200 "$R/5_route.odb MAX_ROUTING_LAYER=M9"; [ -f $R/5_route.odb ] || { say "STOP: detailed route failed"; err; exit 1; }
  grep -E 'Number of violations' $LG/5_2_route.log | tail -1 | tee -a $LOG
  nv=$(grep -E 'Number of violations' $LG/5_2_route.log | tail -1 | grep -oE '[0-9]+' | tail -1)
  [ "${nv:-1}" -eq 0 ] || { say "STOP: the detailed route ended with ${nv:-unknown} violations (not closed)"; exit 1; }
  say "routed; finishing"
  mk $W 28800 "finish MAX_ROUTING_LAYER=M9"; [ -f $R/6_final.odb ] || { say "STOP: finish failed"; err; exit 1; }
fi
if [ -f $R/6_final.spef ]; then bash $C/hr_corner_sta.sh $W $R/6_final.odb $R/6_final.sdc spef:$R/6_final.spef wp35e_routed | tee -a $LOG
else say "no 6_final.spef; placement-model parasitics"; bash $C/hr_corner_sta.sh $W $R/6_final.odb $R/6_final.sdc placement wp35e_routed | tee -a $LOG; fi
say "WP32 ROUTED DONE"
