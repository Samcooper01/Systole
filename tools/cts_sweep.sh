#!/bin/bash
# Sweep clock-tree-synthesis settings on an already-placed block, ranking them by the skew the
# stage reports. Only the CTS stage is re-run, so each trial costs a couple of minutes instead of
# the two hours a floorplan-to-route rebuild costs.
#
# Why the stage report is the right meter here: the C3's whole frequency problem is skew. Its
# critical register-to-register path spends 559.6 ps of its 1501.6 ps period waiting for the launch
# clock to catch up with the capture clock, against 537.0 ps of child clock-to-out and 408.2 ps of
# child setup, and 0.3 ps of actual wire between the two macros. The stage's estimated parasitics
# read about 2.2x pessimistic against the routed result (1208 ps estimated became 556 ps routed on
# the shipped build), but that factor is common to every trial, so the ranking still holds.
set -uo pipefail
D=${1:?usage: cts_sweep.sh <block dir> <trial name> <cts args...>}
NAME=${2:?trial name}
shift 2
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
DN=$(grep -oE '^export DESIGN_NAME *= *.*' "$D/config.mk" | sed 's/.*= *//')
RES=$D/results/asap7/$DN/base; REP=$D/reports/asap7/$DN/base; LOG=$D/logs/asap7/$DN/base

# Force the stage to actually re-run. ORFS keys off output mtimes, and a change that lives only in
# an environment variable leaves every output newer than every input, so the stage is skipped and
# the previous trial's report is read back as if it were this trial's.
rm -f $RES/4_*.odb $RES/4_*.sdc $REP/4_*.rpt $LOG/4_*.log $LOG/4_*.json

# Pass the hand-built-tree knobs as MAKE VARIABLES, not environment variables. A block's config.mk
# may set them with `export HTREE_PITCH_UM = 250`, and a makefile assignment beats the environment,
# so an env var is silently ignored and the trial quietly repeats the baseline. A make command-line
# variable beats both. This is the same trap as CTS_ARGS: the tell is a trial whose numbers are
# bit-identical to the previous one, which is why that is now checked below.
mkvars=""
for v in PRE_CTS_TCL HTREE_PITCH_UM HTREE_LEAF; do
  eval "val=\${$v:-}"
  [ -n "$val" ] && mkvars="$mkvars $v='$val'"
done

# PRE_CTS_TCL and the HTREE_* knobs are forwarded because a trial may be a hand-built clock tree
# rather than a setting; env -i would otherwise drop them and the trial would silently be a repeat
# of the baseline, which is exactly the failure this harness exists to avoid.
( env -i PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin HOME="$HOME" USER="${USER:-sam}" \
    TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 SHELL=/bin/bash \
    PRE_CTS_TCL="${PRE_CTS_TCL:-}" HTREE_PITCH_UM="${HTREE_PITCH_UM:-}" HTREE_LEAF="${HTREE_LEAF:-}" \
    bash -c "cd '$ORFS/flow' && source '$ORFS/env.sh' >/dev/null 2>&1 && \
             CTS_ARGS='$*' timeout 5400 make DESIGN_CONFIG='$D/config.mk' WORK_HOME='$D' \
             PYTHON_EXE=/usr/bin/python3 $mkvars cts" ) >> $D/cts_sweep.log 2>&1
rc=$?

if [ $rc -ne 0 ]; then printf "%-22s  FAILED (rc=%d)\n" "$NAME" $rc; exit 1; fi

# Re-analyse with the clock PROPAGATED, rather than trusting the stage report.
#
# ORFS makes the clock propagated as a side effect of running clock-tree synthesis. When the tree
# is hand-built and synthesis skips the net (CTS-0110), that never happens, and the stage's own
# worst-slack and minimum-period numbers come out of an IDEAL-clock analysis: zero insertion, zero
# skew, and byte-identical between two trees that are nothing alike. The skew report is still real,
# because it reports latencies either way, but the frequency is not. So measure it here.
libs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && \
       make DESIGN_CONFIG="$D/config.mk" print-WC_NLDM_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
mlibs=$(cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && \
       make DESIGN_CONFIG="$D/config.mk" print-SS_LIB_FILES 2>/dev/null | tail -1 | sed 's/^[^:]*: //')
odb=$RES/4_cts.odb; [ -f "$odb" ] || odb=$RES/4_1_cts.odb
sdc=$RES/4_cts.sdc; [ -f "$sdc" ] || sdc=$RES/3_place.sdc
sta=$(mktemp)
{
  echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"
  for lf in $libs $mlibs; do [ -f "$lf" ] && echo "read_liberty $lf"; done
  echo "read_db $odb"
  echo "read_sdc $sdc"
  echo "source $ORFS/flow/platforms/asap7/setRC.tcl"
  echo "estimate_parasitics -placement"
  echo "set_propagated_clock [all_clocks]"
  echo 'set c [lindex [all_clocks] 0]'
  echo 'puts "PROP_R2R [expr {[sta::find_clk_min_period $c 0]*1e12}]"'
  echo "report_clock_skew -setup"
  echo "exit"
} > $sta
out=$(env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 \
      bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && timeout 1800 openroad -exit -no_init $sta" 2>/dev/null)
rm -f $sta
r2r=$(echo "$out" | grep -oE 'PROP_R2R [0-9.]+' | tail -1 | cut -d' ' -f2)
pskew=$(echo "$out" | awk '/setup skew/{print $1; exit}')
fmax=$([ -n "$r2r" ] && awk -v p="$r2r" 'BEGIN{printf "%.1f", 1e6/p}' || echo "-")
skew=$(awk '/report_clock_skew/{p=1} p&&/setup skew/{print $1; exit}' $REP/4_cts_final.rpt)
src=$(awk '/report_clock_skew/{p=1} p&&/source latency/{print $1; exit}' $REP/4_cts_final.rpt)
wns=$(awk '/cts final report_wns/{getline;getline;print $3; exit}' $REP/4_cts_final.rpt)
lvl=$(grep -oE 'Max level of the clock tree: [0-9]+' $LOG/4_1_cts.log | tail -1 | grep -oE '[0-9]+$')
bufmax=$(grep -oE 'Maximum number of buffers in the clock path: [0-9]+' $LOG/4_1_cts.log | tail -1 | grep -oE '[0-9]+$')
bufmin=$(grep -oE 'Minimum number of buffers in the clock path: [0-9]+' $LOG/4_1_cts.log | tail -1 | grep -oE '[0-9]+$')
wlen=$(grep -oE 'Average sink wire length [0-9.]+' $LOG/4_1_cts.log | tail -1 | grep -oE '[0-9.]+$')
rsz=$(grep -oE 'Inserted [0-9]+ buffers in [0-9]+ nets' $LOG/4_1_cts.log | tail -1)
ht=$(grep -oE 'htree: [0-9]+ buffers' $LOG/4_1_cts.log | tail -1 | grep -oE '[0-9]+')
[ -n "$ht" ] && rsz="htree $ht + $rsz"
sig="$skew/$src/$r2r"
prev=$(cat "$D/.cts_last_sig" 2>/dev/null || true)
echo "$sig" > "$D/.cts_last_sig"
dup=""
[ -n "$prev" ] && [ "$sig" = "$prev" ] && dup="   <-- IDENTICAL to the previous trial: the setting probably never reached the tool"
printf "%-22s skew %8s  insert %9s  | propagated: skew %8s  reg2reg %9s ps  fmax %9s MHz  | %s%s\n" \
  "$NAME" "${skew:--}" "${src:--}" "${pskew:--}" "${r2r:--}" "${fmax:--}" "$rsz" "$dup"
# Keep this trial's clock reports so the winner can be inspected later.
mkdir -p $D/cts_trials/$NAME
cp -a $REP/4_cts_final.rpt $LOG/4_1_cts.log $D/cts_trials/$NAME/ 2>/dev/null
