#!/usr/bin/env python3
# 2026-10-28 1:30 PM: fake-macro pin iteration for the Scratchpad shell (Sam 2026-10-19: iterate the macro's pins on a
# fake, then regenerate the real macro once).
# wp33's detailed route fell to 3,315 violations by pass 8 and was slowing (10%, 10%, 7% per pass); about 3,650 of the
# 3,949 in pass 6 sat in a 25 um band under the accumulator macro's bottom edge. That edge carries 4,422 Metal 5 pins
# at a 0.096 um pitch (two tracks per pin, 0.024 um between pins) with 0.024 um obstruction slivers between every pair
# from y 0.144 to 0.244. The left and right edges (4,664 and 2,396 Metal 4 pins at 0.144 um, three tracks per pin)
# route with almost no violations.
# This rewrites the abstract: the bottom Metal 5 pins keep their order and their shape (0.072 x 0.244 um, the exported
# abstract's grown landing) but move to a 0.144 um pitch, and every Metal 5 obstruction within 0.34 um of the bottom
# edge is removed (taller ones are clipped to start at 0.34). Nothing else changes, so the timing libraries still
# match pin for pin.
# 2026-10-28 9:45 PM (wp35): wp34's route (bottom row centred, x 26..663) cut the bottom band ~70% but jammed the
# macro's bottom-right corner (1,654 violations in the 5 um column beside it, reader_resp_bits_data nets turning into
# the lowest right-edge pins at y 2). Two options: --bottom-end puts the last bottom pin at that x (wp33's row ended at
# 650.952), and --right-shift moves every right-edge Metal 4 signal pin up by that many um (a multiple of the 0.048 um
# Metal 4 track), with the Metal 4 obstructions within 0.34 um of the right edge cleared the same way.
# 2026-10-29 8:30 AM (wp35d): --bottom-width W redraws every bottom pin shape W um wide about its centre. wp35c's
# remaining ~1,060 bottom-edge violations sat inside the macro's bottom 0.3 um, between pins: a router wire on the track
# beside a 0.072 um pin merges with it into a 0.096 um shape (not in the Metal 5 width table, and wider than 0.025 so it
# needs 0.072 um spacing), and Metal 5's end-of-line keep-out applies to the whole line end (Metal 4's is CORNERONLY,
# which is why the side edges, also 0.072 um at 0.144 um, route clean). A minimum-width pin (0.024) is the rule for
# physical pins (2026-10-24); the centres do not move, so placements made on v9 stay valid.
# 2026-10-29 3 PM (v11): --side-width W does the same for the left- and right-edge Metal 4 pins (W um tall about their
# centres). wp35d's route (v10) cleared the corner and the bottom band; its last 44 violations at pass 16 were all on the
# left edge (x 208.0..208.2), Metal 4 Rect Only / shorts where router wires merged with the 0.072 um pins.
# Usage: spread_bottom_pins.py <in.lef> <out.lef> [--bottom-end X] [--right-shift DY] [--bottom-width W] [--side-width W]
import re, sys

args = sys.argv[1:]
SRC, DST = args[0], args[1]
opt = {args[i]: float(args[i + 1]) for i in range(2, len(args), 2)}
PITCH, TRACK, BAND = 0.144, 0.048, 0.34
txt = open(SRC).read()
size = float(re.search(r'SIZE ([\d.]+) BY', txt).group(1))
pin_re = re.compile(r'(  PIN (\S+)\n)(.*?)(  END \2\n)', re.S)

# bottom-edge Metal 5 pins, in edge order
bottom = []
right = set()
left = set()
for m in pin_re.finditer(txt):
    r = re.search(r'LAYER (M\d) ;\s*RECT ([\d.\s-]+);', m.group(3))
    if not r:
        continue
    x0, y0, x1, y1 = map(float, r.group(2).split())
    if r.group(1) == 'M5' and y0 < 1.0:
        bottom.append((x0, m.group(2)))
    if r.group(1) == 'M4' and x1 > size - 1.0 and ('--right-shift' in opt or '--side-width' in opt):
        right.add(m.group(2))
    if r.group(1) == 'M4' and x0 < 1.0 and '--side-width' in opt:
        left.add(m.group(2))
bottom.sort()
n = len(bottom)
span = (n - 1) * PITCH
want = opt['--bottom-end'] - span if '--bottom-end' in opt else (size - span) / 2.0
start = bottom[0][0] - round((bottom[0][0] - want) / TRACK) * TRACK  # stay on the Metal 5 track grid
newx = {name: start + i * PITCH for i, (_, name) in enumerate(bottom)}
dy = opt.get('--right-shift', 0.0)
assert abs(dy / TRACK - round(dy / TRACK)) < 1e-6, 'the right-edge shift must be a whole number of Metal 4 tracks'


def move_pin(m):
    # every pin has two shapes (the grown 0.072 um landing and the 0.024 um core inside it): shift them all by the
    # same distance (a first version moved only the landing, and macro placement failed with MPL-0005)
    name, body = m.group(2), m.group(3)
    if name in newx:
        x_first = float(re.search(r'LAYER M5 ;\s*RECT ([\d.\s-]+);', body).group(1).split()[0])
        ddx, ddy = newx[name] - x_first, 0.0
    elif name in right:
        ddx, ddy = 0.0, dy
    elif name in left:
        ddx, ddy = 0.0, 0.0
    else:
        return m.group(0)
    bw = opt.get('--bottom-width') if name in newx else None
    sw = opt.get('--side-width') if (name in right or name in left) else None
    def rect(r):
        x0, y0, x1, y1 = map(float, r.group(1).split())
        x0, y0, x1, y1 = x0 + ddx, y0 + ddy, x1 + ddx, y1 + ddy
        if bw:
            c = (x0 + x1) / 2.0
            x0, x1 = c - bw / 2.0, c + bw / 2.0
        if sw:
            c = (y0 + y1) / 2.0
            y0, y1 = c - sw / 2.0, c + sw / 2.0
        return 'RECT %.3f %.3f %.3f %.3f ;' % (x0, y0, x1, y1)
    body = re.sub(r'RECT ([\d.\s-]+);', rect, body)
    return m.group(1) + body + m.group(4)


out = pin_re.sub(move_pin, txt)

# obstructions next to the moved pin rows: Metal 5 along the bottom, and Metal 4 along the right edge when it moved
head, obs = out[:out.index('  OBS')], out[out.index('  OBS'):]
lines, layer, dropped, clipped = [], None, 0, 0
for line in obs.split('\n'):
    lm = re.match(r'\s*LAYER (\S+)', line)
    if lm:
        layer = lm.group(1)
    rm = re.match(r'(\s*)RECT ([\d.\s-]+);', line)
    if rm and layer == 'M5':
        x0, y0, x1, y1 = map(float, rm.group(2).split())
        if y0 < BAND:
            if y1 <= BAND:
                dropped += 1
                continue
            line = '%sRECT %.3f %.3f %.3f %.3f ;' % (rm.group(1), x0, BAND, x1, y1)
            clipped += 1
    if rm and layer == 'M4' and right and dy:
        x0, y0, x1, y1 = map(float, rm.group(2).split())
        if x1 > size - BAND:
            if x0 >= size - BAND:
                dropped += 1
                continue
            line = '%sRECT %.3f %.3f %.3f %.3f ;' % (rm.group(1), x0, y0, size - BAND, y1)
            clipped += 1
    lines.append(line)
open(DST, 'w').write(head + '\n'.join(lines))
print('SPREAD %d bottom Metal 5 pins: x %.3f..%.3f at %.3f um (was %.3f..%.3f); %d right-edge Metal 4 pins moved up %.3f um;'
      ' %d left-edge pins narrowed; obstructions dropped %d, clipped %d'
      % (n, start, start + span, PITCH, bottom[0][0], bottom[-1][0], len(right), dy, len(left), dropped, clipped))
