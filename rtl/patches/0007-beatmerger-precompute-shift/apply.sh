#!/bin/bash
# Apply patch 0007 (BeatMerger shift precompute). See README.md.
set -euo pipefail
RTL=$(cd "$(dirname "$0")/../.." && pwd)
python3 $RTL/patches/0007-beatmerger-precompute-shift/apply.py $RTL
