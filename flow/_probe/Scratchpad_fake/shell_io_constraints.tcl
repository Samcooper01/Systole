# Die 936 x 1744; SRAM row 60..724; DMA band 724..1053; the accumulator macro at 120..809 x 1053..1742 (macro_place.tcl,
# moved up on 2026-10-22 to widen the DMA band). Each die port goes to the edge next to the logic it talks to.
# 2026-10-25 (night): the 10-07 plan (tools/gen_shell_floorplan_v3.py) put the accumulator read, DMA write, counter and
# busy ports on the top edge, above a 175 um band that the 10-22 macro move removed: the macro now reaches the top
# edge, so every accumulator read wire (out of the macro's bottom edge, the scale unit's outputs) had to cross the
# macro, whose abstract leaves zero routing capacity below Metal 9 (the shell routes to Metal 8). wp23's global route
# overflowed over the whole macro (capacity 0, usage 1 to 5). Those ports now sit on the side edges of the DMA band.
proc pins {pats} { set l {}; foreach p $pats { foreach q [get_ports $p] { lappend l [get_full_name $q] } }; return $l }
set accrd  [pins {io_acc_read_*}]
set accwr  [pins {io_acc_write_*}]
set lowlft [pins {io_dma_write_* io_counter_* io_busy}]
set upleft [pins {auto_id_out_* io_tlb_* io_dma_read_*}]
set lsram  [pins {io_srams_read_0_* io_srams_write_0_* io_srams_read_1_* io_srams_write_1_*}]
set bsram  [pins {io_srams_read_2_* io_srams_write_2_* io_srams_read_3_* io_srams_write_3_*}]
puts "shell io constraints: acc read [llength $accrd], acc write [llength $accwr], dma write / counter / busy [llength $lowlft], upper left [llength $upleft], left srams [llength $lsram], bottom srams [llength $bsram]"
set_io_pin_constraint -pin_names $accrd  -region right:724-1053
set_io_pin_constraint -pin_names $accwr  -region right:1053-1744
set_io_pin_constraint -pin_names $lowlft -region left:724-799
set_io_pin_constraint -pin_names $upleft -region left:799-1744
set_io_pin_constraint -pin_names $lsram  -region left:0-724
set_io_pin_constraint -pin_names $bsram  -region bottom:*
