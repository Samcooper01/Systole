# 2026-11-01 5:10 AM: drt::check_drc over the whole macro on a given database (MC_DB), no changes. Comparing the routed
# database (5_route.odb, the router's own final count was 20) with the cleaned final one separates what the standalone
# check counts differently from what fill / swaps / the sliver cleanup changed.
read_db $::env(MC_DB)
set_thread_count 16
set S [[[ord::get_db_block] getDieArea] xMax]
drt::check_drc -box [list 0 0 $S $S] -output_file $::env(MC_RPT)
set n 0; set f [open $::env(MC_RPT)]; while {[gets $f l] >= 0} { if {[string match "violation type:*" $l]} { incr n } }; close $f
puts "MACRO CHECK [file tail $::env(MC_DB)]: $n violations"
exit
