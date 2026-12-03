# PRE_GLOBAL_PLACE fences for floorplan v7b (2026-10-27 4 PM): v7 with the DMA reader split in two.
# v7 (one reader box 898..1077 x 745..1500) moved the response store up beside the macro's 2,394 right-edge pins as
# intended, but let the reader's control core spread too: its TLB queue went from y 835..1092 (v6) to 837..1387, and
# every one of the 194 endpoints still failing after a typical-corner setup repair (-159 ps) was a TLB queue register
# fed from the TileLink buffer (tl_chan, bottom left). So:
#   reader_core 898..1077 x 745..1000: the reader core (TLB queue included), its TLB response registers, the read
#     issue queue and the zero writer; all of them talk to TileLink below;
#   reader_r    898..1077 x 1000..1500: the rest of the reader (beat packer, response store), which talks to the
#     macro's right-edge pins (y 1128..1478); only the narrow TileLink response bus crosses between the boxes.
# mkfence now skips instances already in a group, so reader_r's broad "reader" pattern leaves reader_core's alone.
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
    if {[$inst getGroup] ne "NULL"} continue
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
mkfence $block reader_core 898.0 745.0 1077.0 1000.0 {reader/core/ reader_io_tlb read_issue_q zero_writer/ zero_writer.}
mkfence $block reader_r 898.0 1000.0 1077.0 1500.0 {reader}
puts "FENCE TCL DONE"
