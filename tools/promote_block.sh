#!/bin/bash
# Promote a re-hardened block into its canonical directory, the one that mirrors the RTL hierarchy.
#
# The fast-library retries were built in a scratch tree (flow/slvt_blocks/<block>) so the original
# build stayed intact while they ran. Once a retry wins, the canonical directory should hold it:
# that is the directory the flow monitor lists and the one anyone reading the repository will open.
# The superseded build is moved aside rather than deleted, so a comparison is still possible.
#
# Usage: tools/promote_block.sh <block> [more blocks...]
set -uo pipefail
S=/home/sam/Geetus2.0/Systole
OLD=$S/flow/_superseded
promote() {
  local b=$1
  local src=$S/flow/slvt_blocks/$b
  local dst=$(find $S/flow/soc -maxdepth 4 -type d -name "$b" | head -1)
  [ -d "$src" ] || { echo "$b: no retry build at $src"; return 1; }
  [ -n "$dst" ] || { echo "$b: no canonical directory under flow/soc"; return 1; }
  # Judge "finished" by the finish report existing, not by the runner's closing line: a run that
  # completes its stages but exits untidily still produced a real, usable result.
  local dn=$(grep -oE '^export DESIGN_NAME *= *.*' $src/config.mk | sed 's/.*= *//')
  [ -f "$src/reports/asap7/$dn/base/6_finish.rpt" ] || { echo "$b: retry has not finished"; return 1; }
  # Read the design name from EACH side's own config. The directory name and the design name are
  # not the same thing (cluster_int64_v4 builds PEClusterInt64), and using the directory name to
  # find the old report made `was` come back empty, which let any build through the speed gate.
  local ddn=$(grep -oE '^export DESIGN_NAME *= *.*' $dst/config.mk 2>/dev/null | sed 's/.*= *//')
  ddn=${ddn:-$b}

  # Judge speed on the register-to-register number when it exists, not on the finish report.
  #
  # The finish report quotes the worst setup path of ANY kind, and for over half these blocks that
  # path starts or ends at a PORT, where it is set by the placeholder constants in block.sdc rather
  # than by the design. It is not merely noisy, it inverts: the 64x64's hand-built clock tree reads
  # 504 MHz on the finish report against the previous build's 546, while its register-to-register
  # period is 24.7 percent BETTER (1204.79 ps against 1501.57 ps). Gating on the finish report would
  # have thrown away the better build. tools/reg2reg_sweep.sh writes reg2reg.txt next to the block.
  meter_of() {
    local rep=$1/reg2reg.txt
    if [ -f "$rep" ]; then grep -oE 'reg2reg_fmax_mhz [0-9.]+' "$rep" | cut -d' ' -f2; return; fi
    grep -oE 'fmax = [0-9.]+' $1/6_finish.rpt 2>/dev/null | tail -1 | cut -d' ' -f3
  }
  local srep=$src/reports/asap7/$dn/base
  local drep=$dst/reports/asap7/$ddn/base
  local fmax=$(meter_of $srep)
  local was=$(meter_of $drep)
  local meter="finish report"
  [ -f "$srep/reg2reg.txt" ] && meter="register-to-register"
  local drc=$(grep -c 'violation type' $srep/5_route_drc.rpt 2>/dev/null)
  local drc_was=$(grep -c 'violation type' $drep/5_route_drc.rpt 2>/dev/null)

  # Violations: require clean, OR no worse than the build being replaced. An absolute zero gate is
  # right for a block that routes clean and wrong for one that only routes at all with
  # -allow_congestion; refusing to promote a faster build because it carries the SAME routing
  # problem as the one already there just keeps the slower build and the problem.
  if [ "${drc:-1}" != 0 ]; then
    if [ -z "$drc_was" ] || [ "$drc" -gt "$drc_was" ]; then
      echo "$b: $drc violations against ${drc_was:-0} already there, not promoting"; return 1
    fi
  fi
  if [ -n "$was" ]; then
    awk -v n="$fmax" -v o="$was" 'BEGIN{exit !(n+0 > o+0)}' || {
      echo "$b: $fmax MHz is not faster than the $was MHz already there ($meter), not promoting"
      return 1; }
  fi
  mkdir -p $OLD
  rm -rf $OLD/$b
  mkdir -p $OLD/$b
  for f in config.mk logs objects reports results run.log overnight.log summary.log; do
    [ -e "$dst/$f" ] && mv "$dst/$f" "$OLD/$b/"
  done
  for f in config.mk logs objects reports results run.log summary.log; do
    [ -e "$src/$f" ] && mv "$src/$f" "$dst/$f"
  done
  rmdir $src 2>/dev/null || mv $src $OLD/$b.retrydir
  local ghz="over 1 GHz"
  awk -v f="$fmax" 'BEGIN{exit !(f+0 > 1000)}' || ghz="under 1 GHz"
  printf "%-18s %s -> %s MHz (%s, %s), %s violations   (previous build kept at flow/_superseded/%s)\n" \
         "$b" "${was:-none}" "$fmax" "$ghz" "$meter" "$drc" "$b"
}
rc=0
for b in "$@"; do promote "$b" || rc=1; done
exit $rc
