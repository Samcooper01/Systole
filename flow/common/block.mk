# ============================================================================
# flow/common/block.mk - generic OpenROAD-flow-scripts (ORFS) wrapper.
#
# Include this from any block folder; `make` there runs the ORFS flow for THAT
# block, using the folder's own config.mk and writing every output into the folder.
# So the flow tree mirrors rtl/soc/, and `make` hardens "whatever folder we are in":
#
#   include /home/sam/Geetus2.0/Systole/flow/common/block.mk
#
# Targets:  make | make synth|floorplan|place|cts|route|finish | make gui_final | make clean_all
#
# It sources ORFS's env.sh (its own OpenROAD 26Q3 + Yosys 0.64) and forces system
# Python 3.10, so it works regardless of the active conda env. ORFS stays read-only;
# WORK_HOME points here so results/reports/logs/objects land in the block folder.
# ============================================================================

ORFS    := /home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts
DESIGN  := $(CURDIR)/config.mk
WORK    := $(CURDIR)
PYTHON  := /usr/bin/python3

FLOW = cd $(ORFS)/flow && source $(ORFS)/env.sh && \
       make DESIGN_CONFIG=$(DESIGN) WORK_HOME=$(WORK) PYTHON_EXE=$(PYTHON)

OPENROAD := $(ORFS)/tools/install/OpenROAD/bin/openroad
DETAIL   := /home/sam/Geetus2.0/Systole/flow/common/detailed_abstract.tcl

MAKEFLAGS += --no-print-directory
.PHONY: all synth floorplan place cts route finish generate_abstract gui_final clean_all
all:
	@bash -c '$(FLOW)'
synth floorplan place cts route finish gui_final clean_all:
	@bash -c '$(FLOW) $@'

# generate_abstract: run ORFS's abstract, then rewrite the LEF with DETAILED
# obstructions (ORFS blankets every occupied layer, which buries lower-layer pins
# from a parent router; the rewrite traces real metal so they stay reachable).
generate_abstract:
	@bash -c '$(FLOW) generate_abstract'
	@bash -c 'WORK=$(WORK) $(OPENROAD) -exit -no_init $(DETAIL)'
