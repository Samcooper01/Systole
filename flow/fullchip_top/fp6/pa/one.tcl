# 2026-11-17, chip top (fp6): one macro alone, with only the nets on its pins, power grid kept: the smallest database on
# which the router's pin access check still sees that macro exactly as the top does. ONE_INST = instance, ONE_OUT = file.
read_db /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/pa/macros_only.odb
set b [ord::get_db_block]
foreach i [$b getInsts] { if {[$i getName] ne $::env(ONE_INST)} { odb::dbInst_destroy $i } }
set n 0; foreach net [$b getNets] { if {[$net isSpecial] || [llength [$net getITerms]] > 0} continue; odb::dbNet_destroy $net; incr n }
puts "ONE: [llength [$b getInsts]] instance, [llength [$b getNets]] nets kept, $n removed"
write_db $::env(ONE_OUT)
exit
