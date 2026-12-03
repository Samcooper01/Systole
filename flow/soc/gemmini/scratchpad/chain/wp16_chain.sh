#!/bin/bash
# wp16 (2026-10-23): wp15 plus the write issue queue as a non-pipe queue at half rate (proven 12:45 AM). Two seeds
# (the accumulator macro rebuild shares the machine). wp15 was: wp14 plus move-out bank reads issued on the bank's registered idle condition (read_idle).
# wp14 was: wp13 plus free-slot data writes outside the enable, the macro data-pin crossing
# exception, and one-entry move-out stages fenced by the writer (dma_read_top). wp13 was: wp12 plus the scaler-output queue at the macro's pins and read-pointer copies on the move-in
# queues. wp12 was: patch 0024 revised: one phase copy per region instance, inline queue and crossing; the
# bank write registers named and given the two-cycle crossing exception. Seeds 1-3, fences, MAX_PLACE_STEP_COEF 1.03
# (wp11: fences with the default step diverged on all three seeds).
# 2026-10-22: patch 0024 (the DMA engines at half rate, same clock): regen + repartition, macro-unchanged gate,
# fake libs renamed if the boundary names moved, the half-rate transform on the shell closure, synthesis +
# floorplan once, then three placement seeds side by side (wp16_seed.sh). The proof runs separately
# (verify_0024.sh). Times in 12-hour form.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
F=$S/flow/_probe/accsub_fake_abs_v3; D=$S/flow/_probe/Scratchpad_fake; T=$S/flow/_probe/pin_loop/wp16; B=$S/rtl/patches/0024-dma-half-rate/proofs/pre_partition
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts; R=$D/results/asap7/Scratchpad/base
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
LOG=$C/wp16_chain.log; : > $LOG; mkdir -p $T $B
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
mk(){ env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 bash -c "cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && timeout $1 make DESIGN_CONFIG=$D/config.mk WORK_HOME=$D PYTHON_EXE=/usr/bin/python3 NUM_CORES=16 GPL_TIMING_DRIVEN=1 $2" >> $C/wp16_synth.log 2>&1; }
[ -f $B/AccumulatorSubsystem.v ] || cp -p $P10/*.v $C/shell_files_v2.f $C/accsub_files_v2.f $B/
T0=$(date +%s); say "regen + repartition"
bash $C/partition_v2.sh > $C/partition_0024.log 2>&1
grep -q 'PARTITION V2 END' $C/partition_0024.log || { say "STOP: partition failed"; tail -5 $C/partition_0024.log | tee -a $LOG; exit 1; }
grep -E 'refreshed|added|ports \(|closure|0007' $C/partition_0024.log | tee -a $LOG
n=0; for f in $(cat $C/accsub_files_v2.f); do case $f in *Scratchpad_partitioned.v) continue;; esac; [ $(stat -c %Y $f) -ge $T0 ] && { say "  macro file changed: $f"; n=$((n+1)); }; done
python3 $C/macro_same.py $B/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v | tee -a $LOG
if [ $n -ne 0 ] || ! python3 $C/macro_same.py $B/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v | grep -q 'MACRO SAME' || ! grep -q '^1601 ports' $C/partition_0024.log; then say "STOP: the macro changed ($n files)"; exit 1; fi
say "macro unchanged; matching the fake macro's timing models to the boundary names"
for c in ss tt ff; do [ -f $F/AccumulatorSubsystem_${c}_pre0024.lib ] || cp -p $F/AccumulatorSubsystem_$c.lib $F/AccumulatorSubsystem_${c}_pre0024.lib
  python3 $S/tools/rename_lib_pins.py $B/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v $F/AccumulatorSubsystem_${c}_pre0024.lib $F/AccumulatorSubsystem_$c.lib | tail -1 | sed "s/^/$c: /" | tee -a $LOG; done
grep -q 'without a lib pin: 0; lib pins not in the new netlist: 0' <(python3 $S/tools/rename_lib_pins.py $B/AccumulatorSubsystem.v $P10/AccumulatorSubsystem.v $F/AccumulatorSubsystem_ss_pre0024.lib /dev/null 2>&1) || { say "STOP: lib pins do not match the new boundary"; exit 1; }
python3 $C/pinmap_wp6.py $P10/AccumulatorSubsystem.v $P10/AccumulatorSubsystem_bb.v $T/map_in.txt | head -1 | tee -a $LOG
python3 $S/tools/fake_abstract.py $F/AccumulatorSubsystem_coarse_1015.lef $F/AccumulatorSubsystem_coarse.lef 1.0 $P10/AccumulatorSubsystem_bb.v $T/map_in.txt > $T/fake.log 2>&1 && cp $F/AccumulatorSubsystem_coarse.lef $T/ || { say "STOP: fake abstract failed"; exit 1; }
say "the half-rate region on the shell closure"
rm -rf $S/rtl/patches/0024-dma-half-rate/shell_rtl
python3 $S/rtl/patches/half_rate/hr_region.py --filelist $C/shell_files_v2.f --parent Scratchpad --enable hr_ce --instances $INST \
  --out-dir $S/rtl/patches/0024-dma-half-rate/shell_rtl --out-filelist $C/shell_files_hr.f --manifest $S/rtl/patches/0024-dma-half-rate/shell_region.txt 2>&1 | grep -v '^note:' | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the region transform refused"; exit 1; }
cp $C/shell_files_hr.f $D/files.f
python3 $S/rtl/patches/half_rate/hr_macro_pins.py $P10/AccumulatorSubsystem.v $D/hr_macro_data_pins.txt | tee -a $LOG
[ $(grep -c . $D/hr_macro_data_pins.txt) -gt 500 ] || { say "STOP: the macro data-pin list is short"; exit 1; }
sed -i "s#^export SDC_FILE = .*#export SDC_FILE = $D/probe_hr.sdc#" $D/config.mk
grep -q "probe_hr.sdc" $D/config.mk && grep -q 'fences_v4.tcl' $D/config.mk || { say "STOP: probe config not set"; exit 1; }
say "synthesis + floorplan (full clean: the shell RTL changed)"
rm -rf $D/results $D/logs $D/reports $D/objects; : > $C/wp16_synth.log
mk 7200 $R/3_2_place_iop.odb; [ -f $R/3_2_place_iop.odb ] || { say "STOP: synthesis / floorplan / io placement failed"; grep -E 'ERROR|Error' $C/wp16_synth.log | tail -4 | tee -a $LOG; exit 1; }
grep -h 'HALF RATE REGION' $D/logs/asap7/Scratchpad/base/1_synth.log | tee -a $LOG
nreg=$(grep -h 'HALF RATE REGION total' $D/logs/asap7/Scratchpad/base/1_synth.log | tail -1 | awk '{print $(NF-1)}')
nk=$(grep -h 'HALF RATE REGION' $D/logs/asap7/Scratchpad/base/1_synth.log | grep -vc total)
[ -n "$nreg" ] && [ "$nreg" -gt 10000 ] && [ "$nk" -ge 20 ] || { say "STOP: the region constraint found $nreg registers in $nk groups (expected 15 instances + 5 inline queues)"; exit 1; }
grep -h "HALF RATE CROSSING bank write registers" $D/logs/asap7/Scratchpad/base/1_synth.log | tee -a $LOG
grep -h "HALF RATE CROSSING macro data pins" $D/logs/asap7/Scratchpad/base/1_synth.log | tee -a $LOG
grep -q "macro data pins: [0-9]* ports, [1-9]" $D/logs/asap7/Scratchpad/base/1_synth.log || { say "STOP: the macro data-pin exception was not applied"; exit 1; }
grep -q "bank write registers: [1-9]" $D/logs/asap7/Scratchpad/base/1_synth.log || { say "STOP: the bank write registers were not found"; exit 1; }
grep -c "enable hr_ce_" $S/rtl/patches/0024-dma-half-rate/shell_region.txt | grep -qx 12 || { say "STOP: not every region instance has its own enable"; exit 1; }
say "synthesis + floorplan ok; three placement seeds side by side"
for s in 1 2; do  # fenced, smaller placer step; two seeds while the macro rebuild runs
  avail=$(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo)
  if [ "$avail" -lt 16 ]; then say "seed $s waits: $avail GB available"; while [ $(awk '/MemAvailable/{print int($2/1048576)}' /proc/meminfo) -lt 16 ]; do sleep 60; done; fi
  PROBE=wp16 setsid nohup bash $C/wp11_seed.sh $s phi > $C/wp16_s${s}phi.out 2>&1 < /dev/null &
  say "seed $s launched (pid $!)"; sleep 120
done
say "CHAIN DONE (seeds running; results in wp16_s<seed>_result.log)"
