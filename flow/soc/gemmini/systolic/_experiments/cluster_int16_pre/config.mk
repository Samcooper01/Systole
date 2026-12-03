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
C1_ABS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int4/results/asap7/PEClusterInt4/base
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
export PRE_GLOBAL_ROUTE_TCL = /home/sam/Geetus2.0/Systole/flow/common/pre_global_route_bus.tcl

# Skip the post-global-route incremental timing repair (setup + hold). Same root cause as the
# CTS hold-repair skip: the macros' internal clock insertion is not balanced against this
# level's clock tree, so thousands of macro-boundary paths look hold-violating and the hold
# repair hits the buffer cap (RSZ-0060) after global route (it fit at C1 with 16 PEs, not at
# C2 with 16 clusters x 481 pins). Setup Fmax is read from the final report; hold balancing
# across macro clock trees is the silicon follow-on.
export SKIP_INCREMENTAL_REPAIR = 1

# Bus planning (preroute_abutment.tcl) needs the level's boundary links to be straight pin-to-pad
# wires: do not insert the flow's port buffers (they turn each link into two nets through a
# Metal 1 cell in the channel). The block pads are driven by the next level up, as in abutment.
export DONT_BUFFER_PORTS = 1
# The post-global-route antenna repair errors (ANT-0008) on the mix of fixed pre-routed wires and
# route guides, and is moot here: ASAP7 ships no antenna diode cell (GRT-0246).
export SKIP_ANTENNA_REPAIR = 1

# see pre_detail_route_bus.tcl (guides re-read so detailed route accepts the fixed wires)
export PRE_DETAIL_ROUTE_TCL = /home/sam/Geetus2.0/Systole/flow/common/pre_detail_route_bus.tcl
