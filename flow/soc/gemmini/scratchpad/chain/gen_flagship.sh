#!/bin/bash
# Regenerate the flagship RTL (SystoleFP8SaturnHierConfig) after a Chisel change; the flow's
# rtl/soc files are refreshed from its gen-collateral. Never `make run-binary`.
CHIPYARD=${CHIPYARD:-/home/sam/chipyard-saturn}
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd "$CHIPYARD" && source env.sh >/dev/null 2>&1
cd "$CHIPYARD/sims/verilator"
echo "FLAGSHIP ELAB START $(date)"; make CONFIG=SystoleFP8SaturnHierConfig verilog > /tmp/gen_flagship.log 2>&1; rc=$?
sed 's/\x1b\[[0-9;]*m//g' /tmp/gen_flagship.log | grep -E '\[error\]|error:' | grep -v 'error-device\|error0' | head -5
echo "FLAGSHIP ELAB END rc=$rc $(date)"
