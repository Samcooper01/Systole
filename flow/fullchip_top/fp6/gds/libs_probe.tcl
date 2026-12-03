read_db $::env(ODB)
foreach l [[ord::get_db] getLibs] { set nb 0; foreach m [$l getMasters] { if {[$m isBlock]} { incr nb } }; puts "LIB [$l getName] masters [llength [$l getMasters]] blocks $nb" }
set seen {}
foreach i [[ord::get_db_block] getInsts] { set m [$i getMaster]; if {[$m isBlock] && [lsearch $seen [$m getName]] < 0} { lappend seen [$m getName]; puts "BLOCK [$m getName] lib [[$m getLib] getName]" } }
