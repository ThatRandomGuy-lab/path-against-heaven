#!/usr/bin/env python3
"""Preview a sliced rig the way Godot draws it (tree order + show_behind_parent), plus an exploded sheet.
  python3 tools/rig_preview.py m_v2  ->  art/rig_previews/<name>_tree.jpg, <name>_parts.jpg"""
import json, os, sys
from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
name = sys.argv[1]
d = os.path.join(ROOT, "project", "art", "rigs", name)
rig = json.load(open(os.path.join(d, "rig.json")))
P = rig["parts"]
imgs = {n: Image.open(os.path.join(d, n + ".png")).convert("RGBA") for n in P}
kids = {n: sorted([c for c in P if P[c]["parent"] == n], key=lambda c: P[c]["z"]) for n in P}
root = [n for n in P if P[n]["parent"] is None][0]
W = max(P[n]["origin"][0] + P[n]["size"][0] for n in P) + 40
H = max(P[n]["origin"][1] + P[n]["size"][1] for n in P) + 40
canvas = Image.new("RGBA", (W, H), (222, 214, 192, 255))
order = []
def walk(n):
    for c in kids[n]:
        if P[c]["z"] < P[n]["z"]:
            walk(c)
    order.append(n)
    for c in kids[n]:
        if P[c]["z"] >= P[n]["z"]:
            walk(c)
walk(root)
for n in order:
    canvas.alpha_composite(imgs[n], tuple(P[n]["origin"]))
canvas.convert("RGB").save(os.path.join(ROOT, "art", "rig_previews", name + "_tree.jpg"), quality=88)
# exploded sheet
cols = 6
cell = 300
rows = (len(P) + cols - 1) // cols
sheet = Image.new("RGB", (cols * cell, rows * (cell + 18)), (60, 60, 66))
dr = ImageDraw.Draw(sheet)
for i, n in enumerate(order):
    im = imgs[n].copy()
    im.thumbnail((cell - 10, cell - 10))
    x, y = (i % cols) * cell, (i // cols) * (cell + 18)
    bg = Image.new("RGBA", (cell - 4, cell - 4), (222, 214, 192, 255))
    bg.alpha_composite(im, ((cell - 4 - im.width) // 2, (cell - 4 - im.height) // 2))
    sheet.paste(bg.convert("RGB"), (x + 2, y + 18))
    dr.text((x + 4, y + 3), "%d. %s" % (i, n), fill=(255, 255, 255))
sheet.save(os.path.join(ROOT, "art", "rig_previews", name + "_parts.jpg"), quality=88)
print("draw order:", order)
