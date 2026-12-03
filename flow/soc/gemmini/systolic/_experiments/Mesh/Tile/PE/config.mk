# ============================================================================
# ORFS (OpenROAD-flow-scripts) design config for one Systole PE (PE_16384).
# ASAP7 baseline, driven by the default flow. This is OUR design description;
# ORFS + the ASAP7 platform stay external.
#
# Run from the ORFS flow directory, e.g.:
#   make DESIGN_CONFIG=/home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile/PE/config.mk
# ============================================================================

export PLATFORM      = asap7
export DESIGN_NAME   = PE_16384

# --- multi-corner sign-off (setup @ slow SS, hold @ fast FF), shared setup ---
SYSTOLE_FLOW := $(dir $(lastword $(MAKEFILE_LIST)))
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk

# --- RTL: the PE and its full dependency closure (13 files in our repo) ---
SYSTOLE_RTL = /home/sam/Geetus2.0/Systole/rtl/soc/gemmini/systolic
export VERILOG_FILES = \
  $(SYSTOLE_RTL)/MacUnit.sv \
  $(SYSTOLE_RTL)/MulAddRecFNToRaw_postMul_e5_s11.sv \
  $(SYSTOLE_RTL)/MulAddRecFNToRaw_preMul_e5_s11.sv \
  $(SYSTOLE_RTL)/MulAddRecFN_e5_s11.sv \
  $(SYSTOLE_RTL)/MulFullRawFN_128.sv \
  $(SYSTOLE_RTL)/MulRawFN_128.sv \
  $(SYSTOLE_RTL)/MulRecFN_128.sv \
  $(SYSTOLE_RTL)/PE_16384.sv \
  $(SYSTOLE_RTL)/RecFNToRecFN_256.sv \
  $(SYSTOLE_RTL)/RecFNToRecFN_768.sv \
  $(SYSTOLE_RTL)/RoundAnyRawFNToRecFN_ie4_is4_oe5_os11.sv \
  $(SYSTOLE_RTL)/RoundAnyRawFNToRecFN_ie5_is13_oe5_os11.sv \
  $(SYSTOLE_RTL)/RoundRawFNToRecFN_e5_s11.sv

# --- our timing constraints ---
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile/PE/constraint.sdc

# --- floorplan: realistic density (~65%), matching the shipped ASAP7 designs ---
export CORE_UTILIZATION  = 65
export CORE_ASPECT_RATIO = 1
export CORE_MARGIN       = 2

# --- keep the PE macro ENTIRELY on lower metals (<= M5), both signal AND power,
#     so that when 1024 of them tile into the Tile, M6-M7 stay completely free for
#     the Tile's power grid and top routing (standard hierarchical practice). ---
export MAX_ROUTING_LAYER = M5
# BLOCK_grid_strategy = the macro-block PDN that tops out at M5 (pins M5, ring
# M4/M5, no M6 ring). Without this the PE keeps an M6 power ring that blocks the
# Tile's M6 straps over each macro (PDN ElementGrid finds no shapes to connect).
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/block_pdn_ringless.tcl
export POST_IO_PLACEMENT_TCL = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile/PE/pe_pins.tcl
