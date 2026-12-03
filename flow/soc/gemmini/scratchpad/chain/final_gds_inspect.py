# 2026-11-01: inspect the Scratchpad's final layout: top cell and size, the accumulator macro cell's own geometry, and
# which threshold-voltage cell families are present. Run: klayout -b -rd gds=<file> -r final_gds_inspect.py
import pya
ly = pya.Layout(); ly.read(gds)
tops = [c.name for c in ly.top_cells()]
print('TOP cells:', tops)
t = ly.top_cells()[0]; b = t.dbbox()
print('TOP %s size %.3f x %.3f um' % (t.name, b.width(), b.height()))
a = ly.cell('AccumulatorSubsystem')
if a is None: print('MACRO cell missing')
else:
    n = sum(a.shapes(li).size() for li in ly.layer_indexes())
    ab = a.dbbox(); print('MACRO AccumulatorSubsystem: %d own shapes, %d child cells, size %.3f x %.3f um' % (n, a.child_cells(), ab.width(), ab.height()))
    print('MACRO placed %d times in the top' % sum(1 for i in t.each_inst() if i.cell_index == a.cell_index()))
fam = {}
for c in ly.each_cell():
    for s in ('_ASAP7_75t_SL', '_ASAP7_75t_L', '_ASAP7_75t_R'):
        if c.name.endswith(s): fam[s] = fam.get(s, 0) + 1
print('CELL families (distinct cells):', fam)
