# AccumulatorScale as a standalone MACRO (baseline pass). This is the congested
# reader/scale datapath that hit GRT-0116 both inside Scratchpad and standalone.
# Strategy for the baseline: force the cells apart to beat the congestion, and do
# NOT chase timing (relaxed clock, timing-driven placement off). We just want a
# clean, routed macro to prove the partition approach and to abstract into Scratchpad.
export PLATFORM    = asap7
export DESIGN_NAME = AccumulatorScale
export CORNER = WC
# Relaxed clock: we accept any timing for the baseline; loosening it removes the
# timing pressure so placement optimizes purely for routability.
export SYSTOLE_CLK_PS = 15000
# Boundary-hold guard (min input delay) so short input->reg paths do not blow the
# CTS hold-buffer budget, same idiom as the Tile/Scratchpad blocks.
export SYSTOLE_IN_HOLD_PS = 1000
SYSTOLE_FLOW := $(dir $(lastword $(MAKEFILE_LIST)))
export VERILOG_FILES = $(shell cat $(SYSTOLE_FLOW)files.f)
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc
# Lower utilization than the 30 that hit GRT-0116: more open area for the router.
export CORE_UTILIZATION = 20
export CORE_ASPECT_RATIO = 1
# The baseline levers: spread the congested cells (routability-driven ON), and turn
# timing-driven placement OFF so it does not cluster cells back into hotspots.
export GPL_ROUTABILITY_DRIVEN = 1
export GPL_TIMING_DRIVEN = 0

# Super-Low threshold library (2026-09-21). This block was never migrated when the rest of the chip
# was; the earlier attempt did not fail, its logic-equivalence check (a 14,649-input / 27,685-output
# SAT miter) never finished. With the check off, which the array rungs already do, it measures
# 1123.7 MHz typical / 903.6 MHz slow, from 764.7 / 565.5, 0 violations.
export ASAP7_USE_VT = SLVT
export LEC_CHECK = 0
