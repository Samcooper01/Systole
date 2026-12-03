# ============================================================================
# ORFS design config for the Systole Mesh (16 Tiles).
# The Tile is a HARDENED MACRO here, not flattened: Mesh reads only Mesh.sv and
# treats each Tile as a black box, using the Tile's abstract views (LEF + Liberty)
# produced by the Tile build. The overnight runner discovers those abstract files
# from the Tile results and passes them in via ADDITIONAL_LEFS / ADDITIONAL_LIBS.
#
# Single default corner for this first Mesh existence pass (multi-corner macro
# wiring is a later step); the 16 Tile macros are auto-placed by ORFS.
# ============================================================================

export PLATFORM    = asap7
export DESIGN_NAME = Mesh

# Use the 816 config's Mesh: an 8x8 grid of 64 SIXTEEN-wide Tiles = 8*16 = 128x128 array.
# This matches the 16-wide Tile we already hardened (its abstract), unlike rtl/Mesh.sv which
# is a 4x4 grid of intractable 32-wide Tiles. Same 128x128 array, tractable tiling.
MESH816 = /home/sam/chipyard-saturn/sims/verilator/generated-src/chipyard.harness.TestHarness.SystoleFP8SaturnHier816Config/gen-collateral

# --- RTL: Mesh + a Verilog BLACKBOX STUB for Tile (ports only). The builtin Yosys
# frontend needs Tile defined at canonicalize; the .lib gives its timing at synth. ---
MESH_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
export VERILOG_FILES = $(MESH816)/Mesh.sv $(MESH_DIR)Tile_blackbox.v

# --- shared timing constraints ---
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc

# --- floorplan: FIXED die sized to the TIGHT tile grid (629um pitch = 40um channels). Grid
# spans to ~5192um; a 5.5mm die packs it. Tight channels shorten the inter-tile wires (io_out
# RIGHT -> io_in LEFT across the channel), cutting slew and the buffer count, and shrinking the
# die for less route memory. ---
export DIE_AREA  = 0 0 5500 5500
export CORE_AREA = 150 150 5350 5350
export CORE_ASPECT_RATIO = 1

# GRID PLACEMENT: hand-place logical mesh_i_j into physical grid slot (i,j) so the systolic
# nearest-neighbors are physically adjacent (short tile-to-tile wires). RTL-MP scattered them,
# which exploded timing-driven placement 470k->4.7M cells (RSZ-2005, never converged).
export MACRO_PLACEMENT_TCL = $(MESH_DIR)mesh_grid_placement.tcl
# Baseline placement drivers OFF: timing-driven carpet-bombed buffers on the long scattered
# wires; with the grid's short wires it is unneeded. Routability-driven off too (short wires
# => low congestion, and it avoids the churn we saw when there is nothing to fix).
export GPL_TIMING_DRIVEN = 0
export GPL_ROUTABILITY_DRIVEN = 0

# The 16 Tile macros come in as abstracts: .lef (outline + 1636 pins) + _typ.lib (timing).
TILE_ABS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile/results/asap7/Tile/base
export ADDITIONAL_LEFS = $(TILE_ABS)/Tile.lef
export ADDITIONAL_LIBS = $(TILE_ABS)/Tile_typ.lib
# Relaxed clock for the baseline (do not chase timing). Tile internal budget was 11 ns.
export SYSTOLE_CLK_PS = 15000
export SYSTOLE_IN_HOLD_PS = 1000
# 16 Tile macros auto-placed; give them halo + wide channels for the inter-tile web.
export MACRO_PLACE_HALO = 20 20
# Wide inter-tile channels (area is not a concern): room for the 470k interconnect std cells
# AND a repairable power grid between the 64 tiles, which the tight 40um channels denied.
export MACRO_PLACE_CHANNEL = 100 100
# Baseline: skip CTS hold repair so macro-boundary hold paths cannot trip RSZ-0060.
export SKIP_CTS_REPAIR_TIMING = 1
# MACRO-AWARE PDN: with 64 Tile macros, the default no-macro grid (M1-M2-M5-M6) ran M6 power
# straps over the Tiles and got blocked by their M7 obstruction (PDN-0006). Use the BLOCKS
# strategy: it defines an ElementGrid that connects each macro's VDD/VSS pins and routes the
# core straps in the channels around the macros instead of through them.
# With the Tile abstract now carrying DETAILED obstructions (detailed_abstract.tcl, ~4% M6/M7
# coverage instead of a blanket block), the standard macro-aware BLOCKS grid works - the M6
# straps have room over the tiles. No more custom M8/M9 PDN needed.
export PDN_TCL = /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/flow/platforms/asap7/openRoad/pdn/BLOCKS_grid_strategy.tcl
export MACRO_ROWS_HALO_X = 2
export MACRO_ROWS_HALO_Y = 2
