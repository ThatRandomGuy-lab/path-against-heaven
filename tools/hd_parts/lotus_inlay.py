"""Lays a round white jade medallion with a golden lotus into the jade terrace, over the stray stone the painter left there."""
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import comfy
im = Image.open(f"{comfy.RAW}/ground_jade_terrace-5.png").convert("RGB"); W, H = im.size; N = 1600; c = N / 2
g = Image.new("L", (N, N)); d = ImageDraw.Draw(g); ring = lambda r, w: d.ellipse([c - r, c - r, c + r, c + r], outline=255, width=w)
ring(780, 16); ring(740, 6); ring(560, 10); ring(130, 10)
def petal(a, r0, r1, wide, w):
    p = [(r0 + (r1 - r0) * t, wide * math.sin(math.pi * t ** .8) ** .9) for t in [i / 40 for i in range(41)]]; q = p + [(x, -y) for x, y in p[::-1]]; d.line([(c + x * math.cos(a) - y * math.sin(a), c + x * math.sin(a) + y * math.cos(a)) for x, y in q], fill=255, width=w, joint="curve")
for i in range(12): petal(i * math.pi / 6, 130, 540, 100, 10); petal(i * math.pi / 6, 190, 400, 48, 6)
for i in range(12): petal((i + .5) * math.pi / 6, 330, 555, 80, 7)
for i in range(24):   # cloud scrolls in the outer band
    a = i * math.pi / 12; x, y = c + 650 * math.cos(a), c + 650 * math.sin(a)
    for r, s in ((52, 0), (32, 60), (14, 150)): d.arc([x - r, y - r, x + r, y + r], math.degrees(a) + s, math.degrees(a) + s + 250, fill=255, width=8)
cx, cy, rx, up, dn = W * .497, H * .425, W * .235, H * .125, H * .165   # the far half is shorter than the near half
u = np.mgrid[0:H, 0:W].astype(np.float32); y, x = u; v = y - cy; ny = np.where(v < 0, v / up, v / dn); wide = 1 + .13 * ny; nx = (x - cx) / (rx * wide); r = np.hypot(nx, ny)
sx, sy = ((nx * 790 + c).clip(0, N - 1)).astype(int), ((ny * 790 + c).clip(0, N - 1)).astype(int); gold = np.asarray(g.filter(ImageFilter.GaussianBlur(3))).astype(np.float32)[sy, sx] / 255 * (r < 1)
a = np.asarray(im).astype(np.float32); base = np.asarray(im.filter(ImageFilter.GaussianBlur(70))).astype(np.float32); rng = np.random.default_rng(3); vein = sum(np.asarray(Image.fromarray(rng.integers(0, 256, (H // k, W // (k * 3)), "uint8")).resize((W, H), Image.BICUBIC)).astype(np.float32) / 255 - .5 for k in (6, 24, 70))
jade = base * .66 + np.array((66, 84, 78)) * (.75 + .5 * (1 - y / H))[..., None]; jade *= (1 + vein * .13)[..., None]; m = np.clip((1 - r) * 60, 0, 1)[..., None]; a = a * (1 - m) + jade * m
lit = .62 + .75 * np.exp(-((x - W * .5) / (W * .16)) ** 2) * (.6 + .4 * np.sin(y * .05) ** 2); shade = np.roll(gold, 2, 0) * (1 - gold); a *= (1 - .45 * shade)[..., None]; a = a * (1 - gold[..., None]) + np.array((232, 186, 92)) * lit[..., None] * gold[..., None]
edge = np.exp(-((r - 1.0) / .012) ** 2)[..., None]; a = a * (1 - edge * .6); Image.fromarray(a.clip(0, 255).astype("uint8")).save(f"{comfy.RAW}/ground_jade_terrace-9.png")
