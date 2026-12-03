#!/bin/bash
# 2026-10-24: patch 0028 (each scratchpad bank's "a move-in queue head writes this bank" from its own register) with
# 0011-0019, 0021-0027, vs the stock words. Same procedure as verify_0027.sh. Silence limit 35 min (2026-10-23 7:11 PM: the accumulate
# check prints 6 lines, ~7.5 min each on an idle machine; under load its second line came after the old 15 min limit).
# The simulator is built from the collateral AFTER rtl/patches/half_rate/hr_region.py (the register gating is a
# Verilog transform), through chipyard's sim_common_files override. Fail fast: a watcher compares the words as
# they print against the stock words and stops both runs on the first difference or after 15 minutes of silence.
S=/home/sam/Geetus2.0/Systole; CH=/home/sam/chipyard-saturn; CFG=SystoleAccCheckMvinBankConfig
P=$S/rtl/patches/0028-mvin-bank-local/proofs; O=$S/rtl/patches/0012-gemmini-scale-pipe/out; LOG=$S/flow/soc/gemmini/scratchpad/chain/patch0028.log
G=$CH/sims/verilator/generated-src/chipyard.harness.TestHarness.$CFG
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
say(){ echo "$(date '+%m-%d %I:%M %p') $*" | tee -a $LOG; }
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd $CH && source env.sh >/dev/null 2>&1; export JAVA_HEAP_SIZE=6G
cd $CH/sims/verilator
if [ "${SKIP_ELAB:-0}" != 1 ]; then
  say "0028 elab start"; make CONFIG=$CFG verilog > $P/elab.log 2>&1; rc=$?; say "0028 elab end rc=$rc"
  [ $rc -eq 0 ] || { sed 's/\x1b\[[0-9;]*m//g' $P/elab.log | grep -E '\[error\]|error:' | grep -v 'error-device\|error0' | head -6 | tee -a $LOG; exit 1; }
fi
rm -rf $G/hr_region
python3 $S/rtl/patches/half_rate/hr_region.py --filelist $G/sim_files.common.f --parent Scratchpad --enable hr_ce \
  --instances $INST --out-dir $G/hr_region --out-filelist $P/check_files_hr.f --manifest $P/check_region.txt 2>&1 | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "0028 STOP: the region transform refused"; exit 1; }
say "0028 build start"; make CONFIG=$CFG -j4 sim_common_files=$P/check_files_hr.f > $P/build.log 2>&1; say "0028 build end rc=$?"
[ -x $CH/sims/verilator/simulator-chipyard.harness-$CFG ] || { say "0028 STOP: no simulator"; exit 1; }
# the proof means nothing unless Verilator compiled the transformed files: its dependency file lists every input
grep -rqs --include='*__ver.d' 'hr_region/StreamReader.sv' $G || { say "0028 STOP: the simulator was not built from the transformed files"; exit 1; }
say "0028 checks start (about 85 min)"
w(){ grep -E '^(SPAD|ACC) ' $1 | grep -v 'CHECK DONE'; }
cp $O/sc.stock_parallel.words $P/scale_check.stock.words; w $O/acc_accumulate_check.SystoleAccCheckStockConfig.long.out > $P/acc_accumulate_check.stock.words
bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG scale_check 10800 & p1=$!
bash $S/rtl/patches/0012-gemmini-scale-pipe/proofs/run_one.sh $CFG acc_accumulate_check 10800 & p2=$!
# watcher: prefix comparison every minute
declare -A last cnt; for t in scale_check acc_accumulate_check; do last[$t]=$(date +%s); cnt[$t]=-1; done
while kill -0 $p1 2>/dev/null || kill -0 $p2 2>/dev/null; do
  sleep 60
  for t in scale_check acc_accumulate_check; do
    f=$O/$t.$CFG.long.out; [ -f $f ] || continue
    w $f > $P/$t.hr.partial; n=$(( $(wc -l < $P/$t.hr.partial) - 1 ))   # the last line may still be printing
    [ $n -lt 0 ] && n=0
    if ! head -n $n $P/$t.stock.words | cmp -s - <(head -n $n $P/$t.hr.partial); then
      say "0028 FAIL FAST: $t differs from stock within its first $n words"; diff <(head -n $n $P/$t.stock.words) $P/$t.hr.partial | head -4 | cut -c1-140 | tee -a $LOG
      pkill -P $p1; pkill -P $p2; kill $p1 $p2 2>/dev/null; exit 1
    fi
    [ "$n" != "${cnt[$t]}" ] && { last[$t]=$(date +%s); cnt[$t]=$n; }
    if grep -q 'RUN_ONE DONE' $f; then continue; fi
    if [ $(( $(date +%s) - ${last[$t]} )) -gt 2100 ]; then
      say "0028 FAIL FAST: $t printed nothing new for 35 minutes ($n words)"; pkill -P $p1; pkill -P $p2; kill $p1 $p2 2>/dev/null; exit 1
    fi
  done
done
ok=0; for t in scale_check acc_accumulate_check; do
  w $O/$t.$CFG.long.out > $P/$t.hr.words
  if [ -s $P/$t.hr.words ] && cmp -s $P/$t.hr.words $P/$t.stock.words; then say "VERIFY 0028 $t: IDENTICAL to stock ($(wc -w < $P/$t.hr.words) words)"; ok=$((ok+1)); else say "VERIFY 0028 $t: DIFFER or incomplete"; diff $P/$t.hr.words $P/$t.stock.words | head -3 | cut -c1-140 | tee -a $LOG; fi; done
[ $ok -eq 2 ] && say "VERIFY 0028 PASSED" || say "VERIFY 0028 FAILED"
