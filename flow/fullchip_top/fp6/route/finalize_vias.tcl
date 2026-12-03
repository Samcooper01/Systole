# fp6 chip top, 11-20: put the rail via arrays back on the converged route (5_2_route.odb = drt_iter2.odb, which
# still has the single-cut rail vias used for global routing). Database only, no libraries, no filler.
# Writes 5_2_route_pdn.odb; the launcher swaps it in only if this script prints VIAS DONE.
source $::env(SCRIPTS_DIR)/load.tcl
read_db $::env(RESULTS_DIR)/5_2_route.odb
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/route/pdn_v1.tcl
pdn_v1_restore
write_db $::env(RESULTS_DIR)/5_2_route_pdn.odb
set f [open /proc/self/status]; set s [read $f]; close $f; regexp {VmHWM:\s+(\d+)} $s _ h
puts [format "MEM peak %.1f GB" [expr {$h/1048576.0}]]
puts "VIAS DONE"
