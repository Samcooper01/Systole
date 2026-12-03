# 2026-11-17: fp6 = the chip top to ASSEMBLE (place, clock tree, route): the two-clock flat top of the ports chip
# (SystoleFP8SaturnMesh1L0TwoClockSpadPortsConfig, patch 0033; netlist glue_synth6 through prep_netlist.sh). Floorplan,
# macro origins, power grid and bridges exactly as fp5 (bridge_check: 4270 of 4270). Macro libraries: the corrected list
# (fp5/plan/macros_e6.mk: chip-mode Scratchpad models of flow/_probe/scratchpad_export4). Constraints: two_clock.sdc.
# Every hardened macro is frozen; this top absorbs all fixes.
export PLATFORM    = asap7
export DESIGN_NAME = ChipTop
export CORNER      = WC
SYSTOLE_FLOW := $(dir $(lastword $(MAKEFILE_LIST)))
include $(SYSTOLE_FLOW)macros.mk
export SYNTH_NETLIST_FILES = $(SYSTOLE_FLOW)ChipTop_glue.v
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/fullchip_top/two_clock.sdc
export ASAP7_USE_VT = SLVT
export ADDITIONAL_LEFS = $(MACRO_LEFS)
export ADDITIONAL_LIBS = $(MACRO_SS)
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk
export SS_LIB_FILES += $(MACRO_SS)
export TT_LIB_FILES += $(MACRO_TT)
export FF_LIB_FILES += $(MACRO_FF)
export DIE_AREA  = 0 0 5128 3888
export CORE_AREA = 10 10 5118 3878
export MACRO_PLACEMENT_TCL = $(SYSTOLE_FLOW)macro_place.tcl
export MACRO_PLACE_HALO = 10 10
export MACRO_ROWS_HALO_X = 1
export MACRO_ROWS_HALO_Y = 1
export MAX_ROUTING_LAYER = M9
export LEC_CHECK = 0
export GDS_ALLOW_EMPTY = .*_ext
export PDN_TCL = $(SYSTOLE_FLOW)top_pdn.tcl
export POST_PDN_TCL = $(SYSTOLE_FLOW)post_pdn.tcl
# ---- placement (2026-11-17). The Scratchpad shell's proven large-block settings: no timing-driven or
# routability-driven global placement (the shell's timing-driven buffering pass grew the design 77% chasing boundary
# paths that no gate can fix, and the Mesh's grew 470k cells to 4.7M); the flow's repair_design still runs on the placed
# design (slew, capacitance, long wires). No timing repair loop in the clock tree or global route stages: the macro
# boundary paths are fixed by the frozen macros' models, and a repair loop that chases them runs for hours and
# changes nothing. Timing is measured at the typical corner after each stage and repaired by a separate, bounded step.
export GPL_TIMING_DRIVEN = 0
export GPL_ROUTABILITY_DRIVEN = 0
export SKIP_CTS_REPAIR_TIMING = 1
export SKIP_INCREMENTAL_REPAIR = 1
# Standard cells fill about 3% of the area the macros leave free, so density costs no area: 0.45 (platform default
# 0.60) leaves room beside the macro pin edges for repeaters, clock buffers and hold buffers.
export PLACE_DENSITY = 0.45
# ---- clock tree (2026-11-17). clock/pre_cts.tcl puts every clock consumer (the glue registers, each macro clock pin,
# each clock gate) on its own branch behind one buffer before the tree is built; the tool then builds one tree per
# branch with no latency matching of its own. The branches are balanced afterwards in a separate typical-corner session
# (clock/run_balance.sh), because this flow session carries three corners and would measure arrivals at the slow one.
export CTS_ARGS = -sink_clustering_enable -repair_clock_nets -no_insertion_delay
export PRE_CTS_TCL = $(SYSTOLE_FLOW)clock/pre_cts.tcl
# ---- global route (2026-11-17). The Scratchpad shell's proven layers: signals M2 to M9, clock M6 to M9.
export PRE_GLOBAL_ROUTE_TCL = $(SYSTOLE_FLOW)clock/pre_grt.tcl
