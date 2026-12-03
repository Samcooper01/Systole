#!/usr/bin/env python3
"""Generate an auto-refreshing HTML monitor of the per-block synthesis: which
blocks are running, which have closed, their cell counts and areas, and the
full stat report per block. Usage: gen_monitor.py <OUTDIR>"""
import json, os, sys, glob, html, time

OUT = sys.argv[1]
STATUS_DIR = os.path.join(OUT, "status")
HTML = os.path.join(OUT, "monitor.html")

# Fixed block order (roughly fast -> slow) so the table is stable as they close.
ORDER = ["Rocket", "FPU", "Gemmini", "RocketTile"]

def load():
    out = {}
    for f in glob.glob(os.path.join(STATUS_DIR, "*.json")):
        try:
            d = json.load(open(f))
            out[d["block"]] = d
        except Exception:
            pass
    return out

def badge(status):
    color = {"running": "#b58900", "done": "#2aa198", "failed": "#dc322f"}.get(status, "#657b83")
    label = {"running": "RUNNING", "done": "CLOSED", "failed": "FAILED"}.get(status, "QUEUED")
    return f'<span style="background:{color};color:#fff;padding:2px 8px;border-radius:4px;font-size:12px">{label}</span>'

def report_html(block):
    rpt = os.path.join(OUT, f"{block}.rpt")
    if not os.path.exists(rpt):
        return "<em>no report yet</em>"
    txt = open(rpt).read()
    # keep the compact stat block (the last ~40 lines usually holds the summary + area)
    lines = [l for l in txt.splitlines() if l.strip()]
    tail = "\n".join(lines[-45:])
    return f"<pre style='background:#073642;color:#93a1a1;padding:10px;overflow:auto;max-height:340px;font-size:12px'>{html.escape(tail)}</pre>"

st = load()
now = int(time.time())
rows = []
for b in ORDER:
    d = st.get(b, {"block": b, "status": "queued"})
    stt = d.get("status", "queued")
    if stt == "running" and "start" in d:
        el = now - d["start"]
    else:
        el = d.get("elapsed", "")
    el_s = f"{el}s" if el != "" else ""
    rows.append(f"""<tr>
      <td style='font-weight:600'>{b}</td>
      <td>{badge(stt)}</td>
      <td style='text-align:right'>{el_s}</td>
      <td style='text-align:right'>{d.get('cells','')}</td>
      <td style='text-align:right'>{d.get('area_um2','')}</td>
    </tr>""")

details = "".join(
    f"<details style='margin:8px 0'><summary style='cursor:pointer;font-weight:600'>{b} report</summary>{report_html(b)}</details>"
    for b in ORDER
)

doc = f"""<!doctype html><html><head><meta charset="utf-8">
<meta http-equiv="refresh" content="5">
<title>Systole synthesis monitor</title>
<style>
 body{{font-family:-apple-system,Segoe UI,Roboto,sans-serif;max-width:900px;margin:24px auto;padding:0 16px;background:#fdf6e3;color:#073642}}
 h1{{font-size:20px;margin:0 0 4px}} .sub{{color:#657b83;font-size:13px;margin-bottom:16px}}
 table{{border-collapse:collapse;width:100%;margin-bottom:20px}}
 th,td{{padding:8px 10px;border-bottom:1px solid #eee8d5;text-align:left}}
 th{{font-size:12px;text-transform:uppercase;color:#657b83}}
</style></head><body>
<h1>Systole synthesis monitor</h1>
<div class="sub">Per-block Yosys to ASAP7 (RVT), area-oriented. Auto-refreshes every 5 seconds. Last update: {time.strftime('%H:%M:%S')}</div>
<table>
 <tr><th>Block</th><th>Status</th><th>Elapsed</th><th>Cells</th><th>Area (square micrometers)</th></tr>
 {''.join(rows)}
</table>
<h2 style="font-size:15px">Reports</h2>
{details}
</body></html>"""

open(HTML, "w").write(doc)
print(f"wrote {HTML}")
