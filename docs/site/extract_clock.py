#!/usr/bin/env python3
"""Extract the routed clock network of a 64x64 cluster build from its final layout (DEF).

Starting from the clock port's net, the script follows every buffer from input to output until
it reaches the block clock pins, and keeps each net's routed wire segments. It writes a small
JSON file the page builder draws to scale:

    python3 extract_clock.py <6_final.def> <out.json> [clock net name]

Only the clock network is kept, so the output is a few hundred kilobytes rather than the
DEF's hundred megabytes.
"""
import json
import re
import sys

BUF_IN, BUF_OUT = "A", "Y"   # ASAP7 buffer and inverter pin names


def parse(path, clock_net):
    comps, nets = {}, {}
    units = 1000
    die = None
    section = None
    cur = None
    with open(path) as f:
        for line in f:
            s = line.strip()
            if s.startswith("UNITS DISTANCE MICRONS"):
                units = int(s.split()[3])
            elif s.startswith("DIEAREA"):
                n = list(map(int, re.findall(r"-?\d+", s)))
                die = [n[0] / units, n[1] / units, n[2] / units, n[3] / units]
            elif s.startswith("COMPONENTS"):
                section = "C"
            elif s.startswith("END COMPONENTS"):
                section = None
            elif s.startswith("NETS"):
                section = "N"
            elif s.startswith("END NETS"):
                section = None
            elif section == "C" and s.startswith("- "):
                m = re.match(r"- (\S+) (\S+).*?(?:PLACED|FIXED) \( (-?\d+) (-?\d+) \) (\S+)", s)
                if m:
                    comps[m.group(1)] = (m.group(2), int(m.group(3)) / units, int(m.group(4)) / units, m.group(5))
            elif section == "N":
                if s.startswith("- "):
                    name = s.split()[1]
                    cur = {"name": name, "pins": [], "text": [s]}
                    nets[name] = cur
                elif cur is not None:
                    cur["text"].append(s)
                if cur is not None and s.endswith(";"):
                    body = " ".join(cur["text"])
                    cur["pins"] = re.findall(r"\( (\S+) (\S+) \)", body.split("+")[0])
                    cur["body"] = body
                    del cur["text"]
                    cur = None
    return units, die, comps, nets


def segments(body, units):
    """Routed wire segments as [x1, y1, x2, y2, layer] in micrometres."""
    out = []
    if "ROUTED" not in body:
        return out
    route = body.split("ROUTED", 1)[1]
    for part in route.split("NEW"):
        toks = part.replace(";", " ").split()
        if not toks:
            continue
        layer = toks[0]
        pts = []
        for m in re.finditer(r"\( (\S+) (\S+)(?: \S+)? \)", part):
            x, y = m.group(1), m.group(2)
            px = pts[-1][0] if (x == "*" and pts) else (int(x) if x != "*" else 0)
            py = pts[-1][1] if (y == "*" and pts) else (int(y) if y != "*" else 0)
            pts.append((px, py))
        for a, b in zip(pts, pts[1:]):
            if a != b:
                out.append([a[0] / units, a[1] / units, b[0] / units, b[1] / units, layer])
    return out


def main():
    path, out = sys.argv[1], sys.argv[2]
    clock = sys.argv[3] if len(sys.argv) > 3 else "clock"
    units, die, comps, nets = parse(path, clock)
    pin_net = {}
    for n in nets.values():
        for inst, pin in n["pins"]:
            pin_net[(inst, pin)] = n["name"]
    seen, todo, bufs, sinks, segs = set(), [clock], [], [], []
    while todo:
        name = todo.pop()
        if name in seen or name not in nets:
            continue
        seen.add(name)
        net = nets[name]
        segs.extend(segments(net["body"], units))
        for inst, pin in net["pins"]:
            if inst == "PIN":
                continue
            master = comps.get(inst, ("?",))[0]
            if master.startswith("PEClusterInt") or "Cluster" in master:
                sinks.append(inst)
            elif pin == BUF_IN and (master.startswith("BUF") or master.startswith("INV") or master.startswith("CKINV")
                                    or master.startswith("HB")):
                bufs.append([comps[inst][1], comps[inst][2], master, inst])
                nxt = pin_net.get((inst, BUF_OUT))
                if nxt:
                    todo.append(nxt)
    blocks = [[v[1], v[2], k] for k, v in comps.items() if v[0].startswith("PEClusterInt16")]
    data = {"die": die, "blocks": blocks, "block_size": 416.0, "buffers": bufs, "segments": segs,
            "nets": len(seen), "sinks": len(sinks)}
    json.dump(data, open(out, "w"))
    print(out, "nets", len(seen), "buffers", len(bufs), "segments", len(segs), "sinks", len(sinks), "blocks", len(blocks))


if __name__ == "__main__":
    main()
