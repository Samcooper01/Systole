#!/bin/bash
# Apply patch 0005 (split LoopConv's longest address sums across command_p's two stages). Needs 0002 first.
set -euo pipefail
RTL=$(cd "$(dirname "$0")/../.." && pwd)
python3 $RTL/patches/0005-loopconv-split-address/split_address.py $RTL \
  LoopConvExecute:b_addr LoopConvExecute:a_addr LoopConvLdWeight:spad_addr LoopConvLdWeight:dram_addr LoopConvSt:dram_addr LoopConvSt:pool_dram_addr
