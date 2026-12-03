#!/bin/bash
# 2026-10-21: after the 0018 check model's elaboration (one sbt at a time), regenerate the flagship with
# patch 0018 and repartition; then report what moved at the macro boundary.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition; LOG=$C/patch0018.log
say(){ echo "$(date +%m-%d_%I:%M%p) $*" | tee -a $LOG; }
until grep -qE '0018 elab end' $LOG 2>/dev/null; do sleep 30; done
grep -q '0018 elab end rc=0' $LOG || { say "REGEN STOP: the check model did not elaborate"; exit 1; }
say "flagship regen + repartition start"
bash $C/partition_v2.sh > $C/partition_0018.log 2>&1
grep -q 'PARTITION V2 END' $C/partition_0018.log || { say "REGEN STOP: partition failed"; tail -5 $C/partition_0018.log | tee -a $LOG; exit 1; }
grep -E 'refreshed|closure|added' $C/partition_0018.log | tee -a $LOG
grep -c 'Queue2_PixelRepeaterResp\|rep_out' $P10/Scratchpad_shell.v | sed 's/^/shell refs to the repeater queue: /' | tee -a $LOG
say "REGEN DONE"
