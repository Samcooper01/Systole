#!/usr/bin/env python3
"""Systole hierarchy + schematic explorer.

Reads the elaborated per-module Verilog in ``rtl/gen-collateral`` (one module per
file, emitted by CIRCT firtool) and generates a single self-contained interactive
HTML (HyperText Markup Language) page with two synchronized views:

  * Tree     - the module instantiation hierarchy, click to expand.
  * Diagram  - a block schematic of the current module: its sub-blocks drawn as
               boxes with the directed wire bundles between them, click a block to
               drill in. Identical instances are collapsed by type (Tile x16,
               PE x1024) so every level stays readable; clock and reset nets are
               hidden. Layout is done by Graphviz (dot).

Both extractions are validated against known ground truth before the page is
written. Requires ``dot`` (Graphviz) on PATH for the diagram view.

Usage:
    python3 tools/hier_explorer.py
    python3 tools/hier_explorer.py --rtl rtl/gen-collateral --top ChipTop \\
        --out docs/hierarchy.html --fragment build/hierarchy.fragment.html
"""
import argparse
import json
import os
import re
import subprocess
import sys
from collections import defaultdict

MODULE_DECL = re.compile(r"\bmodule\s+(\\?[A-Za-z_]\w*)")
INST = re.compile(r"(?m)^[ \t]*([A-Za-z_]\w*)[ \t]+\\?[A-Za-z_]\w*[ \t]*\(")
PORTMAP = re.compile(r"\.(\w+)\s*\(")
ASSIGN = re.compile(r"(?m)^\s*assign\s+(\w+)\s*=\s*(\w+)\s*;")
# a whole-line non-blocking assignment `r <= net;` is a pipeline register: for a
# block diagram we trace straight through it (the register is systolic skew, not a
# block). The whole-line anchor avoids matching `<=` used as a comparison operator.
NONBLOCK = re.compile(r"(?m)^\s*(\w+)\s*<=\s*(\w+)\s*;\s*$")
IDENT = re.compile(r"[A-Za-z_]\w*")
NUMLIT = re.compile(r"\d*'[sS]?[bBoOdDhH][0-9a-fA-FxXzZ_]+|\b\d+\b")
KEYWORDS = {"input", "output", "inout", "wire", "reg", "logic", "assign", "begin",
            "end", "module", "endmodule", "parameter", "localparam", "signed"}


def strip_noise(text):
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.S)
    text = re.sub(r"//[^\n]*", "", text)
    text = re.sub(r'"(?:\\.|[^"\\])*"', '""', text)
    return text


def match_paren(text, i):
    """Index of the paren matching the open paren at text[i]."""
    depth = 0
    for k in range(i, len(text)):
        c = text[k]
        if c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                return k
    return len(text) - 1


def split_top_commas(text):
    out, depth, start = [], 0, 0
    for k, c in enumerate(text):
        if c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
        elif c == "," and depth == 0:
            out.append(text[start:k])
            start = k + 1
    out.append(text[start:])
    return out


def is_clkrst(name):
    low = name.lower()
    return "clock" in low or "reset" in low or low in ("clk", "rst", "clk_i", "rst_i")


def parse_modules(files):
    modules = {}
    for path in files:
        try:
            raw = open(path, "r", errors="replace").read()
        except OSError:
            continue
        clean = strip_noise(raw)
        for m in MODULE_DECL.finditer(clean):
            name = m.group(1).lstrip("\\")
            end = clean.find("endmodule", m.end())
            body = clean[m.start(): end if end != -1 else len(clean)]
            modules[name] = {"file": path, "body": body, "lines": body.count("\n") + 1}
    return modules


def parse_ports(body):
    """Port name -> direction ('input'/'output'/'inout') from the ANSI header."""
    i = body.find("(")
    if i < 0:
        return {}
    header = body[i + 1: match_paren(body, i)]
    ports = {}
    for seg in split_top_commas(header):
        seg = seg.strip()
        mm = re.match(r"(input|output|inout)\b", seg)
        if not mm:
            continue
        ids = [t for t in IDENT.findall(seg) if t not in KEYWORDS]
        if ids:
            ports[ids[-1]] = mm.group(1)
    return ports


def extract_nets(expr):
    expr = NUMLIT.sub(" ", expr)
    return {t for t in IDENT.findall(expr) if t not in KEYWORDS}


def build_graph(modules):
    """Hierarchy: name -> {childType: count}."""
    known = set(modules)
    children = {}
    for name, info in modules.items():
        counts = {}
        for m in INST.finditer(info["body"]):
            t = m.group(1)
            if t in known and t != name:
                counts[t] = counts.get(t, 0) + 1
        children[name] = counts
    return children


def build_diagram(name, modules, children, ports_of, acc_set):
    """Aggregated, directed block schematic for one module.

    Returns (nodes_info, edges) where nodes are collapsed by sub-module type plus
    __IN__/__OUT__ boundary nodes, and edges are directed type->type bundles whose
    weight is the number of distinct nets crossing them. Clock/reset nets excluded.
    """
    body = modules[name]["body"]
    known = set(modules)

    # net aliasing from trivial `assign a = b;`
    parent = {}

    def find(x):
        parent.setdefault(x, x)
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a, b):
        parent[find(a)] = find(b)

    for m in ASSIGN.finditer(body):
        union(m.group(1), m.group(2))
    for m in NONBLOCK.finditer(body):
        union(m.group(1), m.group(2))

    def rep(n):
        return find(n)

    drivers = defaultdict(set)   # net -> {typeLabel that drives it}
    sinks = defaultdict(set)     # net -> {typeLabel that reads it}

    # parent module's own ports: an input drives internal nets, an output reads them
    for p, d in ports_of.get(name, {}).items():
        if is_clkrst(p):
            continue
        if d == "input":
            drivers[rep(p)].add("__IN__")
        elif d == "output":
            sinks[rep(p)].add("__OUT__")

    # each sub-instance's port connections, keyed by the child's port directions
    for m in INST.finditer(body):
        t = m.group(1)
        if t == name:
            continue
        op = body.find("(", m.end() - 1)
        pm = body[op + 1: match_paren(body, op)]
        tports = ports_of.get(t, {})
        for q in PORTMAP.finditer(pm):
            port = q.group(1)
            pi = pm.find("(", q.end() - 1)
            expr = pm[pi + 1: match_paren(pm, pi)]
            d = tports.get(port)
            if d is None:
                continue  # unknown-direction port (rare blackbox): skip, stay honest
            for net in extract_nets(expr):
                if is_clkrst(net):
                    continue
                if d == "output":
                    drivers[rep(net)].add(t)
                elif d == "input":
                    sinks[rep(net)].add(t)
                else:  # inout
                    drivers[rep(net)].add(t)
                    sinks[rep(net)].add(t)

    edgew = defaultdict(int)
    for net in set(drivers) | set(sinks):
        for a in drivers.get(net, ()):
            for b in sinks.get(net, ()):
                if a == b and a in ("__IN__", "__OUT__"):
                    continue
                edgew[(a, b)] += 1

    nodes = set(children[name])          # every child type appears, even if unwired
    for a, b in edgew:
        nodes.add(a)
        nodes.add(b)
    if any(d == "input" and not is_clkrst(p) for p, d in ports_of.get(name, {}).items()):
        nodes.add("__IN__")
    if any(d == "output" and not is_clkrst(p) for p, d in ports_of.get(name, {}).items()):
        nodes.add("__OUT__")

    info = {}
    for n in nodes:
        if n == "__IN__":
            info[n] = {"kind": "in", "label": "in", "w": 0.55, "h": 0.36}
        elif n == "__OUT__":
            info[n] = {"kind": "out", "label": "out", "w": 0.58, "h": 0.36}
        else:
            cnt = children[name].get(n, 1)
            label = n + (f" ×{cnt}" if cnt > 1 else "")
            info[n] = {"kind": "block", "label": label, "count": cnt,
                       "acc": n in acc_set, "leaf": not children.get(n),
                       "w": max(0.95, 0.085 * len(label) + 0.35), "h": 0.44}
    return info, dict(edgew)


def layout(info, edges):
    """Run Graphviz dot -Tplain and return px geometry, or None on failure."""
    lines = ["digraph{rankdir=LR;nodesep=0.28;ranksep=0.55;",
             "node[shape=box,fixedsize=true,label=\" \"];"]
    for nm, ni in info.items():
        lines.append(f'"{nm}"[width={ni["w"]:.3f},height={ni["h"]:.3f}];')
    if "__IN__" in info:
        lines.append('{rank=source;"__IN__";}')
    if "__OUT__" in info:
        lines.append('{rank=sink;"__OUT__";}')
    for (a, b) in edges:
        lines.append(f'"{a}"->"{b}";')
    lines.append("}")
    try:
        out = subprocess.run(["dot", "-Tplain"], input="\n".join(lines),
                             capture_output=True, text=True, timeout=30).stdout
    except (OSError, subprocess.SubprocessError):
        return None
    H = 0.0
    pos, splines = {}, []
    for line in out.splitlines():
        tk = _tok(line)
        if not tk:
            continue
        if tk[0] == "graph":
            H = float(tk[3])
        elif tk[0] == "node":
            pos[tk[1]] = (float(tk[2]), float(tk[3]), float(tk[4]), float(tk[5]))
        elif tk[0] == "edge":
            a, b, n = tk[1], tk[2], int(tk[3])
            pts = [(float(tk[4 + 2 * k]), float(tk[5 + 2 * k])) for k in range(n)]
            splines.append((a, b, pts))
    S = 72.0
    def fx(x): return round(x * S, 1)
    def fy(y): return round((H - y) * S, 1)
    W = round(max((p[0] + p[2] / 2 for p in pos.values()), default=0) * S, 1)
    Hpx = round(H * S, 1)
    nodes = {nm: {"x": fx(x), "y": fy(y), "w": round(w * S, 1), "h": round(h * S, 1)}
             for nm, (x, y, w, h) in pos.items()}
    elist = [{"from": a, "to": b, "pts": [[fx(px), fy(py)] for px, py in pts]}
             for a, b, pts in splines]
    return {"w": W, "h": Hpx, "pos": nodes, "edges": elist}


def _tok(line):
    out, i, n = [], 0, len(line)
    while i < n:
        while i < n and line[i] == " ":
            i += 1
        if i >= n:
            break
        if line[i] == '"':
            j = i + 1
            while j < n and line[j] != '"':
                j += 1
            out.append(line[i + 1:j])
            i = j + 1
        else:
            j = i
            while j < n and line[j] != " ":
                j += 1
            out.append(line[i:j])
            i = j
    return out


def subtree_count(name, children, memo):
    if name in memo:
        return memo[name]
    memo[name] = 0
    total = 0
    for t, cnt in children.get(name, {}).items():
        total += cnt * (1 + subtree_count(t, children, memo))
    memo[name] = total
    return total


def reachable(roots, children):
    seen, stack = set(), list(roots)
    while stack:
        n = stack.pop()
        if n in seen:
            continue
        seen.add(n)
        stack.extend(children.get(n, {}))
    return seen


def validate(children, diagrams):
    ok = True
    for parent, child, want in [("Mesh", "Tile", 16), ("Tile", "PE_16384", 1024)]:
        got = children.get(parent, {}).get(child, 0)
        s = "OK" if got == want else "MISMATCH"
        ok &= got == want
        print(f"  [{s}] hierarchy: {parent} x {got} {child} (want {want})")
    has_mac = "MacUnit" in children.get("PE_16384", {})
    ok &= has_mac
    print(f"  [{'OK' if has_mac else 'MISMATCH'}] hierarchy: PE_16384 contains MacUnit")
    # netlist checks: the systolic PE->PE self-bundle, and PE->MacUnit wiring
    tile = diagrams.get("Tile", {})
    tedges = {(e["a"], e["b"]) for e in tile.get("edges", [])} if tile else set()
    pe_self = ("PE_16384", "PE_16384") in tedges
    print(f"  [{'OK' if pe_self else 'CHECK'}] netlist: Tile has a PE->PE systolic bundle")
    pe = diagrams.get("PE_16384", {})
    pedges = {(e["a"], e["b"]) for e in pe.get("edges", [])} if pe else set()
    mac_wired = any("MacUnit" in (a, b) for a, b in pedges)
    print(f"  [{'OK' if mac_wired else 'CHECK'}] netlist: PE_16384 wires to MacUnit")
    return ok


def build_payload(modules, children, top, repo, config):
    ports_of = {n: parse_ports(m["body"]) for n, m in modules.items()}
    parents = defaultdict(set)
    for p, kids in children.items():
        for t in kids:
            parents[t].add(p)
    memo = {}
    for n in modules:
        subtree_count(n, children, memo)
    acc = reachable([n for n in modules if "Gemmini" in n], children)

    diagrams = {}      # module -> {w,h,nodes:[...],edges:[...]}
    for name in modules:
        if not children[name]:
            continue
        info, edges = build_diagram(name, modules, children, ports_of, acc)
        lay = layout(info, edges)
        if not lay:
            continue
        nodes = []
        for nm, ni in info.items():
            g = lay["pos"].get(nm)
            if not g:
                continue
            node = {"id": nm, "kind": ni["kind"], "label": ni["label"],
                    "x": g["x"], "y": g["y"], "w": g["w"], "h": g["h"]}
            if ni["kind"] == "block":
                node["acc"] = ni["acc"]
                node["leaf"] = ni["leaf"]
            nodes.append(node)
        elist = []
        for e in lay["edges"]:
            a, b = e["from"], e["to"]
            aacc = info.get(a, {}).get("acc")
            bacc = info.get(b, {}).get("acc")
            elist.append({"a": a, "b": b, "w": edges.get((a, b), 1),
                          "pts": e["pts"], "acc": bool(aacc and bacc)})
        diagrams[name] = {"w": lay["w"], "h": lay["h"], "nodes": nodes, "edges": elist}

    mods = {}
    for name, info in modules.items():
        kids = sorted(children[name].items(), key=lambda kv: (-kv[1], kv[0]))
        mods[name] = {
            "file": os.path.relpath(info["file"], repo),
            "lines": info["lines"],
            "children": [[t, c] for t, c in kids],
            "parents": sorted(parents[name]),
            "sub": memo[name],
            "acc": name in acc,
        }
        if name in diagrams:
            mods[name]["diagram"] = diagrams[name]
    payload = {
        "top": top, "config": config, "modules": mods,
        "stats": {"modules": len(modules), "flattened": memo.get(top, 0),
                  "acc_modules": len(acc), "diagrams": len(diagrams)},
    }
    return payload, diagrams


# ------------------------------- page -------------------------------

STYLE = """
:root{
  --sans:system-ui,-apple-system,"Segoe UI",Roboto,Helvetica,Arial,sans-serif;
  --mono:ui-monospace,"SF Mono","JetBrains Mono",Menlo,Consolas,monospace;
  --ground:#eaeef2;--surface:#ffffff;--surface-2:#f3f6f8;--border:#d3dae1;
  --ink:#161c25;--muted:#5c6774;--faint:#8b95a2;
  --accent:#0d7d98;--accent-soft:rgba(13,125,152,.13);--on-accent:#ffffff;
  --acc:#b0600c;--acc-soft:rgba(176,96,12,.13);--acc-line:#d1892f;
  --shadow:0 1px 2px rgba(20,30,45,.07),0 8px 26px rgba(20,30,45,.07);
}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){
  --ground:#0d1218;--surface:#141b23;--surface-2:#19222c;--border:#28323e;
  --ink:#dee5ee;--muted:#8794a4;--faint:#5e6b7b;
  --accent:#34c3e3;--accent-soft:rgba(52,195,227,.15);--on-accent:#08222b;
  --acc:#f0a52a;--acc-soft:rgba(240,165,42,.15);--acc-line:#f0a52a;
  --shadow:0 1px 2px rgba(0,0,0,.45),0 10px 28px rgba(0,0,0,.4);
}}
:root[data-theme="dark"]{
  --ground:#0d1218;--surface:#141b23;--surface-2:#19222c;--border:#28323e;
  --ink:#dee5ee;--muted:#8794a4;--faint:#5e6b7b;
  --accent:#34c3e3;--accent-soft:rgba(52,195,227,.15);--on-accent:#08222b;
  --acc:#f0a52a;--acc-soft:rgba(240,165,42,.15);--acc-line:#f0a52a;
  --shadow:0 1px 2px rgba(0,0,0,.45),0 10px 28px rgba(0,0,0,.4);
}
*{box-sizing:border-box}
body{margin:0;height:100vh;display:flex;flex-direction:column;overflow:hidden;
  background:var(--ground);color:var(--ink);font-family:var(--sans);font-size:14px;line-height:1.45}
button{font-family:inherit}
.bar{display:flex;align-items:center;justify-content:space-between;gap:16px;
  padding:12px 18px;background:var(--surface);border-bottom:1px solid var(--border);box-shadow:var(--shadow);z-index:5}
.brand{display:flex;align-items:center;gap:12px;min-width:0}
.logo{width:24px;height:24px;border-radius:6px;color:var(--accent);flex:none;
  background:radial-gradient(currentColor 1.4px,transparent 1.6px) 0 0/7px 7px;opacity:.92}
.brand h1{font-size:15px;margin:0;font-weight:650;letter-spacing:.2px}
.brand .dim{color:var(--muted);font-weight:400}
.meta{margin:1px 0 0;font-size:11.5px;color:var(--muted);font-family:var(--mono);
  white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.tools{display:flex;align-items:center;gap:8px;flex:none}
.searchwrap{position:relative}
#search{width:190px;padding:7px 10px;border:1px solid var(--border);border-radius:8px;
  background:var(--surface-2);color:var(--ink);font-size:13px;font-family:var(--mono);outline:none}
#search:focus{border-color:var(--accent);box-shadow:0 0 0 3px var(--accent-soft)}
.results{position:absolute;top:calc(100% + 6px);right:0;width:280px;max-height:320px;overflow:auto;
  background:var(--surface);border:1px solid var(--border);border-radius:10px;box-shadow:var(--shadow);padding:5px;z-index:20}
.results button{display:flex;width:100%;justify-content:space-between;gap:10px;align-items:center;
  padding:6px 9px;border:none;background:none;border-radius:6px;cursor:pointer;color:var(--ink);
  font-family:var(--mono);font-size:12.5px;text-align:left}
.results button:hover{background:var(--surface-2)}
.results .sz{color:var(--faint);font-size:11px;font-variant-numeric:tabular-nums}
.results .empty{padding:8px 9px;color:var(--muted);font-size:12.5px}
.btn{padding:7px 11px;border:1px solid var(--border);border-radius:8px;background:var(--surface-2);
  color:var(--ink);font-size:12.5px;cursor:pointer}
.btn:hover{border-color:var(--accent);color:var(--accent)}
.btn.icon{padding:7px 9px;font-size:14px;line-height:1}
.legend{display:flex;flex-wrap:wrap;gap:16px;align-items:center;padding:8px 18px;
  background:var(--surface);border-bottom:1px solid var(--border);font-size:11.5px;color:var(--muted)}
.lg{display:inline-flex;align-items:center;gap:6px}
.lg b{color:var(--ink);font-family:var(--mono);font-weight:600}
.sw{width:11px;height:11px;border-radius:3px;display:inline-block}
.sw-acc{background:var(--acc)}.sw-cont{background:var(--accent)}.sw-leaf{background:var(--faint)}
.grid{flex:1;min-height:0;display:grid;grid-template-columns:1fr minmax(300px,360px)}
.leftpane{display:flex;flex-direction:column;min-height:0;min-width:0;overflow:hidden}
.leadhdr{display:flex;align-items:center;gap:12px;padding:8px 14px;border-bottom:1px solid var(--border);
  background:var(--surface);flex-wrap:wrap}
.viewtoggle{display:inline-flex;border:1px solid var(--border);border-radius:8px;overflow:hidden;flex:none}
.viewtoggle button{padding:6px 14px;border:none;background:var(--surface-2);color:var(--muted);cursor:pointer;font-size:12.5px}
.viewtoggle button.on{background:var(--accent);color:var(--on-accent);font-weight:600}
.crumbs{display:flex;flex-wrap:wrap;gap:2px;align-items:center;font-family:var(--mono);font-size:12px;min-width:0}
.crumbs button{border:none;background:none;color:var(--accent);cursor:pointer;font:inherit;padding:2px 5px;border-radius:5px}
.crumbs button:hover{background:var(--accent-soft)}
.crumbs .sep{color:var(--faint);padding:0 1px}
.crumbs .here{color:var(--ink);font-weight:600;padding:2px 5px}
#tree{flex:1;overflow:auto;padding:12px 14px;--indent:15px}
#tree.hidden,#diagram.hidden{display:none}
#diagram{flex:1;display:flex;flex-direction:column;min-height:0}
.dwrap{flex:1;overflow:auto;padding:16px;background:
  radial-gradient(var(--border) .6px,transparent .7px) 0 0/18px 18px}
.frame{border:1px solid var(--border);border-radius:12px;background:var(--surface);
  box-shadow:var(--shadow);display:inline-block;min-width:100%}
.frame.acc{border-color:var(--acc-line)}
.frametitle{display:flex;align-items:center;gap:8px;padding:9px 14px;border-bottom:1px solid var(--border);
  font-family:var(--mono);font-size:13px;font-weight:650}
.frame.acc .frametitle{color:var(--acc)}
.frametitle .kids{margin-left:auto;font-size:11px;color:var(--faint);font-weight:400}
.dsvg{display:block;max-width:100%;height:auto;padding:12px}
.node{cursor:default}
.node.block{cursor:pointer}
.node rect{fill:var(--surface-2);stroke:var(--border);stroke-width:1.2;rx:7}
.node.block:hover rect{stroke:var(--accent)}
.node.acc rect{fill:var(--acc-soft);stroke:var(--acc-line)}
.node.io rect{fill:transparent;stroke:var(--muted);stroke-dasharray:3 3}
.node.sel rect{stroke:var(--accent);stroke-width:2.2}
.node text{fill:var(--ink);font-family:var(--mono);font-size:11px;dominant-baseline:middle;text-anchor:middle}
.node.acc text{fill:var(--acc)}
.node.io text{fill:var(--muted);font-size:10px}
.edge{fill:none;stroke:var(--faint);opacity:.75}
.edge.acc{stroke:var(--acc-line);opacity:.9}
.tip{font-family:var(--mono);font-size:11px;fill:var(--muted)}
.detail{overflow:auto;border-left:1px solid var(--border);background:var(--surface);padding:18px 18px 40px}
.dhead{display:flex;align-items:center;gap:10px;flex-wrap:wrap;margin-bottom:16px}
.dname{font-family:var(--mono);font-size:16px;font-weight:650;word-break:break-all}
.dhead.acc .dname{color:var(--acc)}
.tag{font-size:10.5px;text-transform:uppercase;letter-spacing:.7px;color:var(--acc);
  background:var(--acc-soft);padding:3px 8px;border-radius:999px;font-weight:600}
.facts{display:grid;gap:0;margin:0 0 18px;border:1px solid var(--border);border-radius:10px;overflow:hidden}
.facts>div{display:flex;justify-content:space-between;gap:14px;padding:8px 12px}
.facts>div:nth-child(odd){background:var(--surface-2)}
.facts dt{margin:0;color:var(--muted);font-size:11.5px;text-transform:uppercase;letter-spacing:.5px}
.facts dd{margin:0;font-family:var(--mono);font-size:12.5px;text-align:right;font-variant-numeric:tabular-nums;word-break:break-all}
.dsec{margin-bottom:18px}
.dsec h3{font-size:11.5px;text-transform:uppercase;letter-spacing:.6px;color:var(--muted);margin:0 0 8px;font-weight:600}
.ilist{list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:2px}
.ilist li{display:flex;align-items:center;gap:8px;padding:2px 0}
.lnk{border:none;background:none;color:var(--accent);font-family:var(--mono);font-size:12.5px;cursor:pointer;padding:2px 4px;border-radius:5px;text-align:left}
.lnk:hover{background:var(--accent-soft)}
.ilist .sz{margin-left:auto;color:var(--faint);font-size:11px;font-variant-numeric:tabular-nums}
.plist{display:flex;flex-wrap:wrap;gap:6px;margin:0}
.none{color:var(--muted);font-size:12.5px}
.mult{font-family:var(--mono);font-size:10.5px;color:var(--accent);background:var(--accent-soft);padding:1px 6px;border-radius:999px}
:focus-visible{outline:2px solid var(--accent);outline-offset:2px}
@media (max-width:760px){.grid{grid-template-columns:1fr}.detail{border-left:none;border-top:1px solid var(--border)}#search{width:130px}}
"""

BODY = """
<header class="bar">
  <div class="brand">
    <span class="logo" aria-hidden="true"></span>
    <div style="min-width:0">
      <h1>Systole <span class="dim">/ explorer</span></h1>
      <p class="meta" id="metaline"></p>
    </div>
  </div>
  <div class="tools">
    <div class="searchwrap">
      <input id="search" type="text" placeholder="Find a module…" autocomplete="off" spellcheck="false">
      <div id="results" class="results" hidden></div>
    </div>
    <button class="btn" id="expandAcc" title="Go to the Gemmini accelerator">Accelerator</button>
    <button class="btn icon" id="theme" title="Toggle light / dark" aria-label="Toggle theme">◑</button>
  </div>
</header>
<div class="legend">
  <span class="lg"><i class="sw sw-acc"></i>accelerator datapath</span>
  <span class="lg"><i class="sw sw-cont"></i>has sub-modules</span>
  <span class="lg"><i class="sw sw-leaf"></i>leaf cell</span>
  <span class="lg"><b>×n</b>&nbsp;instances</span>
  <span class="lg">arrows = dataflow · thickness = bundle width · clock/reset hidden</span>
</div>
<main class="grid">
  <section class="leftpane">
    <div class="leadhdr">
      <div class="viewtoggle">
        <button id="vTree" class="on">Tree</button><button id="vDiag">Diagram</button>
      </div>
      <div class="crumbs" id="crumbs" hidden></div>
    </div>
    <div id="tree"></div>
    <div id="diagram" class="hidden"><div class="dwrap" id="dwrap"></div></div>
  </section>
  <aside class="detail" id="detail" aria-live="polite"></aside>
</main>
"""

SCRIPT = r"""
const DATA = __DATA__;
const MOD = DATA.modules, TOP = DATA.top, SVGNS = "http://www.w3.org/2000/svg";
const fmt = n => n.toLocaleString('en-US');
const tree = document.getElementById('tree');
const detailEl = document.getElementById('detail');
let cur = null, rootEl = null;

/* ---------- shared detail panel ---------- */
function renderDetail(name){
  const m = MOD[name]; if(!m) return;
  const kids = m.children || [];
  const rows = kids.map(([t,c]) => {
    const sz = (MOD[t] && MOD[t].sub) ? fmt(MOD[t].sub) : 'leaf';
    return `<li><button class="lnk" data-go="${t}">${t}</button>`
         + (c>1 ? `<span class="mult">×${c}</span>` : '')
         + `<span class="sz">${sz}</span></li>`;
  }).join('');
  const par = (m.parents||[]).map(p => `<button class="lnk" data-go="${p}">${p}</button>`).join('');
  detailEl.innerHTML =
    `<div class="dhead ${m.acc?'acc':''}"><span class="dname">${name}</span>`
    + (m.acc ? '<span class="tag">accelerator</span>' : '') + '</div>'
    + '<dl class="facts">'
    + `<div><dt>source</dt><dd>${m.file}</dd></div>`
    + `<div><dt>lines</dt><dd>${fmt(m.lines)}</dd></div>`
    + `<div><dt>flattened sub-instances</dt><dd>${m.sub ? fmt(m.sub) : '0 (leaf)'}</dd></div>`
    + `<div><dt>distinct child modules</dt><dd>${kids.length}</dd></div>`
    + '</dl>'
    + '<div class="dsec"><h3>Instantiates</h3>'
    + (kids.length ? `<ul class="ilist">${rows}</ul>` : '<p class="none">Nothing — this is a leaf cell.</p>')
    + '</div><div class="dsec"><h3>Instantiated by</h3>'
    + (par ? `<p class="plist">${par}</p>` : '<p class="none">Nothing — this is a top-level module.</p>')
    + '</div>';
  detailEl.querySelectorAll('[data-go]').forEach(b => b.onclick = () => go(b.dataset.go));
}

/* go(name): reveal in whichever view is active */
function go(name){
  if(view === 'diagram') diagramTo(name);
  else revealTree(name);
}

/* ---------- tree view ---------- */
function makeNode(name, count){
  const info = MOD[name] || {children:[],lines:0,sub:0};
  const kids = info.children || [];
  const node = document.createElement('div');
  node.className = 'tnode' + (info.acc ? ' acc' : ''); node.dataset.mod = name;
  const row = document.createElement('div'); row.className = 'trow';
  const exp = document.createElement('button');
  exp.className = 'texp' + (kids.length ? '' : ' leaf'); exp.textContent = kids.length ? '▸' : '·';
  row.appendChild(exp);
  const nm = document.createElement('span'); nm.className = 'tnm'; nm.textContent = name; row.appendChild(nm);
  if(count > 1){ const b=document.createElement('span'); b.className='mult'; b.textContent='×'+count; row.appendChild(b); }
  if(kids.length){ const s=document.createElement('span'); s.className='tsub'; s.textContent=fmt(info.sub); row.appendChild(s); }
  node.appendChild(row);
  const box = document.createElement('div'); box.className='tkids'; box.hidden=true; node.appendChild(box);
  let built = false;
  function open(){ if(!kids.length) return; if(!built){ for(const [t,c] of kids) box.appendChild(makeNode(t,c)); built=true; } box.hidden=false; exp.textContent='▾'; }
  function toggle(){ if(!kids.length) return; if(box.hidden) open(); else { box.hidden=true; exp.textContent='▸'; } }
  exp.addEventListener('click', e => { e.stopPropagation(); toggle(); });
  row.addEventListener('click', () => selectTree(node));
  node._open = open;
  return node;
}
function selectTree(node){ if(cur) cur.classList.remove('sel'); cur=node; node.classList.add('sel'); renderDetail(node.dataset.mod); }
function pathTo(target){
  if(target === TOP) return [TOP];
  const q=[[TOP]], seen=new Set([TOP]);
  while(q.length){ const p=q.shift(), last=p[p.length-1];
    for(const [t] of (MOD[last].children||[])){ if(t===target) return [...p,t]; if(!seen.has(t)){ seen.add(t); q.push([...p,t]); } } }
  return null;
}
function childEl(nodeEl, name){ const box=nodeEl.querySelector(':scope > .tkids'); return box ? box.querySelector(`:scope > .tnode[data-mod="${CSS.escape(name)}"]`) : null; }
function revealTree(target){
  const path = pathTo(target); if(!path) return;
  let el = rootEl; el._open && el._open();
  for(let i=1;i<path.length;i++){ const nx=childEl(el,path[i]); if(!nx) break; el=nx; el._open && el._open(); }
  selectTree(el); el.scrollIntoView({block:'center',behavior:'smooth'}); hideResults();
}
function buildTree(){ tree.innerHTML=''; rootEl=makeNode(TOP,1); tree.appendChild(rootEl); rootEl._open(); selectTree(rootEl); }

/* ---------- diagram view ---------- */
const dwrap = document.getElementById('dwrap');
const crumbs = document.getElementById('crumbs');
let stack = [TOP];

function diagramTo(name){
  // pick the nearest ancestor-or-self that actually has a diagram
  let target = name;
  if(!MOD[name] || !MOD[name].diagram){
    const p = pathTo(name);
    if(p){ for(let i=p.length-1;i>=0;i--){ if(MOD[p[i]].diagram){ target=p[i]; break; } } }
  }
  const p = pathTo(target) || [target];
  stack = p;
  renderDiagram(target);
  renderDetail(name);
  hideResults();
}
function pushDiagram(name){ stack = [...stack, name]; renderDiagram(name); renderDetail(name); }
function popTo(i){ stack = stack.slice(0, i+1); const n=stack[stack.length-1]; renderDiagram(n); renderDetail(n); }

function renderCrumbs(){
  crumbs.hidden = false; crumbs.innerHTML = '';
  stack.forEach((n,i) => {
    if(i) { const s=document.createElement('span'); s.className='sep'; s.textContent='/'; crumbs.appendChild(s); }
    if(i === stack.length-1){ const h=document.createElement('span'); h.className='here'; h.textContent=n; crumbs.appendChild(h); }
    else { const b=document.createElement('button'); b.textContent=n; b.onclick=()=>popTo(i); crumbs.appendChild(b); }
  });
}
function svgEl(t,a){ const e=document.createElementNS(SVGNS,t); for(const k in a) e.setAttribute(k,a[k]); return e; }
function edgePath(pts){
  if(pts.length < 2) return '';
  let d = `M ${pts[0][0]} ${pts[0][1]}`;
  if((pts.length-1) % 3 === 0){ for(let i=1;i<pts.length;i+=3) d += ` C ${pts[i][0]} ${pts[i][1]} ${pts[i+1][0]} ${pts[i+1][1]} ${pts[i+2][0]} ${pts[i+2][1]}`; }
  else { for(let i=1;i<pts.length;i++) d += ` L ${pts[i][0]} ${pts[i][1]}`; }
  return d;
}
function renderDiagram(name){
  renderCrumbs();
  const m = MOD[name], dg = m.diagram;
  dwrap.innerHTML = '';
  const frame = document.createElement('div'); frame.className='frame'+(m.acc?' acc':'');
  const title = document.createElement('div'); title.className='frametitle';
  title.innerHTML = `<span>${name}</span>`+(m.acc?'<span class="tag">accelerator</span>':'')
    + `<span class="kids">${(m.children||[]).length} sub-blocks</span>`;
  frame.appendChild(title);
  if(!dg){ const p=document.createElement('div'); p.style.padding='22px'; p.className='none'; p.textContent='Leaf cell — no sub-blocks to show.'; frame.appendChild(p); dwrap.appendChild(frame); return; }
  const svg = svgEl('svg',{class:'dsvg', viewBox:`0 0 ${dg.w} ${dg.h}`, width:dg.w, height:dg.h});
  const defs = svgEl('defs',{});
  for(const [id,col] of [['ar','var(--faint)'],['ar-acc','var(--acc-line)']]){
    const mk = svgEl('marker',{id, viewBox:'0 0 10 10', refX:9, refY:5, markerWidth:7, markerHeight:7, orient:'auto-start-reverse'});
    mk.appendChild(svgEl('path',{d:'M0 0 L10 5 L0 10 z', fill:col}));
    defs.appendChild(mk);
  }
  svg.appendChild(defs);
  for(const e of dg.edges){
    const w = Math.max(1.1, Math.min(5, 1 + Math.log2(e.w+1)*0.7));
    svg.appendChild(svgEl('path',{class:'edge'+(e.acc?' acc':''), d:edgePath(e.pts),
      'stroke-width':w.toFixed(2), 'marker-end':`url(#${e.acc?'ar-acc':'ar'})`}));
  }
  for(const nd of dg.nodes){
    const g = svgEl('g',{class:'node '+(nd.kind==='block'?'block':'io')+(nd.acc?' acc':'')});
    g.dataset.mod = nd.id;
    const x = nd.x - nd.w/2, y = nd.y - nd.h/2;
    g.appendChild(svgEl('rect',{x:x.toFixed(1), y:y.toFixed(1), width:nd.w, height:nd.h, rx:7}));
    const tx = svgEl('text',{x:nd.x, y:nd.y}); tx.textContent = nd.label; g.appendChild(tx);
    if(nd.kind === 'block'){
      g.addEventListener('click', () => { if(MOD[nd.id] && MOD[nd.id].diagram) pushDiagram(nd.id); else renderDetail(nd.id); });
    }
    svg.appendChild(g);
  }
  frame.appendChild(svg);
  dwrap.appendChild(frame);
}

/* ---------- view toggle ---------- */
let view = 'tree';
const vTree = document.getElementById('vTree'), vDiag = document.getElementById('vDiag');
const diagramEl = document.getElementById('diagram');
function setView(v){
  view = v;
  vTree.classList.toggle('on', v==='tree'); vDiag.classList.toggle('on', v==='diagram');
  tree.classList.toggle('hidden', v!=='tree'); diagramEl.classList.toggle('hidden', v!=='diagram');
  crumbs.hidden = v!=='diagram';
  if(v==='diagram'){ const start = (cur && MOD[cur.dataset.mod].diagram) ? cur.dataset.mod : TOP; diagramTo(start); }
}
vTree.onclick = () => setView('tree');
vDiag.onclick = () => setView('diagram');

/* ---------- search ---------- */
const search = document.getElementById('search'), results = document.getElementById('results');
function hideResults(){ results.hidden=true; results.innerHTML=''; }
search.addEventListener('input', () => {
  const q = search.value.trim().toLowerCase();
  if(!q){ hideResults(); return; }
  const hits = Object.keys(MOD).filter(n => n.toLowerCase().includes(q))
    .sort((a,b) => (MOD[b].sub - MOD[a].sub) || a.localeCompare(b)).slice(0,60);
  results.innerHTML = hits.length ? hits.map(n =>
    `<button data-go="${n}"><span>${n}</span><span class="sz">${MOD[n].sub?fmt(MOD[n].sub):'leaf'}</span></button>`).join('')
    : '<div class="empty">no match</div>';
  results.querySelectorAll('[data-go]').forEach(b => b.onclick = () => { go(b.dataset.go); search.value=''; });
  results.hidden = false;
});
search.addEventListener('keydown', e => {
  if(e.key==='Enter'){ const f=results.querySelector('[data-go]'); if(f){ go(f.dataset.go); search.value=''; } }
  if(e.key==='Escape'){ search.value=''; hideResults(); }
});
document.addEventListener('click', e => { if(!e.target.closest('.searchwrap')) hideResults(); });

/* ---------- controls ---------- */
document.getElementById('expandAcc').onclick = () => {
  const g = Object.keys(MOD).filter(n => /Gemmini/.test(n) && MOD[n].acc).sort((a,b)=>MOD[b].sub-MOD[a].sub)[0];
  if(g) go(g);
};
document.getElementById('theme').onclick = () => {
  const r=document.documentElement, c=r.getAttribute('data-theme');
  const dark = c ? c==='dark' : matchMedia('(prefers-color-scheme: dark)').matches;
  r.setAttribute('data-theme', dark?'light':'dark');
};

/* ---------- tree node styles (scoped, injected) ---------- */
const css = document.createElement('style');
css.textContent = `
#tree .tkids{margin-left:var(--indent);border-left:1px solid var(--border);padding-left:5px}
#tree .tnode.acc>.tkids{border-left-color:var(--acc-line)}
.trow{display:flex;align-items:center;gap:8px;padding:3px 8px;border-radius:7px;cursor:pointer;user-select:none}
.trow:hover{background:var(--surface-2)}
.tnode.sel>.trow{background:var(--accent-soft);box-shadow:inset 0 0 0 1px var(--accent)}
.texp{width:15px;height:15px;flex:none;border:none;background:none;cursor:pointer;color:var(--muted);font-size:10px;line-height:15px;text-align:center;padding:0}
.texp.leaf{cursor:default;color:var(--faint)}
.tnm{font-family:var(--mono);font-size:12.5px;color:var(--ink);white-space:nowrap}
.tnode.acc>.trow .tnm{color:var(--acc);font-weight:600}
.tsub{margin-left:auto;font-family:var(--mono);font-size:10.5px;color:var(--faint);font-variant-numeric:tabular-nums;padding-left:12px}`;
document.head.appendChild(css);

document.getElementById('metaline').textContent =
  `${DATA.config} · ${fmt(DATA.stats.modules)} modules · ${fmt(DATA.stats.diagrams)} schematics · ${fmt(DATA.stats.flattened)} instances flattened`;
buildTree();
"""


def render(payload, fragment=False):
    data = json.dumps(payload, separators=(",", ":"))
    inner = f"<style>{STYLE}</style>\n{BODY}\n<script>{SCRIPT.replace('__DATA__', data)}</script>\n"
    if fragment:
        return inner
    return ("<!doctype html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n"
            "<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">\n"
            "<title>Systole explorer</title>\n</head>\n<body>\n" + inner + "</body>\n</html>\n")


def main():
    ap = argparse.ArgumentParser(description="Generate the Systole hierarchy + schematic explorer.")
    ap.add_argument("--rtl", default="rtl/gen-collateral")
    ap.add_argument("--top", default="ChipTop")
    ap.add_argument("--out", default="docs/hierarchy.html")
    ap.add_argument("--fragment", default=None)
    ap.add_argument("--repo", default=".")
    ap.add_argument("--config", default="SystoleFP8SaturnHierConfig")
    args = ap.parse_args()

    files = [os.path.join(r, n) for r, _, ns in os.walk(args.rtl) for n in ns if n.endswith((".sv", ".v"))]
    if not files:
        sys.exit(f"no .sv/.v files under {args.rtl}")
    print(f"reading {len(files)} Verilog files under {args.rtl} ...")
    modules = parse_modules(files)
    children = build_graph(modules)
    print(f"parsed {len(modules)} modules")
    if args.top not in modules:
        sys.exit(f"top module {args.top!r} not found")

    print("laying out block schematics with Graphviz ...")
    payload, diagrams = build_payload(modules, children, args.top, args.repo, args.config)
    print(f"generated {len(diagrams)} schematics")

    print("validating extraction against ground truth:")
    if not validate(children, diagrams):
        print("  WARNING: a hierarchy check failed - inspect the parser before trusting the page.")

    s = payload["stats"]
    print(f"top={args.top}: {s['flattened']:,} flattened instances, {s['acc_modules']} accelerator modules")
    os.makedirs(os.path.dirname(args.out) or ".", exist_ok=True)
    open(args.out, "w").write(render(payload))
    print(f"wrote {args.out}")
    if args.fragment:
        os.makedirs(os.path.dirname(args.fragment) or ".", exist_ok=True)
        open(args.fragment, "w").write(render(payload, fragment=True))
        print(f"wrote {args.fragment}")


if __name__ == "__main__":
    main()
