#!/usr/bin/env python3
"""Build docs/index.html and docs/style.css for the project page.

page.html is the page with {{NAME}} slots; each slot is filled by a function below that draws
one data figure as inline vector graphics from the numbers recorded in docs/pd-sticking-points.md
and docs/fullchip-summary.md. Every colour is a class from the shared stylesheet, so the figures
follow the light and dark themes. Run from anywhere:

    python3 docs/site/build.py
"""
from pathlib import Path

HERE = Path(__file__).resolve().parent
DOCS = HERE.parent


def esc(s):
    return str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def t(x, y, s, cls="dg-t", anchor="start", extra=""):
    return f'<text class="{cls}" x="{x:.1f}" y="{y:.1f}" text-anchor="{anchor}"{extra}>{esc(s)}</text>'


def svg(w, h, body, label):
    return (f'<svg viewBox="0 0 {w} {h}" role="img" aria-label="{esc(label)}">'
            f'<defs><marker id="ah" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">'
            f'<path d="M0 0 L10 5 L0 10 z" class="dg-head"/></marker></defs>{body}</svg>')


def fmt(n):
    return f"{n:,}"


# ---------------------------------------------------------------- the workload
def inference_loop():
    """The decoder-only inference loop (docs/block-diagrams/inference-loop.d2)."""
    b = [t(10, 18, "FROM A PROMPT TO A REPLY", "dg-k")]
    def box(x, y, w, h, a, sub, cls="dg-chip"):
        s = f'<rect class="{cls}" x="{x}" y="{y}" width="{w}" height="{h}" rx="8"/>'
        s += t(x + w / 2, y + h / 2 - 3, a, "dg-t dg-b", "middle")
        s += t(x + w / 2, y + h / 2 + 13, sub, "dg-m", "middle")
        return s
    b.append(box(10, 40, 110, 54, "Prompt", "text in", "dg-frame"))
    b.append(box(140, 40, 110, 54, "Tokenize", "text to numbers"))
    b.append(box(270, 40, 110, 54, "Embed", "number to vector"))
    b.append(box(400, 34, 180, 66, "Prefill", "whole prompt, 32 blocks", "dg-chip final"))
    b.append(box(600, 40, 120, 54, "Predict", "pick next token"))
    b.append(box(740, 40, 110, 54, "Reply", "tokens to text", "dg-frame"))
    for x1, x2 in ((121, 136), (251, 266), (381, 396), (581, 596), (721, 736)):
        b.append(f'<path class="dg-flow" d="M{x1} 67 L{x2} 67" marker-end="url(#ah)"/>')
    b.append(box(560, 140, 200, 60, "Decode", "the newest token, 32 blocks", "dg-chip final"))
    b.append(f'<path class="dg-flow" d="M660 96 L660 136" marker-end="url(#ah)"/>')
    b.append(f'<path class="dg-flow" d="M560 170 L520 170 L520 118 L614 118 L614 98" marker-end="url(#ah)"/>')
    b.append(t(500, 160, "repeat until", "dg-m", "end"))
    b.append(t(500, 174, "an end token", "dg-m", "end"))
    b.append(t(10, 150, "The prompt is read once, all at once.", "dg-t"))
    b.append(t(10, 166, "Every later token goes through the model", "dg-m"))
    b.append(t(10, 180, "alone, reusing what earlier tokens left", "dg-m"))
    b.append(t(10, 194, "in the key/value cache.", "dg-m"))
    return svg(860, 214, "".join(b), "The inference loop: the prompt is tokenized, embedded and run through the model's 32 blocks in one prefill pass; the next token is predicted; then each new token is fed back alone through the 32 blocks in the decode loop until an end token, and the tokens are turned back into text.")


def transformer_block():
    """One of the 32 identical blocks (docs/block-diagrams/transformer-pipeline.d2)."""
    b = [t(10, 18, "ONE TRANSFORMER BLOCK (LLAMA 3 8B HAS 32)", "dg-k")]
    steps = [("Normalize", "", "dg-chip"), ("Attention", "mixes tokens", "dg-chip final"), ("+", "", "add"),
             ("Normalize", "", "dg-chip"), ("Feed-forward", "per token", "dg-chip final"), ("+", "", "add")]
    x = 90
    xs = []
    for a, sub, cls in steps:
        if cls == "add":
            b.append(f'<circle class="dg-chip" cx="{x+14}" cy="76" r="14"/>' + t(x + 14, 81, "+", "dg-t dg-b", "middle"))
            xs.append((x, 28)); x += 28 + 26
        else:
            w = 112
            b.append(f'<rect class="{cls}" x="{x}" y="50" width="{w}" height="52" rx="8"/>')
            b.append(t(x + w / 2, 72 if sub else 80, a, "dg-t dg-b", "middle"))
            if sub:
                b.append(t(x + w / 2, 88, sub, "dg-m", "middle"))
            xs.append((x, w)); x += w + 26
    b.append(t(10, 80, "vectors in", "dg-m"))
    for (x1, w1), (x2, _) in zip(xs, xs[1:]):
        b.append(f'<path class="dg-flow" d="M{x1+w1+1} 76 L{x2-3} 76" marker-end="url(#ah)"/>')
    b.append(f'<path class="dg-flow" d="M70 76 L86 76" marker-end="url(#ah)"/>')
    b.append(f'<path class="dg-flow" d="M{xs[-1][0]+29} 76 L{xs[-1][0]+60} 76" marker-end="url(#ah)"/>')
    b.append(t(xs[-1][0] + 64, 80, "out", "dg-m"))
    for start, add, ly in ((80, xs[2], 116), (xs[2][0] + 14, xs[5], 132)):
        b.append(f'<path class="dg-line m dg-dash" d="M{start} {90 if start != 80 else 76} L{start} {ly} L{add[0]+14} {ly} L{add[0]+14} 92" marker-end="url(#ah)"/>')
    b.append(t(10, 158, "Attention lets each token look at the ones before it. Feed-forward then works on each token on its own. Both are mostly matrix multiplies.", "dg-m"))
    return svg(860, 168, "".join(b), "One transformer block: normalize, attention, add back the input, normalize, feed-forward, add back again.")


def layer_weights():
    """The weight matrices of one Llama 3 8B layer (docs/workload.md, section 2)."""
    rows = [("Query", "4096 x 4096", 16.78), ("Key", "4096 x 1024", 4.19), ("Value", "4096 x 1024", 4.19),
            ("Output", "4096 x 4096", 16.78), ("Feed-forward gate", "4096 x 14336", 58.72),
            ("Feed-forward up", "4096 x 14336", 58.72), ("Feed-forward down", "14336 x 4096", 58.72)]
    b = [t(10, 18, "THE WEIGHT MATRICES IN ONE LAYER, MILLIONS OF NUMBERS", "dg-k")]
    X0, W = 270, 450
    for i, (n, shape, m) in enumerate(rows):
        y = 50 + i * 24 + (26 if i >= 4 else 0)
        b.append(t(X0 - 116, y + 14, n, "dg-t", "end"))
        b.append(t(X0 - 10, y + 14, shape, "dg-mono m", "end"))
        w = W * m / 60
        b.append(f'<rect class="{"dg-bar" if i >= 4 else "dg-bar dim"}" x="{X0}" y="{y+2}" width="{w:.1f}" height="16" rx="2"/>')
        b.append(t(X0 + w + 6, y + 14, f"{m}", "dg-mono"))
    b.append(t(X0 - 116, 44, "ATTENTION", "dg-k", "end"))
    b.append(t(X0 - 116, 166, "FEED-FORWARD", "dg-k", "end"))
    b.append(t(10, 266, "218 million numbers per layer, times 32 layers: 6.98 billion of the model's 8.03 billion. Feed-forward holds 81 percent of them.", "dg-m"))
    return svg(860, 276, "".join(b), "The seven weight matrices of one Llama 3 8B layer: query and output 16.78 million numbers each, key and value 4.19 million each, and three feed-forward matrices of 58.72 million each.")


def batch_curve():
    """Decode throughput against batch size, 128x128 array at 1 GHz, 1 TB/s, 8-bit (sweeps/scale-sim/phase-b/results_batch.csv)."""
    import csv, math
    rows = [(int(r["batch"]), float(r["tokens_per_sec_at_1TBs"])) for r in csv.DictReader(open(HERE.parent.parent / "sweeps/scale-sim/phase-b/results_batch.csv"))]
    X0, Y0, W, H, M = 82, 34, 548, 170, 2400
    def px(bt): return X0 + W * math.log2(bt) / 8
    def py(v): return Y0 + H - H * v / M
    b = [t(10, 18, "TOKENS PER SECOND AGAINST BATCH SIZE (LLAMA 3 8B, 8-BIT, 1 TB/S MEMORY)", "dg-k")]
    b.append(f'<rect x="{X0}" y="{Y0}" width="{px(32)-X0:.1f}" height="{H}" style="fill:var(--macro);fill-opacity:.06"/>')
    b.append(f'<rect x="{px(32):.1f}" y="{Y0}" width="{X0+W-px(32):.1f}" height="{H}" style="fill:var(--heat);fill-opacity:.07"/>')
    b.append(t(X0 + 8, Y0 + 16, "waiting on memory", "dg-k"))
    b.append(t(X0 + W - 8, Y0 + H - 10, "the array is the limit", "dg-k", "end"))
    for v in (0, 500, 1000, 1500, 2000):
        b.append(f'<path class="ch-gridl" d="M{X0} {py(v):.1f} L{X0+W} {py(v):.1f}"/>')
        b.append(t(X0 - 6, py(v) + 4, f"{v:,}", "dg-mono m", "end"))
    pts = " ".join(f"{px(bt):.1f},{py(v):.1f}" for bt, v in rows)
    b.append(f'<polyline class="ch-line s1" points="{pts}"/>')
    for bt, v in rows:
        b.append(f'<circle class="ch-dot s1" cx="{px(bt):.1f}" cy="{py(v):.1f}" r="4.5"/>')
        b.append(t(px(bt), Y0 + H + 16, str(bt), "dg-mono m", "middle"))
    b.append(t(X0 + W / 2, Y0 + H + 32, "conversations served together (batch)", "dg-m", "middle"))
    b.append(f'<text class="dg-m" text-anchor="middle" transform="translate(16 {Y0 + H / 2}) rotate(-90)">tokens per second</text>')
    b.append(f'<circle class="dg-dot" cx="{px(32):.1f}" cy="{py(2180):.1f}" r="7" fill="none" stroke="var(--accent)" stroke-width="2"/>')
    b.append(t(px(32) - 12, py(2180) + 22, "batch 32: 2,180 tokens/s", "dg-t dg-b", "end"))
    b.append(t(px(1) + 12, py(144) + 4, "batch 1: 144 tokens/s", "dg-t dg-b"))
    X2 = 660
    b.append(t(X2, 60, "Every token reads all", "dg-t"))
    b.append(t(X2, 76, "7.1 GB of weights.", "dg-t"))
    b.append(t(X2, 100, "A batch shares each read,", "dg-m"))
    b.append(t(X2, 114, "so traffic per token falls", "dg-m"))
    b.append(t(X2, 128, "from 7.1 GB to 0.35 GB", "dg-m"))
    b.append(t(X2, 142, "at batch 32. Past that,", "dg-m"))
    b.append(t(X2, 156, "more batch buys nothing.", "dg-m"))
    return svg(860, 252, "".join(b), "Decode throughput rises from 144 tokens per second at batch 1 to 2,180 at batch 32, then stays flat at larger batches because the array, not memory, is the limit.")


def array_sweep():
    """Prefill sweep per array size, output-stationary, with post-synthesis cell area and speed (runs/02-array-size)."""
    import math
    rows = [(16, 98.6, 20130, 46.1, 0.033), (32, 97.1, 5108, 45.4, 0.133), (64, 94.3, 1315, 44.1, 0.531), (128, 89.2, 348, 41.7, 2.125)]
    b = [t(10, 18, "ARRAY SIZE: TIME TO READ A PROMPT, AND WHAT EACH SIZE COSTS", "dg-k")]
    b.append(t(150, 42, "time to process the prompt (whole model)", "dg-m"))
    b.append(t(560, 42, "busy cells", "dg-m"))
    b.append(t(660, 34, "trillion operations", "dg-m"))
    b.append(t(660, 46, "per second per mm²", "dg-m"))
    b.append(t(790, 42, "area", "dg-m"))
    for i, (n, util, ms, eff, mm2) in enumerate(rows):
        y = 52 + i * 34
        top = n == 128
        b.append(t(10, y + 17, f"{n} x {n}", "dg-t" + (" dg-b" if top else "")))
        w = 360 * (math.log10(ms) - 2) / (math.log10(25000) - 2)
        b.append(f'<rect class="{"dg-bar" if top else "dg-bar dim"}" x="150" y="{y+3}" width="{w:.1f}" height="20" rx="3"/>')
        b.append(t(156 + w, y + 18, f"{ms/1000:.2f} s" if ms < 10000 else f"{ms/1000:.1f} s", "dg-mono"))
        b.append(t(560, y + 18, f"{util}%", "dg-mono"))
        b.append(t(660, y + 18, f"{eff}", "dg-mono"))
        b.append(t(790, y + 18, f"{mm2} mm²", "dg-mono"))
    b.append(t(10, 206, "Time bars on a log scale. Throughput per mm² barely moves, so a bigger array costs area in proportion and returns speed in proportion.", "dg-m"))
    return svg(860, 216, "".join(b), "Array sizes 16 to 128: prompt time falls from 20.1 seconds to 0.35, busy cells fall only from 98.6 to 89.2 percent, and throughput per square millimetre stays between 46 and 42.")


def datapath():
    """One multiply-add cell in three number formats, post-synthesis, ASAP7 typical (runs/02-array-size)."""
    rows = [("8-bit integer", "32-bit integer sum", 129.7, 3.03), ("8-bit floating point", "32-bit floating-point sum", 454.7, 0.64),
            ("8-bit floating point", "16-bit floating-point sum", 197.8, 2.70)]
    b = [t(10, 18, "ONE MULTIPLY-ADD CELL, THREE NUMBER FORMATS (POST-SYNTHESIS)", "dg-k")]
    b.append(t(300, 42, "cell area", "dg-m"))
    b.append(t(590, 42, "clock speed", "dg-m"))
    for i, (a_, s_, area, ghz) in enumerate(rows):
        y = 52 + i * 40
        top = i == 2
        b.append(t(10, y + 14, a_, "dg-t" + (" dg-b" if top else "")))
        b.append(t(10, y + 29, s_, "dg-m"))
        wa = 200 * area / 460
        b.append(f'<rect class="{"dg-bar" if top else "dg-bar dim"}" x="300" y="{y+5}" width="{wa:.1f}" height="20" rx="3"/>')
        b.append(t(306 + wa, y + 20, f"{area} µm²", "dg-mono"))
        wf = 160 * ghz / 3.1
        b.append(f'<rect class="{"dg-bar" if top else "dg-bar dim"}" x="590" y="{y+5}" width="{wf:.1f}" height="20" rx="3"/>')
        b.append(t(850, y + 20, f"{ghz:.2f} GHz", "dg-mono", "end"))
    x1 = 590 + 160 * 1.0 / 3.1
    b.append(f'<path class="rc-goal" d="M{x1:.1f} 46 L{x1:.1f} 172"/>')
    b.append(t(x1, 186, "1 GHz", "dg-mono m", "middle"))
    b.append(t(10, 206, "Post-synthesis speeds are optimistic; layout brings them down. The 32-bit floating-point sum could not reach 1 GHz even before layout.", "dg-m"))
    return svg(860, 216, "".join(b), "One cell in three formats: 8-bit integer 129.7 square micrometres at 3.03 gigahertz; 8-bit floating point with a 32-bit sum 454.7 at 0.64; with a 16-bit sum 197.8 at 2.70.")


# ---------------------------------------------------------------- one cell
def one_cell():
    b = [t(10, 18, "ONE CELL, EVERY CLOCK", "dg-k")]
    CX, CY = 430, 130
    b.append(f'<rect class="dg-chip final" x="{CX-110}" y="{CY-62}" width="220" height="132" rx="12"/>')
    b.append(f'<circle class="dg-chip" cx="{CX-45}" cy="{CY-18}" r="21"/>' + t(CX - 45, CY - 11, "×", "dg-t dg-big", "middle"))
    b.append(f'<circle class="dg-chip" cx="{CX+35}" cy="{CY-18}" r="21"/>' + t(CX + 35, CY - 11, "+", "dg-t dg-big", "middle"))
    b.append(f'<rect class="dg-res" x="{CX+7}" y="{CY+24}" width="56" height="30" rx="5"/>' + t(CX + 35, CY + 44, "sum", "dg-mono", "middle"))
    b.append(f'<path class="dg-line" d="M{CX-24} {CY-18} L{CX+11} {CY-18}" marker-end="url(#ah)"/>')
    b.append(f'<path class="dg-line" d="M{CX+35} {CY+3} L{CX+35} {CY+21}" marker-end="url(#ah)"/>')
    b.append(f'<path class="dg-line m" d="M{CX+63} {CY+39} L{CX+84} {CY+39} L{CX+84} {CY-50} L{CX+35} {CY-50} L{CX+35} {CY-42}" marker-end="url(#ah)"/>')
    # a enters on the multiplier's row and leaves on the far side
    b.append(f'<path class="dg-line a" d="M{CX-290} {CY-18} L{CX-69} {CY-18}" marker-end="url(#ah)"/>')
    b.append(t(CX - 288, CY - 28, "a, from the left", "dg-a"))
    b.append(f'<path class="dg-line a dg-dash" d="M{CX+110} {CY+56} L{CX+290} {CY+56}" marker-end="url(#ah)"/>')
    b.append(t(CX + 290, CY + 48, "a, passed right", "dg-a", "end"))
    # b enters from above into the multiplier and leaves below
    b.append(f'<path class="dg-line h" d="M{CX-45} 28 L{CX-45} {CY-42}" marker-end="url(#ah)"/>')
    b.append(t(CX - 35, 42, "b, from above", "dg-bv"))
    b.append(f'<path class="dg-line h dg-dash" d="M{CX-80} {CY+70} L{CX-80} {CY+112}" marker-end="url(#ah)"/>')
    b.append(t(CX - 70, CY + 106, "b, passed down", "dg-bv"))
    b.append(t(CX + 128, CY - 22, "The sum stays in the cell.", "dg-t dg-b"))
    b.append(t(CX + 128, CY - 6, "Only a and b move, one", "dg-m"))
    b.append(t(CX + 128, CY + 8, "cell per clock.", "dg-m"))
    b.append(t(10, CY + 12, "In Systole's design:", "dg-t dg-b"))
    b.append(t(10, CY + 28, "8-bit floating-point a and b,", "dg-m"))
    b.append(t(10, CY + 42, "16-bit floating-point sum", "dg-m"))
    return svg(860, 252, "".join(b), "One cell: it multiplies the a value from its left neighbour by the b value from the cell above, adds the product to a sum that stays in the cell, and passes a to the right and b down.")


# ---------------------------------------------------------------- architecture
def architecture():
    b = []

    def box(x, y, w, h, title, sub="", cls="dg-chip", tcls="dg-t dg-b"):
        s = f'<rect class="{cls}" x="{x}" y="{y}" width="{w}" height="{h}" rx="8"/>'
        s += t(x + w / 2, y + h / 2 + (-3 if sub else 4), title, tcls, "middle")
        if sub:
            s += t(x + w / 2, y + h / 2 + 13, sub, "dg-m", "middle")
        return s
    b.append('<rect class="dg-frame" x="10" y="10" width="620" height="312" rx="12"/>')
    b.append(t(24, 32, "ON THE CHIP", "dg-k"))
    b.append('<rect class="dg-soft" x="24" y="44" width="376" height="264" rx="10" fill-opacity=".5"/>')
    b.append(t(38, 64, "GEMMINI ACCELERATOR", "dg-k"))
    b.append(box(38, 76, 212, 112, "Matrix array", "128 x 128 multiply-add cells", "dg-chip final"))
    b.append(box(262, 76, 124, 52, "Scratchpad", "inputs and results"))
    b.append(box(262, 136, 124, 52, "Transposer", "rows to columns"))
    b.append(box(38, 198, 170, 46, "Loop unrollers", "convolution, matrix multiply"))
    b.append(box(216, 198, 170, 46, "Reservation station", "command queue"))
    b.append(box(38, 254, 348, 40, "Address translation, command decode", "", "dg-chip", "dg-m"))
    b.append(box(418, 44, 198, 58, "Rocket control core", "runs the generation loop"))
    b.append(box(418, 110, 96, 44, "Float unit"))
    b.append(box(520, 110, 96, 44, "Data cache"))
    b.append(box(418, 162, 198, 58, "Saturn vector unit", "softmax, norms, activations"))
    b.append(box(418, 228, 198, 80, "Level-2 cache, buses", "interrupts, debug, serial link"))
    b.append(box(670, 92, 180, 66, "Off-chip memory", "model weights", "dg-frame"))
    b.append(box(670, 222, 180, 66, "Host", "prompts in, tokens out", "dg-frame"))
    b.append('<path class="dg-flow" d="M616 250 L640 250 L640 125 L666 125" marker-end="url(#ah)"/>')
    b.append('<path class="dg-flow" d="M616 280 L666 260" marker-end="url(#ah)"/>')
    b.append(t(10, 344, "All generated with Chipyard. Saturn shares Rocket's floating-point unit for its multiply-adds.", "dg-m"))
    return svg(860, 352, "".join(b), "Block diagram: the Gemmini accelerator (matrix array, scratchpad, transposer, loop unrollers, reservation station), the Rocket control core with its floating-point unit and data cache, the Saturn vector unit, the level-2 cache and buses, off-chip memory and the host.")


# ---------------------------------------------------------------- the flow
def flow():
    steps = [("Synthesis", "logic to gates"), ("Floorplan", "size, pins, power"), ("Placement", "where gates go"),
             ("Clock tree", "clock to registers"), ("Routing", "every wire"), ("Extraction", "real wire delays")]
    b = [t(10, 18, "WHAT EVERY BLOCK WENT THROUGH", "dg-k")]
    for i, (a, sub) in enumerate(steps):
        x = 10 + i * 116
        b.append(f'<rect class="dg-chip" x="{x}" y="34" width="104" height="58" rx="8"/>')
        b.append(t(x + 52, 60, a, "dg-t dg-b", "middle"))
        b.append(t(x + 52, 77, sub, "dg-m", "middle"))
        b.append(f'<path class="dg-flow" d="M{x+105} 63 L{x+114} 63" marker-end="url(#ah)"/>')
    x = 10 + 6 * 116
    b.append(f'<rect class="dg-chip final" x="{x}" y="28" width="148" height="70" rx="8"/>')
    b.append(t(x + 74, 56, "Freeze", "dg-t dg-b", "middle"))
    b.append(t(x + 74, 72, "a box with pins", "dg-m", "middle"))
    b.append(t(x + 74, 86, "and a timing model", "dg-m", "middle"))
    b.append(f'<path class="dg-flow" d="M{x+74} 100 L{x+74} 124 L62 124 L62 96" marker-end="url(#ah)"/>')
    b.append(t(430, 142, "the frozen block becomes one cell of the next level's design", "dg-m", "middle"))
    return svg(860, 150, "".join(b), "The flow each block went through: synthesis, floorplan, placement, clock tree, routing and extraction, then the block is frozen into a box with pins and a timing model and used as one cell of the next level.")


# ---------------------------------------------------------------- clock skew
def period_bar():
    parts = [("clock skew", 559.60, "dg-seg-d"), ("child clock-to-output", 536.96, "dg-seg-c"),
             ("child setup", 408.20, "dg-seg-c")]
    total = 1501.58
    X0, W = 20, 800
    b = [t(10, 18, "THE 64X64'S WORST PATH, SLOW CORNER, TOOL-BUILT CLOCK TREE: 1501.6 PS", "dg-k")]
    x = X0
    for name, v, cls in parts:
        w = W * v / total
        b.append(f'<rect class="{cls}" x="{x:.1f}" y="34" width="{w:.1f}" height="40" rx="3"/>')
        b.append(t(x + 8, 58, f"{name}", "dg-t dg-b"))
        b.append(t(x + 8, 92, f"{v:.1f} ps  ({v/total*100:.0f}%)", "dg-mono"))
        x += w
    b.append(t(X0 + W, 110, "wire from one cluster to the next: 0.28 ps", "dg-m", "end"))
    b.append(f'<path class="dg-line a" d="M{X0} 124 L{X0 + W*(559.6/total):.1f} 124"/>')
    b.append(t(X0, 140, "Only the skew can move: the other two terms are the 16x16 block's own timing, frozen one level down.", "dg-m"))
    return svg(860, 150, "".join(b), "The 64x64 cluster's worst path at the slow corner: 559.6 picoseconds of clock skew, 537.0 of child clock-to-output and 408.2 of child setup, against 0.28 of wire.")


def real_clock():
    """The two routed clock networks of the 64x64 cluster, drawn to scale from their layouts.

    data/clock_v3.json and data/clock_v5.json come from extract_clock.py run on the two builds'
    final DEF files (cluster_int64_v3: the tool's tree; cluster_int64_v5: the hand-built tree)."""
    import json
    panels = [("v3", "THE TOOL'S TREE (BUILD V3)", "dg-line a", "852 MHz typical", "559.6 ps routed skew"),
              ("v5", "THE HAND-BUILT TREE (BUILD V5)", "dg-line h", "1185 MHz typical", "150.8 ps routed skew")]
    b = []
    S = 380 / 1700
    for k, (v, title, cls, mhz, skew) in enumerate(panels):
        d = json.load(open(HERE / "data" / f"clock_{v}.json"))
        ox, oy = 20 + k * 430, 36
        def P(x, y):
            return ox + x * S, oy + (1700 - y) * S
        b.append(t(ox, 22, title, "dg-k"))
        b.append(f'<rect class="dg-frame" x="{ox}" y="{oy}" width="{1700*S:.1f}" height="{1700*S:.1f}" rx="3"/>')
        for bx, by, _ in d["blocks"]:
            x0, y1 = P(bx, by + 416)
            b.append(f'<rect class="dg-chip" x="{x0:.1f}" y="{y1:.1f}" width="{416*S:.1f}" height="{416*S:.1f}"/>')
        path = "".join(f"M{P(x1, y1)[0]:.1f} {P(x1, y1)[1]:.1f}L{P(x2, y2)[0]:.1f} {P(x2, y2)[1]:.1f}"
                       for x1, y1, x2, y2, _ in d["segments"])
        b.append(f'<path class="{cls}" stroke-width="1.8" stroke-linecap="round" d="{path}"/>')
        for x, y, _, _ in d["buffers"]:
            px, py = P(x, y)
            b.append(f'<circle class="dg-dot" cx="{px:.1f}" cy="{py:.1f}" r="2.6"/>')
        wire = sum(abs(x2 - x1) + abs(y2 - y1) for x1, y1, x2, y2, _ in d["segments"])
        ty = oy + 1700 * S + 22
        b.append(t(ox, ty, mhz, "dg-t dg-b"))
        b.append(t(ox + 150, ty, skew, "dg-t"))
        b.append(t(ox, ty + 17, f"{len(d['buffers'])} buffers, {wire/1000:.1f} mm of clock wire", "dg-mono m"))
    return svg(860, 470, "".join(b), "The routed clock networks of the two 64x64 builds, drawn to scale from their layouts. Left, the tool's tree: buffers strung in chains along two rows, reaching the sixteen clusters unevenly. Right, the hand-built tree: the same branching pattern repeated, with equal legs to every cluster.")


def skew_steps():
    rows = [("tool-built tree, any settings", 559.6, 852.1, "2 h"), ("hand-built, split at the centre of the sinks", 231.2, 1084.3, "33 min"),
            ("hand-built, split at the midpoint, balanced legs", 150.8, 1185.1, "19 min")]
    b = [t(10, 18, "THE SAME 64X64, SAME PLACEMENT, SAME LIBRARY: ONLY THE CLOCK TREE CHANGES", "dg-k")]
    b.append(t(330, 44, "routed skew", "dg-m"))
    b.append(t(600, 44, "typical frequency", "dg-m"))
    for i, (name, sk, f, rt) in enumerate(rows):
        y = 58 + i * 44
        b.append(t(10, y + 18, name, "dg-t" + (" dg-b" if i == 2 else "")))
        w = 170 * sk / 600
        b.append(f'<rect class="dg-seg-d" x="330" y="{y+4}" width="{w:.1f}" height="22" rx="3"/>')
        b.append(t(560, y + 20, f"{sk} ps", "dg-mono", "end"))
        w2 = 160 * f / 1200
        b.append(f'<rect class="dg-bar{"" if i == 2 else " dim"}" x="600" y="{y+4}" width="{w2:.1f}" height="22" rx="3"/>')
        b.append(t(850, y + 20, f"{f:.0f} MHz", "dg-mono", "end"))
    x1 = 600 + 160 * 1000 / 1200
    b.append(f'<path class="rc-goal" d="M{x1:.1f} 52 L{x1:.1f} 192"/>')
    b.append(t(x1, 206, "1 GHz", "dg-mono m", "middle"))
    return svg(860, 214, "".join(b), "Three clock trees on the same 64x64 cluster: the tool's tree routes to 559.6 picoseconds of skew and 852 megahertz; a hand-built tree split at the sink centre gives 231.2 and 1084; split at midpoints with balanced legs gives 150.8 and 1185.")


# ---------------------------------------------------------------- corner bug
def rocket_paths():
    """The control core's worst path, as built and with the bit-count path ignored (entry 38)."""
    rows = [("typical, as built", 1019.0, "dg-seg-d"), ("typical, without bit counting", 790.4, "dg-seg-h"),
            ("slow, as built", 1392.8, "dg-seg-d"), ("slow, without bit counting", 1085.7, "dg-seg-h")]
    b = [t(10, 18, "THE CONTROL CORE'S SLOWEST PATH", "dg-k")]
    X0, W, M = 250, 520, 1500
    for i, (n, v, cls) in enumerate(rows):
        y = 48 + i * 32 + (12 if i >= 2 else 0)
        b.append(t(X0 - 10, y + 16, n, "dg-t", "end"))
        w = W * v / M
        b.append(f'<rect class="{cls}" x="{X0}" y="{y}" width="{w:.1f}" height="22" rx="3"/>')
        b.append(t(X0 + w + 6, y + 16, f"{v} ps", "dg-mono"))
    x1 = X0 + W * 1000 / M
    b.append(f'<path class="rc-goal" d="M{x1:.1f} 40 L{x1:.1f} 112"/>')
    b.append(t(x1, 36, "1 GHz typical target", "dg-mono m", "middle"))
    b.append(t(10, 196, "Without the bit-counting circuit, the slowest remaining path is 22 percent shorter and clears 1 GHz at typical.", "dg-m"))
    return svg(860, 206, "".join(b), "The control core's worst path: 1019.0 picoseconds typical as built, 790.4 without the bit-counting circuit; 1392.8 and 1085.7 at the slow corner.")


def corner_arcs():
    b = [t(10, 18, "ONE TIMING ARC OF THE MULTIPLY-ADD UNIT'S MODEL, AT EACH CORNER", "dg-k")]
    rows = [("slow", 1110, "dg-seg-d"), ("typical", 1108, "dg-seg-d"), ("fast", 1107, "dg-seg-d"), ("typical, fixed", 853, "dg-seg-h")]
    for i, (n, v, cls) in enumerate(rows):
        y = 34 + i * 34 + (14 if i == 3 else 0)
        b.append(t(120, y + 17, n, "dg-t" + (" dg-b" if i == 3 else ""), "end"))
        w = 560 * v / 1200
        b.append(f'<rect class="{cls}" x="130" y="{y}" width="{w:.1f}" height="24" rx="3"/>')
        b.append(t(136 + w, y + 17, f"{v} ps", "dg-mono"))
    b.append(t(720, 66, "three corners,", "dg-t"))
    b.append(t(720, 82, "one set of delays", "dg-t"))
    b.append(t(720, 98, "(all three are the", "dg-m"))
    b.append(t(720, 112, "slow corner's)", "dg-m"))
    return svg(860, 186, "".join(b), "The multiply-add unit's model arc read 1110, 1108 and 1107 picoseconds at the slow, typical and fast corners: the same slow delays three times. Written correctly, the typical arc is 853 picoseconds.")


# ---------------------------------------------------------------- floating-point pipeline
def fpu_pipe():
    b = []

    def stage(x, y, w, label, sub, cls="dg-chip"):
        return (f'<rect class="{cls}" x="{x}" y="{y}" width="{w}" height="46" rx="6"/>' + t(x + w / 2, y + 20, label, "dg-t dg-b", "middle")
                + t(x + w / 2, y + 36, sub, "dg-m", "middle"))

    def reg(x, y):
        return f'<rect class="dg-macro" x="{x}" y="{y}" width="10" height="46" rx="2"/>'
    b.append(t(10, 18, "BEFORE: THE WHOLE MULTIPLY AND ADD IN ONE CLOCK", "dg-k"))
    b.append(reg(20, 32) + stage(40, 32, 500, "53 x 53-bit multiply, then 106-bit add", "about 2165 ps at the slow corner", "dg-chip final") + reg(550, 32))
    b.append(t(580, 52, "1 GHz typical allows", "dg-t"))
    b.append(t(580, 68, "about 1377 ps here", "dg-m"))
    b.append(t(10, 112, "AFTER: SPLIT INSIDE THE MULTIPLIER, IN THE GENERATOR", "dg-k"))
    b.append(reg(20, 126) + stage(40, 126, 300, "partial products, 3:2 compressor tree", "carry-save: no carry ripples", "dg-chip")
             + reg(350, 126) + stage(370, 126, 200, "one carry add", "sum row + carry row") + reg(580, 126)
             + stage(600, 126, 170, "rounding", "moved off the write path") + reg(780, 126))
    b.append(t(10, 196, "Two more cycles of latency on scalar floating-point instructions, which are not on the inference datapath.", "dg-m"))
    return svg(860, 204, "".join(b), "Before: the full multiply and add ran in one clock, about 2165 picoseconds against 1377 allowed. After: the partial products reduce to carry-save form, get registered, and the carry add and the rounding each get their own stage.")


# ---------------------------------------------------------------- routing the chip
ATTEMPTS = [("1", "out of memory", "assigning tracks", "warn"), ("2", "out of memory", "first pass", "warn"),
            ("3", "out of memory", "first pass", "warn"), ("4", "stopped", "too slow", "info"),
            ("5", "stopped", "53.6 of 56 GB", "info"), ("6", "lost", "shut down at 40%", "info"),
            ("7", "finished", "50 GB peak", "good")]


def attempts():
    b = [t(10, 18, "SEVEN ATTEMPTS AT THE FULL-CHIP DETAILED ROUTE", "dg-k")]
    for i, (n, what, why, kind) in enumerate(ATTEMPTS):
        x = 10 + i * 120
        cls = {"warn": "dg-seg-d", "info": "dg-seg-c", "good": "dg-chip final"}[kind]
        b.append(f'<rect class="{cls}" x="{x}" y="32" width="110" height="66" rx="8"/>')
        b.append(t(x + 10, 52, f"attempt {n}", "dg-mono m"))
        b.append(t(x + 10, 72, what, "dg-t dg-b"))
        b.append(t(x + 10, 88, why, "dg-m"))
    b.append(t(10, 118, "Attempts 1 to 3 ran out of memory; the router patch made attempts 6 and 7 hold a steady ceiling.", "dg-m"))
    return svg(860, 126, "".join(b), "Seven attempts at the full-chip route: three ran out of memory, one was stopped as too slow, one was stopped close to the memory cap, one was lost to a shutdown, and the seventh finished.")


def convergence():
    its = [1_749_501, 1_442_921, 1_359_831, 1_359_792]
    prog = [(10, 444_636), (30, 514_855), (40, 855_187), (50, 860_877), (60, 1_259_432), (80, 1_317_186), (100, 1_628_450)]
    b = [t(10, 18, "FIRST PASS, VIOLATIONS AS IT GOES", "dg-k"), t(470, 18, "AFTER EACH REPAIR PASS", "dg-k")]
    X0, Y0, W, H, M = 66, 40, 344, 150, 2_000_000
    b.append(f'<text class="dg-m" text-anchor="middle" transform="translate(14 {Y0 + H / 2}) rotate(-90)">routing violations</text>')
    for v in (0, 500_000, 1_000_000, 1_500_000, 2_000_000):
        y = Y0 + H - H * v / M
        b.append(f'<path class="ch-gridl" d="M{X0} {y:.1f} L{X0+W} {y:.1f}"/>')
        b.append(t(X0 - 6, y + 4, f"{v/1e6:.1f} M" if v else "0", "dg-mono m", "end"))
    pts = " ".join(f"{X0 + W*p/100:.1f},{Y0 + H - H*v/M:.1f}" for p, v in prog)
    b.append(f'<polyline class="ch-line s2" points="{X0},{Y0+H} {pts}"/>')
    for p, v in prog:
        b.append(f'<circle class="ch-dot s2" cx="{X0 + W*p/100:.1f}" cy="{Y0 + H - H*v/M:.1f}" r="4"/>')
    for p in (0, 50, 100):
        b.append(t(X0 + W * p / 100, Y0 + H + 16, f"{p}%", "dg-mono m", "middle"))
    ax, ay = X0 + W * 0.4, Y0 + H - H * 855_187 / M
    b.append(f'<path class="dg-line m dg-thin" d="M{ax+3:.1f} {ay+6:.1f} L{ax+22:.1f} {ay+30:.1f}"/>')
    b.append(t(ax + 26, ay + 40, "the jump at 40%: the Scratchpad's area", "dg-m"))
    # right: bars per pass
    X1 = 500
    for i, v in enumerate(its):
        h = H * v / M
        x = X1 + i * 84
        b.append(f'<rect class="dg-bar{"" if i == 3 else " dim"}" x="{x}" y="{Y0 + H - h:.1f}" width="56" height="{h:.1f}" rx="3"/>')
        b.append(t(x + 28, Y0 + H - h - 6, f"{v/1e6:.2f} M", "dg-mono", "middle"))
        b.append(t(x + 28, Y0 + H + 16, f"pass {i}", "dg-mono m", "middle"))
    b.append(t(10, 230, "The count stopped falling after pass 3 (1,359,831 to 1,359,792): the remaining violations are real congestion, not first-pass noise.", "dg-m"))
    return svg(860, 240, "".join(b), "Left: routing violations climbing through the first pass, jumping over the Scratchpad area to 1.63 million. Right: violations after each repair pass, 1.75 million, 1.44, 1.36 and 1.36 million, where they stopped falling.")


def memory_gauge():
    b = [t(10, 18, "WHERE THE PATCHED ROUTER'S MEMORY SAT, ON A 62 GB MACHINE", "dg-k")]
    X0, W, M = 20, 800, 62
    def x(v): return X0 + W * v / M
    b.append(f'<rect class="dg-frame" x="{X0}" y="40" width="{W}" height="34" rx="4"/>')
    b.append(f'<rect class="dg-seg-c" x="{x(0):.1f}" y="40" width="{x(29.0)-x(0):.1f}" height="34" rx="4"/>')
    b.append(t(x(0) + 8, 62, "base, after freed memory goes back: about 29 GB", "dg-t"))
    b.append(f'<rect class="dg-seg-w" x="{x(37.6):.1f}" y="40" width="{x(45.6)-x(37.6):.1f}" height="34"/>')
    b.append(t(x(41.6), 96, "working swing 37.6 to 45.6", "dg-m", "end"))
    for v, lab, cls, ly, anc in ((48, "no new tiles above 48", "dg-line h", 30, "end"), (50, "peak 50.0", "dg-line a", 96, "middle"), (56, "allowed 56", "dg-line", 30, "start")):
        b.append(f'<path class="{cls}" d="M{x(v):.1f} 34 L{x(v):.1f} 82"/>')
        b.append(t(x(v) + (-4 if anc == "end" else 4 if anc == "start" else 0), ly, lab, "dg-mono", anc))
    for v in (0, 20, 40, 62):
        b.append(t(x(v), 118, f"{v} GB", "dg-mono m", "middle"))
    return svg(860, 126, "".join(b), "The patched router's memory: a base of about 29 gigabytes after freeing memory, a working swing of 37.6 to 45.6, no new tiles started above 48, a peak of 50.0, under a 56 gigabyte cap on a 62 gigabyte machine.")


# ---------------------------------------------------------------- top-level clocks and timing
def clocks():
    b = [t(10, 18, "THE CHIP'S CLOCK, MEASURED FROM THE PLACED DESIGN", "dg-k")]
    b.append('<rect class="dg-chip final" x="20" y="96" width="140" height="50" rx="8"/>' + t(90, 118, "clock input", "dg-t dg-b", "middle") + t(90, 134, "1 GHz", "dg-mono m", "middle"))
    rows = [(40, "1 GHz domain", "368,987 registers, 17 block clock pins", "accelerator, Scratchpad, uncore"),
            (110, "processor gate, half rate", "3,801 registers, 7 blocks", "Rocket, float unit, cache, vector unit"),
            (180, "debug gate", "107 registers, 1 block", "debug module")]
    for y, a, bb, c in rows:
        b.append(f'<path class="dg-flow" d="M160 121 C 200 121, 200 {y+25}, 236 {y+25}" marker-end="url(#ah)"/>')
        b.append(f'<rect class="dg-chip" x="240" y="{y}" width="310" height="50" rx="8"/>')
        b.append(t(252, y + 21, a, "dg-t dg-b"))
        b.append(t(252, y + 38, bb, "dg-mono m"))
        b.append(t(566, y + 30, c, "dg-m"))
    return svg(860, 244, "".join(b), "The chip clock feeds a 1 gigahertz domain of 368,987 registers and 17 block clock pins, a half-rate processor gate of 3,801 registers and 7 blocks, and a debug gate of 107 registers.")


def block_latency():
    """Clock delay inside each frozen block (flow/fullchip_top/fp6/clock/macro_latency.txt) and the balance step's target."""
    names = {"MeshInt128": "Matrix array", "Scratchpad": "Scratchpad", "AlwaysOutTransposer": "Transposer",
             "VectorBackend": "Vector backend", "LoopConv": "Convolution unroller", "FPU": "Floating-point unit",
             "DCache": "Data cache", "Frontend": "Instruction fetch", "ReservationStation": "Reservation station",
             "Rocket": "Rocket control core", "VectorMemUnit": "Vector memory unit", "LoopMatmul": "Matrix multiply unroller",
             "CLINT": "Timer and interrupts", "PTW": "Page-table walker", "TLDebugModuleInner": "Debug module",
             "DTLB_2": "Accelerator address translation", "TLPLIC": "Interrupt controller"}
    rows = []
    for line in open(HERE.parent.parent / "flow/fullchip_top/fp6/clock/macro_latency.txt"):
        k, v = line.split()
        if k in names and float(v) > 0:
            rows.append((names[k], float(v)))
    rows.sort(key=lambda r: -r[1])
    TARGET = 6782
    X0, W = 230, 560
    def sx(v): return X0 + W * v / 7000
    b = [t(10, 18, "CLOCK DELAY ALREADY INSIDE EACH FROZEN BLOCK, AND THE TARGET EVERY BRANCH WAS PADDED TO", "dg-k")]
    for i, (n, v) in enumerate(rows):
        y = 34 + i * 19
        b.append(t(X0 - 8, y + 12, n, "dg-t", "end"))
        b.append(f'<rect class="dg-seg-h" x="{X0}" y="{y+2}" width="{max(1.5, sx(v)-X0):.1f}" height="13" rx="2"/>')
        b.append(f'<rect class="dg-pad" x="{sx(v):.1f}" y="{y+2}" width="{sx(TARGET)-sx(v):.1f}" height="13" rx="2"/>')
        b.append(t(sx(v) + 5 if v > 2000 else sx(v) + 5, y + 12, f"{v:,.0f} ps" if v > 2000 else f"{v:.0f}", "dg-mono"))
    yb = 34 + len(rows) * 19
    b.append(f'<path class="rc-goal" d="M{sx(TARGET):.1f} 28 L{sx(TARGET):.1f} {yb}"/>')
    b.append(t(sx(TARGET), yb + 14, "6,782 ps target", "dg-mono", "end"))
    b.append(t(10, yb + 34, "Blue: delay inside the block, fixed when it was frozen. Grey: delay the top level had to add in front of it. The balance step added 27,394 delay buffers.", "dg-m"))
    return svg(860, yb + 44, "".join(b), "Clock delay inside each frozen block: 5,664 picoseconds inside the matrix array, 878 inside the Scratchpad, and under 400 for every other block. Every branch was padded to a 6,782 picosecond target with 27,394 delay buffers.")


def failing_classes():
    rows = [("top-level logic to top-level logic", 28_941, -29_992), ("Scratchpad to top-level logic", 1_979, -5_529),
            ("array to top-level logic", 4_102, -4_468), ("top-level logic to transposer", 1_026, -15_538)]
    b = [t(10, 18, "SETUP FAILURES BY WHERE THE PATH STARTS AND ENDS, TYPICAL CORNER", "dg-k")]
    b.append(t(640, 42, "worst slack", "dg-m"))
    for i, (n, c, w) in enumerate(rows):
        y = 52 + i * 34
        b.append(t(10, y + 17, n, "dg-t"))
        bw = 200 * c / 30_000
        b.append(f'<rect class="dg-bar" x="290" y="{y+3}" width="{bw:.1f}" height="22" rx="3"/>')
        b.append(t(296 + bw, y + 19, fmt(c), "dg-mono"))
        b.append(t(640, y + 19, f"{w:,} ps".replace("-", "−"), "dg-mono"))
    b.append(t(10, 200, "44,247 setup failures in all; two thirds of them run between pieces of top-level logic.", "dg-m"))
    return svg(860, 208, "".join(b), "Setup failures at the typical corner by path class: 28,941 from top-level logic to top-level logic, 1,979 from the Scratchpad, 4,102 from the array and 1,026 into the transposer.")


import blocks  # noqa: E402  (the block catalogue in "Built block by block")

SLOTS = {
    "LOOP": inference_loop, "BLOCK": transformer_block, "WEIGHTS": layer_weights, "BATCH": batch_curve, "ASWEEP": array_sweep, "DPATH": datapath, "CELL": one_cell, "ARCH": architecture, "FLOW": flow,
    "PERIOD": period_bar, "REALCLOCK": real_clock, "SKEW": skew_steps, "CORNER": corner_arcs, "ROCKET": rocket_paths, "FPU": fpu_pipe,
    "BLOCKTABLE": blocks.table, "BLOCKCARDS": blocks.cards,
    "ATTEMPTS": attempts, "CONVERGE": convergence, "MEMORY": memory_gauge, "CLOCKS": clocks, "LATENCY": block_latency, "CLASSES": failing_classes,
}


def main():
    for src, out in (("page.html", "index.html"), ("page_llm.html", "llm.html")):
        page = (HERE / src).read_text()
        for key, fn in SLOTS.items():
            if "{{" + key + "}}" in page:
                page = page.replace("{{" + key + "}}", fn())
        assert "{{" not in page, page[page.index("{{"):page.index("{{") + 40]
        (DOCS / out).write_text(page)
        print("wrote", DOCS / out, len(page), "bytes")
    (DOCS / "style.css").write_text("".join((HERE / f).read_text() for f in ("base.css", "extra.css", "theme.css")))
    # Version the stylesheet and script links by content, so a browser never pairs a new page with a cached old file.
    import hashlib
    tags = {name: hashlib.sha1((DOCS / name).read_bytes()).hexdigest()[:10] for name in ("style.css", "app.js", "systole.js")}
    for out in ("index.html", "llm.html"):
        page = (DOCS / out).read_text()
        page = page.replace('href="style.css"', f'href="style.css?v={tags["style.css"]}"')
        for js in ("app.js", "systole.js"):
            page = page.replace(f'src="{js}"', f'src="{js}?v={tags[js]}"')
        (DOCS / out).write_text(page)
    # The blocks used to have their own page; old links land on the section that replaced it.
    (DOCS / "blocks.html").write_text(
        '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Systole: the blocks</title>'
        '<meta http-equiv="refresh" content="0; url=index.html#build"><link rel="canonical" href="index.html#build">'
        '<script>location.replace(location.hash.length > 1 ? "index.html#b-" + location.hash.slice(1) : "index.html#build")</script>'
        '</head><body><p>The blocks are now on the <a href="index.html#build">main page</a>.</p></body></html>\n')


if __name__ == "__main__":
    main()
