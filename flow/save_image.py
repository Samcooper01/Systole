import pya, os
gds = os.environ["GDS"]; png = os.environ["PNG"]
mw = pya.Application.instance().main_window()
mw.load_layout(gds, 0)
lv = mw.current_view()
lv.max_hier()
lv.save_image(png, 2000, 2000)
print("saved", png)
