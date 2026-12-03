#!/bin/bash
# Work through a list of block retries a few at a time, promoting each winner as it lands.
#
# Run one at a time and the machine idles; run all of them and the big routes fight for memory
# with whatever rung of the array is building. Three at a time keeps both busy without thrashing,
# and the queue survives blocks that fail: a failure is logged and the next one starts.
#
# Usage: tools/retry_queue.sh <block> [block ...]
set -uo pipefail
S=/home/sam/Geetus2.0/Systole
Q=$S/flow/slvt_blocks/queue.log
# A block that already closes at 1 GHz is done. Re-running it costs machine time that a block
# still short of 1 GHz needs, and a second measurement of a block that already passed changes
# nothing. Checked against the canonical build, so it holds however the queue is invoked.
closed_at_1ghz() {
  local b=$1
  local can=$(find $S/flow/soc -maxdepth 4 -type d -name "$b" | head -1)
  [ -n "$can" ] || return 1
  local dn=$(grep -oE '^export DESIGN_NAME *= *.*' $can/config.mk 2>/dev/null | sed 's/.*= *//')
  local f=$(grep -oE 'fmax = [0-9.]+' $can/reports/asap7/$dn/base/6_finish.rpt 2>/dev/null | tail -1 | cut -d' ' -f3)
  [ -n "$f" ] && awk -v f="$f" 'BEGIN{exit !(f+0 >= 1000)}'
}

run_one() {
  local b=$1
  if closed_at_1ghz $b; then
    echo "[$(date '+%F %T')] skip  $b (already closes at 1 GHz)" >> $Q
    return 0
  fi
  # Memory gate. A rung of the array can be routing at the same time and those runs peak in the
  # tens of gigabytes; starting a synthesis into 8 GB free is how both jobs die instead of one.
  local w=0
  # 26 GB, not 14. The gate has to cover what the job GROWS to, not what it needs to start:
  # LoopConv started comfortably at 14 GB free, climbed to 22.4 GB during detailed routing while a
  # rung of the array held 22 GB of its own, and the kernel killed it 14 minutes in.
  until [ "$(free -g | awk '/Mem:/{print $7}')" -ge 26 ] || [ $w -ge 240 ]; do sleep 60; w=$((w+1)); done
  echo "[$(date '+%F %T')] start $b (free $(free -g | awk '/Mem:/{print $7}')g)" >> $Q
  bash $S/flow/common/harden_block.sh $S/flow/slvt_blocks/$b >/dev/null 2>&1
  local dn=$(grep -oE '^export DESIGN_NAME *= *.*' $S/flow/slvt_blocks/$b/config.mk | sed 's/.*= *//')
  local line=$(grep -oE 'period_min = [0-9.]+ fmax = [0-9.]+' \
                 $S/flow/slvt_blocks/$b/reports/asap7/$dn/base/6_finish.rpt 2>/dev/null | tail -1)
  echo "[$(date '+%F %T')] end   $b ${line:-no result}" >> $Q
  $S/tools/promote_block.sh $b >> $Q 2>&1
}
export -f run_one
export S Q
printf '%s\n' "$@" | xargs -P 3 -I{} bash -c 'run_one {}'
echo "[$(date '+%F %T')] queue finished" >> $Q
