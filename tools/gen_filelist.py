#!/usr/bin/env python3
"""Compute the exact Verilog file closure for a top module in rtl/gen-collateral.

Given a top module name, walk the instantiation graph and emit the list of .sv
files needed to synthesize just that block (its dependency closure). Also reports
direct child-instance counts, so the hierarchy can be sanity-checked.

Usage:
    gen_filelist.py <top_module> [--counts]

Files are printed one per absolute path per line (ready for VERILOG_FILES).
"""
import os
import re
import sys

# Search the whole rtl/ tree so a module's on-disk location no longer matters
# (files may live under rtl/soc/<subsystem>/ after reorganization). Override with
# RTL_DIR to point at an alternate elaboration (e.g. a fully-pipelined mesh's
# gen-collateral) without moving files into the repo tree.
GEN = os.environ.get("RTL_DIR", "/home/sam/Geetus2.0/Systole/rtl")

MODULE_DECL = re.compile(r"\bmodule\s+(\\?[A-Za-z_]\w*)")

# Block and line comments. Stripped before any module/instance scan so that a
# comment like `// external module plusarg_reader` (FIRRTL emits these in
# extern_modules.sv) is not misread as a real `module` declaration.
COMMENTS = re.compile(r"/\*.*?\*/|//[^\n]*", re.DOTALL)


def strip_comments(text):
    return COMMENTS.sub("", text)


def parse_modules(gen_dir):
    """Return {module_name: {'file': path, 'body': text}} for every .sv module,
    searching gen_dir recursively."""
    mods = {}
    sv_files = []
    for root, _dirs, files in os.walk(gen_dir):
        # never resolve a module to a patch's `original/` copy (rtl/patches/*/original holds the
        # pre-patch versions of files that also live in soc/; 2026-09-23 this picked patch 0004's
        # old AddrGen.sv over the tree's and produced a closure that did not elaborate)
        _dirs[:] = [d for d in _dirs if d != "patches"]
        for fn in files:
            # include .sv AND per-module .v (e.g. plusarg_reader, EICG_wrapper), but
            # skip the sv2v flat netlist, which redefines every module (duplicates).
            if fn.endswith((".sv", ".v")) and fn != "SystoleFP8SaturnHier.v":
                sv_files.append(os.path.join(root, fn))
    for path in sv_files:
        with open(path, errors="ignore") as fh:
            text = strip_comments(fh.read())
        pos = 0
        while True:
            m = MODULE_DECL.search(text, pos)
            if not m:
                break
            name = m.group(1).lstrip("\\")
            end = text.find("endmodule", m.end())
            body = text[m.end(): end if end != -1 else len(text)]
            # A module can be declared twice: a blackbox stub (e.g. in
            # extern_modules.sv) and the real implementation (e.g. plusarg_reader.v).
            # Keep the one with the larger body so the real implementation wins.
            if name not in mods or len(body) > len(mods[name]["body"]):
                mods[name] = {"file": path, "body": body}
            pos = end + len("endmodule") if end != -1 else len(text)
    return mods


# One instantiation: `ModuleName [#(...)] instName (` -> capture ModuleName.
INST = re.compile(
    r"\b([A-Za-z_]\w*)\s*(?:#\s*\([^;{}]*?\)\s*)?\\?[A-Za-z_]\w*\s*\(")


def children(body, known):
    """Module names instantiated in `body` (single pass, filtered to known modules)."""
    found = {}
    for m in INST.finditer(body):
        name = m.group(1)
        if name in known:
            found[name] = found.get(name, 0) + 1
    return found


def closure(top, mods):
    known = set(mods)
    seen, order, stack = set(), [], [top]
    while stack:
        cur = stack.pop()
        if cur in seen or cur not in mods:
            continue
        seen.add(cur)
        order.append(cur)
        for child in children(mods[cur]["body"], known):
            if child != cur and child not in seen:
                stack.append(child)
    return order


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    top = sys.argv[1]
    want_counts = "--counts" in sys.argv
    mods = parse_modules(GEN)
    if top not in mods:
        sys.exit(f"error: module {top!r} not found in {GEN}")
    order = closure(top, mods)
    files = sorted({mods[m]["file"] for m in order})
    if want_counts:
        kids = children(mods[top]["body"], set(mods))
        sys.stderr.write(f"# top {top}: {len(order)} modules, {len(files)} files\n")
        for k, n in sorted(kids.items(), key=lambda x: -x[1]):
            sys.stderr.write(f"#   instantiates {k} x{n}\n")
    for f in files:
        print(f)


if __name__ == "__main__":
    main()
