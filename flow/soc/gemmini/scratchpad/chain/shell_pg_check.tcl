# 2026-11-01: power-grid connectivity of the frozen Scratchpad shell (wp35e). Its ORFS report step confirmed VDD
# ("All shapes on net VDD are connected") and was then stopped by the chain's own time limit before VSS. Here both nets,
# standalone, on the swapped database (the swaps change no metal). Env: PG_DB
read_db $::env(PG_DB)
foreach n {VDD VSS} {
  if {[catch {check_power_grid -net $n} e]} { puts "PG $n: check failed: $e" } else { puts "PG $n: checked" }
}
exit
