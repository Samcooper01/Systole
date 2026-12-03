#!/usr/bin/env python3
"""Reorganize the flat rtl/gen-collateral dump into rtl/soc/<subsystem>/ by the
SoC's own module hierarchy, plus rtl/sim and rtl/metadata.

The SoC is nested (DigitalTop > RocketTile > Gemmini > Mesh), so each .sv is
placed under its MOST-SPECIFIC owning subsystem:
    gemmini/systolic  the PE/Tile/Mesh array (+ its FP MAC closure)
    gemmini           the rest of the Gemmini accelerator (control, scratchpad, DMA)
    core              RocketTile: Rocket core, Saturn vector, caches
    uncore            SoC interconnect, clock/reset, DigitalTop
    chiptop           ChipTop / IO / blackbox not reachable from DigitalTop

Repeatable: safe to re-run after a Chipyard regeneration re-flattens gen-collateral.
Dry-run by default; pass --apply to actually move files.

Usage:  tools/reorg_rtl.py [--apply]
"""
import os
import sys
import shutil

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_filelist as gf  # noqa: E402

RTL = "/home/sam/Geetus2.0/Systole/rtl"
SOC = os.path.join(RTL, "soc")
SIM = os.path.join(RTL, "sim")
META = os.path.join(RTL, "metadata")
SRC = os.path.join(RTL, "gen-collateral")

APPLY = "--apply" in sys.argv

# ---- closures from the current on-disk state (recursive) ----
mods = gf.parse_modules(RTL)


def clo(top):
    return set(gf.closure(top, mods)) if top in mods else set()


mesh, gem, rocket, dt = clo("Mesh"), clo("Gemmini"), clo("RocketTile"), clo("DigitalTop")
SUBSYS = ["gemmini/systolic", "gemmini", "core", "uncore", "chiptop"]


def rank(name):
    if name in mesh:
        return 0
    if name in gem:
        return 1
    if name in rocket:
        return 2
    if name in dt:
        return 3
    return 4


# Within a subsystem, group files by block. Each block maps to sub-module tops; a
# file goes to the most-specific (smallest-closure) block owning it, else the
# subsystem's shared/ folder (the subsystem's own top module stays at its root).
SUBSYS_BLOCKS = {
    "gemmini": {"top": "Gemmini", "blocks": {
        "execute":     ["ExecuteController"],
        "accumulator": ["AccumulatorMem", "AccumulatorScale", "AccPipe", "AccPipeShared"],
        "scratchpad":  ["Scratchpad"],
        "dma":         ["LoadController", "StoreController", "BeatMerger", "DMACommandTracker"],
        "loop":        ["LoopMatmul", "LoopConv"],
        "tlb":         ["FrontendTLB", "DecoupledTLB"],
        "frontend":    ["ReservationStation", "CounterController", "Im2Col"],
    }},
    "core": {"top": "RocketTile", "blocks": {
        "rocket":   ["Rocket"],       # the scalar integer pipeline
        "fpu":      ["FPU"],          # floating-point unit
        "frontend": ["Frontend"],     # instruction fetch + I-cache
        "dcache":   ["DCache"],       # data cache
        "ptw":      ["PTW"],          # page-table walker (memory management)
        "vector":   ["SaturnRocketUnit"],  # Saturn RISC-V Vector unit
    }},
}
_block_sets = {
    sub: {b: set().union(*[clo(t) for t in tops]) for b, tops in cfg["blocks"].items()}
    for sub, cfg in SUBSYS_BLOCKS.items()
}


def subsys_subdir(sub, names):
    """Sub-folder within `sub`: most-specific block owning the file, else the
    subsystem's own top stays at root ('') and remaining glue goes to 'shared'."""
    cands = [(len(s), b) for b, s in _block_sets[sub].items() if any(n in s for n in names)]
    if cands:
        return min(cands)[1]
    return "" if SUBSYS_BLOCKS[sub]["top"] in names else "shared"


# chiptop is a grab-bag of leaf cells (no deep hierarchy), so group it by name; the
# *_TestHarness_* modules are testbench, not the chip, and go to sim/.
def chiptop_dest(bn):
    base = os.path.join(SOC, "chiptop")
    if "TestHarness" in bn or "TestDriver" in bn:
        return SIM
    if "IOCell" in bn:
        return os.path.join(base, "io")
    if any(k in bn for k in ("EICG", "ClockSource", "Reset", "Async", "Synchronizer", "ClockCrossing")):
        return os.path.join(base, "clocking")
    if any(k in bn for k in ("Serial", "Serdes", "Phit", "Flit", "Beat", "TSI", "Deserial", "Serializer")):
        return os.path.join(base, "serial")
    if "UART" in bn:
        return os.path.join(base, "uart")
    if bn.startswith("ram_") or "SRAM" in bn or ".mems" in bn or bn.startswith("mem"):
        return os.path.join(base, "mem")
    if bn.startswith("ChipTop"):
        return base
    return os.path.join(base, "shared")


# uncore is half real peripherals, half generic TileLink fabric. Carve the
# peripherals that a file is UNIQUELY owned by; everything shared/bus-level goes to
# fabric/, sub-split by module KIND (there is no block hierarchy in the fabric).
UNCORE_PERI = {
    "clint":    ["CLINTClockSinkDomain"],
    "plic":     ["PLICClockSinkDomain"],
    "debug":    ["TLDebugModule", "DebugTransportModuleJTAG"],
    "bootrom":  ["bootromClockSinkDomain"],
    "uart":     ["TLUARTClockSinkDomain"],
    "serial":   ["SerialTL0ClockSinkDomain"],
    "memory":   ["ScratchpadBank_4", "CoherenceManagerWrapper"],
    "clocking": ["ClockGroupAggregator_allClocks", "ClockGroupCombiner",
                 "ClockGroupAsyncResetCoercer", "TilePRCIDomain",
                 "ChipyardPRCICtrlClockSinkDomain", "IntSyncSyncCrossingSink_n1x1"],
}
_peri_sets = {b: set().union(*[clo(t) for t in tops]) for b, tops in UNCORE_PERI.items()}


def fabric_kind(bn):
    if bn.startswith("TLMonitor"):
        return "monitors"
    if "Xbar" in bn:
        return "crossbars"
    if bn.startswith("TLBuffer"):
        return "buffers"
    if any(bn.startswith(p) for p in ("TLFragmenter", "TLWidthWidget", "TLSourceShrinker", "TLFIFOFixer")) \
            or "ToBeat" in bn or "FromBeat" in bn:
        return "adapters"
    if bn.startswith("Async") or "ClockCrossing" in bn or "Synchronizer" in bn:
        return "async"
    if "Queue" in bn:
        return "queues"
    return "shared"


def uncore_subdir(names, bn):
    owners = [b for b, s in _peri_sets.items() if any(n in s for n in names)]
    if len(owners) == 1:               # uniquely owned by one peripheral
        return owners[0]
    if "DigitalTop" in names:          # the subsystem top stays at the root
        return ""
    return os.path.join("fabric", fabric_kind(bn))


def dest_dir(sub, names, bn):
    if sub in SUBSYS_BLOCKS:            # gemmini / core -> per-block folders
        blk = subsys_subdir(sub, names)
        return os.path.join(SOC, sub, blk) if blk else os.path.join(SOC, sub)
    if sub == "chiptop":               # chiptop -> name-based folders (harness -> sim)
        return chiptop_dest(bn)
    if sub == "uncore":                # uncore -> peripherals + fabric-by-kind
        return os.path.join(SOC, "uncore", uncore_subdir(names, bn))
    return os.path.join(SOC, sub)      # systolic -> as-is


# ---- plan .sv moves (group modules by file; a file goes to its most-specific bucket) ----
file_mods = {}
for name, info in mods.items():
    file_mods.setdefault(info["file"], []).append(name)

moves = {}  # src -> dst
for f, names in file_mods.items():
    sub = SUBSYS[min(rank(n) for n in names)]
    bn = os.path.basename(f)
    moves[f] = os.path.join(dest_dir(sub, names, bn), bn)


# ---- plan non-.sv moves (only files under gen-collateral) ----
def classify_other(fn):
    sim = ("mm.cc", "mm.h", "mm_dramsim2", "remote_bitbang", "SimDRAM", "SimJTAG",
           "SimTSI", "SimUART", "TestDriver", "plusarg_reader", "TestHarness", ".mems.v")
    chip = ("EICG_wrapper", "GenericDigital", "IOCell", "ClockSourceAtFreqMHz")
    if fn.endswith((".cc", ".h")) or any(k in fn for k in sim):
        return SIM
    if fn.endswith(".f") or fn.endswith(".json"):
        return META
    if any(k in fn for k in chip) or fn.endswith(".v"):
        return chiptop_dest(fn)  # name-based chiptop sub-folder
    return None


# Scan both the raw dump (fresh run) and the current soc/ tree (re-run), so tech
# cells already moved into chiptop/ still get grouped by name.
for scan in (SRC, SOC):
    if not os.path.isdir(scan):
        continue
    for root, _d, files in os.walk(scan):
        for fn in files:
            if fn.endswith(".sv"):
                continue  # handled above
            dd = classify_other(fn)
            if dd:
                moves[os.path.join(root, fn)] = os.path.join(dd, fn)

# ---- report ----
counts = {}
for dst in moves.values():
    key = os.path.relpath(os.path.dirname(dst), RTL)
    counts[key] = counts.get(key, 0) + 1
print(f"{'APPLY' if APPLY else 'DRY-RUN'}: {len(moves)} files ->")
for k in sorted(counts):
    print(f"  {counts[k]:4d}  rtl/{k}/")

# ---- execute ----
if APPLY:
    for src, dst in moves.items():
        if os.path.abspath(src) == os.path.abspath(dst):
            continue  # already in place (idempotent re-run)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.move(src, dst)
    # drop the now-empty gen-collateral tree
    for root, dirs, files in os.walk(SRC, topdown=False):
        if not os.listdir(root):
            os.rmdir(root)
    print("done.")
else:
    print("(dry run - pass --apply to move)")
