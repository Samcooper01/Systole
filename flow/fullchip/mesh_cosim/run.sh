#!/bin/bash
# Build and run the Mesh co-simulation (Verilator). Log: /home/sam/Geetus2.0/Systole/flow/fullchip/mesh_cosim/cosim.log
source /home/sam/miniforge3/etc/profile.d/conda.sh; cd /home/sam/chipyard-saturn && source env.sh >/dev/null 2>&1
cd /home/sam/Geetus2.0/Systole/flow/fullchip/mesh_cosim; echo "COSIM BUILD START $(date '+%I:%M %p')" > cosim.log
/usr/bin/time -v verilator --binary --timing -j 8 -O1 -Wno-fatal -Wno-lint -Wno-style +define+RANDOMIZE_REG_INIT +define+NCYC=12000   --top-module tb -Mdir obj src/tb.sv src/GLD_*.sv src/HWM_* >> cosim.log 2>&1 || { echo "COSIM BUILD FAILED" >> cosim.log; exit 1; }
echo "COSIM RUN START $(date '+%I:%M %p')" >> cosim.log
./obj/Vtb >> cosim.log 2>&1; echo "COSIM END rc=$? $(date '+%I:%M %p')" >> cosim.log
