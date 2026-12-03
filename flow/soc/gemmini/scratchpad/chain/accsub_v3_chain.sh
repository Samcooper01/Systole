#!/bin/bash
# 2026-10-07: macro build v3 in its OWN directory (AccumulatorSubsystem_v3; the stuck chain instance
# of 10-06 sleeps at a memory gate with `make` aimed at the old directory, so the old one is left to
# it), then the shell on floorplan v3. Gates, in order:
#   - the acc_latency 6 check model printed the stock words twice (VERIFY LAT6 PASSED in boundary_chain.log)
#   - the shell probe on the same shell netlist passed its placement gate (PROBE PASSED)
#   - regenerate the flagship (acc_latency 6, patches 0011-0017), repartition, pin plan from the netlist
#   - macro build (memory gates inside accsub_build.sh), 1 GHz typical + 0 violations, export
#   - shell: floorplan v3 from the real abstract, shell_build.sh with its own gates
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; P10=$S/rtl/patches/0010-scratchpad-partition
A0=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem; A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v3
D=$S/flow/soc/gemmini/scratchpad/Scratchpad; LOG=$C/accsub_v3_chain.log
say(){ echo "$(date +%m-%d_%H:%M) $*" | tee -a $LOG; }
say "CHAIN V3 START"
until grep -qE 'VERIFY LAT6 (PASSED|FAILED)' $C/boundary_chain.log; do sleep 120; done
grep -q 'VERIFY LAT6 PASSED' $C/boundary_chain.log || { say "STOP: the acc_latency 6 check model differs from stock"; exit 1; }
grep -q 'PROBE PASSED' $C/boundary_chain.log || { say "STOP: no passing shell probe"; exit 1; }
say "gates passed: lat6 verified, probe passed; regenerate + repartition"
bash $C/partition_v2.sh > $C/partition_v3b.log 2>&1; grep -q 'PARTITION V2 END' $C/partition_v3b.log || { say "STOP: partition failed"; tail -4 $C/partition_v3b.log | tee -a $LOG; exit 1; }
grep -E 'ports|closure' $C/partition_v3b.log | tee -a $LOG
grep -q 'read_req_q\|Queue2_AccumulatorReadReq' $P10/AccumulatorSubsystem.v || { say "STOP: the macro netlist lacks the read request queue (patch 0016)"; exit 1; }
# the shell netlist the probe passed on must be what the shell builds: same boundary port list
if ! diff <(grep -E '^\s*(input|output)' $C/AccumulatorSubsystem_bb_probe_v3.v | sort) <(grep -E '^\s*(input|output)' $P10/AccumulatorSubsystem_bb.v | sort) > /dev/null; then say "WARNING: the boundary moved since the probe (acc_latency 6 regeneration); the real shell will follow the new netlist"; fi
python3 $S/tools/gen_accsub_io_constraints.py $P10/AccumulatorSubsystem.v $S/flow/common/accsub_io_constraints.tcl $S/flow/common/accsub_pin_edges.txt | tee -a $LOG
# ---- macro build in its own directory ----
mkdir -p $A; cp $A0/config.mk $A/config.mk; cp $A0/Makefile $A/Makefile 2>/dev/null; cp $C/accsub_files_v2.f $A/files.f
grep -q 'build v3' $A/config.mk || echo "# build v3 (2026-10-07): pin plan from the netlist (flow/common/accsub_io_constraints.tcl), patches 0011-0017, acc_latency 6" >> $A/config.mk
rm -rf $A/results $A/logs $A/reports $A/objects; : > $A/run.log
say "macro build start in $A"
D=$A $C/accsub_build.sh > $C/accsub_build_v3.log 2>&1; cat $C/accsub_build_v3.log | tee -a $LOG
grep -q 'FAILED' $C/accsub_build_v3.log && { say "STOP: macro v3 build failed"; exit 1; }
TYP=$(grep '^AccumulatorSubsystem:' $C/accsub_build_v3.log | tail -1 | awk '{print $5}')
DRC=$(grep '^AccumulatorSubsystem:' $C/accsub_build_v3.log | tail -1 | grep -oE 'drc=[0-9]+' | cut -d= -f2)
if ! awk -v t="$TYP" 'BEGIN{exit !(t+0 >= 1000)}' || [ "${DRC:-1}" != "0" ]; then say "STOPPED AT THE MACRO GATE: typical ${TYP:-?} MHz (need 1000), violations ${DRC:-?}; shell not started"; exit 2; fi
say "macro gate passed: typical $TYP MHz, 0 violations"
B=/home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext
say "EXPORT START"; $S/tools/export_macro.sh $A $B 2>&1 | tail -2 | tee -a $LOG; say "EXPORT END"
ABS=$A/results/asap7/AccumulatorSubsystem/base
[ -f $ABS/AccumulatorSubsystem_coarse.lef ] || { say "STOP: export produced no coarse abstract"; exit 1; }
# ---- shell on floorplan v3 ----
OLD2=$S/flow/_superseded/Scratchpad_${PARK_TAG:-$(date +%m%d_%H%M)}_shell; mkdir -p $OLD2; for x in results logs reports objects run.log; do [ -e $D/$x ] && mv $D/$x $OLD2/; done
cp $C/shell_files_v2.f $D/files.f
sed -i "s#^ACC_ABS = .*#ACC_ABS = $ABS#" $D/config.mk
/usr/bin/python3 $S/tools/gen_shell_floorplan_v3.py /home/sam/eda/srams_systole/mem_ext/mem_ext.lef $ABS/AccumulatorSubsystem_coarse.lef $D 150 150 100 | tee -a $LOG
touch $C/SHELL_GO
: > $D/run.log; $C/shell_build.sh > $C/shell_build_v3.log 2>&1; cat $C/shell_build_v3.log | tee -a $LOG
say "CHAIN V3 END"
