# 2026-11-17: glue synthesis of the two-clock top with patch 0033 (Scratchpad ports registered in the glue, execute owns the
# accumulator write port; RTL = SystoleFP8SaturnMesh1L0TwoClockSpadPortsConfig, verified in chip simulation). Copy of glue_synth5/config.mk.
# result is the cell count and area of the logic the flat top itself must place (Sam: see the floorplan first).
# The Mesh: the agent's generated wrapper is glue (int8 in, 256 int20 to FP16 converters out); the hardened MeshInt128 is the black box.
export PLATFORM    = asap7
export DESIGN_NAME = ChipTop
export CORNER      = WC
SYSTOLE_FLOW := $(dir $(lastword $(MAKEFILE_LIST)))
export VERILOG_FILES = $(shell cat $(SYSTOLE_FLOW)files.f)
export SDC_FILE = $(SYSTOLE_FLOW)glue.sdc
export ASAP7_USE_VT = SLVT
export SYNTH_HIERARCHICAL = 0
# (the generic pad cells hold tri-state buffers ASAP7 cannot map; ASAP7 has no pads, the chip pins are plain die pins)
export SYNTH_BLACKBOXES = Rocket FPU DCache Frontend PTW VectorBackend VectorMemUnit LoopConv LoopMatmul AlwaysOutTransposer \
  ReservationStation DTLB_2 CLINT TLDebugModuleInner TLPLIC DecoupledSerialPhy HW_Scratchpad MeshInt128 \
  cc_banks_0_ext cc_dir_ext mem_0_0_ext mem_ext mem_0_ext \
  GenericDigitalInIOCell GenericDigitalOutIOCell
export CORE_UTILIZATION = 30
export LEC_CHECK = 0
# the generated RTL is SystemVerilog (casts etc.) that the default Yosys reader rejects: use the slang frontend
export SYNTH_HDL_FRONTEND = slang
# the boot ROM (TLROM, 512 x 64 constants) is the one inferred memory above 4096 bits; a ROM becomes logic
export SYNTH_MEMORY_MAX_BITS = 32768
