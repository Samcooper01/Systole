#!/bin/bash
# Geometric pin-access gate: run it on a finished floorplan, BEFORE committing to a route.
#
# Detailed routing of a big rung costs hours, and a macro pin the router cannot reach fails it at
# the very end (DRT-0073). check_pin_access.py answers the same question from geometry in seconds.
# This wrapper exists because the runners were calling a path that did not exist, and the `|| true`
# around the call meant a missing gate looked exactly like a passing one.
#
# Usage: pin_gate.sh <work dir> <design name> <child LEF> [child master]
set -uo pipefail
ORFS=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
C=$(dirname "$(readlink -f "$0")")
D=$1; DES=$2; LEF=$3; MASTER=${4:-}
R=$D/results/asap7/$DES/base
ODB=$R/2_floorplan.odb
[ -f "$ODB" ] || { echo "pin_gate: no floorplan at $ODB"; exit 2; }
TMP=$(mktemp -d)
trap 'rm -rf $TMP' EXIT
echo "read_db $ODB
write_def $TMP/fp.def" > $TMP/w.tcl
( cd $ORFS/flow && $ORFS/tools/install/OpenROAD/bin/openroad -exit -no_init -no_splash $TMP/w.tcl ) >/dev/null 2>&1
[ -s "$TMP/fp.def" ] || { echo "pin_gate: could not write a DEF from $ODB"; exit 2; }
python3 $C/check_pin_access.py $TMP/fp.def $LEF $MASTER
