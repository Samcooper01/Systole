# ============================================================================
# FLAT 16x16 Tile (256 PEs synthesized as STANDARD CELLS, no PE macros).
# Chosen (Sam, 2026-08-14) after the PE-as-macro approach hit an unwinnable pin-access
# conflict: the PE's io_in/io_out pins are interleaved at ~0.15um and cannot both get
# access points in a 256-macro array. Flattening removes macro pin access entirely.
# The Mesh will tile THIS flat Tile as a macro (far fewer boundary pins than 256 PEs).
#
# Combinational 16-deep tile (Option B). The macro version is saved as config_macro.mk.bak.
# ============================================================================
export PLATFORM    = asap7
export DESIGN_NAME = Tile
export CORNER = WC

SYSTOLE_FLOW := $(dir $(lastword $(MAKEFILE_LIST)))

# 16-deep combinational path; keep the same budget the macro tile used (routing RC over
# the ~600um die pushes the 16-deep chain to ~9400 ps; 11000 ps closes with margin).
export SYSTOLE_CLK_PS = 11000
# Boundary-hold guard: large min-input delay so the ~thousands of short input->PE-register
# paths do not blow the CTS hold-buffer budget (that boundary hold belongs to the Mesh).
export SYSTOLE_IN_DELAY_PS = 70
export SYSTOLE_IN_HOLD_PS   = 1000

# Full flat closure: Tile.sv + PE_16384.sv + MacUnit + the FP8 multiply-add tree.
export VERILOG_FILES = $(shell cat $(SYSTOLE_FLOW)files_flat.f)
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc

# Standard-cell floorplan (no macros): let ORFS size the die from utilization. 256 PEs of
# ~400um^2 logic -> ~100k um^2; 45% util leaves routing room for the dense passthrough web.
export CORE_UTILIZATION  = 45
export CORE_ASPECT_RATIO = 1
export PLACE_DENSITY      = 0.55

# Keep the PE hierarchical during synthesis (mapped ONCE, instantiated 256x) instead of
# flattening 256 FP8 multipliers into one gate sea - that flattening blows up Yosys's
# SAT-based SHARE pass and ABC mapping. keep_hierarchy is a NETLIST attribute only: place
# and route still implement standard cells (no macros), so the pin-access problem is gone.
export SYNTH_HIERARCHICAL = 1
export SYNTH_MINIMUM_KEEP_SIZE = 1000

# ALIGNED PIN PLACEMENT: force io pins to systolic-aligned positions so abutting tiles connect
# with zero-length wires (Mesh.scala dataflow: only 'a' horizontal L/R, all else vertical T/B).
# Kills the ~600um inter-tile wires that caused the 637k slew-repair buffers at the Mesh level.
export POST_IO_PLACEMENT_TCL = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile/tile_pins.tcl
