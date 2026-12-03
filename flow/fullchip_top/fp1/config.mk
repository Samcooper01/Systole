# 2026-11-15: the flat top (ChipTop) floorplan v1, from the synthesized glue netlist (flow/fullchip_top/glue_synth, pads
# replaced by assigns, HW_Scratchpad renamed to the shell abstract's Scratchpad). One 1 GHz clock (Sam 11-15). This run stops
# at macro placement and tap cells so Sam can see the floorplan before anything is placed (Sam: "see the floorplan first").
export PLATFORM    = asap7
export DESIGN_NAME = ChipTop
export CORNER      = WC
SYSTOLE_FLOW := $(dir $(lastword $(MAKEFILE_LIST)))
include $(SYSTOLE_FLOW)macros.mk
export SYNTH_NETLIST_FILES = $(SYSTOLE_FLOW)ChipTop_glue.v
export SDC_FILE = /home/sam/Geetus2.0/Systole/flow/fullchip_top/glue_synth/glue.sdc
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
