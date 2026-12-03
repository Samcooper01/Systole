#!/usr/bin/env python3
"""One diagnose-fix-relaunch pass over every Systole SoC block. Meant to be called
repeatedly (e.g. from a Claude /loop) to harden everything overnight, applying the
recommended fix to each failure and retrying until it routes or we give up.

Fix ladder per failure signature (bounded by MAX_ATTEMPTS):
  * SystemVerilog syntax (OP_CAST)      -> convert the closure with sv2v, repoint files.f
  * too many IO pins (PPL-0024)         -> lower CORE_UTILIZATION (bigger die)
  * timing grind / stuck / interrupted  -> relax SYSTOLE_CLK_PS (x1.4) and rerun clean
  * SRAM port/name mismatch (_ext)      -> marked needs-manual (FakeRAM regen, not auto)

State (attempts, applied fixes, clock, util) persists in runs/07-overnight/state.json.
Prints a summary table each pass. Launches at most MAX_CONC blocks concurrently.
"""
import glob
import json
import os
import re
import shutil
import subprocess
import time

SYS = "/home/sam/Geetus2.0/Systole"
SOC = f"{SYS}/flow/soc"
SV2V = "/home/sam/eda/sv2v-Linux/sv2v"
STATE_DIR = f"{SYS}/runs/07-overnight"
STATE_FILE = f"{STATE_DIR}/state.json"

MAX_CONC = 8   # laptop can handle more parallelism
MAX_ATTEMPTS = 6
STUCK_SEC = 7200          # kill + relax a block running longer than this (2h safety net;
                          # was 75min but that false-killed slow-but-progressing blocks under load)
CLOCK_MULT = 1.4
UTIL_MIN = 18

STAGE_FINAL = {1: "1_synth.odb", 2: "2_floorplan.odb", 3: "3_place.odb",
               4: "4_cts.odb", 5: "5_route.odb", 6: "6_final.odb"}

# Blocks needing SRAM macros we do not yet have (name+dim mismatch) -> not auto-fixable.
SRAM_SKIP = {"DCache", "Frontend", "Scratchpad"}
# Assemblies whose sub-macro is not ready yet (the 4x4 Mesh-of-Tiles needs the Tile
# abstract; that is its own chain). Keyed by path relative to flow/soc.
SKIP_REL = {"gemmini/systolic/Mesh"}
# Dropped: not a viable standalone macro (none currently). PTW was here but is now
# hardened with an explicit pad-limited die (140um square) instead of dropped.
DROPPED = set()
# Hold-limited (not setup): the fully-pipelined meshes have hundreds of short-path HOLD
# violations. Clock relax does NOTHING for hold, so never relax these - just let them run
# their hold repair to completion. The loop should not clean/re-run them on retry.
NO_RELAX = {"gemmini/systolic/PipeMesh16", "gemmini/systolic/PipeMesh32"}


def relkey(folder):
    return os.path.relpath(folder, SOC)


def sh(cmd):
    return subprocess.run(cmd, shell=True, capture_output=True, text=True)


def load_state():
    try:
        return json.load(open(STATE_FILE))
    except (OSError, ValueError):
        return {}


def save_state(s):
    os.makedirs(STATE_DIR, exist_ok=True)
    json.dump(s, open(STATE_FILE, "w"), indent=2)


def discover():
    out = []
    for cfg in glob.glob(f"{SOC}/**/config.mk", recursive=True):
        folder = os.path.dirname(cfg)
        dn = None
        for line in open(cfg):
            m = re.search(r"DESIGN_NAME\s*=\s*(\S+)", line)
            if m:
                dn = m.group(1)
                break
        if dn:
            out.append((os.path.normpath(folder), dn))
    return out


def proc_map():
    """folder -> (pid, etime_seconds) for a block with a live make/openroad/yosys.
    The WORK_HOME=/DESIGN_CONFIG= vars live on the make process (not the openroad
    child), so match any process carrying them, plus the make wrappers themselves."""
    m = {}
    r = sh("pgrep -f 'WORK_HOME=|DESIGN_CONFIG='")
    for pid in r.stdout.split():
        try:
            cl = open(f"/proc/{pid}/cmdline", "rb").read().replace(b"\0", b" ").decode(errors="ignore")
        except OSError:
            continue
        mm = re.search(r"(?:WORK_HOME=|DESIGN_CONFIG=)(\S+)", cl)
        if not mm:
            continue
        p = mm.group(1)
        if p.endswith("config.mk"):
            p = os.path.dirname(p)
        p = os.path.normpath(p)
        et = sh(f"ps -o etimes= -p {pid}").stdout.strip()
        et = int(et) if et.isdigit() else 0
        # keep the longest-running pid seen for this folder
        if p not in m or et > m[p][1]:
            m[p] = (pid, et)
    return m


def furthest(folder, dn):
    base = f"{folder}/results/asap7/{dn}/base"
    odbs = {os.path.basename(f) for f in glob.glob(f"{base}/*.odb")}
    done = [n for n, f in STAGE_FINAL.items() if f in odbs]
    return max(done) if done else 0


def last_error(folder, dn):
    logdir = f"{folder}/logs/asap7/{dn}/base"
    logs = sorted(glob.glob(f"{logdir}/*.log")) + [f"{folder}/overnight.log"]
    for lg in reversed(logs):
        try:
            txt = open(lg, errors="ignore").read()
        except OSError:
            continue
        if "OP_CAST" in txt or "syntax error" in txt:
            return "sv2v"
        if "PPL-0024" in txt or "exceeds maximum number of available positions" in txt:
            return "pins"
        if "does not have a port" in txt or re.search(r"Module `?\\?\w+_ext'? .*not (part|found)", txt):
            return "sram"
    return "timing"   # default: assume it needs a looser clock / rerun


def get_cfg_val(folder, key, default):
    m = _grep(f"{folder}/config.mk", rf"{key}\s*=\s*(\S+)")
    return m if m is not None else default


def _grep(path, pat):
    try:
        for line in open(path, errors="ignore"):
            m = re.search(pat, line)
            if m:
                return m.group(1)
    except OSError:
        pass
    return None


def set_cfg_val(folder, key, value):
    """Set or append `export key = value` in config.mk."""
    cfg = f"{folder}/config.mk"
    lines = open(cfg).read().splitlines()
    pat = re.compile(rf"^(export\s+)?{key}\s*=")
    hit = False
    for i, ln in enumerate(lines):
        if pat.match(ln):
            lines[i] = f"export {key} = {value}"
            hit = True
    if not hit:
        lines.append(f"export {key} = {value}")
    open(cfg, "w").write("\n".join(lines) + "\n")


def clean(folder):
    for d in ("results", "reports", "logs", "objects"):
        shutil.rmtree(f"{folder}/{d}", ignore_errors=True)


def apply_sv2v(folder, dn):
    """Convert the block's closure to plain Verilog with sv2v and repoint files.f."""
    ff = f"{folder}/files.f"
    if not os.path.exists(ff):
        return False
    files = [l.strip() for l in open(ff) if l.strip()]
    out = f"{folder}/sv2v_{dn}.v"
    r = sh(f"{SV2V} -DSYNTHESIS {' '.join(files)} > {out} 2>{folder}/sv2v.err")
    if r.returncode != 0 or not os.path.exists(out) or os.path.getsize(out) < 100:
        return False
    shutil.copy(ff, f"{ff}.orig")
    open(ff, "w").write(out + "\n")
    return True


def launch(folder):
    clean_log = f"{folder}/overnight.log"
    subprocess.Popen(
        f"cd '{folder}' && make finish > overnight.log 2>&1",
        shell=True, start_new_session=True,
        stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )


def main():
    state = load_state()
    blocks = discover()
    procs = proc_map()

    # 1) kill stuck grinds -> flag for clock relax (kill the whole block process tree)
    for folder, dn in blocks:
        if folder in procs and procs[folder][1] > STUCK_SEC:
            sh(f"pkill -f 'WORK_HOME={re.escape(folder)}'")
            sh(f"kill {procs[folder][0]} 2>/dev/null")
            state.setdefault(relkey(folder), {})["stuck"] = True
            procs.pop(folder, None)

    running = set(procs)
    slots = MAX_CONC - len(running)
    log = []

    # 2) work the not-done, not-running blocks, fewest-attempts first
    todo = [(f, d) for f, d in blocks
            if furthest(f, d) != 6 and f not in running
            and relkey(f) not in SKIP_REL and relkey(f) not in DROPPED]
    todo.sort(key=lambda fd: state.get(relkey(fd[0]), {}).get("attempts", 0))

    for folder, dn in todo:
        key = relkey(folder)
        st = state.setdefault(key, {"attempts": 0, "fixes": []})
        if st.get("gaveup"):
            continue
        if dn in SRAM_SKIP:
            st["status"] = "needs-manual (SRAM macros)"
            continue
        if st["attempts"] >= MAX_ATTEMPTS:
            st["gaveup"] = True
            st["status"] = "gave up (max attempts)"
            continue
        if slots <= 0:
            continue

        started = furthest(folder, dn)
        diag = last_error(folder, dn) if (st["attempts"] > 0 or started > 0) else None
        did = None

        if diag == "sv2v" and "sv2v" not in st["fixes"]:
            if apply_sv2v(folder, dn):
                st["fixes"].append("sv2v"); clean(folder); did = "sv2v"
            else:
                st["gaveup"] = True; st["status"] = "sv2v conversion failed"; continue
        elif diag == "pins":
            util = int(get_cfg_val(folder, "CORE_UTILIZATION", "55") or "55")
            newu = max(UTIL_MIN, util - 15)
            if newu < util:
                set_cfg_val(folder, "CORE_UTILIZATION", newu)
                st["fixes"].append(f"util{newu}"); clean(folder); did = f"util->{newu}"
            else:
                st["gaveup"] = True; st["status"] = "pin-limited (util floor)"; continue
        elif diag == "sram":
            st["status"] = "needs-manual (SRAM macros)"; continue
        elif relkey(folder) in NO_RELAX:
            # hold-limited mesh: never relax the clock (useless for hold). Just resume
            # (no clean) so its long hold-repair keeps its progress.
            st.pop("stuck", None); did = "resume (hold-limited)"
        elif st.get("stuck") or st["attempts"] > 0:
            # genuine retry or killed-stuck grind -> loosen the clock and rerun clean
            clk = int(get_cfg_val(folder, "SYSTOLE_CLK_PS", "4000") or "4000")
            newc = int(clk * CLOCK_MULT)
            set_cfg_val(folder, "SYSTOLE_CLK_PS", newc)
            st["fixes"].append(f"clk{newc}"); st.pop("stuck", None); clean(folder); did = f"clk->{newc}ps"
        # else: first touch of an interrupted/fresh block -> just (re)launch (make resumes)

        launch(folder)
        st["attempts"] += 1
        st["status"] = f"launched (attempt {st['attempts']}" + (f", {did}" if did else "") + ")"
        slots -= 1
        log.append(f"  {dn:<22} {st['status']}")

    save_state(state)

    # 3) summary
    fin = sum(1 for f, d in blocks if furthest(f, d) == 6)
    print(f"[{time.strftime('%F %T')}] pass: {fin}/{len(blocks)} finished, "
          f"{len(running)} running, {slots} free slots")
    for line in log:
        print(line)
    print("  --- state ---")
    for folder, dn in sorted(blocks, key=lambda x: relkey(x[0])):
        fu = furthest(folder, dn)
        stg = {0: "-", 1: "synth", 2: "floorplan", 3: "place", 4: "cts", 5: "route", 6: "FINISHED"}[fu]
        run = " RUNNING" if folder in running else ""
        st = state.get(relkey(folder), {})
        if relkey(folder) in SKIP_REL:
            extra = " [skip: waits on sub-macro]"
        elif st.get("gaveup"):
            extra = f" [{st.get('status', 'gave up')}]"
        elif dn in SRAM_SKIP:
            extra = " [needs-manual SRAM]"
        elif st.get("fixes"):
            extra = f" fixes={','.join(st['fixes'])}"
        else:
            extra = ""
        print(f"    {relkey(folder):<40} {dn:<16} {stg:<10}{run}{extra}")


if __name__ == "__main__":
    main()
