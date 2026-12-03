# ============================================================================
# C2 = 16x16 integer Tile: 4x4 grid of C1 cluster macros (PEClusterInt4, 99um each), pure
# abutment (all pipeline registers already live inside C1), aligned boundary pins so C2s abut
# at C3. Built by the generic tiler (gen_tile.py / gen_tile_pins.py). Rung 3 of the 4-4-2 ladder.
# ============================================================================
export PLATFORM    = asap7
export DESIGN_NAME = PEClusterInt16
C2_DIR := $(dir $(lastword $(MAKEFILE_LIST)))

# multi-corner (ss setup / ff hold / tt); append the C1 macro's per-corner libs.
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk
C1_ABS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int4_slvt/results/asap7/PEClusterInt4/base
export SS_LIB_FILES += $(C1_ABS)/PEClusterInt4_ss.lib
export FF_LIB_FILES += $(C1_ABS)/PEClusterInt4_ff.lib
export TT_LIB_FILES += $(C1_ABS)/PEClusterInt4_tt.lib
export ADDITIONAL_LEFS = $(C1_ABS)/PEClusterInt4.lef

export VERILOG_FILES = $(C2_DIR)PEClusterInt16.v $(C2_DIR)PEClusterInt4_bb.v
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc

# Die sized to the 4x4 grid of 99um blocks (pitch 101um, 2um offset -> span ~408um).
export DIE_AREA  = 0 0 416 416
export CORE_AREA = 1 1 415 415
export CORE_ASPECT_RATIO = 1

export MACRO_PLACEMENT_TCL = $(C2_DIR)grid.tcl
export MACRO_PLACE_HALO = 0 0
export MACRO_ROWS_HALO_X = 0
export MACRO_ROWS_HALO_Y = 0

export SYSTOLE_CLK_PS = 900
export DETAILED_ROUTE_END_ITERATION = 8
export SKIP_CTS_REPAIR_TIMING = 1
export LEC_CHECK = 0

export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/tile_pdn_m7m8.tcl
export POST_IO_PLACEMENT_TCL = $(C2_DIR)tile_pins.tcl


# Keep Metal 6 clear along the top/bottom edges so the PARENT can via-up onto this block's
# Metal 5 boundary pins (see edge_blockage.tcl).
export PRE_GLOBAL_ROUTE_TCL = /home/sam/Geetus2.0/Systole/flow/common/edge_blockage.tcl

# Skip the post-global-route incremental timing repair (setup + hold). Same root cause as the
# CTS hold-repair skip: the macros' internal clock insertion is not balanced against this
# level's clock tree, so thousands of macro-boundary paths look hold-violating and the hold
# repair hits the buffer cap (RSZ-0060) after global route (it fit at C1 with 16 PEs, not at
# C2 with 16 clusters x 481 pins). Setup Fmax is read from the final report; hold balancing
# across macro clock trees is the silicon follow-on.
export SKIP_INCREMENTAL_REPAIR = 1

# SLVT (Super-Low Threshold Voltage) ladder rebuild, 2026-09-19 (entry 13): same geometry, faster
# cell library at every level; the child abstracts below are the SLVT ones.
export ASAP7_USE_VT = SLVT

# The child macro's own layout, so the final GDS merge has real geometry for it instead of an
# empty cell ("LEF Cell ... has no matching GDS/OAS cell", which made every rung's finish exit
# non-zero). Each rung merges its child; the child merged its own child, so the top-level file
# ends up with the whole hierarchy's shapes.
export ADDITIONAL_GDS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int4_slvt/results/asap7/PEClusterInt4/base/6_final.gds

# CTS: flow default, per entry 21. The clustered settings this rung was first built with give
# the same result here to within 0.1 percent (1066.7 vs 1065.4 MHz), and the default is the
# one that is safe at every die size (entry 19), so the default is what the project uses.

# Delay the macro clocks AFTER clock-tree synthesis, not before. Inserted before, the tool simply
# rebuilt the rest of the tree deeper and preserved the same 295 ps gap (macro 206 -> 412 ps, but
# flops 501 -> 708). After synthesis it cannot compensate.
export POST_CTS_TCL = /home/sam/Geetus2.0/Systole/flow/common/macro_clock_delay.tcl
export MACRO_CLOCK_DELAY_STAGES = 12
