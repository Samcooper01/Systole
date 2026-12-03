# Mesh = 128x128: 2x2 grid of C3 macros (PEClusterInt64, 1684um each), pure abutment. The top of
# the 4-4-2 ladder. Only 4 macros, but the ~3.4mm die is the largest run (PDN/routing grid scale
# with area); watch memory here.
export PLATFORM    = asap7
export DESIGN_NAME = MeshInt128
M_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk
C3_ABS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int64_slvt/results/asap7/PEClusterInt64/base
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
export DIE_AREA  = 0 0 3396 3396
export CORE_AREA = 1 1 3395 3395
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
# Mesh grid: Metal 9 straps aligned to the C3 macros' Metal 9 pin straps (same pitch/offset), connect by same-net overlap; no via-connect (see mesh_pdn_m9_bridged.tcl). Untested until the Mesh runs.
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
export ADDITIONAL_GDS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster_int64_slvt/results/asap7/PEClusterInt64/base/6_final.gds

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


# v2: the macros start 8.1um from the die edge instead of 2.16um. Every one of the 3144
# violations in the first build was a Metal 5 spacing fault in the 0.16um strip at the die edge,
# where all 6656 bottom boundary pins turn their escape wires at once; nothing in the array
# itself violated anything. This gives those wires room to turn.

# Power grid aligned to the macros' Metal 9 pins (entry 25): the straps can only reach those
# pins by same-layer overlap, and with the flow's plain offset every pin missed. IR-drop
# analysis is enabled again here, since it is now the check that proves the grid connects.
