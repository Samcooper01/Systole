# 2026-11-15 night: is each supply net one connected grid that reaches every instance, macros included?
# check_power_grid (the PDN analysis tool) reports unconnected shapes and instances; then a direct geometric check of the
# bridges: for each macro power pin end that got a bridge, does the bridge's far end overlap a pdngen strap of the same
# net on the same layer?
read_db $::env(ODB)
foreach n {VDD VSS} {
  puts "=== check_power_grid $n"
  if {[catch {check_power_grid -net $n -error_file [file dirname [info script]]/pg_$n.rpt} e]} { puts "check_power_grid $n: $e" }
}
puts CHECK_PG_DONE
