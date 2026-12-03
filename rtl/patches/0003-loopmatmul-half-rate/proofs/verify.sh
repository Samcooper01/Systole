#!/bin/bash
# Re-check patch 0003 (LoopMatmul at half rate). Usage: verify.sh [seeds] [steps per seed]
HERE=$(cd "$(dirname "$0")" && pwd)
exec $HERE/../../half_rate/verify_half_rate.sh LoopMatmul matmul $HERE/../original \
  LoopMatmulExecute,LoopMatmulLdA,LoopMatmulLdB,LoopMatmulLdD,LoopMatmulStC,LoopMatmulStCSpad,WeightedArbiter "$@"
