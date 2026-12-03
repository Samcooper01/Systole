# ============================================================================
# 4x4 INTEGER PE cluster (C1-int): 16 PE_256 macros on a grid, aligned-pin abutment.
# The integer PE is a hardened MACRO (abstract LEF + per-corner libs). First rung of the
# integer hierarchy; goal is to keep the assembled cluster over 1 GHz at the typical corner.
# ============================================================================
export PLATFORM    = asap7
export DESIGN_NAME = PEClusterInt4

CL_DIR := $(dir $(lastword $(MAKEFILE_LIST)))

# multi-corner sign-off (ss setup / ff hold / tt typical); append the PE macro's per-corner libs.
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk
PE_ABS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/PE_int_slvt/results/asap7/PE_256/base
export SS_LIB_FILES += $(PE_ABS)/PE_256_ss.lib
export FF_LIB_FILES += $(PE_ABS)/PE_256_ff.lib
export TT_LIB_FILES += $(PE_ABS)/PE_256_tt.lib
export ADDITIONAL_LEFS = $(PE_ABS)/PE_256.lef

# RTL: the cluster + a Verilog blackbox stub for PE_256 (ports only) for the synth frontend.
export VERILOG_FILES = $(CL_DIR)PEClusterInt4.v $(CL_DIR)PE_256_bb.v

export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc

# Die sized to the 4x4 grid (PE pitch 21.65um, 2um offset -> array spans ~91um).
export DIE_AREA  = 0 0 99 99
export CORE_AREA = 1 1 98 98
export CORE_ASPECT_RATIO = 1

# Hand-place the 16 PE macros into the grid so systolic neighbors abut.
export MACRO_PLACEMENT_TCL = $(CL_DIR)cluster_grid.tcl
export MACRO_PLACE_HALO = 0 0
export MACRO_ROWS_HALO_X = 0
export MACRO_ROWS_HALO_Y = 0

# Aggressive clock so timing-driven optimization pushes (Fmax read from the report at each corner).
export SYSTOLE_CLK_PS = 900

# Cap detailed-route repair iterations. The Metal 5 rectangle-only pin-junction violations are
# router-unfixable and hit their floor within ~5 iterations; the default 64 just grinds ~60
# wasted iterations on a flat count. 8 reaches the floor with margin and stops.
export DETAILED_ROUTE_END_ITERATION = 8

# Skip CTS timing (hold) repair: with ~960 boundary flops, hold repair hits the buffer cap
# (RSZ-0060) because the PE macro's internal clock insertion is not balanced against the
# cluster clock tree, so flop->macro paths look too fast. Hold does not affect the setup Fmax
# we are measuring; proper macro clock-latency balancing is the follow-on for silicon.
export SKIP_CTS_REPAIR_TIMING = 1

# Disable the post-resize logical equivalence check: it needs a logical model for the PE_256
# macro (a black box), which does not exist, so it errors. LEC is a before/after-resizing
# equivalence check, not needed for the Fmax measurement. (Macro-based designs would otherwise
# need the blackbox stub fed via LEC_AUX_VERILOG_FILES.)
export LEC_CHECK = 0

# Macro-aware ring-less PDN (channels get straps, each macro's power connected), and aligned
# boundary pins so clusters abut at the next level.
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/cluster_pdn_ringless.tcl
export POST_IO_PLACEMENT_TCL = $(CL_DIR)cluster_pins.tcl


# Keep Metal 6 clear along the top/bottom edges so the PARENT can via-up onto this block's
# Metal 5 boundary pins (see edge_blockage.tcl).
export PRE_GLOBAL_ROUTE_TCL = /home/sam/Geetus2.0/Systole/flow/common/edge_blockage.tcl

# SLVT (Super-Low Threshold Voltage) ladder rebuild, 2026-09-19 (entry 13): same geometry, faster
# cell library at every level; the child abstracts below are the SLVT ones.
export ASAP7_USE_VT = SLVT
# Clock tree clustered onto the macro clock pins (entry 14): free +1 percent, 8 ps less skew.
export CTS_ARGS = -sink_clustering_enable -sink_clustering_size 4 -sink_clustering_max_diameter 160 -distance_between_buffers 80 -repair_clock_nets

# Skip the post-global-route incremental (hold) repair, as at C2/C3: the macro clock insertion is
# not balanced against this level's tree, and with SLVT cells every hold path is shorter still
# (472 endpoints, 1188 buffers, then RSZ-0060). Hold balancing is the silicon follow-on.
export SKIP_INCREMENTAL_REPAIR = 1

# The child macro's own layout, so the final GDS merge has real geometry for it instead of an
# empty cell ("LEF Cell ... has no matching GDS/OAS cell", which made every rung's finish exit
# non-zero). Each rung merges its child; the child merged its own child, so the top-level file
# ends up with the whole hierarchy's shapes.
export ADDITIONAL_GDS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/PE_int_slvt/results/asap7/PE_256/base/6_final.gds
