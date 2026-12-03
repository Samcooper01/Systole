# 2026-11-16: fp5 = the TWO-CLOCK flat top with the Gemmini busy/interrupt crossing register, Scratchpad models re-exported with input checks (scratchpad_export2); otherwise as fp2 (SystoleFP8SaturnMesh1L0TwoClockConfig: processor tile at 1 GHz / 2, patch
# 0031; full-word top memories by read-modify-write, patch 0030). Netlist: glue_synth5 through prep_netlist.sh (no mask
# drop). Macro origins, power grid and bridges as verified in fp2probe (bridge_check: 4270 of 4270). Constraints:
# two_clock.sdc. Runs to the power grid; placement (with per-domain regions) is a separate, later step.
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
