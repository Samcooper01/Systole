# 2026-11-29: pictures of a merged layout (KLayout draws the metal layers; Pillow draws block outlines and names).
# klayout -zz -rd layout_file=... -rd views=<json file> -r render.py
# views json: [{"out": png, "box": [x0,y0,x1,y1] um or null (whole top), "width": px,
#               "frames": [[cell name, depth limit, color, line px, label 0/1], ...]}]
import pya, json, os
from PIL import Image, ImageDraw, ImageFont

METALS = [  # (layer, name, color)  same palette as the OpenROAD pictures; Metal 2 gray, Metal 5 gold, nothing red
    (19, "M1", "#3a3aff"), (20, "M2", "#505050"), (30, "M3", "#09dd00"), (40, "M4", "#bef451"),
    (50, "M5", "#e0b030"), (60, "M6", "#20d8fd"), (70, "M7", "#fd6ca0"), (80, "M8", "#753fc2"),
    (90, "M9", "#809b31")]

ly = pya.Layout(); ly.read(layout_file)
top = ly.top_cells()[0]
print("RENDER loaded", layout_file, "top", top.name, flush=True)

lv = pya.LayoutView()
cvi = lv.load_layout(layout_file, True)
lv.select_cell(lv.cellview(cvi).layout().cell(top.name).cell_index(), cvi)
lv.clear_layers()
for ln, nm, col in METALS:
    p = pya.LayerPropertiesNode()
    p.source = f"{ln}/0@1"; p.name = nm
    c = int(col[1:], 16); p.fill_color = c; p.frame_color = c; p.dither_pattern = 1 if ln not in (19, 20) else 0
    lv.insert_layer(lv.end_layers(), p)
for k, v in [("background-color", "#000000"), ("text-visible", "false"), ("cell-box-visible", "false"),
             ("grid-visible", "false"), ("no-stipple", "true")]:
    lv.set_config(k, v)
lv.max_hier_levels = 40

def frames_of(cellname, depth):
    """bounding boxes (um) of every instance of cellname at most depth levels below the top"""
    out = []
    want = ly.cell(cellname)
    if want is None: return out
    it = pya.RecursiveInstanceIterator(ly, top); it.max_depth = depth
    it.targets = [want.cell_index()]
    while not it.at_end():
        out.append((it.dtrans() * it.inst_dtrans()) * want.dbbox()); it.next()
    return out

font_path = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
def set_hidden(hide):
    it = lv.begin_layers()
    while not it.at_end():
        node = it.current().dup(); node.visible = node.name not in hide
        lv.set_layer_properties(it, node); it.next()

for v in json.load(open(views)):
    set_hidden(v.get("hide", []))
    if v.get("box_cell"):   # zoom to one instance of a sub-block: the box_index-th from the bottom left, plus a margin
        bs = sorted(frames_of(v["box_cell"], 10), key=lambda b: (round(b.bottom), round(b.left)))
        b0 = bs[v.get("box_index", 0)]; m = v.get("margin", 0.03) * b0.width()
        box = pya.DBox(b0.left - m, b0.bottom - m, b0.right + m, b0.top + m)
    else:
        box = pya.DBox(*v["box"]) if v.get("box") else top.dbbox()
    W = int(v["width"]); H = int(round(W * box.height() / box.width()))
    lv.save_image_with_options(v["out"], W, H, 0, 1, 0, box, False)
    img = Image.open(v["out"]).convert("RGB"); d = ImageDraw.Draw(img)
    sx = W / box.width(); sy = H / box.height()
    px = lambda x: (x - box.left) * sx; py = lambda y: (box.top - y) * sy
    n_drawn = 0
    for cell, depth, color, lw, label in v.get("frames", []):
        for b in frames_of(cell, depth):
            if b.right < box.left or b.left > box.right or b.top < box.bottom or b.bottom > box.top: continue
            d.rectangle([px(b.left), py(b.top), px(b.right), py(b.bottom)], outline=color, width=lw); n_drawn += 1
            if label:
                w_px = (b.right - b.left) * sx
                size = max(14, min(int(w_px / max(6, len(cell)) * 1.5), int(v.get("max_font", 72))))
                f = ImageFont.truetype(font_path, size)
                cx = (max(px(b.left), 0) + min(px(b.right), W)) / 2; cy = (max(py(b.top), 0) + min(py(b.bottom), H)) / 2
                d.text((cx, cy), cell, fill=color, font=f, anchor="mm", stroke_width=max(2, size // 12), stroke_fill="black")
    img.save(v["out"]); print("RENDER wrote", v["out"], W, "x", H, "frames", n_drawn, flush=True)
