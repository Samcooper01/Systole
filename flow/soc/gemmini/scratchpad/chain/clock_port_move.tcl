# PRE_CTS (2026-10-22, probe wp15 route): put the shell's clock input on the left die edge beside the accumulator
# macro's clock pin. The accumulator macro is clocked early by its own internal clock delay (its library's
# max_clock_tree_path, about 850 ps), and the latency balancer can only ADD delay: with the clock input at the
# bottom-right corner, 2300 um from the macro's clock pin, the macro's branch alone took 1360 ps, so the balancer
# delayed the whole register tree by 970 ps to match (hold -548 ps from the macro's outputs into shell registers).
# Next to the macro's clock pin, the macro branch is short and the balancer delays the macro and SRAM subtrees
# instead. In the real chip the shell's pin plan is ours to set; the parent delivers the clock to wherever it is.
set block [ord::get_db_block]; set dbu [[ord::get_db_tech] getDbUnitsPerMicron]
set acc [$block findInst acc_subsystem]
set y 0
if {$acc ne "NULL"} { set it [$acc findITerm clock]; if {$it ne "NULL"} { set b [$it getBBox]; set y [expr {([$b yMin] + [$b yMax]) / 2.0 / $dbu}] } }
if {$y == 0} { error "clock_port_move: no accumulator macro clock pin" }
place_pin -pin_name clock -layer M4 -location [list 0.1 $y] -pin_size {0.164 0.072} -force_to_die_boundary
puts [format "CLOCK PORT MOVED to the left edge at y %.1f um (the accumulator macro's clock pin)" $y]
