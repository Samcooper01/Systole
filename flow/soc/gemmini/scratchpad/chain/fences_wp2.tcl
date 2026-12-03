# PRE_GLOBAL_PLACE fence (2026-10-21): the write-request control logic drives the macro's
# top-edge read-req / handshake pins (Y~1569, X~480-500) but global placement scattered it full-die,
# so the signals route around the 689um-tall macro. Fence it into the band ABOVE the macro top edge,
# next to those pins. gpl honors a dbRegion with a boundary box linked to a dbGroup of instances.
set block [ord::get_db_block]
# fetch the DBU-per-micron inside the proc: this file is sourced from within an ORFS proc scope,
# so a top-level `set` is not visible as a global (that bug cost one 5 min restart on 2026-10-21).
proc _d {um} { return [expr {int(round($um*[[ord::get_db_tech] getDbUnitsPerMicron]))}] }
proc mkfence {block name x0 y0 x1 y1 pats} {
  set reg [odb::dbRegion_create $block $name]
  if {$reg eq "NULL" || $reg eq ""} { puts "FENCE ERROR could not create region $name"; return 0 }
  odb::dbBox_create $reg [_d $x0] [_d $y0] [_d $x1] [_d $y1]
  set grp [odb::dbGroup_create $block "${name}_grp"]
  odb::dbRegion_addGroup $reg $grp
  set n 0
  foreach inst [$block getInsts] {
    set nm [$inst getName]
    foreach p $pats {
      if {[string match "${p}*" $nm]} { $grp addInst $inst; incr n; break }
    }
  }
  puts "FENCE $name box ($x0,$y0)-($x1,$y1) um : $n insts"
  return $n
}
# 2026-10-21 wp2: two fences side by side in the channel between the macro (y 880, halo to 870) and
# the SRAMs (y 724, halo to 734). The pixel repeater sits between the SRAM write-pin gaps (die x 223 and
# 588) under the macro's scaled move-in output pins (die x 346-464); the write path sits to its right
# under the read-out pins (die x 464-774). Both only steer global placement: chain/unfence.tcl removes
# them in POST_GLOBAL_PLACE_TCL.
mkfence $block mvin_rep 330.0 745.0 470.0 860.0 {mvin_scale_pixel_repeater}
mkfence $block wr_chan 480.0 745.0 790.0 860.0 \
  {write_dispatch_q write_norm_q write_scale_q write_issue_q writer_req_writer_req_q writer/}
puts "FENCE TCL DONE"
