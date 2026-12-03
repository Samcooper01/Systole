# Mesh = 128x128: 2x2 grid of C3 macros (PEClusterInt64, 1684um each), pure abutment. The top of
# the 4-4-2 ladder. Only 4 macros, but the ~3.4mm die is the largest run (PDN/routing grid scale
# with area); watch memory here.
export PLATFORM    = asap7
export DESIGN_NAME = MeshInt128
M_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk
C3_ABS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int64/results/asap7/PEClusterInt64/base
export SS_LIB_FILES += $(C3_ABS)/PEClusterInt64_ss.lib
export FF_LIB_FILES += $(C3_ABS)/PEClusterInt64_ff.lib
export TT_LIB_FILES += $(C3_ABS)/PEClusterInt64_tt.lib
export ADDITIONAL_LEFS = $(C3_ABS)/PEClusterInt64.lef
export VERILOG_FILES = $(M_DIR)MeshInt128.v $(M_DIR)PEClusterInt64_bb.v
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc
export DIE_AREA  = 0 0 3384 3384
export CORE_AREA = 1 1 3383 3383
export CORE_ASPECT_RATIO = 1
export MACRO_PLACEMENT_TCL = $(M_DIR)grid.tcl
export MACRO_PLACE_HALO = 0 0
export MACRO_ROWS_HALO_X = 0
export MACRO_ROWS_HALO_Y = 0
export SYSTOLE_CLK_PS = 900
export DETAILED_ROUTE_END_ITERATION = 8
export SKIP_CTS_REPAIR_TIMING = 1
export LEC_CHECK = 0
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/mesh_pdn_m9.tcl
# Mesh grid: Metal 9 straps aligned to the C3 macros' Metal 9 pin straps (same pitch/offset), connect by same-net overlap; no via-connect (see mesh_pdn_m9.tcl). Untested until the Mesh runs.
export POST_IO_PLACEMENT_TCL = $(M_DIR)tile_pins.tcl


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
