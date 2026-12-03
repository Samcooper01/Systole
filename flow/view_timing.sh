#!/usr/bin/env bash
# ============================================================================
# view_timing.sh - open a block stage in the OpenROAD GUI with timing loaded,
# so a critical path highlights on the layout. Uses a SCRUBBED environment
# (the VS Code snap terminal pollutes GTK/Qt vars and breaks the Qt GUI).
#
# Usage:
#   flow/view_timing.sh <odb> <sdc> [macro_lib] [to_filter]
# Example (Tile post-CTS, worst path to the io_out_c output ports):
#   flow/view_timing.sh \
#     flow/soc/gemmini/systolic/Mesh/Tile/results/asap7/Tile/base/4_cts.odb \
#     flow/soc/gemmini/systolic/Mesh/Tile/results/asap7/Tile/base/4_cts.sdc \
#     flow/soc/gemmini/systolic/Mesh/Tile/PE/results/asap7/PE_16384/base/PE_16384_ss.lib \
#     "io_out_c*"
# ============================================================================
set -euo pipefail
ROOT=/home/sam/Geetus2.0/Systole
OR=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad

ODB=$(readlink -f "$1")
SDCF=$(readlink -f "$2")
PELIB=$(readlink -f "${3:-}" 2>/dev/null || true)
TO="${4:-}"

env -i \
  DISPLAY="${DISPLAY:-:0}" \
  XAUTHORITY="$HOME/.Xauthority" \
  HOME="$HOME" USER="${USER:-sam}" \
  PATH=/usr/bin:/bin \
  QT_QPA_PLATFORM=xcb \
  ODB="$ODB" SDCF="$SDCF" PELIB="$PELIB" TO="$TO" \
  "$OR" -gui "$ROOT/flow/view_timing.tcl"
