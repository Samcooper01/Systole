# ============================================================================
# ORFS (OpenROAD-flow-scripts) config for one INTEGER Systole Processing Element
# (PE_256): int8 x int8 multiply into int32 accumulate, output-stationary. This is
# the Fmax experiment: the accumulate recurrence is an integer multiply plus add
# (no floating-point align/normalize/round), so it should clock far above the
# floating-point PE's ~266 MHz. Hardened timing-driven with an aggressive clock.
# ============================================================================
export PLATFORM      = asap7
export DESIGN_NAME   = PE_256

# multi-corner sign-off (setup @ slow SS, hold @ fast FF)
PE_INT_DIR := $(dir $(lastword $(MAKEFILE_LIST)))
include /home/sam/Geetus2.0/Systole/flow/common/asap7-mmmc.mk

# RTL: the integer PE and its only submodule, the integer MacUnit.
export VERILOG_FILES = $(PE_INT_DIR)PE_256.sv $(PE_INT_DIR)MacUnit.sv

export SDC_FILE = $(PE_INT_DIR)constraint.sdc

# realistic density; timing-driven placement and routability are ON (ORFS defaults),
# which the earlier relaxed FP existence-pass did not lean on.
export CORE_UTILIZATION  = 65
export CORE_ASPECT_RATIO = 1
export CORE_MARGIN       = 2

# Push for Fmax: aggressive target period (ps). The report's period_min / fmax at the
# slow corner is the real answer regardless of whether it closes at this exact target.
export SYSTOLE_CLK_PS = 800

# Booth-encoded tree multiplier: maps $mul to a Booth tree; on the single-cycle integer MAC it
# gave the best clean (no-added-latency) result, ~721 MHz at the slow corner vs 669 without it.
export SYNTH_ARGS = -booth

# Cap detailed-route repair iterations: the rectangle-only pin-junction violations are
# router-unfixable and reach their floor within ~5 iterations, so 64 wastes ~60 of them.
export DETAILED_ROUTE_END_ITERATION = 8

# --- MACRO settings (for assembling the integer PE into the hierarchy) ---
# Keep the macro entirely on M5 and below (signal + power) so M6/M7 stay free for the parent
# cluster's power grid and routing (standard hierarchical practice, same as the FP PE macro).
export MAX_ROUTING_LAYER = M5
# Ring-less block PDN (no M6 ring, no perimeter M4/M5 ring over the boundary pins).
export PDN_TCL = /home/sam/Geetus2.0/Systole/flow/common/block_pdn_ringless.tcl
# Aligned boundary pins (align_pins.py output): a on LEFT/RIGHT (M4, tall pads), vertical
# families on BOTTOM/TOP (M5), snapped to tracks, so identical PEs abut with ~zero-length wires.
export POST_IO_PLACEMENT_TCL = $(PE_INT_DIR)int_pe_pins.tcl

# Threshold-voltage experiment: harden the whole PE in SLVT (Super-Low Threshold Voltage) cells.
# ASAP7 ships RVT / LVT / SLVT flavours of every cell at the SAME voltage corners, so this is a
# legitimate library choice, not an overdrive: at the slow corner (0.63 V, 100 C) an INVx2 is
# 9.25 ps in RVT, 7.42 in LVT, 6.25 in SLVT (about 32 percent faster), at roughly 10x the leakage.
# Standard practice for a timing-critical datapath; the array is exactly that.
export ASAP7_USE_VT = SLVT
