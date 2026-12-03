#!/bin/bash
# Build the full-chip RTL (Register Transfer Level) of Systole from ONE elaboration plus every Verilog-level
# transform, in a fixed order, into a new directory. Nothing under rtl/soc or rtl/patches is modified.
#
#   build_fullchip_rtl.sh [CONFIG] [OUT]
#     CONFIG  default SystoleFP8SaturnMesh1L0Config (flow/fullchip/elab.sh elaborates it): 1x1 tiles,
#             tile_latency 0, mesh_output_delay 1, the pipeline shape of the hardened integer Mesh
#     OUT     default rtl/fullchip/<CONFIG>
#
# Order (each step stops the build on failure):
#   1. copy the elaboration's simulation file list (chipyard sim_files.common.f) into OUT/gen
#   2. RTL-level patches on the copies, in number order: 0001 (Rocket), 0002, 0005, 0006 (LoopConv),
#      0003 (LoopMatmul), 0007 (BeatMerger). 0004 is parked and not applied.
#      Patches 0008, 0009, 0011 to 0028 are Chisel and are already in the elaboration (0020 and 0029 off).
#   3. the Scratchpad: the exact sources of the two hardened Scratchpad macros (the half-rate-transformed shell,
#      patches 0010 and 0024, and the accumulator macro's RTL), renamed HW_* and wrapped (wires only) in the
#      chip's port names; see tools/fullchip_spad_import.py
#   5. the Mesh: the hardened integer array (MeshInt128 and the cluster and PE sources it was built from,
#      children renamed HWM_*) behind tools/gen_mesh_int_wrapper.py's wrapper (int8 in, FP16 out; Sam
#      approved 2026-11-15). MESH=generated keeps the elaboration's FP8 Mesh instead (a placeholder only).
#   6. TWO_CLOCK (default on for *TwoClock* configurations): tools/fullchip_two_clock.py splits the tile into the slow
#      processor domain and the fast Gemmini domain and adds the divider (rtl/fullchip/src/SystoleClockDiv2.sv)
# Output: OUT/fullchip.f (the file list to simulate or synthesize) and OUT/BUILD.log.
set -o pipefail
S=/home/sam/Geetus2.0/Systole; CH=/home/sam/chipyard-saturn
CONFIG=${1:-SystoleFP8SaturnMesh1L0Config}; OUT=${2:-$S/rtl/fullchip/$CONFIG}
G=$CH/sims/verilator/generated-src/chipyard.harness.TestHarness.$CONFIG
P=$S/rtl/patches; P10=$P/0010-scratchpad-partition
INST=reader,writer,zero_writer,zero_writer_pixel_repeater,mvin_scale_pixel_repeater,read_issue_q,write_dispatch_q_q,write_issue_q,dma_read_pipe,dma_read_pipe_1,dma_read_pipe_2,dma_read_pipe_3
MESH=${MESH:-int}
[ -s $G/sim_files.common.f ] || { echo "BUILD STOP: no elaboration for $CONFIG ($G)"; exit 1; }
# OUT may already hold the configuration's design note (DESIGN.md), written before the build; anything else stops it
[ -e $OUT ] && [ -n "$(ls -A $OUT | grep -v '^DESIGN.md$')" ] && { echo "BUILD STOP: $OUT exists; remove it first"; exit 1; }
mkdir -p $OUT/gen $OUT/tmp; LOG=$OUT/BUILD.log
say(){ echo "$(date '+%m-%d %I:%M %p') $*" | tee -a $LOG; }
say "BUILD START $CONFIG -> $OUT (MESH=$MESH)"

# ---- 1. copy the elaboration
n=0; : > $OUT/gen.f
for f in $(grep -vE '^\s*$|^#' $G/sim_files.common.f); do
  [ -f "$f" ] || { say "BUILD STOP: listed file missing: $f"; exit 1; }
  cp "$f" $OUT/gen/; echo "$OUT/gen/$(basename $f)" >> $OUT/gen.f; n=$((n+1))
done
say "1. copied $n files from the elaboration"

# ---- 2. RTL-level patches (each written against rtl/soc/<dir>/<file>; applied to the flat copies)
apply_patch(){ # $1 patch file, $2 strip prefix of its paths inside a tree rooted at rtl/
  local pf=$1 t=$OUT/tmp/patch; rm -rf $t; mkdir -p $t
  local files; files=$(grep -E '^\+\+\+ ' $pf | awk '{print $2}' | sed 's#^b/##; s#^rtl/##')
  for rel in $files; do mkdir -p $t/$(dirname $rel); b=$(basename $rel)
    [ -f $OUT/gen/$b ] && cp $OUT/gen/$b $t/$rel; done
  (cd $t && patch -s -p$2 --batch --no-backup-if-mismatch < $pf) || return 1
  for rel in $files; do b=$(basename $rel)
    [ -f $t/$rel ] || return 1
    [ -f $OUT/gen/$b ] || echo "$OUT/gen/$b" >> $OUT/gen.f
    cp $t/$rel $OUT/gen/$b; done
}
apply_patch $P/0001-rocket-drop-bitcount.patch 2 || { say "BUILD STOP: patch 0001 did not apply"; exit 1; }
# A patch that does not apply stops the build, with one exception: the module it patches is not part of the chip any
# more. That is the case for a module that lives only under the elaboration's Scratchpad, which step 3 drops for the
# hardened one (the hardened sources carry their own patched copy). Example: 0007 (BeatMerger) once the elaboration
# simplifies the reader (patch 0033: the accumulator write valid is the constant 1). tools/rtl_unreachable.py decides.
applied="0001"; notneeded=""
for p in 0002-loopconv-half-rate 0005-loopconv-split-address 0006-loopconv-register-slot-dims 0003-loopmatmul-half-rate 0007-beatmerger-precompute-shift; do
  if apply_patch $P/$p.patch 1; then applied="$applied ${p%%-*}"; continue; fi
  mods=$(grep -E '^\+\+\+ ' $P/$p.patch | sed -E 's#^\+\+\+ +[^ \t]*/([A-Za-z0-9_]+)\.s?v.*#\1#' | sort -u | tr '\n' ' ')
  python3 $S/tools/rtl_unreachable.py $OUT/gen TestHarness Scratchpad $mods 2>&1 | tee -a $LOG | grep -q '^UNREACHABLE' \
    || { say "BUILD STOP: patch $p did not apply"; exit 1; }
  notneeded="$notneeded ${p%%-*}"
done
say "2. RTL-level patches applied: $applied${notneeded:+; not applicable and not needed (module only under the dropped Scratchpad):$notneeded}"

# ---- 3 and 4. the Scratchpad: the exact hardened sources (patches 0010 and 0024 already applied in them)
# The frozen shell (flow/_probe/Scratchpad_fp6/files.f: the half-rate-transformed shell) and the accumulator
# macro's RTL (the partition's AccumulatorSubsystem plus its closure) were elaborated with 4x4 tiles of 32x32;
# tools/fullchip_spad_import.py renames their modules HW_* and wraps them in the chip's Scratchpad port names
# (a wires-only wrapper, element <A>_<B> = element <A*32+B>_0). The elaboration's own Scratchpad is dropped.
# SPAD_TIE_LOW (environment, a regular expression): hardened Scratchpad INPUT ports that this chip configuration does
# not have (patch 0033: ex_write_to_spad = false removes the bank write port) are tied to zero in the wrapper.
# SPAD_TIE_HIGH: the same for inputs the chip holds at 1 (patch 0033: the accumulator write valid; the elaboration
# removes a port whose only driver is a constant), tied to one.
grep -v '/Scratchpad_partitioned\.v$' $S/flow/soc/gemmini/scratchpad/chain/accsub_files_v2.f > $OUT/macro_src.f
echo "$P10/AccumulatorSubsystem.v" >> $OUT/macro_src.f
python3 $S/tools/fullchip_spad_import.py --files $S/flow/_probe/Scratchpad_fp6/files.f $OUT/macro_src.f --keep plusarg_reader \
  --top Scratchpad --prefix HW_ --chip-top-file $OUT/gen/Scratchpad.sv --out-dir $OUT/spad --out-filelist $OUT/spad.f \
  ${SPAD_TIE_LOW:+--tie-low "$SPAD_TIE_LOW"} ${SPAD_TIE_HIGH:+--tie-high "$SPAD_TIE_HIGH"} 2>&1 | tee -a $LOG \
  | grep -q '^SPAD IMPORT' || { say "BUILD STOP: the Scratchpad import refused"; exit 1; }
grep -v '/Scratchpad\.sv$' $OUT/gen.f > $OUT/fullchip.f; rm -f $OUT/gen/Scratchpad.sv; cat $OUT/spad.f >> $OUT/fullchip.f
say "3. Scratchpad: hardened shell + macro sources imported as HW_*, behind the chip's port names"

# ---- 5. the Mesh
SYS=$S/flow/soc/gemmini/systolic
case $MESH in
  int)
    mkdir -p $OUT/mesh
    python3 $S/tools/gen_mesh_int_wrapper.py $OUT/gen/Mesh.sv $OUT/mesh/Mesh.sv 2>&1 | tee -a $LOG | grep -q '^MESH WRAPPER' \
      || { say "BUILD STOP: the Mesh wrapper generator refused"; exit 1; }
    # the hardened array's sources, exactly the files each rung was synthesized from; children renamed HWM_* so they
    # cannot collide with the elaboration's modules (MeshInt128 keeps its name: the wrapper instantiates it)
    for f in $SYS/PE_int_slvt/MacUnit.sv $SYS/PE_int_slvt/PE_256.sv $SYS/cluster_int4_slvt/PEClusterInt4.v \
             $SYS/cluster_int16_slvt_defcts/PEClusterInt16.v $SYS/cluster_int64_v5/PEClusterInt64.v $SYS/mesh_int128_v2/MeshInt128.v; do
      sed -E 's/\b(MacUnit|PE_256|PEClusterInt4|PEClusterInt16|PEClusterInt64)\b/HWM_\1/g' $f > $OUT/mesh/HWM_$(basename $f)
    done
    cp $S/rtl/fullchip/src/SystoleInt20ToFP16.sv $OUT/mesh/
    grep -vE '/gen/(Mesh|Tile|PE_16384)\.sv$' $OUT/fullchip.f > $OUT/fullchip.f.new
    ls $OUT/mesh/*.sv $OUT/mesh/*.v >> $OUT/fullchip.f.new; mv $OUT/fullchip.f.new $OUT/fullchip.f
    rm -f $OUT/gen/Mesh.sv $OUT/gen/Tile.sv $OUT/gen/PE_16384.sv
    say "5. Mesh: the hardened integer array behind the generated wrapper (int8 in, FP16 out)" ;;
  generated) say "5. MESH PLACEHOLDER: the elaboration's FP8 Mesh is kept; the hardened Mesh (MeshInt128) is NOT in this RTL" ;;
  *) say "BUILD STOP: MESH=$MESH unknown"; exit 1 ;;
esac
# ---- 6. two clock domains (option A, 2026-11-15): on for configurations named *TwoClock* (TWO_CLOCK=0/1 overrides)
case $CONFIG in *TwoClock*) TWO_CLOCK=${TWO_CLOCK:-1} ;; *) TWO_CLOCK=${TWO_CLOCK:-0} ;; esac
if [ "$TWO_CLOCK" = 1 ]; then
  python3 $S/tools/fullchip_two_clock.py $OUT/gen 2>&1 | tee -a $LOG | grep -q '^two-clock transform done' \
    || { say "BUILD STOP: the two-clock transform refused"; exit 1; }
  cp $S/rtl/fullchip/src/SystoleClockDiv2.sv $S/rtl/fullchip/src/SystoleXingReg.sv $OUT/gen/
  echo "$OUT/gen/SystoleClockDiv2.sv" >> $OUT/fullchip.f; echo "$OUT/gen/SystoleXingReg.sv" >> $OUT/fullchip.f
  say "6. two clocks: processor tile at 1 GHz / 2 (system.tile_clock_div), Gemmini and the uncore at 1 GHz, phase-aligned crossings"
fi
rm -rf $OUT/tmp
say "BUILD DONE: $(grep -c . $OUT/fullchip.f) files in $OUT/fullchip.f"
