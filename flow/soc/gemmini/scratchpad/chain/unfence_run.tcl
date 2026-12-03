read_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_4_place_resized.odb
# POST_GLOBAL_PLACE (2026-10-21): a fence steers global placement only. The resizer's buffers on
# fenced nets land inside the fence box without being group members, and the detailed placer must
# evict every non-member from a fence (it searches only ~27 um), so legalization fails (DPL-0036).
# Once global placement has clustered the cells, drop the groups and regions; detailed placement
# then only nudges cells locally from where global placement put them.
set block [ord::get_db_block]
set ng 0; set nr 0; set ni 0
foreach grp [$block getGroups] {
  foreach inst [$grp getInsts] { $grp removeInst $inst; incr ni }
  odb::dbGroup_destroy $grp; incr ng
}
foreach reg [$block getRegions] { odb::dbRegion_destroy $reg; incr nr }
puts "UNFENCE removed $ng groups, $nr regions, released $ni insts; left: [llength [$block getGroups]] groups, [llength [$block getRegions]] regions"
write_db /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/results/asap7/Scratchpad/base/3_4_place_resized.odb
exit
