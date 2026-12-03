#!/bin/bash
# Apply patch 0006 (register LoopConv's per-slot "rows/columns without dilation"). Needs 0002 and 0005 first.
set -euo pipefail
RTL=$(cd "$(dirname "$0")/../.." && pwd)
python3 $RTL/patches/0006-loopconv-register-slot-dims/apply.py $RTL
