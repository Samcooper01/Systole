# 2026-10-31 5:10 AM: v11e, applied to v11d's repaired global-route database (chain/pin_absorb.py):
#   1. every shell shape of a pin's own net inside the footprint (pin_absorb.txt, clipped to the macro) becomes an extra
#      rectangle of that pin
#   2. the keep-out obstructions of those same-net shapes are deleted; only the other nets' (shell_keepouts_v4.txt) stay
#   3. the per-pin landing-zone obstructions (edge_blockage_all.tcl: Metal 5 over the side pins, Metal 6 over the bottom
#      pins, within 0.8 um of the edge) are deleted: the shell's actual landing metal is now part of the pins, and a zone
#      over a pin's own rectangle would read as a short
# Checked first with a pins-only abstract against the shell (chain/shell_pintest4_drc.log: 48 = the baseline).
set R /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
set C /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain
read_db $R/5_1_grt.odb
set b [ord::get_db_block]; set t [ord::get_db_tech]; set u [expr {double([$t getDbUnitsPerMicron])}]
set die [$b getDieArea]; set S [$die xMax]
# 1. absorbed pin rectangles
set f [open $C/pin_absorb.txt]; set na 0; set miss 0
while {[gets $f l] >= 0} {
  lassign $l pin ly x0 y0 x1 y1
  set bt [$b findBTerm $pin]; if {$bt eq "NULL"} { incr miss; continue }
  odb::dbBox_create [lindex [$bt getBPins] 0] [$t findLayer $ly] [expr {int(round($x0*$u))}] [expr {int(round($y0*$u))}] [expr {int(round($x1*$u))}] [expr {int(round($y1*$u))}]
  incr na
}
close $f
# 2./3. obstructions: keep only the other nets' keep-outs (and anything not near the edge)
array set keep {}
set f [open $C/shell_keepouts_v4.txt]
while {[gets $f l] >= 0} {
  lassign $l ly x0 y0 x1 y1
  set a [expr {max([$die xMin], int(round($x0*$u)))}]; set c [expr {min([$die xMax], int(round($x1*$u)))}]
  set bb [expr {max([$die yMin], int(round($y0*$u)))}]; set d [expr {min([$die yMax], int(round($y1*$u)))}]
  set kk "$ly $a $bb $c $d"; set keep($kk) 1
}
close $f
array set made {}
set f [open $C/macro_keepouts_created.txt]; while {[gets $f l] >= 0} { set made($l) 1 }; close $f
set edge [expr {int(round(0.8*$u))}]; set dk 0; set dz 0; set kept 0
foreach o [$b getObstructions] {
  set ob [$o getBBox]; set ln [[$ob getTechLayer] getName]
  set k "$ln [$ob xMin] [$ob yMin] [$ob xMax] [$ob yMax]"
  if {[info exists made($k)]} {
    if {[info exists keep($k)]} { incr kept } else { odb::dbObstruction_destroy $o; incr dk }
    continue
  }
  if {$ln in {M5 M6} && ([$ob xMin] < $edge || [$ob yMin] < $edge || [$ob xMax] > $S - $edge || [$ob yMax] > $S - $edge)} {
    odb::dbObstruction_destroy $o; incr dz
  }
}
puts "V11E: $na absorbed rectangles added to pins ($miss pins not found); keep-outs: $kept kept, $dk same-net deleted; $dz landing zones deleted"
write_db $R/5_1_grt.odb
exit
