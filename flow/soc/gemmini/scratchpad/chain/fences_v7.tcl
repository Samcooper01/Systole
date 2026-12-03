# PRE_GLOBAL_PLACE fences for floorplan v7 (2026-10-27 2 PM): v6 with the DMA reader's fence grown up into the channel
# right of the accumulator macro (top 1118 -> 1500). The macro's right edge carries 2,394 reader-response inputs from
# y 1128 to 1478, each driven by one gate (mostly OA21) fed by the reader's response store; with the fence top at 1118
# global placement packed that whole store into the fence's top-left corner, so all 2,394 wires turned the macro's
# bottom-right corner: 96-98% of the global route overflow and 86% of the detailed route violations there (wp27 and
# wp28 v6d, which only moved the jam 28 um down). The channel is nearly empty (1,137 um2 of other cells in 125,000) and
# the reader group fills 18% of its old box, so the bigger box costs no other logic its area. The store can now sit
# beside its pins; only the narrow TileLink response bus has to come up from below.
set block [ord::get_db_block]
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
    foreach p $pats { if {[string match "${p}*" $nm]} { $grp addInst $inst; incr n; break } }
  }
  puts "FENCE $name box ($x0,$y0)-($x1,$y1) um : $n insts"
  return $n
}
# The macro's top (1742.2) sits 0.8 um under the core's top edge (1743): the rows in that sliver took 18085 cells
# in the first v4 run. Block it (and the macro's side halos up there) for standard cells.
proc _blk {block x0 y0 x1 y1} { set b [odb::dbBlockage_create $block [_d $x0] [_d $y0] [_d $x1] [_d $y1]]; puts "BLOCKAGE ($x0,$y0)-($x1,$y1) um"; return $b }
_blk $block 208.5 1817.2 896.7 1823.0   ;# only the sliver: a wider box covered the endcaps at the macro sides (DPL-0033)
# zero-writer repeater and queue: left end, by the accumulator write pins (bottom of the macro's left edge)
mkfence $block zero_chan 2.0 945.0 258.0 1118.0 {zero_writer_pixel_repeater zero_writer_rep_out}
# move-in pixel repeater: under the macro's move-in output pins (die x 346-464), between the SRAM write gaps
mkfence $block mvin_rep 388.0 945.0 538.0 1118.0 {mvin_scale_pixel_repeater}
# writer and write queues: lower band, toward the SRAM row (the DMA writer reads the scratchpad)
# (wp10 also fenced the DMA writer's read pipes here: much worse, 13519 endpoints short of 1 GHz against 7031,
# its 4100 registers squeezed into the band's bottom rows and the placement disturbed; reverted.)
# (wp14: the one-entry move-out stages, dma_read_top, come here; the read pipes themselves stay by the banks)
mkfence $block wr_chan 543.0 745.0 828.0 900.0 \
  {write_dispatch_q write_norm_q write_scale_q write_issue_q writer/ dma_read_top}
# writer request queue: right under the macro's read-out pins (die x 479-774)
mkfence $block wrq_box 648.0 980.0 868.0 1118.0 {writer_req_writer_req_q writer_req_q}
# TileLink crossbar and queues: between the writer and the reader
mkfence $block tl_chan 833.0 745.0 893.0 900.0 {xbar buffer widget}
# DMA reader, its request queue and the zero-writer module: right end, below the reader-response pins
# (bottom of the macro's right edge, die y 1055 up)
mkfence $block reader_r 898.0 745.0 1077.0 1500.0 {reader read_issue_q zero_writer/ zero_writer.}
puts "FENCE TCL DONE"
