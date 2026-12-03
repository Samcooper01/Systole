export PLATFORM    = asap7
export DESIGN_NAME = Rocket
BLK_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
export CORNER      = WC
export SYSTOLE_CLK_PS = 900
export VERILOG_FILES = $(shell cat $(BLK_DIR)files.f)
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc
export CORE_UTILIZATION  = 50
export CORE_ASPECT_RATIO = 1
export CORE_MARGIN       = 2

# Super-Low Threshold Voltage retry (the library gave the Processing Element +65 percent,
# CSRFile +72 and DTLB_2 +69, all with zero violations).
export ASAP7_USE_VT = SLVT

# Post-route timing repair left ON (2026-09-21). SKIP_INCREMENTAL_REPAIR exists for the array rungs,
# where child macros' clock insertion makes thousands of boundary paths look hold-violating; Rocket
# has no macros. With it on, and with rtl/patches/0001-rocket-drop-bitcount applied (the RTL in the
# tree already carries it), this block measures 1334.1 MHz typical / 978.2 MHz slow, 0 violations.
