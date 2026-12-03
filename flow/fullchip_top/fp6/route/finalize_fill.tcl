# fp6 chip top, 11-20, finalize: filler on the routed top, one window per process (see DW_ONLY in dplwin/dpl_windows.tcl).
# FILL_IN -> FILL_OUT; DW_ONLY names the window. FILL_CHECK=1: no filler, only check_placement over every window.
# Database only: no libraries (the cell masters are in the database).
source $::env(SCRIPTS_DIR)/load.tcl
read_db $::env(FILL_IN)
proc mem {t} { set f [open /proc/self/status]; set s [read $f]; close $f
  regexp {VmRSS:\s+(\d+)} $s _ r; regexp {VmHWM:\s+(\d+)} $s _ h
  puts [format "MEM %s: now %.1f GB, peak %.1f GB" $t [expr {$r/1048576.0}] [expr {$h/1048576.0}]] }
mem loaded
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/dplwin/dpl_windows.tcl
# (No Tcl count of filler cells: walking 16 million instances in Tcl took several GB and got window L killed at its
# 44 GB cap on 11-20; the tool's own "Placed N filler instances" line gives the count.)
if {[info exists ::env(FILL_CHECK)] && $::env(FILL_CHECK) == 1} {
  check_placement
  puts "FINALIZE CHECK PASSED"
} else {
  log_cmd filler_placement $::env(FILL_CELLS)
  mem filler
  write_db $::env(FILL_OUT)
}
puts "FINALIZE STEP DONE"
