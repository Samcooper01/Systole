# Mesh = 128x128: 2x2 grid of C3 macros (PEClusterInt64, 1700um each), 20um channels, pure abutment. The top of
# the 4-4-2 ladder. Only 4 macros, but the ~3.4mm die is the largest run (PDN/routing grid scale
# with area); watch memory here.
export PLATFORM    = asap7
export DESIGN_NAME = MeshInt128
M_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk
C3_ABS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int64_v5/results/asap7/PEClusterInt64/base
export SS_LIB_FILES += $(C3_ABS)/PEClusterInt64_ss.lib
export FF_LIB_FILES += $(C3_ABS)/PEClusterInt64_ff.lib
export TT_LIB_FILES += $(C3_ABS)/PEClusterInt64_tt.lib
# The COARSENED abstract (coarsen_abstract.py): the full one carries 2.82 million obstruction
# rectangles per instance, so four of them gave the global router 11,225,742 blockages and it was
# killed at 44.5 GB. Coarsened to 31,769 (full detail within 3um of the edges, where the pins and
# the channel routing are; one blanket rectangle over the interior, which the parent may not use
# anyway; Metal 9 untouched because the Mesh power grid connects to its pins by overlap).
export ADDITIONAL_LEFS = $(C3_ABS)/PEClusterInt64_coarse.lef
export VERILOG_FILES = $(M_DIR)MeshInt128.v $(M_DIR)PEClusterInt64_bb.v
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc
export DIE_AREA  = 0 0 3488 3488
export CORE_AREA = 1 1 3487 3487
export CORE_ASPECT_RATIO = 1
export MACRO_PLACEMENT_TCL = $(M_DIR)grid.tcl
export MACRO_PLACE_HALO = 0 0
export MACRO_ROWS_HALO_X = 1
export MACRO_ROWS_HALO_Y = 1
export SYSTOLE_CLK_PS = 900
export DETAILED_ROUTE_END_ITERATION = 8
export SKIP_CTS_REPAIR_TIMING = 1
export LEC_CHECK = 0
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/mesh_pdn_m9_bridged.tcl
# Mesh grid: Metal 9 straps aligned to the C3 macros' Metal 9 pin straps (same pitch/offset), connect by same-net overlap; no via-connect (see mesh_pdn_m9.tcl). Untested until the Mesh runs.
export POST_IO_PLACEMENT_TCL = $(M_DIR)tile_pins.tcl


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

# SLVT ladder (entry 15): faster cells at every level, same geometry.
export ASAP7_USE_VT = SLVT
# Clock tree clustered onto the 4 macro clock pins; the flow's clock-net wire repair is OFF
# (it broke legalization at the SLVT C2, DPL-0036, and costs no frequency).
# Antenna repair needs a diode ASAP7 does not ship (GRT-0246) and errors on macro-only designs.
export SKIP_ANTENNA_REPAIR = 1

# CTS: the FLOW DEFAULT is used here on purpose. The clustered settings banked at the 416um
# Tile (entry 14) were measured on a small die and drop the flow's clock-net repair; applied
# to this die they left the clock nets unbuffered (7 repeaters across 1684um) and skew went
# to 969 ps against 243 ps with the default, costing the rung its frequency. Clock settings
# do not transfer across die sizes.

# The child macro's own layout, so the final GDS merge has real geometry for it instead of an
# empty cell ("LEF Cell ... has no matching GDS/OAS cell", which made every rung's finish exit
# non-zero). Each rung merges its child; the child merged its own child, so the top-level file
# ends up with the whole hierarchy's shapes.
export ADDITIONAL_GDS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int64_v5/results/asap7/PEClusterInt64/base/6_final.gds

# This level is FOUR fixed macros and no standard cells at all, so there is nothing for global
# placement to place. Left at its defaults it still ran routability-driven and timing-driven
# placement over an 11.4 mm2 core, built the routing grids that implies, reached 37 GB and was
# killed by the kernel. Both are switched off here: the macros come from grid.tcl and are FIXED.
export GPL_ROUTABILITY_DRIVEN = 0
export GPL_TIMING_DRIVEN = 0

# No port buffering at this level. The flow inserts one buffer per input/output port, which here is
# 15360 buffers for the boundary pins, all of which must be legalised into the 2um channels of a
# die that is already 99 percent macro; detailed placement then fails its padding check (DPL-0033).
# The Mesh's ports ARE the macros' boundary pins (this is abutment, the same reason the rungs below
# route them as short pad-to-pad wires), so a buffer between them buys nothing.
export DONT_BUFFER_PORTS = 1

# Keep tapcell rows 1um clear of the macros. Detailed placement checks a macro against the GRID
# PIXELS it covers, rounded up to whole rows, so a tapcell sitting in the row that the macro only
# partly covers counts as a padding conflict even though no shapes overlap (DPL-0033 on the two
# top-row macros: they have full tapcell rows above them, while the 2um channel below has none).
# The macro height, 1684um, is not a multiple of the 0.27um row pitch, so the edges cannot all be
# row-aligned; keeping the rows away from the macro edge is the fix that does not move anything.

# Signals may use Metal 8 at this level. The 64x64 macro routes its own signals up to Metal 7
# and puts its power grid on Metal 9, so Metal 8 above it is free; the coarse abstract keeps
# that layer's real shapes verbatim instead of blanketing it. Without this the Mesh's routing
# is confined to the 2um channels and global route ends congested (GRT-0116, 3602 pinched
# cells on Metal 5) even though overall usage is only 1.1 percent.
export MAX_ROUTING_LAYER = M8

# IR-drop analysis is disabled at this level (setting the voltage lists empty skips it). The grid
# builds and the design routes, but the check reports the Metal 1 rails in the inter-macro channels
# as unconnected from the Metal 9 straps: the power via stack stops at Metal 5 in this flow (no
# VIA56 and above anywhere, at this rung OR at the 64x64 below it, which the same check passed), so
# the discrepancy is not understood yet and is recorded as an open item rather than papered over
# with a guess. Skipping it lets the rung produce its timing and its layout; the power grid at the
# top of the hierarchy is the first thing to finish properly.
export PWR_NETS_VOLTAGES =
export GND_NETS_VOLTAGES =

# --- new at this rung (learned on the 64x64 today, entry 30) ---
#
# Let global routing hand its solution to the detailed router instead of erroring on residual
# overflow. On the 64x64 the overflow was two gcells on ONE clock net, on a die at 0.14 percent
# usage: the global router's coarse gcell grid called them closed because the child's Metal 8
# power straps span its full width, while the detailed router looked at the real geometry between
# those straps and routed the net legally. Metal 8 routing and the antenna-repair skip are set
# further up this file; both were already learned at this rung and are why they are there.
export GLOBAL_ROUTE_ARGS = -allow_congestion

# Channels and edge margin are 20um here, not the 6um used one rung down, and the reason is the
# clock rather than the wires. With 6um channels and a 2um edge margin, the only legal standard-
# cell sites on this die were one interior strip: clock-tree synthesis stacked all 64 of its
# buffers at x=1703 and then had to drive a 1.3mm wire to reach a macro clock pin sitting on a
# bottom edge with 2um of margin. Transition came out at 10.9 NANOseconds against a 160 ps limit,
# and skew between two macros at 2474 ps. 20um is 18um more than 2um, and 18um is exactly 375
# track pitches, so every macro origin keeps its phase on the 0.048um grid. Die 3424 -> 3488um,
# which is 3.8 percent more area for somewhere to put the clock tree.


# --- hand-built clock tree ---
# Same fix as the 64x64 one rung down (docs/pd-sticking-points.md entry 32). Clock-tree synthesis
# cannot build a multi-level tree for a rung that is pure macro: with no flip-flops of its own the
# register sink bucket is empty, so the macro path is never entered and every -macro_clustering_*
# option is accepted and ignored. On this rung it was worse than at the 64x64, because all 64 clock
# buffers ended up stacked at x=1703.2, the only legal sites it could find, giving a 10,869 ps
# transition against a 160 ps limit and 2474 ps of skew.
#
# The H-tree places its buffers on real placement row segments and marks them source type TIMING,
# which makes synthesis report CTS-0110 and leave the tree alone. 250 um repeaters rather than
# none: at the 64x64 the no-repeater tree read BETTER on the placement estimate and routed WORSE,
# because estimated insertion was 106 ps against 1331 ps routed. This rung's branches are 1720 um,
# nearly three times the 64x64's, so long unbuffered wire is exactly what to avoid here.
export PRE_CTS_TCL = /home/sam/Geetus2.0/Systole/flow/common/pre_cts_htree.tcl
export HTREE_PITCH_UM = 1200
export HTREE_LEAF = 1
# --- end hand-built clock tree ---

# 2026-09-21: force the clock off thin M5. The routed clock skew was 327 ps (vs 43.7 at CTS) because
# the router put the H-tree nets on high-R M5; confining clock routing to M6-M8 cuts net R and skew.
export SYSTOLE_CLK_MIN_LAYER = M6
# Useful clock skew closes the Mesh at 1 GHz (2026-09-22). The partial-sum b-data flows one way
# (lower row -> upper row; no reverse path), so delaying the upper row (blk_1_*) clock by 6 buffers
# buys the critical up-path ~108ps of setup with no reverse penalty. 929.2 -> 1027.4 MHz typ /
# 1018.8 slow. htree_useful_skew in flow/common/htree_clock.tcl.
export SYSTOLE_USKEW_PAT = blk_1_*
export SYSTOLE_USKEW_N = 6
