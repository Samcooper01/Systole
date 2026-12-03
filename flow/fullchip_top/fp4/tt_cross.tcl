# 2026-11-16: fp4 typical-corner timing (ideal clocks, no wires), two clocks: failing endpoints by block pair AND by launch -> capture clock, so the processor self-loops (now 2 ns) and the crossings (1 ns) show separately
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
foreach {f t} {LoopMatmul FPU Scratchpad DCache Scratchpad glue} {}
report_checks -from [get_clocks core_clock] -to [get_clocks proc_clock] -group_path_count 6 -endpoint_path_count 1 -fields {fanout} -format end
report_checks -from [get_clocks core_clock] -to [get_clocks proc_clock] -group_path_count 2 -endpoint_path_count 1 -fields {fanout}
exit
