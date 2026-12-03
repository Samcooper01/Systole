#!/bin/bash
# Apply patch 0002 (LoopConv at half rate) to the RTL tree. See README.md.
set -euo pipefail
RTL=$(cd "$(dirname "$0")/../.." && pwd)
python3 $RTL/patches/half_rate/half_rate.py $RTL --top LoopConv --dir soc/gemmini/loop \
  --private LoopConvLdBias,LoopConvLdInput,LoopConvLdWeight,LoopConvExecute,LoopConvSt,Pipeline_3,Pipeline_4,Pipeline_5,Pipeline_6,Pipeline_7 \
  --copies Queue2_GemminiCmd:soc/gemmini/dma,ram_2x274:soc/gemmini/dma
