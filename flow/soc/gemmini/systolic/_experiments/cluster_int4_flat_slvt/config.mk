# FLAT registered 4x4 integer cluster: real PE_256 RTL (not the black-box macro) so the
# typical-corner STA sees real standard cells with true per-corner timing. This is the
# honest MEASUREMENT of the assembled cluster's typical-corner Fmax, free of the
# corner-flat macro-lib artifact that depresses the macro-based cluster's typical read.
export PLATFORM    = asap7
export DESIGN_NAME = PEClusterInt4
FL_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk
export VERILOG_FILES = $(FL_DIR)PEClusterInt4.v $(FL_DIR)PE_256.sv $(FL_DIR)MacUnit.sv
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc
export CORE_UTILIZATION  = 65
export CORE_ASPECT_RATIO = 1
export CORE_MARGIN       = 2
export SYSTOLE_CLK_PS = 900
export SYNTH_ARGS = -booth
export DETAILED_ROUTE_END_ITERATION = 8
export SKIP_CTS_REPAIR_TIMING = 1
export LEC_CHECK = 0

# Flat (no macros) Super-Low-Vt C1, to validate the hierarchical Super-Low numbers the way the
# flat Regular-Vt C1 validated those: a flattened design has no abstract models in it, so its
# typical-corner Fmax is the ground truth the macro-based 626 ps must be checked against.
export ASAP7_USE_VT = SLVT
export SKIP_INCREMENTAL_REPAIR = 1
