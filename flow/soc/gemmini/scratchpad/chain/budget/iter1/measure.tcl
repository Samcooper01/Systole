source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/liberty_suppressions.tcl
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib
read_liberty /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/lib/NLDM/asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib.gz
read_liberty /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/budget/iter1/AccumulatorSubsystem_ss.lib
read_liberty /home/sam/eda/srams_systole/mem_ext/mem_ext.lib
read_db /home/sam/Geetus2.0/Systole/flow/_probe/wp16_s2phi/results/asap7/Scratchpad/base/4_cts.odb
read_sdc /home/sam/Geetus2.0/Systole/flow/_probe/wp16_s2phi/results/asap7/Scratchpad/base/4_cts.sdc
source /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/setRC.tcl
set_wire_rc -clock -layer M7
if {[llength [get_cells -quiet -hierarchical *clkbuf*]] + [llength [get_cells -quiet -hierarchical *cts*]] > 0} { set_propagated_clock [all_clocks] }
estimate_parasitics -placement
# Per-pin boundary budgets of the accumulator macro, measured on the shell (wp17 clock tree, slow corner, 900 ps).
# Input pin p:  D_in(p) = latest data arrival at p - latest clock arrival at the macro's clock pin.
# Output pin p: O(p)   = period + macro clock pin arrival - required time at p (required = arrival + slack).
# Both referenced to the clock at the macro's port, as the macro's own constraint file sees it.
set T 900.0
set ck [get_pins acc_subsystem/clock]
set cka [expr {[get_property $ck arrival_max_rise] * 1.0}]
puts "BUDGET clock pin arrival $cka"
set fo [open /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/budget/iter1/measured.txt w]
puts $fo "# pin direction value_ps (input: D_in arrival after the clock at the port; output: O output delay) slack_ps"
foreach p [get_pins -of_objects [get_cells acc_subsystem]] {
  set d [get_property $p direction]; set n [get_property $p lib_pin_name]
  if {$n eq "clock"} continue
  set ar [get_property $p arrival_max_rise]; set af [get_property $p arrival_max_fall]
  set sl [get_property $p slack_max]
  if {$ar eq "" || $af eq ""} { puts $fo "$n $d none none"; continue }
  set a [expr {max($ar, $af)}]
  if {$sl eq "" || $sl eq "INF" || abs($sl) > 1e6} { set sl NA }
  if {$d eq "input"} {
    puts $fo [format "%s input %.1f %s" $n [expr {$a - $cka}] $sl]
  } elseif {$sl ne "NA"} {
    puts $fo [format "%s output %.1f %s" $n [expr {$T + $cka - ($a + $sl)}] $sl]
  } else { puts $fo "$n output unconstrained NA" }
}
close $fo
exit
