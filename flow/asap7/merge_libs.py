#!/usr/bin/env python3
"""Merge the split ASAP7 NLDM Liberty files (one per cell-function x threshold-voltage)
into a single .lib, because Yosys abc/dfflibmap take one Liberty file. Keeps the first
file's header (units, lu_table_templates) and appends every cell block from all files."""
import glob, sys, os

SRC = "/home/sam/eda/asap7-libs/nldm-tt"
# Optional args: [1] filename filter substring (e.g. "_RVT_" for one threshold
# voltage), [2] output path. Default: all cells -> the full merged library.
FILTER = sys.argv[1] if len(sys.argv) > 1 else ""
OUT = sys.argv[2] if len(sys.argv) > 2 else "/home/sam/eda/asap7-libs/asap7sc7p5t_TT_merged.lib"

def find_lib_body_bounds(text):
    """Return (open_brace_index, matching_close_brace_index) of the top library{} block."""
    i = text.index("library")
    b = text.index("{", i)
    depth = 0
    for j in range(b, len(text)):
        if text[j] == "{":
            depth += 1
        elif text[j] == "}":
            depth -= 1
            if depth == 0:
                return b, j
    raise ValueError("unbalanced library block")

def extract_cells(body):
    """Extract top-level `cell (...) { ... }` blocks from a library body."""
    cells = []
    i = 0
    while True:
        k = body.find("cell", i)
        if k == -1:
            break
        # ensure it's a token 'cell' followed by optional space and '('
        after = body[k+4:k+6]
        if not after.strip().startswith("("):
            i = k + 4
            continue
        b = body.index("{", k)
        depth = 0
        j = b
        while j < len(body):
            if body[j] == "{":
                depth += 1
            elif body[j] == "}":
                depth -= 1
                if depth == 0:
                    break
            j += 1
        cells.append(body[k:j+1])
        i = j + 1
    return cells

libs = sorted(glob.glob(os.path.join(SRC, "*.lib")))
if FILTER:
    libs = [l for l in libs if FILTER in os.path.basename(l)]
if not libs:
    sys.exit("no libs found in " + SRC + " matching " + repr(FILTER))

# First lib: keep its full header + cells, up to (not including) the library close brace.
first = open(libs[0]).read()
ob, cb = find_lib_body_bounds(first)
merged = [first[:cb].rstrip()]   # 'library (..) { <header> <cells...>' without closing brace
total_cells = len(extract_cells(first[ob+1:cb]))

# Remaining libs: append only their cell blocks.
for lib in libs[1:]:
    t = open(lib).read()
    o, c = find_lib_body_bounds(t)
    cells = extract_cells(t[o+1:c])
    total_cells += len(cells)
    merged.append("\n/* cells from " + os.path.basename(lib) + " */\n")
    merged.append("\n".join(cells))

merged.append("\n}\n")
open(OUT, "w").write("\n".join(merged))
print(f"merged {len(libs)} libs, {total_cells} cells -> {OUT}")
