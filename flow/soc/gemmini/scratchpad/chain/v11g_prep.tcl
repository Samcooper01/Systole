# 2026-10-31 6:25 PM: v11g = v11f plus the shell keep-outs that the last genuine conflict needs, widened by 0.05 um
# (chain/corner_keepouts_ok.txt). Against the macro's real metal v11f left one genuine conflict: corner spacing on Metal 6
# at (43.02, 0.29) between the end of the macro's _vsm_io_resp_bits_out_24_bits[6] wire and a corner of the shell's
# net448808 (the macro's router does not apply corner spacing against obstructions); the other 9 corner flags were the
# macro's own wire ending on its own pin (merged metal, no corner). The widened shapes touch no macro pin.
set R /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/results/asap7/AccumulatorSubsystem/base
read_db $R/5_1_grt.odb
set b [ord::get_db_block]; set t [ord::get_db_tech]; set u [expr {double([$t getDbUnitsPerMicron])}]
set f [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/corner_keepouts_ok.txt]; set n 0
while {[gets $f l] >= 0} { lassign $l ly x0 y0 x1 y1
  odb::dbObstruction_create $b [$t findLayer $ly] [expr {int(round($x0*$u))}] [expr {int(round($y0*$u))}] [expr {int(round($x1*$u))}] [expr {int(round($y1*$u))}]; incr n }
close $f
puts "V11G: $n widened shell keep-outs added"
write_db $R/5_1_grt.odb
exit
