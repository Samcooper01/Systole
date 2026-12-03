#!/bin/bash
# Re-check patch 0002 (LoopConv at half rate). Usage: verify.sh [seeds] [steps per seed]
HERE=$(cd "$(dirname "$0")" && pwd)
exec $HERE/../../half_rate/verify_half_rate.sh LoopConv conv $HERE/../original \
  LoopConvLdBias,LoopConvLdInput,LoopConvLdWeight,LoopConvExecute,LoopConvSt,Pipeline_3,Pipeline_4,Pipeline_5,Pipeline_6,Pipeline_7 "$@"
