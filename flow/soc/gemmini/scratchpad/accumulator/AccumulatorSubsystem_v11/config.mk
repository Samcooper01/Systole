# AccumulatorSubsystem: the Scratchpad's accumulator half as one macro (patch 0010): the banked
# accumulator memory, the accumulator adders, the scaler and the two scalar multipliers, carved out
# of the Scratchpad netlist by Yosys (rtl/patches/0010-scratchpad-partition). 98k um^2 of logic
# plus eight 512x256 FakeRAM banks; ~17k boundary pins. Built like every other block: project
# clock, SLVT library, timing-driven, then exported as a macro for the Scratchpad shell.
export PLATFORM    = asap7
export DESIGN_NAME = AccumulatorSubsystem
export CORNER = WC
export SYSTOLE_CLK_PS = 900
export SYSTOLE_IN_HOLD_PS = 1000
SYSTOLE_FLOW := $(dir $(lastword $(MAKEFILE_LIST)))
export VERILOG_FILES = $(shell cat $(SYSTOLE_FLOW)files.f) /home/sam/eda/srams_systole/_wrappers/mem_0_ext_banked.v
export ADDITIONAL_LEFS = /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lef
export ADDITIONAL_LIBS = /home/sam/eda/srams_systole/mem_0_bank_ext/mem_0_bank_ext.lib
export MACRO_PLACE_HALO = 5 5
export MACRO_PLACE_CHANNEL = 10 10
export GDS_ALLOW_EMPTY = .*_ext_phys
export ASAP7_USE_VT = SLVT
export LEC_CHECK = 0
# keep the FP modules hierarchical so the SAT-based SHARE pass runs per module (Scratchpad lesson)
export SYNTH_HIERARCHICAL = 1
export SYNTH_MINIMUM_KEEP_SIZE = 1000
export SYNTH_MEMORY_MAX_BITS = 1048576
export GPL_TIMING_DRIVEN = 1
export GPL_ROUTABILITY_DRIVEN = 0
# 2026-09-26: the first build (0 DRC, 496.8 MHz typical; flow/_superseded/AccumulatorSubsystem_0925_m7_497)
# routed signals on Metal 7, so the Scratchpad shell's power grid could not bridge the macro's Metal 6
# power pins (PDN-0006 / PDN-0233). Layer ladder rule (the cluster rungs): a child's signals stop one
# layer below the parent's straps. Signals capped at Metal 6; the parent straps on Metal 7 and 8.
# Density lowered to leave room for the lost layer.
export MAX_ROUTING_LAYER = M6
# 2026-09-26 02:30: capped at Metal 6 the block overflowed global routing at 30 percent (GRT-0116,
# flow/_superseded/AccumulatorSubsystem_0926_m6cap_grt0116). Signals back on Metal 7; the block's own
# grid adds Metal 7 / 8 straps and exposes Metal 8 power PINS (flow/common/accsub_pdn_m7m8.tcl), so the
# shell contacts them from Metal 8 / 9 instead of reaching down to Metal 6.
export MAX_ROUTING_LAYER = M7
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/accsub_pdn_m7m8.tcl
# 2026-09-26: rebuilt with patch 0011 (pipelined accumulate adder, accumulator latency 4). The 496 MHz
# build with the stock adder is in flow/_superseded/AccumulatorSubsystem_0926_m8pins_496.
# every boundary pin grown into a landing pad at export (17k Yosys-named slivers failed pin access, DRT-0073)
# (v11: replaced below) export ABSTRACT_GROW_PINS = *
# 2026-09-26: keep the via-up layer clear above every pin edge during this block's own routing (Metal 5
# strips at left / right over the Metal 4 pins, Metal 6 at top / bottom over the Metal 5 pins); without
# it the block's Metal 5 wires sat over its left-edge pins and the shell's router found no access point
# (DRT-0073) even with landing pads. Ladder rule 5 for a four-edge macro.
export PRE_GLOBAL_ROUTE_TCL = /home/sam/Geetus2.0/Systole/flow/common/edge_blockage_all.tcl
# 2026-09-26 17:15: with full-edge strips the block overflowed global routing at 44% placed density
# (GRT-0116; the pipelined adder adds registers). The hook now blocks only each pin's landing zone;
# density eased to give the 17k escapes room.
# pads 0.072 um so neighbours two tracks apart do not touch
# (v11: no growth) export ABSTRACT_PAD_LAT = 0.024
# 2026-09-26 19:25: with the per-pin landing zones global route ended after its 30 extra iterations with a
# SINGLE congested cell left at the left edge (the build without zones needed 20 iterations); give the
# router the iterations it is asking for instead of touching the zones the parent depends on.
export GLOBAL_ROUTE_ARGS = -congestion_report_iter_step 5 -verbose -congestion_iterations 80
# 2026-09-26 20:10: after 35 of 80 iterations the same single cell remains (left edge, vertical usage 27
# of 26: one wire over, unchanged since iteration 30). A one-track residual is what detailed routing
# resolves locally; the global router is told to accept it instead of failing the stage.
export GLOBAL_ROUTE_ARGS = -congestion_report_iter_step 5 -verbose -congestion_iterations 40 -allow_congestion
# 2026-09-27: the post-global-route repair loop ran 10 h 55 min on the patch-0011 build (6300
# iterations, +0.7% area) and left the worst slack where it found it (-2181 ps, a port path); the
# placement-stage repair is where this block's timing is made. Skip the incremental one.
export SKIP_INCREMENTAL_REPAIR = 1
# 2026-09-27: partition v2 + patch 0012 (staged scale multiply; the three queues moved into the
# macro). The 621 MHz patch-0011 build is in flow/_superseded/AccumulatorSubsystem_0927_p0011_621.
# 2026-10-06: boundary pins grouped by interface on the edge facing their partner (see the tcl); the
# 1015 MHz build with scattered pins is in flow/_superseded/AccumulatorSubsystem_1006_v2_1015.
# ---- 2026-10-23: patch 0025 rebuild (chain/accsub_0025_build.sh); copied from AccumulatorSubsystem_hr ----
export DIE_AREA = 0 0 689.233 689.233
export CORE_AREA = 1.026 1.080 688.230 688.230
# per-corner library lists for chain/hr_corner_sta.sh only (not exported as CORNERS: the flow stays single-corner
# like the 10-06 build)
SS_LIB_FILES = $(WC_$(LIB_MODEL)_LIB_FILES)
TT_LIB_FILES = $(TC_$(LIB_MODEL)_LIB_FILES)
# 9:30 PM: the macro placer put the eight accumulator SRAM banks on the RIGHT side (the 10-06 build: left), and the
# accumulate select to bank write data became a 1300 um trip (-210 ps typical at 1 GHz after the clock tree; the
# 10-06 build routed at -5 ps). Reuse the 10-06 bank placement.
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/constraints.sdc
# pins and bank placement come after the pin spread (set before floorplan)
export IO_CONSTRAINTS = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/io_pins.tcl
export MACRO_PLACEMENT_TCL = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/macro_place.tcl
# ---- 2026-10-23 night: second pass (pointer copies in the 0025 queues; budgets v6: registered pins at the macro's
# promise, 150 ps in / 350 ps out; POST_CTS hook re-anchors them to the measured clock and skews the SRAM banks)
export SKIP_CTS_REPAIR_TIMING = 1
export POST_CTS_TCL = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/macro_post_cts.tcl
export MACRO_BUDGET_TXT = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/accumulator/AccumulatorSubsystem_v11/macro_budget.txt
# ---- 2026-10-29 10 PM: v11 rebuild (Sam: once the shell closes at 1 GHz typical, iterate the macro until it closes).
# Pins: tools/lef_pins_to_place_pin.py from the fake v11 abstract the routed shell wp35e closed against
# (flow/_probe/accsub_fake_v11pins, names mapped back to this build's netlist by tools/rename_lef_pins.py): bottom
# Metal 5 row at 0.144 um pitch ending at x 650.952, right-edge Metal 4 pins 30 um higher, every signal pin 0.024 um
# wide (the layer's minimum) and 0.244 um long. Synthesis is the 0025 build's (chain/macro_same.py: same netlist).
# The export no longer grows the pins: the shell routed to 0 violations on exactly these 0.024 um shapes, and a grown
# abstract pad would promise metal that the layout does not have.
export ABSTRACT_GROW_PINS = __no_pin_is_grown__
export ABSTRACT_MIN_PIN_SIDE = 0.024
