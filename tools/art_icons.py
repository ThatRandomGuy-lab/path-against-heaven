#!/usr/bin/env python3
"""DESIGN/44 T4: icons of the new arts, cut from batch18a and put on the dark round ground of the other skill icons."""
import os, numpy as np
from PIL import Image, ImageDraw, ImageFilter
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..")); R = ROOT + "/art/raw/batch18a_art_icons/SK2-%s_%d.jpg"; OUT = ROOT + "/project/art/icons/skills/"
PICK = {"flame_qi": 1, "flowing_qi": 1, "sharp_qi": 1, "green_qi": 1, "heavy_qi": 1, "returning_crane": 0, "still_mountain": 1, "crane_step": 1}
vig = Image.new("L", (128, 128), 0); ImageDraw.Draw(vig).ellipse((-30, -30, 158, 158), fill=255); vig = vig.filter(ImageFilter.GaussianBlur(14)); dark = Image.new("RGB", (128, 128), (8, 8, 10))
def close(im):   # the drawing fills the icon
    a = np.asarray(im.convert("RGB")).astype(int); bg = np.median(a[:30, :30].reshape(-1, 3), 0); m = np.abs(a - bg).max(2) > 70; ys, xs = np.where(m); cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
    s = max(xs.max() - xs.min(), ys.max() - ys.min()) * .62; return im.convert("RGB").crop((int(cx - s), int(cy - s), int(cx + s), int(cy + s))).resize((128, 128), Image.LANCZOS)
def put(n, im): Image.composite(im, dark, vig).save(OUT + n + ".png")
for n, v in PICK.items(): put(n, close(Image.open(R % (n, v))))
rock = close(Image.open(R % ("heavy_qi", 0))).resize((84, 84), Image.LANCZOS); g = Image.new("RGB", (128, 128), (8, 8, 10)); d = ImageDraw.Draw(g)
for k, c in ((0, (255, 206, 110)), (9, (206, 140, 60)), (18, (120, 76, 34))): d.ellipse((8 + k, 84 + k // 2, 120 - k, 122 - k // 2), outline=c, width=4)
g = g.filter(ImageFilter.GaussianBlur(1.2)); a = np.maximum(np.asarray(g), 0); b = np.zeros_like(a); b[8:92, 22:106] = np.asarray(rock); put("mountain_drop", Image.fromarray(np.maximum(a, b)))
