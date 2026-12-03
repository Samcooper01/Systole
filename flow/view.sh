#!/usr/bin/env bash
# Open an ORFS ODB in the OpenROAD GUI, scrubbing the VS Code snap environment
# that otherwise breaks Qt (libpthread). Usage: flow/view.sh <path-to .odb>
ODB="$1"
ORD=/home/sam/Geetus2.0/Flow/OpenROAD-flow-scripts/tools/install/OpenROAD/bin/openroad
exec env -i DISPLAY="${DISPLAY:-:0}" XAUTHORITY="$HOME/.Xauthority" HOME="$HOME" USER="$USER" \
  PATH=/usr/bin:/bin QT_QPA_PLATFORM=xcb ODB="$ODB" \
  "$ORD" -gui /home/sam/Geetus2.0/Systole/flow/view.tcl
