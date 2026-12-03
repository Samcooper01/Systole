# AccumulatorMem as a standalone MACRO (spread baseline). The big flops-heavy half of
# the accumulator subsystem (~74k um^2). Same baseline strategy as AccumulatorScale:
# force cells apart to beat congestion, do NOT chase timing. Goal = clean routed macro
# + abstract for the Scratchpad partition.
export PLATFORM    = asap7
export DESIGN_NAME = AccumulatorMem
export CORNER = WC
export SYSTOLE_CLK_PS = 15000
export SYSTOLE_IN_HOLD_PS = 1000
SYSTOLE_FLOW := $(dir $(lastword $(MAKEFILE_LIST)))
# The accumulator memory (mem_0) instantiates the mem_0_ext SRAM macro. Provide it as a
# graybox: the soft wrapper (defines mem_0_ext -> mem_0_ext_phys, mask tied off) plus the
# renamed unmasked FakeRAM .lef/.lib blackbox. Same bridge the Scratchpad uses.
SRAM_WRAP = /home/sam/eda/srams_systole/_wrappers
export VERILOG_FILES = $(shell cat $(SYSTOLE_FLOW)files.f) $(SRAM_WRAP)/mem_0_ext.v
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/common/block.sdc
export ADDITIONAL_LEFS = /home/sam/eda/srams_systole/mem_0_ext/mem_0_ext.lef
export ADDITIONAL_LIBS = /home/sam/eda/srams_systole/mem_0_ext/mem_0_ext.lib
export MACRO_PLACE_HALO = 20 20
# Wide channel so the huge SRAM data bus (the "mem" nets = 168k refs, the congestion)
# has room to fan out around the macro instead of piling up at its pins.
export MACRO_PLACE_CHANNEL = 80 80
# The congestion is vertical-dominant on the memory bus. Open M8/M9 (RC added in setRC.tcl)
# for two more routing layers of capacity over the dense SRAM interface.
export MAX_ROUTING_LAYER = M9
# FakeRAM graybox macro is abstract-only; allow it empty in GDS stream-out.
export GDS_ALLOW_EMPTY = .*_ext_phys
# AccumulatorMem is NOT the congested block (that is the scale datapath). The util-20
# spread scattered the logic and its SRAM into a big sparse core, giving huge clock skew
# to the SRAM and 2701 hold violations (RSZ-0060 buffer blowup). Use a normal, tighter
# core with timing-driven placement instead: shorter clock tree, far less skew.
export CORE_UTILIZATION = 15
export CORE_ASPECT_RATIO = 1
# The block IS congested (SRAM bus), so spread it. SKIP_CTS_REPAIR_TIMING below means the
# spread-induced clock skew no longer blows up hold repair, so routability-driven is safe now.
export GPL_ROUTABILITY_DRIVEN = 1
export GPL_TIMING_DRIVEN = 0
# Baseline: we do not care about timing, so skip the CTS hold repair. This avoids the
# RSZ-0060 max-buffer-count error; the block still routes and gives a valid area baseline.
export SKIP_CTS_REPAIR_TIMING = 1
# The accumulator memory (TwoPortSyncMem) synthesizes to flip-flops, not an SRAM macro;
# raise ORFS's unmapped-memory guard (default 4096) well above it so synth does not error.
export SYNTH_MEMORY_MAX_BITS = 1048576
# Keep FP/pipeline modules hierarchical so the SAT-based SHARE pass runs per-module
# (a few multipliers each) instead of on a flattened sea, avoiding the SHARE blowup.
export SYNTH_HIERARCHICAL = 1
export SYNTH_MINIMUM_KEEP_SIZE = 1000

# variant: banked
# 2026-09-24 banked SRAM: the 512x2048 FakeRAM macro (4110 pins on one 266 um edge, one per M4 track) is replaced by 8 x 512x256 banks (mem_0_bank_ext, 526 pins per 167 um edge) through the banked graybox wrapper; project clock and library, timing-driven, normal density
export VERILOG_FILES = $(shell cat $(SYSTOLE_FLOW)files.f) /home/sam/eda/srams_systole/_wrappers/mem_0_ext_banked.v
export ADDITIONAL_LEFS = /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lef
export ADDITIONAL_LIBS = /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
export SYSTOLE_CLK_PS = 900
export ASAP7_USE_VT = SLVT
export CORE_UTILIZATION = 32
export MACRO_PLACE_HALO = 5 5
export MACRO_PLACE_CHANNEL = 10 10
export GPL_TIMING_DRIVEN = 1
export GPL_ROUTABILITY_DRIVEN = 0
export SKIP_CTS_REPAIR_TIMING = 0
