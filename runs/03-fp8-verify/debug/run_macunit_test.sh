#!/bin/bash
source /home/sam/miniforge3/etc/profile.d/conda.sh
conda activate /home/sam/chipyard/.conda-env
cd /home/sam/chipyard && source env.sh
export SBT_OPTS="-Dsbt.ivy.home=$PWD/.ivy2 -Dsbt.global.base=$PWD/.sbt -Dsbt.boot.directory=$PWD/.sbt/boot/ -Dsbt.supershell=false -Xmx6g"
sbt "project gemmini" "testOnly gemmini.MacUnitFP8Test"
