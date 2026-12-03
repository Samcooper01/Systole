# ============================================================================
# 4x4 PE cluster (C1): 16 PE_16384 macros placed on a grid so the aligned-pin PEs
# abut with ~zero-length wires. The PE is a hardened MACRO here (abstract LEF + lib),
# NOT flattened - so the cluster route only sees 16 black boxes plus tiny interconnect,
# keeping memory small. This is the first rung of PE -> 4x4 -> 4x4 -> ... -> Mesh.
# ============================================================================
export PLATFORM    = asap7
export DESIGN_NAME = PECluster4

CLUSTER_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
# RTL: the cluster + a Verilog blackbox stub for PE_16384 (ports only) for the synth frontend.
export VERILOG_FILES = $(CLUSTER_DIR)PECluster4.v $(CLUSTER_DIR)PE_16384_bb.v

export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc

# Die sized to the 4x4 grid (PE pitch 32.6um, 5um offset -> array spans to ~133um).
export DIE_AREA  = 0 0 132.4 132.4
export CORE_AREA = 1 1 131.4 131.4
export CORE_ASPECT_RATIO = 1

# Hand-place the 16 PE macros into the grid so systolic neighbors abut.
export MACRO_PLACEMENT_TCL = $(CLUSTER_DIR)cluster_grid.tcl
export GPL_TIMING_DRIVEN = 0
export GPL_ROUTABILITY_DRIVEN = 0

# The PE comes in as an aligned-pin macro: abstract LEF (detailed OBS + landing pads) + lib.
PE_ABS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/Mesh/Tile/PE/results/asap7/PE_16384/base
export ADDITIONAL_LEFS = $(PE_ABS)/PE_16384.lef
export ADDITIONAL_LIBS = $(PE_ABS)/PE_16384_tt.lib

# Relaxed clock for the existence pass (not chasing timing yet).
export SYSTOLE_CLK_PS = 2000
export SKIP_CTS_REPAIR_TIMING = 1
export MACRO_PLACE_HALO = 0 0
export MACRO_ROWS_HALO_X = 0
export MACRO_ROWS_HALO_Y = 0

# Macro-aware PDN (16 PE macros): the BLOCKS strategy routes core straps in the channels
# and connects each macro's power pins, instead of running straps through the macro bodies.
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/cluster_pdn_ringless.tcl
export POST_IO_PLACEMENT_TCL = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/systolic/cluster4/cluster_pins.tcl

# Via-in-pin on Metal 4 to Metal 5: make the router drop the pad-to-upper-layer via
# directly inside the Metal 5 pin instead of routing a short min-width coplanar stub above
# it. The stub was the source of the rectangle-only notches (pad-width to stub-width step).
export VIA_IN_PIN_MIN_LAYER = M4
export VIA_IN_PIN_MAX_LAYER = M5
