#!/usr/bin/env python3
# Count global-route congestion entries (congestion.rpt, ORFS) in the box under/around the accumulator macro's
# bottom-right corner (floorplan v6/v7: x 850..1000, y 1050..1150), where wp27 and wp28 stalled. Prints
# "CORNER CONGESTION <corner entries> of <total entries>". wp28 v6d: 941 of 948 (its detailed route stalled at ~33K).
import os, re, sys
# no report = the global route finished without congestion
t = open(sys.argv[1]).read() if os.path.exists(sys.argv[1]) else ''
bb = re.findall(r'bbox = \(\s*([\d.]+),\s*([\d.]+)\s*\) - \(\s*([\d.]+),\s*([\d.]+)\s*\)', t)
n = sum(1 for x1, y1, x2, y2 in bb if 850 <= (float(x1)+float(x2))/2 < 1000 and 1050 <= (float(y1)+float(y2))/2 < 1150)
print(f"CORNER CONGESTION {n} of {len(bb)}")
