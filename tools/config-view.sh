#!/bin/bash
# Flat one-screen summary of an elaborated Chipyard config.
# Usage:  config-view.sh [CONFIG] [CHIPYARD_DIR]
# Default: RocketConfig in /home/sam/chipyard
# Requires the config to have been built once (elaborated) in sims/verilator.

CONFIG=${1:-RocketConfig}
CY=${2:-/home/sam/chipyard}
CFGDIR="$CY/generators/chipyard/src/main/scala/config"
BASE="$CY/sims/verilator/generated-src/chipyard.harness.TestHarness.$CONFIG/chipyard.harness.TestHarness.$CONFIG"
DTS="$BASE.dts"
MEMS="$BASE.top.mems.conf"

echo "############################################################"
echo "#  CONFIG: $CONFIG"
echo "############################################################"

echo
echo "== SOURCE (the fragments it is composed of) =="
SRC=$(grep -rl "class $CONFIG extends Config" "$CFGDIR" 2>/dev/null | head -1)
if [ -n "$SRC" ]; then
  awk -v c="$CONFIG" '
    $0 ~ ("class " c " extends Config") {p=1; depth=0}
    p {
      line=$0; sub(/^[ \t]+/,"",line); print line;
      t=$0; o=gsub(/\(/,"",t); t=$0; cl=gsub(/\)/,"",t); depth += o - cl;
      if (depth<=0) exit;
    }' "$SRC"
  echo "  (defined in: $SRC)"
else
  echo "  (config source not found in $CFGDIR - it may live in another generator)"
fi

if [ ! -f "$DTS" ]; then
  echo
  echo "!! Not elaborated yet. Build it first:"
  echo "   cd $CY/sims/verilator && make CONFIG=$CONFIG"
  exit 0
fi

echo
echo "== CORES =="
awk '/cpu@/{c=1} c&&/compatible|riscv,isa|mmu-type|cache-size|cache-sets|tlb-size/{gsub(/^[ \t]+|;$/,"");print} /^\t\t};/{c=0}' "$DTS" | grep -E "rocket|isa|mmu|cache-size|cache-sets|tlb-size" | sort -u

echo
echo "== L2 CACHE =="
grep -A10 "cache-controller@" "$DTS" | grep -E "cache-size|cache-sets|cache-level|mshr" | sed 's/^[[:space:]]*//;s/;$//' | sort -u

echo
echo "== MEMORY REGIONS =="
grep -E "memory@" "$DTS" | sed 's/^[[:space:]]*//;s/ {.*//'

echo
echo "== PERIPHERALS (address-mapped devices) =="
grep -oE "[a-z][a-z0-9-]+@[0-9a-f]+" "$DTS" | grep -vE "^(cpu|memory)@" | sort -u | tr '\n' ' '; echo

echo
echo "== SRAM MACROS (what you floorplan) =="
cat "$MEMS" 2>/dev/null

echo
echo "== FILES (browse for more) =="
echo "  device tree : $DTS"
echo "  sram list   : $MEMS"
echo "  memory map  : $BASE.memmap.json"
echo "  full config : $BASE.json"
