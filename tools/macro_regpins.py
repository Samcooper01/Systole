#!/usr/bin/env python3
"""List the accumulator macro's boundary ports that patch 0025 registers (2026-10-23).

A port counts when every internal pin it connects to belongs to a registered interface: the multipliers' responses
(vsm, vsm_1 io_resp_*), their request queues' enq side (vsm_in_q, vsm_in_q_1 io_enq_*), the scaler's output
(acc_scale_unit io_out_*) and the normalizer passthrough queue's enq side (norm_unit_passthru_q io_enq_*). A port
that also reaches anything else (Yosys merges a net that leaves the macro once into one port) is left out.
Usage: macro_regpins.py <AccumulatorSubsystem.v> <out.txt>
"""
import re, sys
sys.path.insert(0, __import__('os').path.dirname(__file__))
from rename_lib_pins import port_to_internal

REG = [r'^vsm(_1)?\.io_resp_', r'^vsm_in_q(_1)?\.io_enq_', r'^acc_scale_unit\.io_out_', r'^norm_unit_passthru_q\.io_enq_']

def main():
    ports, m = port_to_internal(sys.argv[1])
    out = sorted(p for p, keys in m.items() if keys and all(any(re.match(r, k) for r in REG) for k in keys))
    mixed = sorted(p for p, keys in m.items() if any(any(re.match(r, k) for r in REG) for k in keys) and p not in out)
    with open(sys.argv[2], 'w') as fo:
        fo.write('# ports registered by patch 0025 (tools/macro_regpins.py)\n'); fo.write('\n'.join(out) + '\n')
    print('REGPINS %d registered ports; %d ports touch a registered interface and something else: %s'
          % (len(out), len(mixed), ' '.join(mixed[:8])))

if __name__ == '__main__':
    main()
