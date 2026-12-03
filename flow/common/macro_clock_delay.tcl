# Delay the clock into each macro, so the parent's clock-tree synthesis stops delivering it to the
# macros far earlier than to the level's own flops.
#
# Why: once a level registers its block boundaries, the clock tree has two very different kinds of
# sink: tens of thousands of ordinary flops, and a handful of macro clock pins that each present a
# whole child tree as load. Measured on the pipelined 16x16 Tile, synthesis put the flops at 501 ps
# and the macro pins at 206 ps, so every flop-to-macro path paid a 295 ps penalty and the rung came
# out SLOWER than without the pipeline stage (1021 vs 1067 MHz), even though its data path had
# improved from 840 ps to 658.
#
# Inserting a buffer chain in front of each macro clock pin BEFORE clock-tree synthesis makes the
# chain's input the sink that synthesis balances, so the macro pin ends up later by the chain's
# delay - which is the direction that helps, because the macro's own arcs are what the cycle is
# made of. The reverse paths (macro output to flop) have slack to absorb it: 262 ps against 658.
#
# MACRO_CLOCK_DELAY_STAGES buffers are inserted per macro (default 11, about 26 ps each).
set _mcd_block [ord::get_db_block]
set _mcd_db    [ord::get_db]
set _mcd_n     [expr {[info exists ::env(MACRO_CLOCK_DELAY_STAGES)] ? $::env(MACRO_CLOCK_DELAY_STAGES) : 11}]
set _mcd_vt    $::env(PRIMARY_VT_TAG)
set _mcd_master "NULL"
foreach cand [list BUFx24_ASAP7_75t_$_mcd_vt BUFx12f_ASAP7_75t_$_mcd_vt] {
  foreach lib [$_mcd_db getLibs] {
    set m [$lib findMaster $cand]
    if { $m ne "NULL" } { set _mcd_master $m ; break }
  }
  if { $_mcd_master ne "NULL" } { break }
}
if { $_mcd_master eq "NULL" } { error "macro_clock_delay: no buffer master for $_mcd_vt" }

set _mcd_made 0
foreach inst [$_mcd_block getInsts] {
  if { ![[$inst getMaster] isBlock] } { continue }
  set it [$inst findITerm clock]
  if { $it eq "NULL" } { continue }
  set net [$it getNet]
  if { $net eq "NULL" } { continue }
  lassign [$inst getLocation] ox oy
  odb::dbITerm_disconnect $it
  set src $net
  for {set i 1} {$i <= $_mcd_n} {incr i} {
    incr _mcd_made
    set b [odb::dbInst_create $_mcd_block $_mcd_master "mcd_buf_[$inst getName]_$i"]
    $b setLocation $ox $oy
    $b setPlacementStatus PLACED
    set out [odb::dbNet_create $_mcd_block "mcd_net_[$inst getName]_$i"]
    $out setSigType CLOCK
    odb::dbITerm_connect [$b findITerm A] $src
    odb::dbITerm_connect [$b findITerm Y] $out
    set src $out
  }
  odb::dbITerm_connect $it $src
}
puts "macro_clock_delay: $_mcd_made buffers inserted ($_mcd_n per macro clock pin)"
