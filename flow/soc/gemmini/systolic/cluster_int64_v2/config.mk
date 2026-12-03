# C3 = 64x64: 4x4 grid of C2 Tile macros (PEClusterInt16, 416um each), pure abutment. Rung 4 of
# the 4-4-2 ladder, built by the generic tiler. NOTE: die ~1.68mm, the largest run before the Mesh.
export PLATFORM    = asap7
export DESIGN_NAME = PEClusterInt64
C3_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk
C2_ABS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int16_slvt_defcts/results/asap7/PEClusterInt16/base
export SS_LIB_FILES += $(C2_ABS)/PEClusterInt16_ss.lib
export FF_LIB_FILES += $(C2_ABS)/PEClusterInt16_ff.lib
export TT_LIB_FILES += $(C2_ABS)/PEClusterInt16_tt.lib
export ADDITIONAL_LEFS = $(C2_ABS)/PEClusterInt16.lef
export VERILOG_FILES = $(C3_DIR)PEClusterInt64.v $(C3_DIR)PEClusterInt16_bb.v
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc
export DIE_AREA  = 0 0 1684 1684
export CORE_AREA = 1 1 1683 1683
export CORE_ASPECT_RATIO = 1
export MACRO_PLACEMENT_TCL = $(C3_DIR)grid.tcl
export MACRO_PLACE_HALO = 0 0
export MACRO_ROWS_HALO_X = 0
export MACRO_ROWS_HALO_Y = 0
export SYSTOLE_CLK_PS = 900
export DETAILED_ROUTE_END_ITERATION = 8
export SKIP_CTS_REPAIR_TIMING = 1
export LEC_CHECK = 0
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/tile_pdn_m9.tcl
export POST_IO_PLACEMENT_TCL = $(C3_DIR)tile_pins.tcl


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

# CTS: the FLOW DEFAULT is used here on purpose. The clustered settings banked at the 416um
# Tile (entry 14) were measured on a small die and drop the flow's clock-net repair; applied
# to this die they left the clock nets unbuffered (7 repeaters across 1684um) and skew went
# to 969 ps against 243 ps with the default, costing the rung its frequency. Clock settings
# do not transfer across die sizes.

# The child macro's own layout, so the final GDS merge has real geometry for it instead of an
# empty cell ("LEF Cell ... has no matching GDS/OAS cell", which made every rung's finish exit
# non-zero). Each rung merges its child; the child merged its own child, so the top-level file
# ends up with the whole hierarchy's shapes.
export ADDITIONAL_GDS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int16_slvt_defcts/results/asap7/PEClusterInt16/base/6_final.gds
