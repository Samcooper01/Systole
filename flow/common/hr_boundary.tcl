# 2026-11-17: the boundary contract of a HALF-RATE block (rtl/patches/half_rate/half_rate.py: LoopConv, LoopMatmul),
# measured and proven on the block's frozen database. Read-only.
#
# Why: inside such a block every register updates only on the clock edge that ends a phase-1 cycle (hr_phase = 1),
# except the phase bit and the completion accumulators, so flow/common/half_rate.sdc gives its register-to-register
# paths two cycles. Paths to the OUTPUT PORTS stayed single-cycle at block level and were not part of the block's
# closure gate, so OpenSTA's write_timing_model exported clock-to-output delays longer than one period (LoopMatmul
# io_out_bits_cmd_rs1[40]: 1245.7 ps latest, 70.0 ps earliest). At the chip no clock offset can satisfy both ends of
# such a pin. The outputs are in fact two-cycle signals; this script collects what is needed to say so honestly:
#   1. launch classes: fr = registers that update every cycle (HB_FR), hr = all the others
#   2. per output and edge, the latest and earliest arrival from each class (rows A)
#   3. the outputs that are a fixed value while the phase bit is 0, whatever every other signal does (rows K).
#      OpenSTA's constant propagation is a three-valued simulation of the gate netlist with every other signal
#      unknown, so a constant here also means the output cannot glitch while the half-rate registers settle.
#   4. proof of the block's own premise on the final netlist: with phase = 0 and reset = 0 no hr register's data pin
#      can be reached from any other startpoint (rows H = counterexamples, expected none)
#   5. for a block that CONSUMES a two-cycle bus: with the bus's valid input at 0, the bus's data inputs reach no
#      endpoint (rows S = counterexamples, expected none). HB_BUS = "valid_port:data_glob ..."
# Conditions as min_model.tcl (no port delays or loads, no derating, inputs pushed out of the way).
#   env: ORFS, MM_RES, MM_SDC, MM_LIBS, MM_MINLIBS, HB_OUT (tsv), HB_FR (regexp, default the half_rate.py names),
#        HB_PHASE (cell glob, default hr_phase*), HB_BUS (optional)
#   rows: A <output> <rise|fall> <hr|fr> <latest> <earliest> <latest startpoint> <earliest startpoint>  (ps from the clock port)
#         K <output> <0|1>        H <register> <foreign startpoint>        S <valid port> <endpoint>
#         T <register> <latest open path at phase 0, ps after the register's own clock edge> <startpoint>
set RES $::env(MM_RES)
source $::env(ORFS)/flow/platforms/asap7/liberty_suppressions.tcl
foreach l $::env(MM_LIBS) { read_liberty $l }
foreach l $::env(MM_MINLIBS) { read_liberty -min $l }
read_db $RES/6_final.odb
source [file dirname [file normalize [info script]]]/check_resolved.tcl
check_resolved
read_sdc $::env(MM_SDC)
read_spef $RES/6_final.spef
if {[llength [all_clocks]] != 1} { puts "HRB STOP: [llength [all_clocks]] clocks, this script handles one"; exit 1 }
set_propagated_clock [all_clocks]
set clk [lindex [all_clocks] 0]
set BIG 100000.0
set ins [all_inputs -no_clocks]; set outs [all_outputs]
set_input_delay -clock $clk -max -$BIG $ins; set_input_delay -clock $clk -min $BIG $ins
set_output_delay -clock $clk 0 $outs
set FR [expr {[info exists ::env(HB_FR)] && $::env(HB_FR) ne "" ? $::env(HB_FR) : {^hr_(phase|ld_acc|st_acc|ex_acc)}}]
set PH [expr {[info exists ::env(HB_PHASE)] && $::env(HB_PHASE) ne "" ? $::env(HB_PHASE) : {hr_phase*}}]
set x [open $::env(HB_OUT) w]
proc owner {pin} { return [regsub {/[^/]+$} [get_full_name $pin] {}] }

# ---- 1. launch classes
set hr {}; set fr {}; set frn {}
foreach r [all_registers] { if {[regexp $FR [get_full_name $r]]} { lappend fr $r; lappend frn [get_full_name $r] } else { lappend hr $r } }
puts "HRB registers: half rate [llength $hr], full rate [llength $fr]; outputs [llength $outs]"
puts "HRB full rate: [lsort $frn]"; flush stdout
if {[llength $fr] == 0 || [llength $hr] == 0} { puts "HRB STOP: a class is empty"; exit 1 }

# ---- 2. arrivals at the outputs, per class and edge
foreach {cls regs} [list hr $hr fr $fr] {
  array unset A
  foreach mm {max min} { foreach rf {rise fall} {
    foreach p [find_timing_paths -from $regs -${rf}_to $outs -path_delay $mm -slack_max 1e12 -group_path_count 10000000 -endpoint_path_count 1 -unique_paths_to_endpoint] {
      set A([get_full_name [get_property $p endpoint]],$rf,$mm) [list [expr {[$p data_arrival_time] * 1e12}] [get_full_name [get_property $p startpoint]]]
    }
  } }
  set n 0
  foreach k [lsort [array names A *,max]] {
    lassign [split $k ,] e rf mm
    if {![info exists A($e,$rf,min)]} { puts "HRB STOP: $e $rf $cls has a latest path and no earliest path"; exit 1 }
    puts $x "A\t$e\t$rf\t$cls\t[format %.2f [lindex $A($k) 0]]\t[format %.2f [lindex $A($e,$rf,min) 0]]\t[lindex $A($k) 1]\t[lindex $A($e,$rf,min) 1]"; incr n
  }
  puts "HRB arrivals, class $cls: $n output edges"; flush stdout
}

# ---- 5. a consumed two-cycle bus: valid = 0 must cut every path from its data inputs
foreach e [all_registers -data_pins] { set isend([get_full_name $e]) 1 }
foreach e $outs { set isend([get_full_name $e]) 1 }
if {[info exists ::env(HB_BUS)]} { foreach b $::env(HB_BUS) {
  lassign [split $b :] v glob
  set data [get_ports $glob]; set vp [get_ports $v]
  if {[llength $data] == 0 || [llength $vp] != 1} { puts "HRB STOP: bus $b: [llength $data] data ports, [llength $vp] valid ports"; exit 1 }
  # get_fanout also returns the gate inputs where the walk stops; a real endpoint is a register data pin or an output
  set before 0; foreach e [get_fanout -from $data -flat -endpoints_only] { if {[info exists isend([get_full_name $e])]} { incr before } }
  set_case_analysis 0 $vp
  set ends [get_fanout -from $data -flat -endpoints_only]
  unset_case_analysis $vp
  set left {}; foreach e $ends { set n [get_full_name $e]; if {[info exists isend($n)]} { lappend left $n } }
  foreach n $left { puts $x "S\t$v\t$n" }
  puts "HRB bus $v -> $glob: [llength $data] data inputs reach $before endpoints; with $v = 0 they reach [llength $left]"; flush stdout
} }

# ---- 3. outputs fixed while the phase bit is 0 (reset and everything else unknown)
set phq {}
foreach c [get_cells $PH] {
  if {![regexp $FR [get_full_name $c]]} { puts "HRB STOP: phase cell [get_full_name $c] is not in the full-rate class"; exit 1 }
  foreach p [get_pins -of_objects $c -filter {direction == output}] {
    set pn [get_full_name $p]
    # an ASAP7 flop drives QN = not(value); a cell with a Q pin drives the value itself
    if {[string match */QN $pn]} { lappend phq $p 1 } elseif {[string match */Q $pn]} { lappend phq $p 0 } else { puts "HRB STOP: unexpected output pin $pn"; exit 1 }
  }
}
if {[llength $phq] == 0} { puts "HRB STOP: no phase cell matches $PH"; exit 1 }
puts "HRB phase pins held at phase = 0: [expr {[llength $phq] / 2}]"
foreach {p v} $phq { set_case_analysis $v $p }
set nk 0; array unset G
foreach o $outs {
  set v [sta::pin_sim_logic_value [[sta::top_instance] find_pin [get_full_name $o]]]
  if {$v ne "X"} { puts $x "K\t[get_full_name $o]\t$v"; incr nk; set G([regsub -all {\[\d+\]} [get_full_name $o] {}]=$v) 1 }
}
puts "HRB outputs fixed at phase = 0: $nk: [lsort [array names G]]"; flush stdout

# ---- 4. the block's premise: at phase = 0 and reset = 0 every hr register holds
set rp [get_ports -quiet reset]
if {[llength $rp] != 1} { puts "HRB STOP: no reset port"; exit 1 }
set_case_analysis 0 $rp
set nh 0; set nreg 0; set nself 0; set nconst 0; set open {}
foreach r $hr {
  set rn [get_full_name $r]; incr nreg
  foreach d [get_pins -of_objects $r -filter {direction == input}] {
    if {[get_property $d is_register_clock]} { continue }
    set dn [get_full_name $d]; set any 0
    set foreign 0
    foreach s [get_fanin -to $d -flat -startpoints_only] {
      set sn [get_full_name $s]
      if {$sn eq $dn} { continue }
      set any 1
      if {[owner $s] ne $rn} { puts $x "H\t$rn\t$sn"; incr nh; set foreign 1 }
    }
    if {$foreign} { lappend open $d } elseif {$any} { incr nself } else { incr nconst }
  }
}
puts "HRB hold proof: $nreg hr registers; data pins fed only by their own register $nself, fed by nothing $nconst; not cut by the constants [llength $open] (foreign startpoints $nh)"
# A data pin the constants do not cut is not a failure yet: constant propagation is local and cannot see that two
# reconverging branches carry the same value. What matters at the edge that ends a phase-0 cycle is that the pin has
# SETTLED, so for these the question becomes a timing one: the latest path that is still open at phase = 0, measured
# from the launch edge and seen from the register's own clock pin (rows T). Below one chip period it is safe.
foreach d $open {
  set dn [get_full_name $d]; set ck [get_pins [owner $d]/CLK]
  set ca [get_property $ck arrival_max_rise]
  foreach p [find_timing_paths -to $d -path_delay max -slack_max 1e12 -group_path_count 1 -endpoint_path_count 1] {
    set a [expr {[$p data_arrival_time] * 1e12}]
    puts $x "T\t[owner $d]\t[format %.1f [expr {$a - $ca}]]\t[get_full_name [get_property $p startpoint]]"
    puts "HRB open at phase 0: [owner $d] latest path [format %.1f [expr {$a - $ca}]] ps after its own clock edge, from [get_full_name [get_property $p startpoint]]"
  }
}
# the same walk without the constants must find foreign startpoints, or the walk proves nothing
foreach {p v} $phq { unset_case_analysis $p }; unset_case_analysis $rp
set nf 0; set ns 0
foreach r [lrange $hr 0 199] {
  set rn [get_full_name $r]; incr ns; set f 0
  foreach d [get_pins -of_objects $r -filter {direction == input}] {
    if {[get_property $d is_register_clock]} { continue }
    foreach s [get_fanin -to $d -flat -startpoints_only] { if {[get_full_name $s] ne [get_full_name $d] && [owner $s] ne $rn} { set f 1; break } }
  }
  incr nf $f
}
puts "HRB hold proof control (no constants): $nf of $ns sampled hr registers have a foreign startpoint"
close $x
puts "HRB DONE"
exit
