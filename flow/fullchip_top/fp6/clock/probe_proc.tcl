# 2026-11-17, chip top (fp6): why do the processor-clock consumers read about 3.5 ns in clock/check_feed.tcl when the
# feed below the clock gate is about 0.6 ns? Read-only. Same setup as check_feed.tcl, then the arrivals per clock at
# the gate's pins and at one consumer of each kind.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
source $::env(ORFS)/flow/platforms/asap7/setRC.tcl
set_wire_rc -clock -layer M7
set P /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6
source $P/clock/pre_cts_v2.tcl
set_propagated_clock [all_clocks]
estimate_parasitics -placement
foreach p {clk_split_proc/A _1369389_/A _1369389_/B _1369389_/Y clk_feed_proc_0/Y clk_split_FPU/A clk_split_pmain_17/A clk_split_main_5/A} {
  puts "PROBE ==== $p"; if {[catch { report_arrival [get_pins $p] } m]} { puts "PROBE error: $m" }
}
puts "PROBE ==== clock latency"
if {[catch { report_clock_latency } m]} { puts "PROBE error: $m" }
puts "PROBE ==== one path into the FPU, clock path expanded"
if {[catch { report_checks -to [get_pins system.tile_prci_domain.element_reset_domain_rockettile.fpuOpt/*] -path_delay max -format full_clock_expanded -fields {fanout} -group_path_count 1 } m]} { puts "PROBE error: $m" }
puts "PROBE DONE"
exit
