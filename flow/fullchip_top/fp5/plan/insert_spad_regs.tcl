# 2026-11-16: what-if for the RTL fix "a register beside every Scratchpad port" (skid queues in Gemmini's controllers,
# outside the frozen macro, as patch 0025 did for the accumulator). In memory only (the database is never written):
# every Scratchpad signal pin except the clock gets a DFFHQNx1 on the Scratchpad's clock net, input pins
# (glue -> flop -> pin) and output pins (pin -> flop -> glue). The flop's inverting output only flips logic polarity,
# which timing does not care about. Then the normal analysis runs on the modified netlist.
set _db [ord::get_db]; set _blk [ord::get_db_block]
set _sp [$_blk findInst system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw]
if {$_sp eq "NULL"} { error "insert_spad_regs: Scratchpad instance not found" }
set _ff [$_db findMaster DFFHQNx1_ASAP7_75t_SL]
set _clk [[$_sp findITerm clock] getNet]
if {$_clk eq "NULL"} { error "insert_spad_regs: Scratchpad clock pin has no net" }
set _nin 0; set _nout 0; set _skip 0; set _k 0; set _left 0
# (2026-11-17) which pin each register sits on: spadreg_map<TAG>.tsv next to this script (index, pin, direction)
set _map [open [file dirname [file normalize [info script]]]/spadreg_map[expr {[info exists ::env(TAG)] ? $::env(TAG) : {}}].tsv w]
foreach it [$_sp getITerms] {
  set mt [$it getMTerm]; set nm [$mt getName]
  if {[$mt getSigType] ne "SIGNAL" || $nm eq "clock"} { continue }
  # SKIP (environment, a regular expression on the pin name): ports left unregistered in this variant
  if {[info exists ::env(SKIP)] && [regexp $::env(SKIP) $nm]} { incr _left; continue }
  # ONLY_OUT=1: register output pins only (inputs stay direct)
  if {[info exists ::env(ONLY_OUT)] && [$mt getIoType] eq "INPUT"} { incr _left; continue }
  set n [$it getNet]; if {$n eq "NULL"} { incr _skip; continue }
  incr _k
  set f [odb::dbInst_create $_blk $_ff "whatif_spadreg_$_k"]
  puts $_map "$_k\t$nm\t[$mt getIoType]"
  set nn [odb::dbNet_create $_blk "whatif_spadnet_$_k"]
  $it disconnect; $it connect $nn
  [$f findITerm CLK] connect $_clk
  if {[$mt getIoType] eq "INPUT"} { [$f findITerm D] connect $n; [$f findITerm QN] connect $nn; incr _nin } else { [$f findITerm D] connect $nn; [$f findITerm QN] connect $n; incr _nout }
}
close $_map
puts "WHATIF registers inserted: $_nin on Scratchpad inputs, $_nout on outputs; $_skip unconnected pins skipped, $_left left unregistered by SKIP"
