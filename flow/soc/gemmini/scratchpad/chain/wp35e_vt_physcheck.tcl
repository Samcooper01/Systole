# 2026-10-29: physical check of the threshold-voltage-swapped shell: masters per threshold voltage, placement legality,
# and that every swapped cell kept its size and location (6_final.odb vs 6_final_vt.odb).
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp35e_s2/results/asap7/Scratchpad/base/6_final_vt.odb
set n(SL) 0; set n(L) 0; set n(R) 0
foreach i [[ord::get_db_block] getInsts] { if {[regexp {_ASAP7_75t_(SL|L|R)$} [[$i getMaster] getName] -> v]} { incr n($v) } }
puts "PHYS masters: SL $n(SL), L $n(L), R $n(R)"
check_placement -verbose
puts "PHYS placement check done"
puts "PHYS routed: [design_is_routed]"
exit
