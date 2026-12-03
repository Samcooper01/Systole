"""The block catalogue (the "Built block by block" section of index.html): one entry per hardened block, with its measured stats.

Frequencies are register to register on each block's own routed layout, typical / slow corner (the
same figures as the main page's results chart). Die size, standard cells of logic (filler, tap and
decoupling cells excluded) and flip-flops were read from each block's final routed database on
2026-12-03 with a read-only OpenROAD script. For a block built from other frozen blocks, "cells"
counts everything inside it, all the way down.
"""
from html import escape

PROC = "Processor clock in the chip: half rate, 500 MHz."
FAST = "The 1 GHz clock in the chip."
LOG = "https://github.com/Samcooper01/Systole/blob/main/docs/pd-sticking-points.md"
PATCH = "https://github.com/Samcooper01/Systole/tree/main/rtl/patches/"

GROUPS = [
    ("array", "The array, bottom to top",
     "Five levels, each one sixteen frozen copies of the level below (four at the top)."),
    ("accel", "Accelerator", "The parts of Gemmini that feed the array and tell it what to do."),
    ("proc", "Processor and vector unit", "The Rocket control core and the Saturn vector unit, on the half-rate processor clock."),
    ("sys", "System", "Interrupts, debug and the link to the host."),
]

# id, group, name, source block, typical, slow, w, h, cells, flops, what it does, how it closed, chip note, note
B = [
    ("cell", "array", "Multiply-add cell", "PE_256", 2672.5, 1955.6, 19.632, 19.632, 1661, 41,
     "One cell of the systolic array: an 8-bit integer multiply-add that keeps its own running sum.",
     "Its speed is set by the accumulation loop, the sum feeding back into itself every clock (log entry 7). The fast, super-low threshold voltage cell library took it over 1 GHz at the slow corner as well (entry 13).",
     FAST, None),
    ("c4", "array", "4×4 cluster", "PEClusterInt4", 1596.8, 1178.7, 99.0, 99.0, 29288, None,
     "Sixteen frozen multiply-add cells and the registers between them.",
     "The first level built from frozen blocks, so the first place pins, the power grid and the cells' edges had to line up (log entry 8).",
     FAST, None),
    ("c16", "array", "16×16 cluster", "PEClusterInt16", 1430.4, 1065.4, 416.0, 416.0, 470549, None,
     "Sixteen frozen 4×4 clusters: 256 multiply-add cells.",
     "Above this level each cluster is only frozen blocks plus the wiring and clock between them, so the work moves from logic to clock delivery and pins.",
     FAST, None),
    ("c64", "array", "64×64 cluster", "PEClusterInt64", 1185.0, 901.0, 1700.0, 1700.0, 7536526, None,
     "Sixteen frozen 16×16 clusters: 4,096 multiply-add cells.",
     "The tool's clock tree gave 559.6 ps of skew and 852 MHz. Two conditions in OpenROAD's C++ source stop its clock tree builder from working on a level made only of blocks, so the tree was built by hand and handed to the tool finished: 150.8 ps of skew (log entry 32).",
     FAST, None),
    ("c128", "array", "128×128 array", "MeshInt128", 1344, 1017.4, 3488.0, 3488.0, 30146126, None,
     "Four frozen 64×64 clusters: all 16,384 multiply-add cells. In the chip it is the 8-bit integer array behind a wrapper.",
     "Routed with a hand-built clock tree. Here the frequency depends almost entirely on where the clock buffers can stand and which metal the clock is routed on (log entries 34 and 35).",
     FAST, "Setup only: hold is not met between its four clusters."),

    ("spad", "accel", "Scratchpad", "Scratchpad", None, None, 1080.0, 1824.0, 1903794, 56062,
     "The array's on-chip memory: stages weights, inputs and results, with the accumulator inside it.",
     "At 1.2 million cells it could not be routed flat on a 62 GB machine, so it was split into an accumulator block and a shell around it (patch 0010). Later patches, 0011 to 0033, registered its boundaries and moved its memory-copy engines to half rate. The accumulator block was then closed inside the already-frozen shell (log entries 42 to 45).",
     FAST, "Meets 1 GHz at typical (setup +22 ps, hold +2 ps); not met at slow. Cells include the 1.29 million inside the accumulator block."),
    ("transposer", "accel", "Transposer", "AlwaysOutTransposer", 1540.1, 1219.5, 418.43, 418.43, 702352, 131080,
     "Turns rows into columns on the way into the array. Over 131,000 flip-flops: it holds a full 128×128 tile of bytes.",
     "No changes to the generated design were needed.", FAST, None),
    ("matmul", "accel", "Matrix multiply unroller", "LoopMatmul", 1647.3, 1195.9, 85.799, 85.799, 41092, 2386,
     "Splits a large matrix multiply into array-sized tiles and issues them.",
     "850.7 MHz as generated. Its control was rebuilt to run at half rate on the same clock, so its long paths get two cycles (patch 0003).",
     FAST, None),
    ("conv", "accel", "Convolution unroller", "LoopConv", 1051.7, 762.2, 203.584, 203.584, 199940, 5542,
     "Turns one convolution command into the sequence of array operations it needs.",
     "Half-rate control (patch 0002) took it to 942.4 MHz. Splitting its longest address sums across the command pipeline (patch 0005) and registering its per-slot sizes (patch 0006) closed the rest.",
     FAST, None),
    ("rs", "accel", "Reservation station", "ReservationStation", 1019.2, 748.0, 103.8, 103.8, 48823, 7828,
     "Queues the accelerator's commands and tracks which ones depend on each other.",
     "No changes to the generated design were needed.", FAST, None),
    ("accmem", "accel", "Accumulator memory", "AccumulatorMem", 1497.6, 1179.3, 388.07, 388.07, 52729, 6368,
     "The accumulator's memory banks and their control, where the array's results are summed.",
     "Built on its own to measure it. In the chip this logic sits inside the accumulator block within the Scratchpad.",
     FAST, None),
    ("accscale", "accel", "Accumulator scaling", "AccumulatorScale", 1123.7, 903.6, 362.131, 362.131, 258956, 12304,
     "Scales results on their way out of the accumulator.",
     "Built on its own to measure it. In the chip this logic sits inside the accumulator block within the Scratchpad.",
     FAST, None),
    ("beat", "accel", "Beat merger", "BeatMerger", 1024.2, 747.9, 161.3, 161.3, 84327, 2141,
     "Reassembles data arriving from memory into full rows for the Scratchpad.",
     "Its buffer shift amounts are now computed one cycle early (patch 0007). In the chip it sits inside the Scratchpad.",
     FAST, None),
    ("dtlb", "accel", "Accelerator address translation", "DTLB_2", 1819.7, 1334.8, 31.76, 31.76, 4910, 464,
     "Translates the accelerator's virtual addresses into physical ones.",
     "No changes to the generated design were needed.", FAST, None),

    ("rocket", "proc", "Rocket control core", "Rocket", 1334.1, 978.2, 104.939, 104.939, 52201, 4227,
     "Runs the generation loop and sends commands to the array and the vector unit.",
     "974 MHz as generated. Its slowest path ran through six bit-counting instructions that the control code never uses, so they were dropped. Formal checks in Yosys confirmed nothing else changed (patch 0001, log entry 38).",
     PROC, None),
    ("csr", "proc", "Control and status registers", "CSRFile", 2136.3, 1615.6, 46.791, 46.791, 10655, 1241,
     "The control core's configuration and status registers.",
     "Built on its own to measure it. In the chip it sits inside the Rocket core.", PROC, None),
    ("fpu", "proc", "Floating-point unit", "FPU", 1168.4, 862.7, 131.467, 131.467, 81400, 5258,
     "Floating-point math for the control core, shared with the vector unit for its multiply-adds.",
     "636 MHz as generated. The real limit was one line of Chisel, require(latency <= 2), which blocked any extra pipelining. The multiplier is now pipelined inside (patch 0008, log entry 39).",
     PROC, None),
    ("dcache", "proc", "Data cache", "DCache", 1177.4, 884.6, 249.089, 249.089, 25078, 2741,
     "The control core's data cache, with its tag and data memories.",
     "744 MHz at first. A faster cell library and a placement density fix closed it.", PROC, None),
    ("fetch", "proc", "Instruction fetch", "Frontend", 1285.9, 959.5, 199.579, 199.579, 33791, 4900,
     "Fetches and predicts the control core's instructions, with the instruction cache.",
     "No changes to the generated design were needed.", PROC, None),
    ("itlb", "proc", "Instruction address translation", "ITLB", 1729.3, 1280.9, 48.278, 48.278, 10045, 1474,
     "Translates instruction addresses for the control core.",
     "Built on its own to measure it. In the chip it sits inside instruction fetch.", PROC, None),
    ("ptw", "proc", "Page-table walker", "PTW", 1662.0, 1239.1, 140.0, 140.0, 6710, 571,
     "Finds address translations in memory when they are not already cached.",
     "No changes to the generated design were needed.", PROC, None),
    ("vb", "proc", "Vector backend", "VectorBackend", 1011.8, 733.8, 293.347, 293.347, 345675, 21494,
     "The Saturn vector unit's math: softmax, normalization, activations, position encoding.",
     "613 MHz as generated. One valid flip-flop gated every operand of every unit. It was re-pipelined in Chisel in 19 batches, each verified before the next (patch 0009, log entry 40).",
     PROC, None),
    ("vmu", "proc", "Vector memory unit", "VectorMemUnit", 1087.2, 794.5, 93.055, 93.055, 50586, 5139,
     "Moves vector data between memory and the vector unit.",
     "810 MHz as generated, limited by a one-cycle loop in its load address generator. Re-pipelined with the vector backend (patch 0009).",
     PROC, None),
    ("compact", "proc", "Vector compactor", "Compactor_4", 1520.0, 1130.1, 70.225, 70.225, 26866, 1224,
     "Packs vector elements together for memory accesses.",
     "An earlier standalone build. In the chip it sits inside the vector memory unit.", PROC, None),

    ("clint", "sys", "Timer and software interrupts", "CLINT", 1980.9, 1337.0, 20.806, 20.806, 1466, 129,
     "Keeps time and raises software interrupts.", "No changes to the generated design were needed.", FAST, None),
    ("plic", "sys", "Interrupt controller", "TLPLIC", 2965.3, 2041.8, 13.087, 13.087, 491, 59,
     "Routes external interrupts to the control core.", "No changes to the generated design were needed.", FAST, None),
    ("debug", "sys", "Debug module", "TLDebugModuleInner", 2318.1, 1729.0, 46.98, 46.98, 9726, 993,
     "Lets a debugger halt the core and read its state.", "No changes to the generated design were needed.",
     "The 1 GHz clock in the chip, through its own gate.", None),
    ("serial", "sys", "Serial link", "DecoupledSerialPhy", None, None, 82.202, 82.202, 25968, 5421,
     "The link to the host: model and prompts in, results out.",
     "It has no register-to-register path inside it, so there is no frequency to report.", FAST, None),
]


# Array levels and the Scratchpad reuse the main page's renders; every other block has its own in img/blocks/.
IMG = {"cell": "img/lvl_pe.jpg", "c4": "img/lvl_c4.jpg", "c16": "img/lvl_c16.jpg", "c64": "img/lvl_c64.jpg",
       "c128": "img/lvl_array.jpg", "spad": "img/06_scratchpad.jpg"}
# Full-screen versions (click a picture): larger renders of the same layouts.
FULL = {"cell": "img/05_pe.jpg", "c4": "img/04_mesh_cluster4.jpg", "c16": "img/03_mesh_cluster16.jpg",
        "c128": "img/02_mesh_hierarchy.jpg", "spad": "img/06_scratchpad.jpg"}


def _cells(n):
    return f"{n / 1e6:.2f} M" if n >= 1e6 else f"{n:,}"


def _die(w, h):
    mm2 = w * h / 1e6
    area = f"{mm2:.2f} mm&sup2;" if mm2 >= 0.1 else f"{w * h:,.0f} &micro;m&sup2;"
    return f"{w:,.0f} &times; {h:,.0f} &micro;m", area


def _speed(b):
    if b[0] == "spad":
        return "1 GHz", "not met"
    if b[0] == "serial":
        return "no path", "no path"
    return f"{b[4]:,.0f} MHz", f"{b[5]:,.0f} MHz"


def table():
    rows = []
    for g, title, _ in GROUPS:
        rows.append(f'<tr class="grp"><td colspan="5">{escape(title)}</td></tr>')
        for b in (x for x in B if x[1] == g):
            typ, slow = _speed(b)
            dim, _area = _die(b[6], b[7])
            star = " *" if b[13] else ""
            rows.append(f'<tr><td><a href="#b-{b[0]}">{escape(b[2])}</a>{star}</td><td class="num">{typ}</td>'
                        f'<td class="num">{slow}</td><td class="num">{dim}</td><td class="num">{_cells(b[8])}</td></tr>')
    return ('<div class="tablewrap"><table class="bt"><thead><tr><th>Block</th><th class="num">Typical</th>'
            '<th class="num">Slow</th><th class="num">Size</th><th class="num">Cells</th></tr></thead><tbody>'
            + "".join(rows) + "</tbody></table></div>")


def _link_refs(text):
    """Link 'patch 00NN' and 'log entry N' / 'entry N' / 'entries N' mentions."""
    import re
    text = escape(text)
    text = re.sub(r"patch (00\d\d)", lambda m: f'<a href="{PATCH}">patch {m.group(1)}</a>', text)
    text = re.sub(r"(log entr(?:y|ies) \d+(?: (?:and|to) \d+)?|entry \d+)", lambda m: f'<a href="{LOG}">{m.group(1)}</a>', text)
    return text.replace("require(latency &lt;= 2)", "<code>require(latency &lt;= 2)</code>")


def cards():
    out = []
    for g, title, sub in GROUPS:
        out.append(f'<div class="bgroup" id="b-{g}"><h3>{escape(title)}</h3><p class="muted">{escape(sub)}</p><div class="bcards">')
        for b in (x for x in B if x[1] == g):
            typ, slow = _speed(b)
            dim, area = _die(b[6], b[7])
            flops = ""
            cells_lbl = "cells, everything inside" if b[1] == "array" and b[0] != "cell" else "cells of logic"
            if b[9]:
                cells_lbl += f", {b[9]:,} flip-flops"
            note = f'<p class="bnote">{escape(b[13])}</p>' if b[13] else ""
            src = IMG.get(b[0], f"img/blocks/{b[0]}.jpg")
            full = FULL.get(b[0], f"img/blocks/full/{b[0]}.jpg")
            out.append(
                f'<article class="bcard" id="b-{b[0]}"><figure class="bimg"><img src="{src}" data-full="{full}" loading="lazy" '
                f'alt="The routed layout of the {escape(b[2].lower())}."></figure>'
                f'<header><h4>{escape(b[2])}</h4><code>{escape(b[3])}</code></header>'
                f'<p>{escape(b[10])}</p>'
                f'<div class="bstats"><div><b>{typ}</b><span>typical</span></div><div><b>{slow}</b><span>slow</span></div>'
                f'<div><b>{area}</b><span>{dim}</span></div><div><b>{_cells(b[8])}</b><span>{cells_lbl}</span></div>{flops}</div>'
                f'<p class="bhow"><b>{"Timing." if b[0] == "serial" else "How it closed."}</b> {_link_refs(b[11])}</p>{note}'
                f'<p class="bclk">{escape(b[12])}</p></article>')
        out.append("</div></div>")
    return "".join(out)
