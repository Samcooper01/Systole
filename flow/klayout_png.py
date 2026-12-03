import pya, os
mw = pya.Application.instance().main_window()
lv = mw.current_view()
lv.max_hier()
lv.save_image(os.environ["PNG"], 2200, 2200)
print("saved", os.environ["PNG"])
pya.Application.instance().exit(0)
