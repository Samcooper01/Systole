read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_place.odb
set block [ord::get_db_block]
set die [$block getDieArea]; puts "DIE [$die xMin] [$die yMin] [$die xMax] [$die yMax] (dbu [$block getDbUnitsPerMicron])"
set u [$block getDbUnitsPerMicron]
proc um {v u} { return [format %.0f [expr {double($v)/$u}]] }
foreach inst [$block getInsts] { if {[[$inst getMaster] isBlock]} { set b [$inst getBBox]; puts "MACRO [$inst getName] [um [$b xMin] $u] [um [$b yMin] $u] [um [$b xMax] $u] [um [$b yMax] $u]" } }
# macro pins of interest: iterm locations
foreach nm {_acc_mems_0_io_read_resp_valid _acc_mems_0_io_read_req_ready norm_unit_passthru_q_io_enq_valid _acc_scale_unit_io_out_bits_fromDMA _acc_scale_unit_io_out_valid _write_norm_q_io_deq_valid _acc_mems_0_io_write_valid _vsm_io_resp_valid _reader_io_resp_valid _vsm_1_io_resp_valid} {
  set it [$block findITerm "acc_subsystem/$nm"]; if {$it == "NULL"} { puts "PIN $nm not found"; continue }
  set r [$it getBBox]; puts "MACROPIN $nm [um [$r xMin] $u] [um [$r yMin] $u]" }
# instances on the path and groups: bounding boxes
proc group_bbox {block pat u label} {
  set n 0; set x0 1e12; set y0 1e12; set x1 -1; set y1 -1; set sx 0; set sy 0
  foreach inst [$block getInsts] { if {[string match $pat [$inst getName]]} { set b [$inst getBBox]; incr n
      set cx [expr {([$b xMin]+[$b xMax])/2.0}]; set cy [expr {([$b yMin]+[$b yMax])/2.0}]; set sx [expr {$sx+$cx}]; set sy [expr {$sy+$cy}]
      if {$cx<$x0} {set x0 $cx}; if {$cy<$y0} {set y0 $cy}; if {$cx>$x1} {set x1 $cx}; if {$cy>$y1} {set y1 $cy} } }
  if {$n} { puts "GROUP $label n=$n bbox [um $x0 $u] [um $y0 $u] [um $x1 $u] [um $y1 $u] centroid [um [expr {$sx/$n}] $u] [um [expr {$sy/$n}] $u]" } else { puts "GROUP $label n=0" } }
group_bbox $block {write_norm_q.ram_ext/Memory*} $u write_norm_q_mem
group_bbox $block {write_norm_q.ram_ext/_*} $u write_norm_q_logic
group_bbox $block {write_scale_q.ram_ext/Memory*} $u write_scale_q_mem
group_bbox $block {write_issue_q*} $u write_issue_q
group_bbox $block {write_dispatch_q*} $u write_dispatch_q
group_bbox $block {q*} $u q_star
group_bbox $block {writer/data_single_block*} $u writer_data_single_block
group_bbox $block {writer/*} $u writer_all
group_bbox $block {reader.beatPacker/buffer*} $u reader_buffer
group_bbox $block {reader*} $u reader_all
group_bbox $block {spad_writer*} $u spad_writer
group_bbox $block {mvin_scale_pixel_repeater*} $u mvin_scale_pixel_repeater
group_bbox $block {mvin_scale_acc*} $u mvin_scale_acc
group_bbox $block {zero_writer*} $u zero_writer
group_bbox $block {spad_mems*} $u spad_mems_wrappers
foreach nm {wire181477 wire181475 wire69849 wire45055 wire38706} { set i [$block findInst $nm]; if {$i != "NULL"} { set b [$i getBBox]; puts "INST $nm [um [$b xMin] $u] [um [$b yMin] $u]" } }
# die pins: per-edge counts and the dma/tl pins
array set edge {}
foreach bt [$block getBTerms] { set nm [$bt getName]; set x -1; set y -1
  foreach bp [$bt getBPins] { foreach bx [$bp getBoxes] { set x [$bx xMin]; set y [$bx yMin] } }
  if {$x < 0} continue
  set e other; if {$x <= [$die xMin]+1000} {set e left} elseif {$x >= [$die xMax]-3000} {set e right} elseif {$y <= [$die yMin]+1000} {set e bottom} elseif {$y >= [$die yMax]-3000} {set e top}
  set pre [regsub {_[0-9]+$} [regsub {\[[0-9]+\]$} $nm {}] {}]; set pre [join [lrange [split $pre _] 0 2] _]
  if {[info exists edge($e,$pre)]} { incr edge($e,$pre) } else { set edge($e,$pre) 1 } }
foreach k [lsort [array names edge]] { if {$edge($k) >= 8} { puts "BTERM $k $edge($k)" } }
puts "GEOM DONE"
exit
