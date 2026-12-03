#!/usr/bin/env python3
"""Pull a block's worst setup path apart and say WHY it is slow.

A frequency number alone does not tell you what to do about it. Logic depth (gates between flops)
points at the Register Transfer Level; a large clock-network term points at the tree; a large
library setup time points at the flop choice. The decomposition is taken from the timing report's
own summary lines rather than summed by hand, because summing the per-pin delay column
double-counts the clock network, which is how this script read LoopConv's path as longer than
LoopConv's period.

Usage: analyze_critical_path.py <6_finish.rpt> [more reports...]
"""
import re, sys, os

def analyze(path):
    txt = open(path, errors="ignore").read()
    name = path.split("/reports/")[0].rstrip("/").split("/")[-1]
    fm = re.search(r"period_min = ([\d.]+) fmax = ([\d.]+)", txt)
    if not fm:
        return f"{name:<22} no timing in report"
    period, fmax = float(fm.group(1)), float(fm.group(2))

    worst, worst_slack, head = None, None, ""
    for m in re.finditer(r"Startpoint: (\S+).*?Endpoint: (\S+).*?Path Type: max(.*?)slack \((?:MET|VIOLATED)\)",
                         txt, re.S):
        body = m.group(3)
        s = re.findall(r"([-\d.]+)\s*$", body.strip().splitlines()[-1]) if body.strip() else []
        sl = float(s[0]) if s else 0.0
        if worst_slack is None or sl < worst_slack:
            worst, worst_slack = m, sl
    if worst is None:
        return f"{name:<22} {fmax:8.1f} MHz   (no max path reported)"
    sp, ep, body = worst.group(1), worst.group(2), worst.group(3)

    def field(pat):
        m = re.search(r"([-\d.]+)\s+" + pat, body)
        return float(m.group(1)) if m else 0.0
    arrival = field("data arrival time")
    clknet  = field(r"clock network delay \(propagated\)")
    setup   = field("library setup time")

    # Depth = data-path cell stages: pin lines naming a cell, minus the clock buffers before launch.
    pins = re.findall(r"[\^v]\s+(\S+)/(\S+)\s+\((\S+)\)", body)
    launch_seen = False
    depth, cells = 0, {}
    delays = re.findall(r"\s([\d.]+)\s+[\d.]+\s+[\^v]\s+(\S+)/(\S+)\s+\((\S+)\)", body)
    for d, inst, pin, cell in delays:
        if inst.startswith("clkbuf") and not launch_seen:
            continue
        launch_seen = True
        if pin in ("CLK", "CK"):
            continue
        depth += 1
        cells[cell] = cells.get(cell, 0.0) + float(d)
    logic = max(0.0, arrival - clknet)
    top = sorted(cells.items(), key=lambda kv: -kv[1])[:3]
    top_s = ", ".join(f"{c.replace('_ASAP7_75t','').replace('_SL','').replace('_R','')} {v:.0f}ps" for c, v in top)
    return (f"{name:<20} {fmax:7.1f} MHz | period {period:6.0f} ps | depth {depth:4d} | "
            f"logic {logic:6.0f} ps  clock net {clknet:5.0f} ps  setup {setup:5.0f} ps\n"
            f"{'':20}   {sp[:44]} -> {ep[:44]}\n"
            f"{'':20}   heaviest: {top_s}")

for p in sys.argv[1:]:
    if os.path.isfile(p):
        print(analyze(p))
