#!/bin/bash
# 2026-10-31 12:20 PM: the frozen shell's routing against the routed macro's REAL metal. The export's abstract
# (detailed_abstract.tcl -> write_abstract_lef default bloat_factor 10) widens, merges and shrinks back every obstruction,
# which fills gaps under 2 x 10 x pitch, so shell wires legally between two macro shapes read as overlaps. Here: an
# abstract with zero widening (ord::write_abstract_lef_cmd ... 0 0; the Tcl wrapper refuses 0), renamed to the shell's
# names, cropped to 12 um from the edges (the shell's metal inside the macro reaches 8.3 um; the full abstract has ~38 M
# rectangles and the check took over an hour), then drt::check_drc in the macro's box and the same-net classification.
# Pin-tip end-of-line flags where the macro's own wire meets its pin are an abstract artifact (two objects, one net).
# Usage: exact_shell_check.sh <tag>
TAG=$1
S=/home/sam/Geetus2.0/Systole; C=$S/flow/soc/gemmini/scratchpad/chain; ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
R=$S/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
OLD=$S/rtl/patches/0027-mvout-req-registered/pre_partition/AccumulatorSubsystem.v; NEW=$S/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem.v
LOG=$C/wp35e_chain.log; say(){ echo "$(date +'%I:%M %p') $*" | tee -a $LOG; }
SP=$C/exact_$TAG; mkdir -p $SP
printf "read_db $R/6_final.odb\nord::write_abstract_lef_cmd $SP/build.lef 0 0\nexit\n" > $SP/write.tcl
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $SP/write.tcl" > $SP/write.log 2>&1
[ -s $SP/build.lef ] || { say "STOP: no zero-widening abstract"; exit 1; }
(cd $S/tools && python3 rename_lef_pins.py $OLD $NEW $SP/build.lef $SP/shellnames.lef) | tee -a $LOG
python3 - $SP/shellnames.lef $C/AccumulatorSubsystem_exact$TAG.lef <<'PYEOF' | tee -a $LOG
import re,sys
src,dst=sys.argv[1:3]; t=open(src).read()
S=float(re.search(r'SIZE\s+([\d.]+)\s+BY',t).group(1)); BAND=12.0
i=t.index('\n  OBS'); j=t.index('\n  END',i+5); out=[]; kept=drop=0
for line in t[i:j].split('\n'):
    m=re.match(r'(\s*)RECT\s+([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s+([-\d.]+)\s*;',line)
    if m:
        x0,y0,x1,y1=map(float,m.groups()[1:])
        if x0>BAND and y0>BAND and x1<S-BAND and y1<S-BAND: drop+=1; continue
        kept+=1
    out.append(line)
open(dst,'w').write(t[:i]+'\n'.join(out)+t[j:])
print('BAND CROP: %d obstruction rectangles kept within %.0f um of the edges, %d interior dropped' % (kept,BAND,drop))
PYEOF
rm -f $SP/build.lef $SP/shellnames.lef
say "the shell's routing against the macro's real metal ($TAG, zero widening, edge band)"
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME DRC_DB=$S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb DRC_SWAP_LEF=$C/AccumulatorSubsystem_exact$TAG.lef DRC_MARGIN=10 DRC_RPT=$C/shell_exact${TAG}_drc.rpt bash -c "source $ORFS/env.sh >/dev/null 2>&1 && openroad -exit -no_init -no_splash $C/shell_realv11_drc.tcl" > $C/shell_exact${TAG}_drc.log 2>&1
grep -E '^DRC|ERROR' $C/shell_exact${TAG}_drc.log | tee -a $LOG
python3 - $C/shell_exact${TAG}_drc.rpt $C/shell_fakev11_drc.rpt <<'PYEOF' | tee -a $LOG
import re,sys,collections
def load(f): return re.findall(r'violation type: (.*?)\n\tsrcs: (.*?)\n\tbbox = \(([\d.]+), ([\d.]+)\) - \(([\d.]+), ([\d.]+)\) on Layer (\S+)',open(f).read())
v=load(sys.argv[1]); bk={(t,a,b,c,d,l) for t,s,a,b,c,d,l in load(sys.argv[2])}
MX0=208.032
tip=[x for x in v if x[0]=='Lef58EolKeepOut' and 'acc_subsystem' in x[1] and min(abs(min(float(x[2])-MX0, 689.233-(float(x[4])-MX0))-dep) for dep in (0.8,0.2))<0.05]
rest=[x for x in v if x not in tip]; base=[x for x in rest if (x[0],)+x[2:] in bk]; new=[x for x in rest if (x[0],)+x[2:] not in bk]
print('EXACT %d violations: %d pin-tip end-of-line (own wire meets its pin: abstract artifact), %d also in the fake-outline baseline, %d new' % (len(v),len(tip),len(base),len(new)))
for k,n in collections.Counter((x[0],x[6],'macro' if 'acc_subsystem' in x[1] else 'shell only') for x in new).most_common(): print('EXACT NEW',n,k)
PYEOF
(cd $S/tools && python3 $C/pin_end_samenet.py $C/shell_exact${TAG}_drc.rpt /dev/null $S/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final.def $R/6_final.def $OLD $NEW) 2>&1 | grep -v 'Lef58EolKeepOut.*same net' | sed 's/^/EXACT CLASS /' | tee -a $LOG
# the macro wire involved ending on its own pin = merged metal, no corner / line end: artifact (2026-10-31 v11f: 9 of 10)
(cd $S/tools && python3 $C/own_pin_end_check.py $C/shell_exact${TAG}_drc.rpt $C/shell_fakev11_drc.rpt $S/flow/_probe/accsub_real_v11/AccumulatorSubsystem_coarse.lef $R/6_final.def) 2>&1 | tee -a $LOG
say "EXACT CHECK $TAG DONE"
