#!/bin/bash
# 2026-11-18, chip top (fp6): detailed route of the global-routed top (5_1_grt.odb from route/grt_lean.tcl). Runs alone
# on the machine (gate on available memory). The power rails' Metal 1 to Metal 2 via cuts (502 million) are hidden from
# the router and put back before the database is written (route/pdn_v1.tcl, route/post_drt.tcl). Antenna repair is
# skipped. The router saves a snapshot after every iteration (route/pre_drt.tcl); only the two newest are kept.
# Tool memory is sampled every 30 s into run_drt_mem.log. DRT_ITERS caps the repair iterations. TA_PANEL_GCELLS=5 narrows
# the track assignment panels (attempt 1 ran out of memory there: every power rail crossing a 76 um panel cost 2,100
# cost entries per worker, 8 workers at once).
# Attempt 3 on: own script route/drt_lean.tcl (the flow's guide check held 12 GB of global router grid for the whole run)
# and 24 threads (each routing worker thread holds about 0.3 to 0.4 GB while it works).
P=/home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6; R=$P/results/asap7/ChipTop/base
[ -s $R/5_1_grt.odb ] || { echo "drt STOP: no global route database" >> $P/status.log; exit 1; }
avail=$(awk '/MemAvailable/ {print int($2/1048576)}' /proc/meminfo)
[ $avail -ge 48 ] || { echo "drt STOP: only $avail GB available, need 48" >> $P/status.log; exit 1; }
rm -f $R/5_2_route.odb $R/5_2_route_raw.odb; rm -rf $R/drt_snap
( while sleep 30; do
    echo "$(date '+%I:%M:%S %p') $(ps -C openroad -o rss= | awk '{s+=$1} END {printf "%.1f GB", s/1048576}') | $(tail -1 $P/run_drt.log | cut -c1-90)"
    ls -t $R/drt_snap/drt_iter*.odb 2>/dev/null | tail -n +3 | while read f; do rm -f "$f"; done
  done ) > $P/run_drt_mem.log 2>&1 &
SP=$!
# Attempt 4 on: database only (no timing libraries, 6.3 GB less), batches of 256 workers, and the router throttles its own
# thread count from its resident memory (limit 52 GB under the 56 GB cap). It logs resident memory at batch ends (DRT-9184).
# Attempt 6 on: batches of 2048 (256 halved the speed: every batch waits for its slowest worker; 1024 still idles about
# half the time), limit 48 GB (8 GB under the 56 GB cap). The router now also gates worker starts on memory, trims inside a batch, and frees each
# finished worker's design rule engine at once. Attempt 5 peaked at 53.6 GB in one batch over the congested area.
$P/mk.sh drt run RUN_SCRIPT=$P/route/drt_lean.tcl OPENROAD_EXE=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD_gcell/bin/openroad GCELL_PITCHES_IN_TILE=${GCELL_PITCHES:-40} TA_PANEL_GCELLS=${TA_PANEL:-5} NUM_CORES=${DRT_THREADS:-32} DR_BATCH_WORKERS=${DR_BATCH:-2048} DR_MEM_LIMIT_GB=${DR_LIMIT:-48} DR_GB_PER_THREAD=${DR_PER_THREAD:-0.35} DRT_END_ITER=${DRT_ITERS:-64}
kill $SP
[ -s $R/5_2_route.odb ] || [ -s $R/5_2_route_raw.odb ] || { echo "drt STOP: no routed database" >> $P/status.log; exit 1; }
