#!/usr/bin/env python3
"""List the accumulator macro's input ports that carry only data consumed under a valid (patch 0024).

flow/common/half_rate_region.sdc gives the half-rate region's paths into these ports two cycles (crossing
exception 2). A port qualifies only if EVERY internal pin it connects to is one of:
  acc_mems_0.io_write_bits_*        AccumulatorMem uses io.write.bits only under io.write.valid/fire (audited
                                    2026-10-22: the write pipeline, adder, bank write and write queue are all
                                    valid-qualified; the two unqualified uses only compute io.write.ready, which
                                    the shell reads on the on phase, and a read address issued with ren off)
  acc_mems_0.io_read_req_bits_*     enters a chisel3 Queue (acc_read_req_registered): stored only on enq.fire
  vsm_in_q*.io_enq_bits_*           chisel3 Queues, no flow-through: stored only on enq.fire
  norm_unit_passthru_q.io_enq_bits_*
On an off-phase cycle the region's valids into these interfaces are gated off (Util.hrGate), and where an execute
controller input shares the pins its select has priority, so a value the region launched is consumed only at the
end of an on-phase cycle. Valid, ready and any port that also reaches another pin keep one cycle.

Usage: hr_macro_pins.py AccumulatorSubsystem.v out.txt   (one port name per line)
"""
import re, sys
sys.path.insert(0, '/home/sam/Geetus2.0/Systole/tools')
from rename_lib_pins import port_to_internal

DATA = re.compile(r'^(acc_mems_0\.io_write_bits_|acc_mems_0\.io_read_req_bits_|vsm_in_q(_1)?\.io_enq_bits_|'
                  r'norm_unit_passthru_q\.io_enq_bits_)')
netlist, out = sys.argv[1], sys.argv[2]
text = open(netlist).read()
head = text[text.index('module AccumulatorSubsystem('):]
head = head[:head.index('endmodule')]
inputs = set()
for m in re.finditer(r'^\s*input\s+(?:\[[^\]]*\]\s*)?([\w$\\]+)\s*;', head, re.M):
    inputs.add(m.group(1))
_, p2i = port_to_internal(netlist)
picked = sorted(p for p, ks in p2i.items() if p in inputs and ks and all(DATA.match(k) for k in ks))
skipped_mixed = sorted(p for p, ks in p2i.items() if p in inputs and any(DATA.match(k) for k in ks) and not all(DATA.match(k) for k in ks))
open(out, 'w').write('\n'.join(picked) + '\n')
print(f'hr_macro_pins: {len(picked)} data-only input ports of {len(inputs)} inputs; '
      f'{len(skipped_mixed)} ports that also reach a non-data pin keep one cycle')
