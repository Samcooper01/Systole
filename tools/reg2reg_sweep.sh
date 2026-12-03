#!/bin/bash
# Report every block's REGISTER-TO-REGISTER minimum period, at the slow (sign-off) corner.
#
# Why this exists: the flow's finish report quotes the worst setup path of any kind, and for over
# half of these blocks that path starts or ends at a PORT, so the number is set by the placeholder
# constants in block.sdc (70 ps input delay, 30 ps output delay, 0.54 load) rather than by the
# design. Three blocks report a port-to-port path with no logic in it at all. A results table whose
# rows mean different things is not a results table.
#
# sta::find_clk_min_period <clock> 0 is the same call write_corner_models.sh uses for the array
# rungs; the trailing 0 excludes port paths.
set -uo pipefail
S=/home/sam/Geetus2.0/Systole
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
NL=$ORFS/flow/platforms/asap7/lib
TMP=$(mktemp -d); trap 'rm -rf $TMP' EXIT
printf "%-26s %10s %10s %10s\n" "block" "finish" "slow" "typical"
printf -- "-%.0s" {1..66}; echo
while read -r p; do
  case "$p" in ''|'#'*) continue;; esac
  d=$S/flow/$p; b=$(basename "$p")
  dn=$(grep -oE '^export DESIGN_NAME *= *.*' "$d/config.mk" 2>/dev/null | sed 's/.*= *//') || continue
  [ -n "$dn" ] || continue
  RES=$d/results/asap7/$dn/base
  [ -f "$RES/6_final.odb" ] || continue
  vt=SLVT; grep -qE '^export ASAP7_USE_VT *= *SLVT' "$d/config.mk" || vt=RVT
  fin=$(grep -oE 'fmax = [0-9.]+' "$d/reports/asap7/$dn/base/6_finish.rpt" 2>/dev/null | tail -1 | cut -d' ' -f3)
  # Ask the flow for the slow-corner library list rather than reconstructing filenames: the names
  # encode dates and threshold flavours that differ per file, and a wrong guess fails silently.
  askmake(){ (cd $ORFS/flow && source $ORFS/env.sh >/dev/null 2>&1 && \
              make DESIGN_CONFIG="$d/config.mk" print-$1 2>/dev/null | tail -1 | sed 's/^[^:]*: //'); }
  # Slow is the sign-off corner; typical is the corner this project's 1 GHz target is stated at.
  # SS_LIB_FILES / TT_LIB_FILES already expand to the platform's worst-case / typical-case lists
  # PLUS any child-macro .lib the block adds (flow/common/asap7-mmmc.mk bridges the ASAP7 BC/WC/TC
  # names onto the ss/ff/tt corner names), so one variable per corner covers both.
  libs=$(askmake SS_LIB_FILES); [ -n "$libs" ] || libs=$(askmake WC_NLDM_LIB_FILES)
  libs_tt=$(askmake TT_LIB_FILES); [ -n "$libs_tt" ] || libs_tt=$(askmake TC_NLDM_LIB_FILES)
  # 2026-10-05: a block's own child macros (an SRAM, a hardened sub-block) come in through
  # ADDITIONAL_LIBS, and the platform fallback lists above do not include them. Without them every path
  # that starts or ends at such a macro is unconstrained and silently left out of the minimum period:
  # the AccumulatorSubsystem read 942 MHz typical while its SRAM-to-adder paths sat at 841.
  add_libs=$(askmake ADDITIONAL_LIBS)
  for lf in $add_libs; do case " $libs " in *" $lf "*) ;; *) libs="$libs $lf";; esac; case " $libs_tt " in *" $lf "*) ;; *) libs_tt="$libs_tt $lf";; esac; done
  [ -n "$libs" ] || { printf "%-26s %10s %10s   %s\n" "$b" "${fin:--}" "-" "no library list"; continue; }
  {
    echo "source $ORFS/flow/platforms/asap7/liberty_suppressions.tcl"
    for lf in $libs; do echo "read_liberty $lf"; done
    echo "read_db $RES/6_final.odb"
    # Older builds did not write 6_final.sdc; fall back to the latest stage constraints that exist.
    for s in 6_final 5_route 4_cts 3_place 2_floorplan 1_synth; do
      [ -f "$RES/$s.sdc" ] && { echo "read_sdc $RES/$s.sdc"; break; }
    done
    [ -f "$RES/6_final.spef" ] && echo "read_spef $RES/6_final.spef"
    echo "set_propagated_clock [all_clocks]"
    echo 'set c [lindex [all_clocks] 0]'
    echo 'set r2r [expr {[sta::find_clk_min_period $c 0]*1e12}]'
    # find_clk_min_period SKIPS every path under a multicycle exception (OpenSTA MinPeriodEndVisitor
    # requires multiCyclePath() == nullptr). A half-rate block (RTL patch 0002, LoopConv) puts all its
    # internal register paths under a 2-cycle rule, so without this step it would report only the
    # phase-bit paths: a fake, very high Fmax. A 2-cycle path meets period P when its delay fits in
    # 2P, so its minimum period is (current period - slack/2); the block needs the worse of the two.
    if grep -q 'set_multicycle_path' "$RES/6_final.sdc" 2>/dev/null; then
      cat <<'TCL'
set gated {}
foreach reg [all_registers] { if { ![regexp {^hr_(phase|ld_acc|st_acc|ex_acc)} [get_full_name $reg]] } { lappend gated $reg } }
set pe [lindex [find_timing_paths -from $gated -to $gated -sort_by_slack -group_path_count 1] 0]
set mc [expr {[get_property $c period] - [get_property $pe slack] / 2.0}]
puts "MULTICYCLE2 $mc"
if { $mc > $r2r } { set r2r $mc }
TCL
    fi
    echo 'puts "REG2REG $r2r"'
    echo "exit"
  } > $TMP/$b.tcl
  r=$(env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 \
      bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && timeout 900 openroad -exit -no_init $TMP/$b.tcl" 2>/dev/null \
      | grep -oE "REG2REG [0-9.]+" | tail -1 | cut -d' ' -f2)
  # Same script again with the typical-corner libraries swapped in.
  r_tt=""
  if [ -n "$libs_tt" ]; then
    sed "s|^read_liberty .*|@|" $TMP/$b.tcl | awk -v L="$libs_tt" '
      /^@/ { if (!done) { n=split(L,a," "); for (i=1;i<=n;i++) print "read_liberty " a[i]; done=1 } ; next }
      { print }' > $TMP/$b.tt.tcl
    r_tt=$(env -i PATH=/usr/local/bin:/usr/bin:/bin HOME="$HOME" TERM=dumb LANG=C.UTF-8 LC_ALL=C.UTF-8 \
        bash -c "source '$ORFS/env.sh' >/dev/null 2>&1 && timeout 900 openroad -exit -no_init $TMP/$b.tt.tcl" 2>/dev/null \
        | grep -oE "REG2REG [0-9.]+" | tail -1 | cut -d' ' -f2)
  fi
  if [ -n "$r" ]; then
    f=$(awk -v p="$r" 'BEGIN{printf "%.1f", 1e6/p}')
    # persist it next to the block so the monitor shows the real number instead of the finish
    # report's, which for over half these blocks is set by an I/O path rather than by logic
    out="$d/reports/asap7/$dn/base/reg2reg.txt"
    printf "reg2reg_period_ps %s\nreg2reg_fmax_mhz %s\n" "$r" "$f" > "$out"
    f_tt="-"
    if [ -n "$r_tt" ]; then
      f_tt=$(awk -v p="$r_tt" 'BEGIN{printf "%.1f", 1e6/p}')
      printf "reg2reg_tt_period_ps %s\nreg2reg_tt_fmax_mhz %s\n" "$r_tt" "$f_tt" >> "$out"
    fi
    printf "%-26s %10s %10s %10s\n" "$b" "${fin:--}" "$f" "$f_tt"
  else
    printf "%-26s %10s %10s   %s\n" "$b" "${fin:--}" "-" "no timing"
  fi
done < "${1:-$S/tools/monitor_blocks.txt}"
