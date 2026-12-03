#!/bin/bash
# Stage watchdog for the Scratchpad shell build (Sam, 2026-10-06: check after each stage, waste no time).
# Polls every 2 minutes and acts at stage boundaries:
#   placement done  -> slow-corner reg-to-reg check on 3_place.odb (child libs included); worse than
#                      PLACE_MAX_NEG_PS below zero => kill the build, report (floorplan/logic problem)
#   clock tree      -> repair loop stuck (same WNS for STUCK_ITERS lines) => kill the stage, set
#                      SKIP_CTS_REPAIR_TIMING, let the chain's make resume from the placed database
#   detailed route  -> violations not falling by iteration 4 => kill, report
# Every verdict goes to stage_watch.log with the time.
S=/home/sam/Geetus2.0/Systole; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; C=$S/flow/soc/gemmini/scratchpad/chain
D=$S/flow/soc/gemmini/scratchpad/Scratchpad; R=$D/results/asap7/Scratchpad/base; L=$D/logs/asap7/Scratchpad/base; LOG=$C/stage_watch.log
PLACE_MAX_NEG_PS=${PLACE_MAX_NEG_PS:-900}; STUCK_ITERS=${STUCK_ITERS:-300}
say(){ echo "$(date +%m-%d_%H:%M) $*" >> $LOG; }
say "WATCH START (place limit -${PLACE_MAX_NEG_PS} ps slow, cts stuck ${STUCK_ITERS})"
place_checked=0; cts_restarted=0; drt_checked=0
while :; do
  sleep 120
  pgrep -f 'chain/shell_build.s[h]' >/dev/null || { say "shell build not running; watch ends"; exit 0; }
  # ---- placement ----
  if [ $place_checked = 0 ] && [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ]; then
    place_checked=1
    libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D/config.mk" print-SS_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
    add=$(grep -oE '^export ADDITIONAL_LIBS *= *.*' $D/config.mk | sed 's/.*= *//' | sed "s#\$(ACC_ABS)#$(grep -E '^ACC_ABS *= *' $D/config.mk | tail -1 | sed 's/.*= *//')#g")
    { echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"; for lf in $libs $add; do echo "read_liberty $lf"; done
      echo "read_db $R/3_place.odb"; echo "read_sdc $R/3_place.sdc"; echo "source $ORFS/flow/platforms/asap7/setRC.tcl"; echo "estimate_parasitics -placement"
      echo 'set regs [all_registers]'; echo 'set p [lindex [find_timing_paths -from $regs -to $regs -sort_by_slack -group_path_count 1] 0]'
      echo 'puts "PLACE_R2R [format %.1f [expr {[get_property $p slack]*1e12}]] [get_full_name [get_property $p startpoint]] -> [get_full_name [get_property $p endpoint]]"'; echo exit; } > $C/stage_watch_place.tcl
    ( env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && timeout 1200 openroad -exit -no_init -no_splash $C/stage_watch_place.tcl" > $C/stage_watch_place.log 2>&1 )
    line=$(grep -m1 '^PLACE_R2R' $C/stage_watch_place.log); sl=$(echo "$line" | awk '{print $2}')
    say "placement check: ${line:-no result (see stage_watch_place.log)}"
    if [ -n "$sl" ] && awk -v s="$sl" -v m="$PLACE_MAX_NEG_PS" 'BEGIN{exit !(s+0 < -m)}'; then
      say "PLACEMENT VERDICT: worst reg-to-reg ${sl} ps at the slow corner is beyond the limit; killing the build"
      bash $C/kill_shell_build.sh >> $LOG 2>&1; echo "Scratchpad/shell: STOPPED BY STAGE WATCH after placement: reg-to-reg ${sl} ps slow ($line)" >> $C/shell_build_v2.log; exit 2
    fi
  fi
  # ---- clock tree repair loop ----
  if [ $cts_restarted = 0 ] && [ -f $L/4_1_cts.tmp.log ]; then
    n=$(grep -cE '^\s+[0-9]+[+*]? +\|' $L/4_1_cts.tmp.log)
    if [ "$n" -ge "$STUCK_ITERS" ]; then
      last=$(grep -E '^\s+[0-9]+[+*]? +\|' $L/4_1_cts.tmp.log | tail -$STUCK_ITERS | awk -F'|' '{print $8}' | sort -u | wc -l)
      if [ "$last" -le 1 ]; then
        cts_restarted=1; say "CTS VERDICT: repair loop stuck for $STUCK_ITERS iterations; restarting the stage with SKIP_CTS_REPAIR_TIMING"
        grep -q 'SKIP_CTS_REPAIR_TIMING' $D/config.mk || printf '# 2026-10-06: stage watch found the clock-tree repair loop stuck on port paths\nexport SKIP_CTS_REPAIR_TIMING = 1\n' >> $D/config.mk
        for p in $(pgrep -x openroad); do c=$(tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null); case "$c" in *cts.tcl*) kill $p; say "killed cts openroad $p";; esac; done
        # the chain's make fails on the killed stage; relaunch the remaining flow from the placed database
        sleep 30; pgrep -f 'chain/shell_build.s[h]' >/dev/null || { say "relaunching shell_build.sh from clock tree"; ( setsid nohup bash $C/shell_build.sh >> $C/shell_build_v2.log 2>&1 < /dev/null & ); }
      fi
    fi
  fi
  # ---- detailed route ----
  f=$L/5_2_route.tmp.log
  if [ $drt_checked = 0 ] && [ -f $f ] && grep -q 'Start 4th optimization iteration' $f; then
    drt_checked=1
    v0=$(grep -E 'Completing 100%' $f | head -1 | grep -oE '[0-9]+ violations' | cut -d' ' -f1); v3=$(grep -E 'Completing 100%' $f | sed -n '4p' | grep -oE '[0-9]+ violations' | cut -d' ' -f1)
    say "route check: iteration 0 ${v0:-?} violations, iteration 3 ${v3:-?}"
    if [ -n "$v0" ] && [ -n "$v3" ] && [ $((v3 * 10)) -gt "$v0" ]; then say "ROUTE VERDICT: violations not converging; killing"; bash $C/kill_shell_build.sh >> $LOG 2>&1; echo "Scratchpad/shell: STOPPED BY STAGE WATCH: route not converging ($v0 -> $v3)" >> $C/shell_build_v2.log; exit 3; fi
  fi
done
