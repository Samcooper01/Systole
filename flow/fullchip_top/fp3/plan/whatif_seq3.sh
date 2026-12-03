#!/bin/bash
# Run what-if variants 3 and 4 one at a time, each in its own memory-limited unit.
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp3
MC=/home/sam/Geetus2.0/Systole/flow/fullchip_top/clocktree/sched/mincycle
BASE='io_tlb|io_busy|io_counter|io_flush|auto_id'
for v in 9 10 11 12; do
  case $v in 9) EXTRA='io_srams_write|io_acc_write|io_dma';; 10) EXTRA='io_srams_write|io_acc_write|io_dma|reset';; 11) EXTRA='io_srams_write|io_acc_write|io_dma|io_srams_read_[0-9]_resp|io_acc_read_resp';; 12) EXTRA='io_srams_write|io_acc_write|io_dma|io_srams_read_[0-9]_req|io_acc_read_req';; esac
  U=systole-fp3-whatif$v
  systemctl --user reset-failed $U 2>/dev/null
  systemd-run --user --unit=$U -p MemoryMax=40G bash -c "cd $P && SKIP='^($BASE|$EXTRA)' PRE=$P/plan/insert_spad_regs.tcl TAG=_whatif$v SMAX=400 KPER=5 CHUNK=500 TCL=plan/edges.tcl LOG=plan/edges_whatif$v.log bash run_tt_sta.sh"
  sleep 20
  while systemctl --user is-active --quiet $U; do sleep 20; done
  echo "variant $v unit result: $(systemctl --user show -p Result --value $U)"
  grep -E 'WHATIF|EDGES DONE|STA EXIT' $P/plan/edges_whatif$v.log
  if [ -s $P/plan/edges_whatif$v.tsv ]; then
    $MC $P/plan/edges_whatif$v.tsv $P/plan/sched_whatif$v.tsv > $P/plan/mincycle_whatif$v.log 2>&1
    head -8 $P/plan/mincycle_whatif$v.log
  else
    echo "variant $v: no edges file"; continue
  fi
  date '+%-I:%M %p'
done
