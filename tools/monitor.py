#!/usr/bin/env python3
"""Live physical-design flow monitor for the Systole macros.

Serves one local web page (light theme) that rescans flow/soc on every request and
shows every block (each folder with a config.mk) as a row in a TABLE whose ordering
MIRRORS THE FOLDER HIERARCHY, with a column per main flow stage:

    Synthesis | Floorplan | Placement | Clock Tree | Routing | Finish

Stage progress is read directly from the ORFS stage outputs (1_synth ... 6_final).
Running/idle/error state and per-block metrics (area, worst slack, clock) come from
the live processes and logs. No dependency on a finished flow.

    python3 tools/monitor.py [port]      # default 8009, then open http://localhost:8009
"""
import glob
import html
import os
import re
import subprocess
import sys
import time
from http.server import BaseHTTPRequestHandler, HTTPServer

FLOW = "/home/sam/Geetus2.0/Systole/flow"
SOC = os.path.join(FLOW, "soc")

# (stage number, final-output odb for the stage, column header)
STAGES = [
    (1, "1_synth.odb", "Synthesis"),
    (2, "2_floorplan.odb", "Floorplan"),
    (3, "3_place.odb", "Placement"),
    (4, "4_cts.odb", "Clock&nbsp;Tree"),
    (5, "5_route.odb", "Routing"),
    (6, "6_final.odb", "Finish"),
]
LABELS = {n: re.sub("&nbsp;", " ", lbl) for n, _, lbl in STAGES}
NCOL = 1 + len(STAGES) + 9  # block + stages + status/area/fmax x3/violations/slack/clock/runtime


def running_folders():
    """Block folders that currently have a live hardening process. The WORK_HOME=/
    DESIGN_CONFIG= vars live on the make process (not the openroad child), so match
    any process carrying them."""
    found = set()
    try:
        pids = subprocess.check_output(["pgrep", "-f", "WORK_HOME=|DESIGN_CONFIG="], text=True).split()
    except subprocess.CalledProcessError:
        pids = []
    for pid in pids:
        try:
            with open(f"/proc/{pid}/cmdline", "rb") as fh:
                cl = fh.read().replace(b"\0", b" ").decode(errors="ignore")
        except OSError:
            continue
        for m in re.finditer(r"(?:WORK_HOME=|DESIGN_CONFIG=)(\S+)", cl):
            p = m.group(1)
            if p.endswith("config.mk"):
                p = os.path.dirname(p)
            found.add(os.path.normpath(p))
    return found


def discover():
    # MONITOR_ONLY = comma-separated relpath substrings to include (empty = show all).
    only = [s for s in os.environ.get("MONITOR_ONLY", "").split(",") if s]
    blocks = []
    # Scan flow/soc plus any other block trees under flow/ (e.g. flow/slvt_blocks): a block that
    # lives outside flow/soc used to be invisible here even while it was running.
    # An explicit list of the blocks actually in use lives in tools/monitor_blocks.txt (one path
    # per line, relative to flow/, "#" comments allowed). Without it, everything is listed, which
    # after a day of experiments meant 84 rows of dead directories.
    keep = []
    listfile = os.path.join(os.path.dirname(os.path.abspath(__file__)), "monitor_blocks.txt")
    if os.path.exists(listfile):
        with open(listfile) as fh:
            keep = [ln.split("#")[0].strip().rstrip("/") for ln in fh if ln.split("#")[0].strip()]
    cfgs = glob.glob(os.path.join(SOC, "**", "config.mk"), recursive=True)
    for extra in sorted(glob.glob(os.path.join(FLOW, "*"))):
        if os.path.isdir(extra) and os.path.basename(extra) not in ("soc", "common", "asap7"):
            cfgs += glob.glob(os.path.join(extra, "**", "config.mk"), recursive=True)
    if keep:
        # The list filters IDLE clutter only. Anything with a live process is always shown, whether
        # or not it is listed: hiding running work is the one thing a status page must never do
        # (removing a tree from the list once took four running jobs off this page).
        live = running_folders()
        cfgs = [c for c in cfgs
                if os.path.relpath(os.path.dirname(c), FLOW).rstrip("/") in keep
                or os.path.normpath(os.path.dirname(c)) in live]
    for cfg in cfgs:
        folder = os.path.dirname(cfg)
        if only and not any(s in os.path.relpath(folder, FLOW) for s in only):
            continue
        dn = None
        try:
            with open(cfg) as fh:
                for line in fh:
                    m = re.search(r"DESIGN_NAME\s*=\s*(\S+)", line)
                    if m:
                        dn = m.group(1)
                        break
        except OSError:
            pass
        if dn:
            blocks.append((os.path.normpath(folder), dn))
    return blocks


def _grep_last(paths, pat):
    val = None
    for p in paths:
        try:
            with open(p, errors="ignore") as fh:
                for line in fh:
                    m = re.search(pat, line)
                    if m:
                        val = m.group(1)
        except OSError:
            pass
    return val


def block_state(folder, dn, running):
    base = os.path.join(folder, "results", "asap7", dn, "base")
    logdir = os.path.join(folder, "logs", "asap7", dn, "base")
    odbs = set()
    if os.path.isdir(base):
        odbs = {os.path.basename(f) for f in glob.glob(os.path.join(base, "*.odb"))}

    done = {n for (n, f, _) in STAGES if f in odbs}
    if 1 not in done and os.path.exists(os.path.join(base, "1_synth.v")):
        done.add(1)
    touched = {int(o[0]) for o in odbs if o[:1].isdigit()}
    last_done = max(done) if done else 0
    is_running = os.path.normpath(folder) in running

    err = None
    if not is_running and last_done < 6:
        for lg in sorted(glob.glob(os.path.join(logdir, "*.log"))) + [
            os.path.join(folder, "overnight.log"),
            os.path.join(folder, "harden.log"),
        ]:
            e = _grep_last([lg], r"(\[ERROR[^\]]*\][^\n]*|ERROR: [^\n]+)")
            if e:
                err = e.strip()[:140]
                break

    current = last_done + 1 if last_done < 6 else 6
    active = current if (is_running or current in touched) and last_done < 6 else 0

    if 6 in done:
        status, cls = "Finished", "ok"
    elif is_running:
        status, cls = f"Running: {LABELS[current]}", "run"
    elif err:
        status, cls = "Error", "err"
    elif last_done > 0:
        status, cls = f"Stopped after {LABELS[last_done]}", "stop"
    else:
        status, cls = "Not started", "idle"

    area = _grep_last(glob.glob(os.path.join(logdir, "*.log")), r"Design area\s+([0-9]+)\s*um")
    wns = _grep_last([os.path.join(logdir, "6_report.log")], r"wns max\s+(-?[0-9.]+)")
    if wns is None:
        wns = _grep_last(sorted(glob.glob(os.path.join(logdir, "*.log"))), r"wns max\s+(-?[0-9.]+)")
    clk = _grep_last([os.path.join(folder, "config.mk")], r"SYSTOLE_CLK_PS\s*=\s*([0-9]+)")
    # Fmax as the flow reports it, and the routed violation count: the two numbers actually being
    # chased. Both come from the finish stage, so they appear as soon as a block completes.
    rptdir = os.path.join(folder, "reports", "asap7", dn, "base")
    fmax = _grep_last([os.path.join(rptdir, "6_finish.rpt")], r"fmax = ([0-9.]+)")
    # The finish report quotes the worst setup path of ANY kind. For more than half of these
    # blocks that path starts or ends at a port, so the number is set by block.sdc's placeholder
    # input/output delays rather than by the design (Frontend reads 959 that way and 1121
    # register-to-register; AccumulatorScale reads 114 and 566). tools/reg2reg_sweep.sh measures
    # the register-to-register minimum period and leaves it here.
    r2r = _grep_last([os.path.join(rptdir, "reg2reg.txt")], r"reg2reg_fmax_mhz ([0-9.]+)")
    # The slow corner is the sign-off corner and the conservative number, but the target this
    # project is steered by is 1 GHz at TYPICAL, so show both rather than make the reader apply a
    # 1.29x ratio in their head.
    r2r_tt = _grep_last([os.path.join(rptdir, "reg2reg.txt")], r"reg2reg_tt_fmax_mhz ([0-9.]+)")
    drc = None
    drcf = os.path.join(rptdir, "5_route_drc.rpt")
    if os.path.exists(drcf):
        try:
            with open(drcf) as fh:
                drc = str(sum(1 for ln in fh if "violation type" in ln))
        except OSError:
            drc = None

    # Build time. Each stage log ends with its own "Elapsed time: [h:]mm:ss.ss", so the total is
    # the sum of the last such line in every stage log. That measures work actually done rather
    # than wall time between the first and last file, which on a shared machine mostly measures
    # how long a stage sat waiting behind somebody else's route.
    runtime = 0.0
    for f in glob.glob(os.path.join(logdir, "*.log")):
        try:
            with open(f, errors="ignore") as fh:
                hits = re.findall(r"Elapsed time: (?:(\d+):)?(\d+):([\d.]+)", fh.read())
        except OSError:
            continue
        if hits:
            h, mi, s = hits[-1]
            runtime += (int(h) if h else 0) * 3600 + int(mi) * 60 + float(s)

    # A stage only writes its elapsed line when it ENDS, so a block in the middle of a long stage
    # reports the time of everything before it and nothing for the stage you are watching. That is
    # backwards: the running stage is the one you want the number for. Add the time since the last
    # finished stage wrote its database, which is when the current stage began. Gate this on a LIVE
    # process, not on "a stage is marked active": a finished block still has an active marker, and
    # measuring from its last database then reports the weeks since the build, not its build time.
    if cls == "run":
        odbs = glob.glob(os.path.join(folder, "results", "*", dn, "base", "*.odb"))
        if odbs:
            runtime += max(0.0, time.time() - max(os.path.getmtime(f) for f in odbs))

    return {"done": done, "active": active, "cls": cls, "status": status,
            "err": err, "area": area, "wns": wns, "clk": clk, "fmax": fmax, "drc": drc,
            "r2r": r2r, "r2r_tt": r2r_tt, "runtime": runtime}


def build_tree(blocks):
    tree = {}
    for folder, dn in blocks:
        parts = os.path.relpath(folder, SOC).split(os.sep)
        node = tree
        for i, part in enumerate(parts):
            node.setdefault(part, {"block": None, "children": {}})
            if i == len(parts) - 1:
                node[part]["block"] = (folder, dn)
            node = node[part]["children"]
    return tree


def stage_cells(st):
    tds = []
    first_pending = (max(st["done"]) + 1) if st["done"] else 1
    for n, _, _ in STAGES:
        if n in st["done"]:
            c, g = "d", "✓"
        elif n == st["active"]:
            c, g = "a" + (" pulse" if st["cls"] == "run" else ""), "●"
        elif st["cls"] == "err" and n == first_pending:
            c, g = "x", "✗"
        else:
            c, g = "p", ""
        tds.append(f'<td class="st {c}">{g}</td>')
    return "".join(tds)


def render_node(name, node, depth):
    out = []
    block = node["block"]
    if block:
        folder, dn = block
        st = STATE[folder]
        area = f'{int(st["area"]):,}' if st["area"] else ""
        wns = st["wns"] if st["wns"] is not None else ""
        clk = st["clk"] or ""
        fmax = f'{float(st["fmax"]):,.0f}' if st.get("fmax") else ""
        r2r = f'{float(st["r2r"]):,.0f}' if st.get("r2r") else ""
        r2r_tt = f'{float(st["r2r_tt"]):,.0f}' if st.get("r2r_tt") else ""
        drc = st.get("drc") or ""
        rt = st.get("runtime") or 0
        if rt >= 3600:
            rts = f'{int(rt // 3600)}h&nbsp;{int(rt % 3600 // 60):02d}m'
        elif rt >= 60:
            rts = f'{int(rt // 60)}m&nbsp;{int(rt % 60):02d}s'
        elif rt > 0:
            rts = f'{rt:.0f}s'
        else:
            rts = ""
        pad = depth * 16 + 10
        out.append(
            f'<tr class="b {st["cls"]}">'
            f'<td class="name" style="padding-left:{pad}px">{html.escape(dn)}'
            f'<span class="fld">{html.escape(name)}/</span></td>'
            f'{stage_cells(st)}'
            f'<td class="stat {st["cls"]}">{html.escape(st["status"])}</td>'
            f'<td class="num">{area}</td><td class="num b">{r2r_tt}</td><td class="num">{r2r}</td>'
            f'<td class="num">{fmax}</td><td class="num">{drc}</td>'
            f'<td class="num">{wns}</td><td class="num">{clk}</td><td class="num">{rts}</td>'
            f'</tr>'
        )
        if st["err"]:
            out.append(f'<tr class="erow"><td></td><td colspan="{NCOL-1}">{html.escape(st["err"])}</td></tr>')
    else:
        pad = depth * 16 + 10
        out.append(f'<tr class="grp"><td colspan="{NCOL}" style="padding-left:{pad}px">{html.escape(name)}/</td></tr>')
    for cname in sorted(node["children"]):
        out.append(render_node(cname, node["children"][cname], depth + 1))
    return "".join(out)


STATE = {}

PAGE = """<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta http-equiv="refresh" content="5">
<title>Systole Flow Monitor</title>
<style>
:root{{color-scheme:light}}
*{{box-sizing:border-box}}
body{{margin:0;background:#ffffff;color:#1f2328;
  font:13px/1.45 ui-monospace,SFMono-Regular,Menlo,Consolas,monospace}}
header{{position:sticky;top:0;background:#f6f8fa;border-bottom:1px solid #d0d7de;padding:12px 20px;z-index:3}}
h1{{margin:0 0 6px;font-size:15px;color:#1f2328;font-weight:600}}
.counts span{{margin-right:16px;font-size:12px}}
.k-ok{{color:#1a7f37}}.k-run{{color:#9a6700}}.k-err{{color:#cf222e}}.k-stop{{color:#57606a}}.k-idle{{color:#8c959f}}
.upd{{color:#8c959f;font-size:12px;margin-top:2px}}
main{{padding:14px 20px 60px}}
table{{border-collapse:collapse;width:100%;max-width:1180px}}
thead th{{position:sticky;top:73px;background:#f6f8fa;border-bottom:2px solid #d0d7de;
  text-align:left;padding:7px 8px;font-size:11px;color:#57606a;font-weight:600;white-space:nowrap}}
thead th.stcol{{text-align:center;width:74px}}
thead th.numcol{{text-align:right}}
td{{border-bottom:1px solid #eaeef2;padding:4px 8px;font-size:12px;vertical-align:middle}}
tr.grp td{{background:#f6f8fa;color:#57606a;font-weight:600;letter-spacing:.02em;border-bottom:1px solid #d0d7de}}
td.name{{font-weight:600;color:#1f2328;white-space:nowrap}}
.fld{{color:#8c959f;font-weight:400;margin-left:8px;font-size:11px}}
td.st{{text-align:center;padding:4px 2px;font-size:12px;line-height:1}}
.st.d{{background:#dafbe1;color:#1a7f37}}
.st.a{{background:#fff8c5;color:#9a6700}}
.st.x{{background:#ffebe9;color:#cf222e}}
.st.p{{background:#fbfcfd;color:#d8dee4}}
td.stat{{white-space:nowrap;font-size:11px}}
.stat.ok{{color:#1a7f37}}.stat.run{{color:#9a6700}}.stat.err{{color:#cf222e}}
.stat.stop{{color:#57606a}}.stat.idle{{color:#8c959f}}
td.num{{text-align:right;color:#57606a;font-variant-numeric:tabular-nums;white-space:nowrap}}
tr.b:hover td{{background:#f6f8fa}}
tr.erow td{{color:#cf222e;font-size:11px;background:#fff8f8;word-break:break-all;padding:2px 8px 5px}}
.pulse{{animation:pl 1.1s ease-in-out infinite}}
@keyframes pl{{0%,100%{{opacity:1}}50%{{opacity:.35}}}}
</style></head><body>
<header>
<h1>Systole Physical-Design Flow Monitor</h1>
<div class="counts">{counts}</div>
<div class="upd">updates every 5 s &middot; {ts} &middot; {total} blocks under flow/</div>
</header>
<main><table>
<thead><tr><th>Block</th>{stagehead}
<th>Status</th><th class="numcol">Area&nbsp;(um<sup>2</sup>)</th>
<th class="numcol">Fmax&nbsp;typical</th><th class="numcol">Fmax&nbsp;slow</th>
<th class="numcol">Fmax&nbsp;any&nbsp;path</th><th class="numcol">Violations</th>
<th class="numcol">Worst&nbsp;Slack&nbsp;(ps)</th><th class="numcol">Target&nbsp;(ps)</th>
<th class="numcol">Build&nbsp;time</th></tr></thead>
<tbody>{body}</tbody></table></main></body></html>"""


def page():
    global STATE
    run = running_folders()
    blocks = discover()
    STATE = {f: block_state(f, dn, run) for f, dn in blocks}
    tree = build_tree(blocks)
    body = "".join(render_node(n, tree[n], 0) for n in sorted(tree))
    stagehead = "".join(f'<th class="stcol">{lbl}</th>' for _, _, lbl in STAGES)

    tally = {"ok": 0, "run": 0, "err": 0, "stop": 0, "idle": 0}
    for st in STATE.values():
        tally[st["cls"]] = tally.get(st["cls"], 0) + 1
    counts = (
        f'<span class="k-ok">&#9679; {tally["ok"]} finished</span>'
        f'<span class="k-run">&#9679; {tally["run"]} running</span>'
        f'<span class="k-err">&#9679; {tally["err"]} error</span>'
        f'<span class="k-stop">&#9679; {tally["stop"]} stopped</span>'
        f'<span class="k-idle">&#9679; {tally["idle"]} not started</span>'
    )
    return PAGE.format(counts=counts, ts=time.strftime("%H:%M:%S"),
                       total=len(blocks), stagehead=stagehead, body=body)


class H(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path not in ("/", "/index.html"):
            self.send_response(404)
            self.end_headers()
            return
        out = page().encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(out)))
        self.end_headers()
        self.wfile.write(out)

    def log_message(self, *a):
        pass


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8009
    print(f"Systole flow monitor on http://localhost:{port}  (Ctrl-C to stop)")
    HTTPServer(("127.0.0.1", port), H).serve_forever()
