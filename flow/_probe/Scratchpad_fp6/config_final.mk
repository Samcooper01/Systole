# Scratchpad SHELL (patch 0010): the Scratchpad with its accumulator half (banked accumulator
# memory, adders, scaler, scalar multipliers) hardened as the AccumulatorSubsystem macro. What is
# left: the four scratchpad banks (each around a 2048x1024 mem_ext SRAM macro), the DMA reader and
# writer, the TileLink buffers and queues, ~40k um^2 of logic around five macros. The flat block
# (1.2 M cells) converged in global route with the banked macro at 30% density on 2026-09-25 and then
# ran out of memory (59.6 GB of 62) before detailed route; see rtl/patches/0010-scratchpad-partition.
export PLATFORM    = asap7
export DESIGN_NAME = Scratchpad
export CORNER = WC
export SYSTOLE_CLK_PS = 900
export SYSTOLE_IN_HOLD_PS = 1000
SYSTOLE_FLOW := $(dir $(lastword $(MAKEFILE_LIST)))
SRAM_WRAP = /home/sam/eda/srams_systole/_wrappers
# 2026-11-01: the final layout merge uses the REAL v11j macro (abstract, models and layout), not the fake pin abstract
ACC_ABS = /home/sam/Geetus2.0/Systole/flow/_probe/accsub_real_v11
export VERILOG_FILES = $(shell cat $(SYSTOLE_FLOW)files.f) $(SRAM_WRAP)/mem_ext.v /home/sam/Geetus2.0/Systole/rtl/patches/0010-scratchpad-partition/AccumulatorSubsystem_bb.v
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/_probe/Scratchpad_fake/probe_hr.sdc
export CORE_UTILIZATION = 40
export CORE_ASPECT_RATIO = 1
export ADDITIONAL_LEFS = /home/sam/eda/srams_systole/mem_ext/mem_ext.lef $(ACC_ABS)/AccumulatorSubsystem_coarse.lef
export ADDITIONAL_LIBS = /home/sam/eda/srams_systole/mem_ext/mem_ext.lib $(ACC_ABS)/AccumulatorSubsystem_ss.lib
# multi-corner library lists (the Mesh idiom): the child macro's per-corner models join each corner
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk
export SS_LIB_FILES += $(ACC_ABS)/AccumulatorSubsystem_ss.lib
export TT_LIB_FILES += $(ACC_ABS)/AccumulatorSubsystem_tt.lib
export FF_LIB_FILES += $(ACC_ABS)/AccumulatorSubsystem_ff.lib
export MACRO_PLACE_HALO = 10 10
export MACRO_PLACE_CHANNEL = 20 20
# the macro's own layout, so the final GDS merge has real geometry for it (Mesh lesson)
export ADDITIONAL_GDS = $(ACC_ABS)/6_final.gds
export GDS_ALLOW_EMPTY = .*_ext_phys
export ASAP7_USE_VT = SLVT
export LEC_CHECK = 0
export SYNTH_HIERARCHICAL = 1
export SYNTH_MINIMUM_KEEP_SIZE = 1000
export SYNTH_MEMORY_MAX_BITS = 16384
# 2026-10-06: timing-driven global placement off for the shell: its buffering pass grew the design 77% chasing
# placeholder port paths and crashed the placer; the placement-stage resizer repairs on the legal placement
export GPL_TIMING_DRIVEN = 0
export GPL_ROUTABILITY_DRIVEN = 0
# 2026-09-26: the macro's Metal 7 obstruction is kept verbatim in the coarse abstract (26.6k rects) so
# the power grid's Metal 6 to Metal 7 vias over the macro's Metal 6 power pins have somewhere to land
# (PDN-0006 with the blanket).
# 2026-09-26: the accumulator macro is rebuilt with its signals capped at Metal 6 (its power pins are
# Metal 6), so the shell's straps live on Metal 7 and 8 and its own signals may use Metal 8:
# flow/common/shell_pdn_m7m8.tcl (the cluster idiom plus the FakeRAM Metal 4 pickup).
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/shell_pdn_m7m8.tcl
# 2026-10-25 5:45 AM: shell signals allowed on Metal 9 (the Metal 8 route overflowed in the channel left of the accumulator macro; wp24_route_m9.sh)
export MAX_ROUTING_LAYER = M9
export MACRO_ROWS_HALO_X = 1
export MACRO_ROWS_HALO_Y = 1
# 2026-09-26: the accumulator macro now carries Metal 8 power pins (accsub_pdn_m7m8.tcl), so the shell's
# straps move to Metal 8 / 9 (flow/common/shell_pdn_m8m9.tcl, Metal 8 straps aligned to the macro's
# pins) and the macros are placed by hand with the accumulator's origin on the 8 um strap pitch
# (tools/gen_shell_floorplan.py -> macro_place.tcl, floorplan.mk).
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/shell_pdn_m8m9.tcl
export MACRO_PLACEMENT_TCL = $(SYSTOLE_FLOW)macro_place.tcl
include $(SYSTOLE_FLOW)floorplan.mk
# 2026-10-25 5:45 AM: shell signals allowed on Metal 9 (the Metal 8 route overflowed in the channel left of the accumulator macro; wp24_route_m9.sh)
export MAX_ROUTING_LAYER = M9
# 2026-09-26: the die is sized by floorplan.mk (DIE_AREA / CORE_AREA); ORFS refuses a utilization target next to it
export CORE_UTILIZATION =
# 2026-10-06: the post-global-route repair loop chases the placeholder port paths for hours (the macro's
# ran 11 h for nothing); the placement-stage repair is where this block's timing is made.
export SKIP_INCREMENTAL_REPAIR = 1
# 2026-10-06: the clock-tree repair loop spends hours on placeholder port paths (-7 ns, 29k endpoints) and
# does not move them; the placement-stage repair is where this block's timing is made
export SKIP_CTS_REPAIR_TIMING = 1
export PRE_GLOBAL_PLACE_TCL = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/fences_v7b.tcl
export POST_GLOBAL_PLACE_TCL = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/unfence.tcl
export PRE_DETAIL_PLACE_TCL = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/pre_dp_v7g.tcl
export PRE_GLOBAL_ROUTE_TCL = /home/sam/Geetus2.0/Systole/flow/soc/gemmini/scratchpad/chain/shell_grt_layers.tcl
# 2026-10-25 7:15 PM: 25 congestion passes (Sam); 6:50 PM: 20 congestion passes (pass 20 left ~2,100 overflow cells, later passes gained little; the 30-pass run hit its 3 h limit at pass 23)
# 2026-10-25 3:50 PM: finish the global route with residual overflow for detailed routing to resolve (wp26 stalled)
export GLOBAL_ROUTE_ARGS = -congestion_report_iter_step 5 -verbose -allow_congestion -congestion_iterations 10
# 2026-10-26 3:40 AM: skip the global-route antenna repair: it found 0 violations but discarded the congested route state, and the stage failed at the next estimate_parasitics (EST-0005) after 8.5 h of routing
export SKIP_ANTENNA_REPAIR = 1
# 2026-10-26 9:30 PM (v6): 10 congestion passes; on v5 the passes after 10 bought little and took ~5 h
