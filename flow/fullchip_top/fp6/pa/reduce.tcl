# 2026-11-17, chip top (fp6): a small copy of the routed-stage database for pin access work: every standard cell
# removed, macros, power grid, ports and nets kept. The router's pin access check on it runs in a fraction of the
# time and memory of the full top, and a macro pin's access depends only on the macro, the power grid and the tracks.
read_db /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/results/asap7/ChipTop/base/4_cts.odb
set b [ord::get_db_block]; set n 0; set k 0
foreach i [$b getInsts] { if {[[$i getMaster] isBlock]} { incr k; continue }; odb::dbInst_destroy $i; incr n }
puts "REDUCE: $n standard cells removed, $k macros kept"
write_db /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/pa/macros_only.odb
puts "REDUCE DONE"
exit
