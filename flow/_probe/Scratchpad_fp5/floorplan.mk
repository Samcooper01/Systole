# 2026-10-25 floorplan v5 (chain/fp5): die 1016 x 1824 (v4: 936 x 1744); the accumulator macro at (176, 1128): left channel
# 176 um (v4 120), right 151 (127), DMA band 723.6..1128 (404 um, v4 329). The shell route on v4 overflowed in the left
# channel and the band under the macro: ~4,660 macro pins on its left edge and ~4,400 on its bottom edge.
export DIE_AREA  = 0 0 1016.0 1824.0
export CORE_AREA = 1 1 1015.0 1823.0
export PLACE_PINS_ARGS =
export IO_CONSTRAINTS = /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fp5/shell_io_constraints.tcl
