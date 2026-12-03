#!/bin/bash
# 2026-10-31 10:35 AM: an abstract of the routed v11e macro with (almost) no obstruction bloat, to check the frozen shell
# against the macro's REAL metal. The export's detailed abstract uses write_abstract_lef's default bloat_factor 10,
# which widens every obstruction (e.g. a via landing at y 0.912-0.936 became 0.912-0.986, over a shell wire legally
# 0.024 um away); the macro's own route kept true spacing to the shell (keep-outs). Verification only: the exported
# macro directory is not changed. The Tcl wrapper rejects 0 (and the factor is an integer); the writer widens each shape
# by factor x pitch, merges, and shrinks back, which FILLS every gap narrower than 2 x factor x pitch (shell wires running
# between two macro shapes then read as overlaps), so the internal command is called with 0.
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
LOG=$C/wp35e_chain.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
SP=$C/v11e_exact; mkdir -p $SP
printf "read_db $R/6_final.odb\nord::write_abstract_lef_cmd $SP/AccumulatorSubsystem_exact_build.lef 0 0\nexit\n" > $SP/write.tcl
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $SP/write.tcl" > $SP/write.log 2>&1
[ -s $SP/AccumulatorSubsystem_exact_build.lef ] || { say "STOP: no exact abstract"; tail -3 $SP/write.log; exit 1; }
(cd $S/tools && python3 rename_lef_pins.py $S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v $S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v $SP/AccumulatorSubsystem_exact_build.lef $C/AccumulatorSubsystem_exactv11e.lef) | tee -a $LOG
say "the shell's routing against the v11e macro's real metal (unbloated abstract)"
T=$C/shell_realv11_drc.tcl
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME DRC_DB=$S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb DRC_SWAP_LEF=$C/AccumulatorSubsystem_exactv11e.lef DRC_MARGIN=10 DRC_RPT=$C/shell_exactv11e_drc.rpt bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $T" > $C/shell_exactv11e_drc.log 2>&1
grep -E '^DRC|ERROR' $C/shell_exactv11e_drc.log | tee -a $LOG
grep '^violation type' $C/shell_exactv11e_drc.rpt | sort | uniq -c | sort -rn | head -6 | tee -a $LOG
echo "involving the macro: $(grep -c 'acc_subsystem' $C/shell_exactv11e_drc.rpt)" | tee -a $LOG
(cd $S/tools && python3 $C/pin_end_samenet.py $C/shell_exactv11e_drc.rpt /dev/null $S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final.def $R/6_final.def $S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v $S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v) 2>&1 | tee -a $LOG
say "EXACT CHECK DONE"
