#!/bin/bash
# 2026-10-23 8:25 PM: partition_v2.sh, then every output whose content did not change gets its old timestamp back. ORFS
# rebuilds a stage whenever a source is newer, even when identical (a repartition made the macro build resynthesize and
# re-floorplan at 7:14 PM); a build in flight must not see untouched files move.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
SNAP=$C/partition_snap; rm -rf $SNAP; mkdir -p $SNAP
OUTS="$P10/AccumulatorSubsystem.v $P10/AccumulatorSubsystem_bb.v $P10/Scratchpad_partitioned.v $P10/Scratchpad_shell.v $C/shell_files_v2.f $C/accsub_files_v2.f $C/scratchpad_full_files.f"
for f in $OUTS; do cp -p $f $SNAP/$(basename $f); done
bash $C/partition_v2.sh; rc=$?
kept=0; changed=0
for f in $OUTS; do s=$SNAP/$(basename $f)
  if cmp -s $f $s; then touch -r $s $f; kept=$((kept+1)); else changed=$((changed+1)); echo "changed: $f"; fi; done
echo "PARTITION KEEP_TS: $kept unchanged (timestamps restored), $changed changed; rc=$rc"
exit $rc
