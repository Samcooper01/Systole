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
# 2026-10-21 wp3: four fences. Channel between the macro (y 880, halo to 870) and the SRAMs (y 724, halo
# to 734), left to right: the pixel repeater between the SRAM write-pin gaps (die x 223 and 588) under the
# macro's move-in output pins (die x 346-464); the write path under the read-out pins (die x 464-774); the
# TileLink crossbar and its queues at the channel's right end. The DMA reader and its request queue in the
# strip right of the macro (x 819 to the die edge), beside its response pins on the macro's right edge
# (die y 882-1113), so reader, crossbar and writer sit within a few hundred um (wp2's reader at the top
# crossed the macro to reach them). All four only steer global placement: chain/unfence.tcl removes them
# in POST_GLOBAL_PLACE_TCL. (wp2's two-fence version: chain/fences_wp2.tcl.)
mkfence $block mvin_rep 330.0 745.0 470.0 860.0 {mvin_scale_pixel_repeater}
# wp7: the writer request queue (patch 0017, ~2100 registers per entry) gets its own compact band right under
# the macro's read-out pins (die x 577-774): in wp6 its write enable fanned out over the whole 310 um write
# fence (7 logic gates, 48 buffers, -1246 ps). The writer and the write queues take the band below.
mkfence $block wr_chan 480.0 745.0 790.0 800.0 \
  {write_dispatch_q write_norm_q write_scale_q write_issue_q writer/}
mkfence $block wrq_box 560.0 803.0 790.0 860.0 {writer_req_writer_req_q}
mkfence $block tl_chan 795.0 745.0 928.0 860.0 {xbar buffer widget}
# wp5: the zero-writer module stays with the reader (it shares the DMA read request with read_issue_q; wp3
# had it at the far left, -1475 ps). Its pixel repeater and output queue go to the channel's left end, next to
# their write targets (SRAM write pins, the accumulator write pins at the bottom of the macro's left edge):
# wp4 put the repeater with the reader and left the queue at the far left (-3216 ps between them).
mkfence $block reader_r 822.0 885.0 928.0 1350.0 {reader read_issue_q zero_writer/ zero_writer.}
mkfence $block zero_chan 190.0 745.0 325.0 860.0 {zero_writer_pixel_repeater zero_writer_rep_out}
puts "FENCE TCL DONE"
