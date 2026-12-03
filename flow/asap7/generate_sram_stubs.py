#!/usr/bin/env python3
"""Generate Yosys blackbox stubs for the SRAM `_ext` macros.

Chipyard leaves the SRAM `_ext` modules external (for a memory compiler), so they
are not in the Verilog. Each is instantiated by a thin wrapper module of the same
name minus `_ext` (e.g. `mem` instantiates `mem_ext`) whose ports match the macro's
interface exactly. We copy each wrapper's port declarations into a `(* blackbox *)`
`<name>_ext` stub so synthesis elaborates with the SRAMs as black boxes."""
import re, sys

DESIGN = "/home/sam/eda/build/SystoleConfig.v"
OUT = "/home/sam/eda/build/sram_blackboxes.v"

# _ext macro -> its wrapper module (name minus _ext)
EXTS = [
    "cc_dir_ext", "cc_banks_0_ext", "data_arrays_0_ext", "tag_array_ext",
    "mem_ext", "mem_0_ext", "tag_array_0_ext", "data_arrays_0_0_ext", "mem_1_ext",
]

text = open(DESIGN).read()

def module_body(name):
    m = re.search(r"\bmodule\s+" + re.escape(name) + r"\s*\((.*?)endmodule", text, re.S)
    if not m:
        return None
    return m.group(0)

stubs = []
for ext in EXTS:
    wrapper = ext[:-4]  # strip '_ext'
    body = module_body(wrapper)
    if body is None:
        sys.exit(f"wrapper module '{wrapper}' not found for '{ext}'")
    # port name list from the module header
    header = re.search(r"\bmodule\s+" + re.escape(wrapper) + r"\s*\((.*?)\);", body, re.S).group(1)
    ports = ", ".join(p.strip() for p in header.split(",") if p.strip())
    # input/output declarations (lines up to the first submodule instantiation)
    decls = []
    for line in body.splitlines():
        s = line.strip()
        if re.match(r"^(input|output)\b", s):
            decls.append("  " + s if s.endswith(";") else "  " + s + ";")
    stub = f"(* blackbox *)\nmodule {ext} (\n  {ports}\n);\n" + "\n".join(decls) + "\nendmodule\n"
    stubs.append(stub)

open(OUT, "w").write("\n".join(stubs))
print(f"wrote {len(stubs)} SRAM blackbox stubs -> {OUT}")
