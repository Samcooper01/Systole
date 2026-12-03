#!/usr/bin/env python3
"""Generate GRAYBOX wrapper modules so the UNMASKED single-port FakeRAM macros can
stand in for the design's MASKED (and sometimes two-port) memories, for RTL2GDS PPA.

Why this exists: the Chisel-generated memories drive a per-byte write mask (RW0_wmask
/ W0_mask) and some are 1R1W (separate read and write ports). FakeRAM2.0 emits only
UNMASKED SINGLE-PORT macros, and with FakeRAM-native pin names (addr_in/wd_in/rd_out/
ce_in/we_in/clk). So the RTL cannot bind to them directly (synthesis errors on the
missing RW0_wmask port). A mask-aware compiler (OpenRAM) is the real fix; until then
each wrapper lets the whole block synthesize/place/route for area/timing/power.

What a wrapper does, per memory <name>:
  1. presents the EXACT behavioral interface (RW0_*/R0_*/W0_*, mask included), parsed
     from the *.mems.v so widths and names match the instantiating RTL byte-for-byte;
  2. instantiates the renamed physical macro <name>_phys, mapping port ROLES:
       1RW  : addr_in=RW0_addr, wd_in=RW0_wdata, rd_out=RW0_rdata, clk=RW0_clk,
              ce_in=RW0_en, we_in=(RW0_en & RW0_wmode);
       1R1W : addr_in=(W0_en?W0_addr:R0_addr), wd_in=W0_data, rd_out=R0_data,
              clk=W0_clk, ce_in=(R0_en|W0_en), we_in=W0_en;
  3. TIES OFF the write mask (full-word write). The mask is NOT functionally modeled.

FIDELITY CAVEATS (stamped into every wrapper header):
  - the mask is ignored: a hardened netlist would corrupt untouched bytes on a partial
    write. This is fine for PPA sign-off (we do not run functional sim on the netlist).
  - 1R1W-onto-1RW (e.g. the accumulator mem_0_ext): read/write collapse onto one port
    (write priority) and the single-port macro UNDERSTATES a true dual-port's area.
    Replace with a real 1R1W masked macro (OpenRAM) for honest accumulator PPA.

It also renames the FakeRAM cell to <name>_phys IN PLACE in the macro's .lef (MACRO)
and .lib (cell), so the wrapper (module <name>) and the physical cell never collide.
Idempotent: re-running skips memories whose cell is already renamed.

BANKED wrappers (2026-09-24): a wide word can be split across several narrower FakeRAM
macros. FakeRAM puts every pin on the macro's LEFT edge at track pitch, so a 2048-bit
word (the accumulator's mem_0_ext: 4110 pins on a 266 um edge, one pin per M4 track)
cannot escape: global routing never converged at any utilization from 15 down to 8
percent. Eight 256-bit banks put 526 pins on each 167 um edge instead (6.6 tracks per
pin). The wrapper instantiates <bank>_phys once per slice of the data word; the address
and control fan out to every bank. Exact: same words, same timing model per bank.

Usage:  gen_sram_wrappers.py <mems.v> <srams_dir> <Name1> [Name2 ...]
        gen_sram_wrappers.py <mems.v> <srams_dir> --bank <Name>=<BankMacro>:<bank_bits>
Writes: <srams_dir>/_wrappers/<Name>.v  (one wrapper each; banked: <Name>_banked.v);
        prints the file list.
"""
import os
import re
import sys


def parse_iface(mems_path, name):
    """Return ordered [(dir, msb, lsb, port)] for `module <name>( ... );`."""
    with open(mems_path) as fh:
        txt = fh.read()
    m = re.search(r"^module %s\(" % re.escape(name), txt, re.M)
    if not m:
        return None
    # port list runs from the "(" to the first ");"
    tail = txt[m.end():]
    end = tail.find(");")
    body = tail[:end]
    ports = []
    for line in body.splitlines():
        line = line.strip().rstrip(",")
        pm = re.match(r"(input|output)\s*(?:\[(\d+):(\d+)\])?\s*([A-Za-z0-9_]+)$", line)
        if pm:
            d, msb, lsb, p = pm.groups()
            ports.append((d, int(msb) if msb else 0, int(lsb) if lsb else 0, p))
    return ports


def decl(ports):
    out = []
    for d, msb, lsb, p in ports:
        rng = "[%d:%d] " % (msb, lsb) if (msb, lsb) != (0, 0) else ""
        out.append("  %-6s %s%s" % (d, rng, p))
    return ",\n".join(out)


def emit_wrapper(name, ports):
    names = {p for _, _, _, p in ports}
    hdr = [
        "// AUTO-GENERATED graybox wrapper (tools/gen_sram_wrappers.py). DO NOT hand-edit.",
        "// Presents the masked RTL memory interface but drives an UNMASKED single-port",
        "// FakeRAM macro (%s_phys) for PPA only. The write mask is TIED OFF (full-word" % name,
        "// write), so this is NOT functionally correct: harden for area/timing/power, do",
        "// not run functional sim on the netlist. Replace with a masked OpenRAM macro.",
    ]
    if "RW0_wmode" in names:            # 1RW
        conns = [
            (".clk",     "RW0_clk"),
            (".ce_in",   "RW0_en"),
            (".we_in",   "(RW0_en & RW0_wmode)"),
            (".addr_in", "RW0_addr"),
            (".wd_in",   "RW0_wdata"),
            (".rd_out",  "RW0_rdata"),
        ]
    elif "W0_en" in names and "R0_en" in names:   # 1R1W collapsed onto 1RW
        hdr.append("// NOTE: 1R1W memory mapped onto a SINGLE-PORT macro (write priority);")
        hdr.append("//       read+write collide and area understates a true dual-port cell.")
        conns = [
            (".clk",     "W0_clk"),
            (".ce_in",   "(R0_en | W0_en)"),
            (".we_in",   "W0_en"),
            (".addr_in", "(W0_en ? W0_addr : R0_addr)"),
            (".wd_in",   "W0_data"),
            (".rd_out",  "R0_data"),
        ]
    else:
        raise SystemExit("unhandled memory topology for %s: ports=%s" % (name, sorted(names)))
    body = ",\n".join("    %-9s (%s)" % (a, b) for a, b in conns)
    return "\n".join(hdr) + "\nmodule %s(\n%s\n);\n  %s_phys phys (\n%s\n  );\nendmodule\n" % (
        name, decl(ports), name, body)


def emit_banked_wrapper(name, ports, bank, bank_bits):
    """Wrapper for <name> built from data-slice banks of the <bank> macro."""
    names = {p for _, _, _, p in ports}
    width = max(msb + 1 for d, msb, lsb, p in ports if p in ("RW0_wdata", "W0_data"))
    if width % bank_bits:
        raise SystemExit("%s: word %d is not a multiple of the bank width %d" % (name, width, bank_bits))
    nb = width // bank_bits
    hdr = [
        "// AUTO-GENERATED graybox wrapper (tools/gen_sram_wrappers.py --bank). DO NOT hand-edit.",
        "// Presents the masked RTL memory interface but drives %d UNMASKED single-port" % nb,
        "// FakeRAM bank macros (%s_phys, %d bits each) for PPA only: FakeRAM puts every" % (bank, bank_bits),
        "// pin on the macro's left edge at track pitch, and a %d-bit word on one edge" % width,
        "// cannot escape global routing. The write mask is TIED OFF (full-word write), so",
        "// this is NOT functionally correct: harden for area/timing/power only.",
    ]
    if "RW0_wmode" in names:
        clk, ce, we, addr, wd, rd = "RW0_clk", "RW0_en", "(RW0_en & RW0_wmode)", "RW0_addr", "RW0_wdata", "RW0_rdata"
    elif "W0_en" in names and "R0_en" in names:
        hdr.append("// NOTE: 1R1W memory mapped onto SINGLE-PORT banks (write priority);")
        hdr.append("//       read+write collide and area understates a true dual-port cell.")
        clk, ce, we, addr, wd, rd = "W0_clk", "(R0_en | W0_en)", "W0_en", "(W0_en ? W0_addr : R0_addr)", "W0_data", "R0_data"
    else:
        raise SystemExit("unhandled memory topology for %s: ports=%s" % (name, sorted(names)))
    insts = []
    for i in range(nb):
        hi, lo = (i + 1) * bank_bits - 1, i * bank_bits
        insts.append("  %s_phys bank_%d (\n    .clk (%s), .ce_in (%s), .we_in (%s), .addr_in (%s),\n    .wd_in (%s[%d:%d]), .rd_out (%s[%d:%d])\n  );"
                     % (bank, i, clk, ce, we, addr, wd, hi, lo, rd, hi, lo))
    return "\n".join(hdr) + "\nmodule %s(\n%s\n);\n%s\nendmodule\n" % (name, decl(ports), "\n".join(insts))


def rename_cell(srams_dir, name):
    """Rename the FakeRAM MACRO/cell to <name>_phys in the .lef and .lib. Idempotent."""
    lef = os.path.join(srams_dir, name, name + ".lef")
    lib = os.path.join(srams_dir, name, name + ".lib")
    phys = name + "_phys"
    if os.path.isfile(lef):
        s = open(lef).read()
        if re.search(r"\bMACRO %s\b" % re.escape(phys), s):
            pass  # already renamed
        else:
            s = re.sub(r"(MACRO )%s\b" % re.escape(name), r"\1" + phys, s)
            s = re.sub(r"(END )%s\s*$" % re.escape(name), r"\1" + phys, s, flags=re.M)
            open(lef, "w").write(s)
    if os.path.isfile(lib):
        s = open(lib).read()
        if re.search(r"cell\s*\(\s*%s\s*\)" % re.escape(phys), s):
            pass
        else:
            s = re.sub(r"(cell\s*\(\s*)%s(\s*\))" % re.escape(name), r"\1" + phys + r"\2", s)
            open(lib, "w").write(s)


def main():
    if len(sys.argv) < 4:
        sys.exit(__doc__)
    mems, srams_dir = sys.argv[1], sys.argv[2]
    outdir = os.path.join(srams_dir, "_wrappers")
    os.makedirs(outdir, exist_ok=True)
    made = []
    args = sys.argv[3:]
    if args and args[0] == "--bank":
        for spec in args[1:]:
            name, rest = spec.split("=")
            bank, bits = rest.split(":")
            ports = parse_iface(mems, name)
            if not ports:
                sys.exit("%s not found in %s" % (name, mems))
            rename_cell(srams_dir, bank)
            path = os.path.join(outdir, name + "_banked.v")
            open(path, "w").write(emit_banked_wrapper(name, ports, bank, int(bits)))
            print("OK  %-32s banked over %s x %s bits -> %s (+ cell renamed to %s_phys)" % (name, bank, bits, path, bank))
            made.append(path)
        print("\n" + " ".join(made))
        return
    for name in args:
        ports = parse_iface(mems, name)
        if not ports:
            print("SKIP %s: not found in %s" % (name, mems))
            continue
        rename_cell(srams_dir, name)
        path = os.path.join(outdir, name + ".v")
        open(path, "w").write(emit_wrapper(name, ports))
        made.append(path)
        topo = "1RW" if any(p == "RW0_wmode" for _, _, _, p in ports) else "1R1W->1RW"
        print("OK  %-32s %-9s -> %s (+ cell renamed to %s_phys)" % (name, topo, path, name))
    print("\n" + " ".join(made))


if __name__ == "__main__":
    main()
