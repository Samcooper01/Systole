# 2026-11-16: fp4 clock latency plan, per-register limits, from pin slacks (one timing pass; the per-register path searches
# of the first version took about 2 seconds per register). Typical corner, ideal clocks, no wires, all clock pins at 0.
# For every register in the four macro groups, plan/per_reg.tsv gets (ps; "x" = unconstrained):
#   in_s  worst setup slack at its data pin (any path in)    out_s  worst setup slack through its output pin (any path out)
#   in_h  worst hold slack at its data pin                   out_h  worst hold slack through its output pin
# A register moved to clock latency L (all else at 0) keeps setup if -in_s <= L <= out_s.
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(TT_LIBS) { read_liberty $l }
read_db $::env(ODB)
read_sdc $::env(SDC)
set P $::env(PLAN)
report_worst_slack -max
proc ps {pins prop} { set w x; foreach p $pins { set s [get_property $p $prop]; if {$s ne "" && $s < 1e10 && ($w eq "x" || $s < $w)} { set w $s } }; if {$w eq "x"} { return x }; return [format %.1f $w] }
set regs [dict create]
foreach g {MO MI SO SI} { set f [open $P/group_$g.txt]; while {[gets $f r] >= 0} { dict lappend regs $r $g }; close $f }
set o [open $P/per_reg.tsv w]
puts $o "reg\tgroups\tin_s\tout_s\tin_h\tout_h"
set n 0
dict for {r gs} $regs {
  set c [get_cells $r]
  set din {}; set qout {}
  foreach p [get_pins -of_objects $c] {
    set nm [get_property $p name]
    if {[get_property $p direction] eq "output"} { lappend qout $p } elseif {$nm eq "D"} { lappend din $p }
  }
  puts $o "$r\t[join $gs ,]\t[ps $din slack_max]\t[ps $qout slack_max]\t[ps $din slack_min]\t[ps $qout slack_min]"
  if {[incr n] % 5000 == 0} { puts "PER_REG $n of [dict size $regs]"; flush stdout; flush $o }
}
close $o
puts "PER_REG DONE $n"
exit
