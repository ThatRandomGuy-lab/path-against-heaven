#!/usr/bin/env python3
"""M1b.3: take the painted dark background out of the talent, skill and form icons, so they sit on parchment
without a black square. No new art: the alpha is derived from how far a pixel is brighter than the background
(a glow on black), and the colour is un-mixed from it, so on a dark panel the icon looks as before.
Run it after talent_icons.py / skill_icons.py. Icons that already have alpha are skipped."""
import os, glob
from PIL import Image

ICONS = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "project", "art", "icons"))
MARGIN = 10      # brightness above the background that still counts as background (JPEG noise, gradients)
EDGE = 0.80      # from this distance to the corner of the square the alpha fades to nothing
n = 0
for path in sorted(glob.glob(os.path.join(ICONS, "*", "*.png"))):
    im = Image.open(path)
    if im.mode == "RGBA":
        continue
    im = im.convert("RGB")
    w, h = im.size
    px = im.load()
    border = [px[x, y] for x in range(w) for y in (0, 1, h - 2, h - 1)] + [px[x, y] for y in range(h) for x in (0, 1, w - 2, w - 1)]
    mid = [sorted(c[k] for c in border)[len(border) // 2] for k in range(3)]   # median edge colour
    # many backgrounds are a vertical gradient inside the vignette: each row is also measured just inside the edge
    rows = []
    for y in range(h):
        side = [px[x, yy] for yy in range(max(0, y - 2), min(h, y + 3)) for x in (9, 11, 13, 15, w - 16, w - 14, w - 12, w - 10)]
        rows.append([max(mid[k], min(mid[k] + 70, sorted(c[k] for c in side)[len(side) // 2])) for k in range(3)])
    out = Image.new("RGBA", (w, h))
    op = out.load()
    for y in range(h):
        for x in range(w):
            c = px[x, y]
            bg = rows[y]
            a = max(max(0.0, (c[k] - bg[k] - MARGIN) / (255.0 - bg[k] - MARGIN)) for k in range(3))
            # the square's edge: nothing may reach it, or the square shows again
            dx, dy = abs(x + 0.5 - w / 2) / (w / 2), abs(y + 0.5 - h / 2) / (h / 2)
            fade = min(1.0, max(0.0, (1.0 - max(dx, dy)) / (1.0 - EDGE)))
            if a <= 0.0 or fade <= 0.0:
                op[x, y] = (0, 0, 0, 0)
                continue
            col = [min(255, max(0, round((c[k] - (1.0 - a) * bg[k]) / a))) for k in range(3)]
            op[x, y] = (col[0], col[1], col[2], round(255 * min(1.0, a ** 0.85) * fade))
    out.save(path)
    n += 1
print("icons given alpha:", n)
