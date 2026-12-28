"""Puts a golden yin-yang where the painter wrote a made-up character on the altar of wall_demon_hall-4 (kept in rejected/writing)."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import comfy
p, q = f"{comfy.RAW}/wall_demon_hall-4.png", f"{comfy.RAW}/rejected/writing/wall_demon_hall-4.png"
if not os.path.exists(q): os.replace(p, q)
im = Image.open(q).convert("RGB"); K = 4; B = (900, 890, 1022, 1012); c = im.crop(B).resize((122 * K, 122 * K), Image.LANCZOS); o = np.array((61.5, 60.5)) * K
def disc(d, x, y, r, f): d.ellipse([x - r, y - r, x + r, y + r], fill=f)
m = Image.new("L", c.size); disc(ImageDraw.Draw(m), *o, 39 * K, 255); m = m.filter(ImageFilter.GaussianBlur(3 * K)); c.paste((9, 3, 6), (0, 0), m)
t = Image.new("L", c.size); d = ImageDraw.Draw(t); r = 28 * K; disc(d, *o, r, 255); disc(d, *o, r - 2 * K, 0); s = r - 4 * K; d.pieslice([o[0] - s, o[1] - s, o[0] + s, o[1] + s], 90, 270, fill=255)
disc(d, o[0], o[1] - s / 2, s / 2, 255); disc(d, o[0], o[1] + s / 2, s / 2, 0); disc(d, o[0], o[1] - s / 2, s / 7, 0); disc(d, o[0], o[1] + s / 2, s / 7, 255)
y = np.mgrid[0:c.size[1], 0:c.size[0]][0] / c.size[1]; gold = np.stack([214 - 70 * y, 134 - 60 * y, 50 - 22 * y], -1).clip(0, 255).astype("uint8")
glow = t.filter(ImageFilter.GaussianBlur(4 * K)).point(lambda v: v // 3); c.paste((150, 60, 14), (0, 0), glow); c.paste(Image.fromarray(gold), (0, 0), t); im.paste(c.resize((122, 122), Image.LANCZOS), B[:2]); im.save(p)
