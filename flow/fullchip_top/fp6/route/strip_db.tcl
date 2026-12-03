# strip_db.tcl: STRIP_IN -> STRIP_OUT with the rail via definitions shrunk (route/pdn_v1.tcl); checks the round trip first
read_db $::env(STRIP_IN)
source /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/route/pdn_v1.tcl
proc sig {} { set l {}; foreach v [[ord::get_db_block] getVias] { if {[[$v getBottomLayer] getName] ne "M1"} continue; set s [$v getName]; foreach b [$v getBoxes] { lappend s "[[$b getTechLayer] getName] [$b xMin] [$b yMin] [$b xMax] [$b yMax]" }; lappend l $s }; return $l }
set a [sig]
pdn_v1_strip; pdn_v1_restore
if {$a ne [sig]} { error "STRIP: round trip differs" }
puts "STRIP: round trip identical on [llength $a] Metal 1 via definitions"
pdn_v1_strip
write_db $::env(STRIP_OUT)
puts "STRIP DONE"
