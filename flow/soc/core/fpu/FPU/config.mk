export PLATFORM    = asap7
export DESIGN_NAME = FPU
BLK_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
export CORNER      = WC
export SYSTOLE_CLK_PS = 900
export VERILOG_FILES = $(shell cat $(BLK_DIR)files.f)
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc
export CORE_UTILIZATION  = 50
export CORE_ASPECT_RATIO = 1
export CORE_MARGIN       = 2

# Super-Low threshold library (2026-09-21). Rule: the canonical directory always holds the fastest
# run, even when it still misses 1 GHz, because the chip clock is set by its slowest blocks.
export ASAP7_USE_VT = SLVT
export LEC_CHECK = 0

# 2026-09-23, patch 0008 (split-multiplier FMA, fmaPipeDepth 6 -> FPUFMAPipe_l5 / MulAddRecFNPipe_l3):
# the 53x53 mantissa multiply is split across two stages and the rounded result is registered.
# Probe on the same files (flow/repair_retry/FPU_l5probe): 1168.4 MHz typical, 862.7 slow, 0 DRC.
# The stock-FMA build (636 MHz typical) is kept in flow/_superseded/FPU_0923_stockfma_636.
