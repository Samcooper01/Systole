# 2026-11-29: pictures of the routed chip top (5_2_route.odb, no fillers), rendered offscreen.
read_db /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/results/asap7/ChipTop/base/5_2_route.odb
puts "SHOT db loaded"
# 1. everything routed, whole die, 2 um per pixel
save_image -resolution 2.0 /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/images/top_routed.png
puts "SHOT routed done"
# 2. floorplan: blocks and cells only, routing layers hidden
gui::set_display_controls "Layers/*" visible false
gui::set_display_controls "Instances/*" visible true
save_image -resolution 2.0 /home/sam/Geetus2.0/Systole/flow/fullchip_top/fp6/images/top_blocks.png
puts "SHOT blocks done"
