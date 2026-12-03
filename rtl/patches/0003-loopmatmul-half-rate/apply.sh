#!/bin/bash
# Apply patch 0003 (LoopMatmul at half rate) to the RTL tree. See README.md.
set -euo pipefail
RTL=$(cd "$(dirname "$0")/../.." && pwd)
python3 $RTL/patches/half_rate/half_rate.py $RTL --top LoopMatmul --dir soc/gemmini/loop \
  --private LoopMatmulExecute,LoopMatmulLdA,LoopMatmulLdB,LoopMatmulLdD,LoopMatmulStC,LoopMatmulStCSpad,WeightedArbiter \
  --copies Queue2_GemminiCmd:soc/gemmini/dma,ram_2x274:soc/gemmini/dma
