#!/bin/bash
# 2026-10-24 night: turn the routed AccumulatorSubsystem_0025 into the macro directory the shell reads (ACC_ABS):
#   1. tools/export_macro.sh: per-corner timing models (one session per corner, the FakeRAM banks' library as the
#      child), the detailed abstract with grown landing pads, carved and coarsened;
#   2. the abstract and the three models renamed from the build's port names (the 0027 pre-partition snapshot) to
#      the current partition's (tools/rename_lef_pins.py, tools/rename_lib_pins.py: by internal connection), with the
#      pin positions checked against the pin plan the build was made from (fake v6 renamed the same way);
#   3. the layout, the current netlist's boundary signature, and the budget file the wp chains check for.
# Usage: prep_real_macro.sh [skip-export]
set -o pipefail
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; T=$S/tools
A=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_0025; R=$A/results/asap7/AccumulatorSubsystem/base
OLD=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v; NEW=$S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v
N=$S/flow/_probe/accsub_real_0025; LOG=$C/prep_real_macro.log
say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
[ -f $R/6_final.odb ] && [ -f $R/6_final.gds ] || { say "STOP: the macro has no final layout"; exit 1; }
python3 $C/macro_same.py $OLD $NEW | grep -q 'MACRO SAME' || { say "STOP: the current macro netlist differs from the one built"; exit 1; }
if [ "${1:-}" != skip-export ]; then
  mkdir -p $A/sram_libs
  for c in ss tt ff; do ln -sf /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib $A/sram_libs/mem_0_bank_ext_$c.lib; done
  say "export (corner models, abstract, carve, coarsen)"
  bash $T/export_macro.sh $A $A/sram_libs/mem_0_bank_ext > $C/prep_real_macro_export.log 2>&1 || { say "STOP: export failed"; tail -5 $C/prep_real_macro_export.log | tee -a $LOG; exit 1; }
  grep -E 'exported|min period|FAILED' $C/prep_real_macro_export.log | tail -4 | tee -a $LOG
fi
for f in AccumulatorSubsystem_coarse.lef AccumulatorSubsystem_ss.lib AccumulatorSubsystem_tt.lib AccumulatorSubsystem_ff.lib; do
  [ -s $R/$f ] || { say "STOP: export did not write $f"; exit 1; }; done
rm -rf $N; mkdir -p $N/map
cd $T
python3 rename_lef_pins.py $OLD $NEW $S/flow/_probe/accsub_fake_abs_v6/AccumulatorSubsystem_coarse.lef $N/map/plan_v6_renamed.lef > /dev/null
python3 rename_lef_pins.py $OLD $NEW $R/AccumulatorSubsystem_coarse.lef $N/AccumulatorSubsystem_coarse.lef $N/map/plan_v6_renamed.lef | tee -a $LOG
[ ${PIPESTATUS[0]} -eq 0 ] || { say "STOP: the abstract's pins do not all map, or do not sit where the build's pin plan put them"; exit 1; }
for c in ss tt ff; do
  python3 rename_lib_pins.py $OLD $NEW $R/AccumulatorSubsystem_$c.lib $N/AccumulatorSubsystem_$c.lib > $N/map/rename_$c.txt 2>&1
  grep -E 'ports renamed|without a lib pin' $N/map/rename_$c.txt | sed "s/^/$c: /" | tee -a $LOG
  grep -q 'new netlist pins without a lib pin: 0;' $N/map/rename_$c.txt || { say "STOP: the $c model lacks pins of the current netlist"; exit 1; }
done
ln -sf $R/6_final.gds $N/6_final.gds
cp $S/flow/_probe/accsub_fake_abs_v8/macro_budget.sdc $N/macro_budget.sdc
python3 - $NEW $N/boundary_signature.txt <<'EOF'
import sys
from rename_lib_pins import port_to_internal
p, m = port_to_internal(sys.argv[1])
open(sys.argv[2], 'w').write(''.join('%s %s\n' % (k, ','.join(sorted(v))) for k, v in sorted(m.items())))
print('signature: %d ports' % len(m))
EOF
python3 check_boundary_signature.py $N/boundary_signature.txt $NEW | tee -a $LOG
say "REAL MACRO DIRECTORY READY: $N"
