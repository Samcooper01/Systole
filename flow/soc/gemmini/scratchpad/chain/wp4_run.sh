#!/bin/bash
# wp4: patches 0019 and 0020, zero-writer fenced with the reader; (wp3 was: patch 0018 (pixel repeater response queue) + reader response on the right edge with the reader, TileLink
# crossbar and queues fenced beside the writer; full clean (the shell RTL changed); gated (2026-10-21)
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; D=$S/flow/_probe/Scratchpad_fake; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=$D/results/asap7/Scratchpad/base
LOG=$C/wp4_result.log; : > $LOG; : > $C/wp4_run.log
say(){ echo "$(date +'%I:%M:%S %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$D PYTHON_EXE=/usr/bin/python3 NUM_CORES=8 GPL_TIMING_DRIVEN=1 $2" >> $C/wp4_run.log 2>&1; }
orun(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 openroad -exit -no_init -no_splash $2"; }
err(){ grep -E 'ERROR|\] Error [12]|FENCE ERROR|no such variable' $C/wp4_run.log | grep -v RSZ-2005 | tail -4 | tee -a $LOG; }
say "WP4 START: full clean, synthesis, floorplan, io placement"
rm -rf $D/results $D/logs $D/reports $D/objects
mk 7200 $R/3_2_place_iop.odb; [ -f $R/3_2_place_iop.odb ] || { say "STOP: floorplan / io placement failed"; err; exit 1; }
say "synthesis + floorplan ok; repeater queue registers in the synthesized shell: $(grep -c 'rep_out_' $R/1_2_yosys.v 2>/dev/null)"
say "global placement with four fences"
mk 5400 $R/3_3_place_gp.odb; [ -f $R/3_3_place_gp.odb ] || { say "STOP: global placement failed"; err; exit 1; }
grep -E '^FENCE (mvin_rep|wr_chan|tl_chan|reader_r)|^UNFENCE' $C/wp4_run.log | tail -5 | tee -a $LOG
for f in mvin_rep wr_chan tl_chan reader_r; do grep -q "^FENCE $f.*: [1-9]" $C/wp4_run.log || { say "STOP: fence $f matched no cells"; exit 1; }; done
{ echo "read_db $R/3_3_place_gp.odb"; cat $C/wp4_where.tcl; } > $C/wp4_span_run.tcl
orun 600 $C/wp4_span_run.tcl > $C/wp4_span.log 2>&1
grep -E 'FLOPS' $C/wp4_span.log | tee -a $LOG
for g in write_dispatch_q mvin_scale_pixel_repeater; do
  read a b < <(grep "^$g FLOPS" $C/wp4_span.log | sed -E 's#.*y p5/p50/p95 = *([0-9.]+)/ *[0-9.]+/ *([0-9.]+).*#\1 \2#')
  if [ -z "$a" ] || ! awk -v a="$a" -v b="$b" 'BEGIN{exit !(a >= 700 && b <= 900)}'; then say "STOP: $g flops not in the channel (y p5-p95 $a-$b)"; exit 2; fi
done
read rx < <(grep "^reader FLOPS" $C/wp4_span.log | sed -E 's#.*x p5/p50/p95 = *([0-9.]+)/.*#\1#')
if [ -z "$rx" ] || ! awk -v a="$rx" 'BEGIN{exit !(a >= 790)}'; then say "STOP: reader flops not in the right strip (x p5 $rx)"; exit 2; fi
read zx < <(grep "^zero_writer_pixel_repeater FLOPS" $C/wp4_span.log | sed -E 's#.*x p5/p50/p95 = *([0-9.]+)/.*#\1#')
if [ -z "$zx" ] || ! awk -v a="$zx" 'BEGIN{exit !(a >= 790)}'; then say "STOP: zero-writer flops not with the reader (x p5 $zx)"; exit 2; fi
say "write path, pixel repeater (channel) and reader (right strip, x p5 $rx) in place; detailed placement"
mk 3600 "$R/3_place.odb $R/3_place.sdc"; [ -f $R/3_place.odb ] && [ -f $R/3_place.sdc ] || { say "STOP: detailed placement failed"; err; exit 1; }
say "placed; slow-corner gate"
D=$D bash $C/place_check.sh >> $LOG 2>&1
say "GATE DONE; congestion estimate"
if [ -f $C/rudy.tcl ]; then { echo "read_db $R/3_place.odb"; echo "set TAG wp4"; cat $C/rudy.tcl; } > $C/wp4_rudy_run.tcl; orun 3600 $C/wp4_rudy_run.tcl > $C/wp4_rudy.log 2>&1; grep -E '^RUDY' $C/wp4_rudy.log | tee -a $LOG; fi
{ libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && make DESIGN_CONFIG="$D/config.mk" print-SS_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
  ACC=$(grep -E '^ACC_ABS *= *' $D/config.mk | tail -1 | sed 's/.*= *//')
  echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"; for lf in $libs /home/sam/eda/srams_systole/mem_ext/mem_ext.lib $ACC/AccumulatorSubsystem_ss.lib; do echo "read_liberty $lf"; done
  echo "read_db $R/3_place.odb"; echo "read_sdc $R/3_place.sdc"; echo "source $ORFS/flow/platforms/asap7/setRC.tcl"; echo "estimate_parasitics -placement"; cat $C/wp2_analysis.tcl; } > $C/wp4_analysis_run.tcl
orun 2400 $C/wp4_analysis_run.tcl > $C/wp4_analysis.log 2>&1
grep -E '^(FAILING|FAM)' $C/wp4_analysis.log | head -10 | tee -a $LOG
sed -e '/^proc ps/,$d' $C/wp4_analysis_run.tcl > $C/wp4_causes_run.tcl; cat $C/wp3_rest2.tcl >> $C/wp4_causes_run.tcl
orun 2400 $C/wp4_causes_run.tcl > $C/wp4_causes.log 2>&1
grep -E '^(FAILING|CAUSE)' $C/wp4_causes.log | tee -a $LOG
say "WP4 DONE"
