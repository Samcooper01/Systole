# 2026-11-17, chip top (fp6): one-macro database -> DEF with the power grid removed, so the macro's abstract can be
# swapped for an edited LEF copy in pin access experiments (pa/exp.tcl). ONE_IN = database, ONE_DEF = output.
read_db $::env(ONE_IN)
foreach net [[ord::get_db_block] getNets] { if {[$net isSpecial]} { foreach sw [$net getSWires] { odb::dbSWire_destroy $sw } } }
foreach r [[ord::get_db_block] getRows] { odb::dbRow_destroy $r }
write_def $::env(ONE_DEF)
exit
