# 2026-11-17: "one clock tree delay" copies of the hardened macros' typical timing libraries, for exact clock planning.
#
# Why: each macro library states its pins' setup, hold and clock-to-output relative to the macro's CLOCK PIN (the real
# internal clock delay to each internal register is already inside those numbers), plus two extra entries on the clock
# pin: the smallest and largest internal clock delay (min_clock_tree_path / max_clock_tree_path). With ideal clocks the
# timing engine subtracts the SMALLEST from early (min) clock paths and the LARGEST from late (max) clock paths
# (sta/search/PathEnd.cc requiredTimeNoCrpr, Search.cc clock-to-output). That is as if the clock pin had two arrival
# times at once: every setup-and-hold pair on a macro pin gains (largest - smallest) of slack that does not exist.
# For the Scratchpad that is 678 ps, for the Mesh 469 ps: the plan built on it is not buildable.
# With one value for both entries the engine subtracts the same number everywhere, which is exact: the macro's node in
# the plan is then "clock pin arrival + that value". The value used is the midpoint (any single value is exact).
# Usage: python3 -s onetree_libs.py <macros.mk> <out_dir>   -> writes copies, prints "master path mid spread"
import re, sys, os
mk, out = sys.argv[1], sys.argv[2]; os.makedirs(out, exist_ok=True)
grp = re.compile(r'(timing_type\s*:\s*(min|max)_clock_tree_path;\s*cell_rise\(scalar\)\s*\{\s*values\(")([-\d.]+)("\);\s*\}\s*cell_fall\(scalar\)\s*\{\s*values\(")([-\d.]+)("\);)')
for line in open(mk):
    if not line.startswith('MACRO_TT'): continue
    path = line.split()[2]; t = open(path).read()
    cell = re.search(r'cell\s*\(\s*"?([^")]+)', t).group(1)
    g = {m.group(2): (float(m.group(3)), float(m.group(5))) for m in grp.finditer(t)}
    n = len(grp.findall(t))
    if n == 0: print(f"{cell}\t{path}\tno-entries"); continue
    if n != 2 or set(g) != {'min', 'max'}: sys.exit(f"{cell}: expected one min and one max clock tree entry, found {n}")
    mr, mf = (g['min'][0] + g['max'][0]) / 2, (g['min'][1] + g['max'][1]) / 2
    t2 = grp.sub(lambda m: f"{m.group(1)}{mr:.5f}{m.group(4)}{mf:.5f}{m.group(6)}", t)
    assert len(t2.splitlines()) == len(t.splitlines())
    dst = os.path.join(out, os.path.basename(path)); open(dst, 'w').write(t2)
    # (2026-11-17) the minimum-analysis sibling (<name>_min.lib, flow/common/write_min_model.sh) gets the same single value
    pmin = path[:-4] + '_min.lib'
    if os.path.exists(pmin):
        tm = open(pmin).read(); assert len(grp.findall(tm)) == 2, pmin
        open(os.path.join(out, os.path.basename(pmin)), 'w').write(grp.sub(lambda m: f"{m.group(1)}{mr:.5f}{m.group(4)}{mf:.5f}{m.group(6)}", tm))
    print(f"{cell}\t{dst}\tmid_rise {mr:.1f}\tspread_rise {g['max'][0] - g['min'][0]:.1f}")
