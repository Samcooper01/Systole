# C3 = 64x64: 4x4 grid of C2 Tile macros (PEClusterInt16, 416um each), pure abutment. Rung 4 of
# the 4-4-2 ladder, built by the generic tiler. NOTE: die ~1.70mm, the largest run before the Mesh.
#
# Channels are 6.032um, not the 2um the earlier builds used. With 2um the only route between
# one channel and the next is the channel network itself, because the child's abstract blocks
# every routable layer across its whole area; global routing ran out of channel capacity and
# pushed a clock net straight through a macro (four gcells of capacity-0 demand, GRT-0116).
# 6.032um rather than 6um: the extra 4.032um is exactly 84 track pitches, so the macro pitch
# keeps the same phase on the 0.048um grid that the routable build had. Same lesson as the
# Mesh's 6um channels, one rung lower.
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
export DIE_AREA  = 0 0 1700 1700
export CORE_AREA = 1 1 1699 1699
export CORE_ASPECT_RATIO = 1
export MACRO_PLACEMENT_TCL = $(C3_DIR)grid.tcl
export MACRO_PLACE_HALO = 0 0
export MACRO_ROWS_HALO_X = 0
export MACRO_ROWS_HALO_Y = 0
export SYSTOLE_CLK_PS = 900
export DETAILED_ROUTE_END_ITERATION = 8
# (native CTS test) export SKIP_CTS_REPAIR_TIMING = 1
export LEC_CHECK = 0
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/tile_pdn_m9.tcl
export POST_IO_PLACEMENT_TCL = $(C3_DIR)tile_pins.tcl


# Keep Metal 6 clear along the top/bottom edges so the PARENT can via-up onto this block's
# Metal 5 boundary pins (see edge_blockage.tcl).
export PRE_GLOBAL_ROUTE_TCL = /home/sam/Geetus2.0/Systole/flow/common/pre_grt_clock_layers.tcl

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

# Let this level route on Metal 8. The platform default caps routing at Metal 7, which leaves the
# only horizontal layers (Metal 4 and Metal 6) the ones the child macro blocks most, 40 and 29
# percent of its area. Metal 8 is blocked over just 12.7 percent of the macro and this level's
# power grid does not use it at all (Metal 1/2 followpins plus Metal 9 straps), so it is a free
# layer to fly over a macro on. Without it, a clock branch between two channels had no legal path
# and global routing pushed it straight through a macro (entry 28, GRT-0116 at 0.16% die usage).
export MAX_ROUTING_LAYER = M8

# Hand global routing's solution to the detailed router even with residual overflow.
# The overflow is two gcells on ONE clock net, on a die at 0.14 percent usage. Global routing
# works on a coarse gcell grid and calls those gcells closed because the child macro's Metal 8
# power straps span its full width on an 8um pitch; the detailed router sees the real shapes and
# the gaps between those straps. Letting it try is a five-minute experiment and it either routes
# the net legally or reports exactly which geometry defeats it, which is more than the global
# router's "capacity:0" tells us.
export GLOBAL_ROUTE_ARGS = -allow_congestion

# Skip antenna repair. With -allow_congestion the flow gets past global routing, then runs
# repair_antennas, which calls detailed placement internally and invalidates the global routing
# result; the next estimate_parasitics then fails with EST-0005 and the stage dies. The repair has
# nothing to do here in any case: the antenna check on this design reports 0 net violations and
# 0 pin violations, and ASAP7 ships no diode with LEF class CORE ANTENNACELL for it to insert
# (GRT-0246), so the step is pure loss.
export SKIP_ANTENNA_REPAIR = 1




# --- hand-built clock tree ---
# Clock-tree synthesis cannot build a multi-level tree here: this rung has no flip-flops of its
# own, so its 16 child macros all land in the macro sink bucket, the register bucket is empty, and
# the macro path is never entered (every -macro_clustering_* option is accepted and ignored). Its
# H-tree then stops after one level because bisecting 16 sinks gives 8 per sub-region and the stop
# threshold is 15, with no command-line way to change it. The result was two nets of fanout 8
# across a 1.7mm die, chopped into repeater chains by the resizer, and 559.6 ps of routed skew out
# of a 1501.6 ps period. See docs/pd-sticking-points.md entry 32.
# (native CTS test) export PRE_CTS_TCL = /home/sam/Geetus2.0/Systole/flow/common/pre_cts_htree.tcl
# export HTREE_PITCH_UM = 250
# export HTREE_LEAF = 4
# --- end hand-built clock tree ---
# export SYSTOLE_CTS_CLK_HILAYER = M6
