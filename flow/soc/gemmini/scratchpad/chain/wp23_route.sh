#!/bin/bash
# wp23 route (2026-10-24 night): route the shell placed on the REAL accumulator macro (AccumulatorSubsystem_0025, routed with legal
# pins, exported by tools/export_macro.sh, abstract and models renamed to the current port names by internal connection).
# Same recipe as wp22 to the clock tree and the typical-corner hold repair, then the route (section 6).
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
D=$S/flow/_probe/Scratchpad_fake; N=$S/flow/_probe/accsub_real_0025; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R0=$D/results/asap7/Scratchpad/base; W=$S/flow/_probe/wp23_s2; R=$W/results/asap7/Scratchpad/base; LG=$W/logs/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp23_chain.log; RUN=$C/wp23_run.log
export HR_CLK_RC_LAYER=M7
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ local wh=$1; shift; env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$wh PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 GPL_RANDOM_SEED=2 MAX_PLACE_STEP_COEF=1.03 $2" >> $RUN 2>&1; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $RUN | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
[ -f $R/4_cts_tthold.odb ] || { say "STOP: no hold-repaired clock-tree database to route"; exit 1; }
# ---- 6. the route (Sam 2026-10-23: no routing unless the clock-tree stage is clean)
sw=$(grep -h 'HRSTA_ALL wp23_final TT setup' $LOG | grep -oE 'worst -?[0-9]+' | awk '{print $2}')
hw=$(grep -h 'HRSTA_ALL wp23_final TT hold' $LOG | grep -oE 'worst -?[0-9]+' | awk '{print $2}')
[ -n "$sw" ] && [ "$sw" -ge 0 ] && [ -n "$hw" ] && [ "$hw" -ge -1 ] || { say "STOP: clock-tree stage not clean (typical setup ${sw:-none} ps, hold ${hw:-none} ps); no route"; exit 2; }
say "clock-tree stage clean (typical setup $sw ps, hold $hw ps); the hold-repaired database becomes the clock-tree result for the route"
if [ -f $R/6_final.odb ] && [ $R/6_final.odb -nt $R/4_cts_tthold.odb ]; then
  say "the shell is already routed; re-timing it against the current macro models"
else
  cp -p $R/4_cts.odb $R/4_cts.flow.odb; cp $R/4_cts_tthold.odb $R/4_cts.odb; touch $R/4_cts.odb
  memgate(){ while pgrep -f 'detailed_route.tcl|global_route.tcl' >/dev/null || [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt $1 ]; do sleep 120; done; }
  memgate 30; say "global route"
  mk $W 10800 $R/5_1_grt.odb; [ -f $R/5_1_grt.odb ] || { say "STOP: global route failed"; err; exit 1; }
  grep -E 'GRT-0096|overflow|Total wirelength' $LG/5_1_grt.log | tail -3 | tee -a $LOG
  memgate 44; say "detailed route ($(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) GB available)"
  mk $W 43200 $R/5_route.odb; [ -f $R/5_route.odb ] || { say "STOP: detailed route failed"; err; exit 1; }
  grep -E 'Number of violations' $LG/5_2_route.log | tail -1 | tee -a $LOG
  say "routed; finishing"
  mk $W 10800 finish; [ -f $R/6_final.odb ] || { say "STOP: finish failed"; err; exit 1; }
fi
if [ -f $R/6_final.spef ]; then bash $C/hr_corner_sta.sh $W $R/6_final.odb $R/6_final.sdc spef:$R/6_final.spef wp23_routed | tee -a $LOG
else say "no 6_final.spef; placement-model parasitics"; bash $C/hr_corner_sta.sh $W $R/6_final.odb $R/6_final.sdc placement wp23_routed | tee -a $LOG; fi
say "WP23 ROUTED DONE"
