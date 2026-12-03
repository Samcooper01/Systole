# 2026-10-26 floorplan v6 (prepared, not run): die 1080 x 1824 (v5 1016); macro at (208, 1128): left strip 208 um (v5 176),
# right 183; SRAM gaps 100 / 110 / 100 (v5 60 / 40 / 60). Aimed at wp26's three detailed-route hot spots.
export DIE_AREA  = 0 0 1080.0 1824.0
export CORE_AREA = 1 1 1079.0 1823.0
export PLACE_PINS_ARGS =
export IO_CONSTRAINTS = /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fp6/shell_io_constraints.tcl
