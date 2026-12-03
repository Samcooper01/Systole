# 2026-11-17: map whatif_spadreg_<k> to its Scratchpad pin (same enumeration and SKIP rule as insert_spad_regs.tcl)
read_db $::env(ODB)
set _blk [ord::get_db_block]; set _sp [$_blk findInst system.tile_prci_domain.element_reset_domain_rockettile.gemmini.spad.hw]
set k 0
foreach it [$_sp getITerms] {
  set mt [$it getMTerm]; set nm [$mt getName]
  if {[$mt getSigType] ne "SIGNAL" || $nm eq "clock"} { continue }
  if {[info exists ::env(SKIP)] && [regexp $::env(SKIP) $nm]} { continue }
  if {[info exists ::env(ONLY_OUT)] && [$mt getIoType] eq "INPUT"} { continue }
  if {[$it getNet] eq "NULL"} { continue }
  incr k; puts "MAP $k $nm [$mt getIoType]"
}
exit
