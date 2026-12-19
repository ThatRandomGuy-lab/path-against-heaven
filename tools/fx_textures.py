#!/usr/bin/env python3
"""Generate projectile / trail sprite textures for the bullet renderer (combat M0e).
Channels: R = white-hot core, G = dark outline, A = shape. Shapes point to +x.
  python3 tools/fx_textures.py
"""
import math, os
from PIL import Image, ImageDraw, ImageFilter, ImageChops

OUT = os.path.join(os.path.dirname(__file__), "..", "project", "art", "fx")
S = 4  # supersampling


def finish(shape, core, name, w, h, outline_px=2):
    shape = shape.resize((w, h), Image.LANCZOS)
    core = core.resize((w, h), Image.LANCZOS)
    inner = shape.filter(ImageFilter.MinFilter(outline_px * 2 + 1))
    ring = ImageChops.subtract(shape, inner)
    img = Image.merge("RGBA", (core, ring, Image.new("L", (w, h), 0), shape))
    img.save(os.path.join(OUT, name + ".png"))
    # plain colour version (light body, dark outline) for direct drawing / modulation
    body = Image.new("RGB", (w, h), (235, 240, 245))
    dark = Image.new("RGB", (w, h), (30, 32, 40))
    rgb = Image.composite(dark, body, ring)
    rgba = rgb.convert("RGBA"); rgba.putalpha(shape)
    rgba.save(os.path.join(OUT, name + "_rgba.png"))


def canvas(w, h):
    a = Image.new("L", (w * S, h * S), 0)
    c = Image.new("L", (w * S, h * S), 0)
    return a, c, ImageDraw.Draw(a), ImageDraw.Draw(c)


def P(pts):
    return [(x * S, y * S) for x, y in pts]


def sword():
    w, h = 128, 24; a, c, da, dc = canvas(w, h); m = h / 2
    da.polygon(P([(30, m - 4.5), (110, m - 2.5), (126, m), (110, m + 2.5), (30, m + 4.5)]), 255)   # blade
    dc.polygon(P([(32, m - 1.2), (112, m - 0.6), (122, m), (112, m + 0.6), (32, m + 1.2)]), 255)
    da.rectangle(P([(24, m - 9), (30, m + 9)]), 255)                                                 # guard
    da.rectangle(P([(6, m - 2.5), (24, m + 2.5)]), 255)                                              # hilt
    da.ellipse(P([(2, m - 3.5), (9, m + 3.5)]), 255)
    finish(a, c, "sword", w, h)


def spear():
    w, h = 160, 24; a, c, da, dc = canvas(w, h); m = h / 2
    da.rectangle(P([(4, m - 1.8), (122, m + 1.8)]), 255)                                             # shaft
    da.polygon(P([(118, m), (130, m - 7), (158, m), (130, m + 7)]), 255)                            # leaf tip
    dc.polygon(P([(124, m), (132, m - 2.5), (154, m), (132, m + 2.5)]), 255)
    da.ellipse(P([(108, m - 5), (120, m + 5)]), 255)                                                 # tassel knot
    finish(a, c, "spear", w, h)


def saber():
    w, h = 128, 48; a, c, da, dc = canvas(w, h)
    pts, core = [], []
    for i in range(41):
        t = i / 40; x = 26 + t * 98; y = 30 - math.sin(t * math.pi * 0.9) * 14 * t
        pts.append((x, y - 11 * (1 - t) - 3)); core.append((x, y - 4 * (1 - t)))
    lower = [(26 + (i / 40) * 98, 30 - math.sin((i / 40) * math.pi * 0.9) * 14 * (i / 40) + 6 * (1 - i / 40) + 1) for i in range(40, -1, -1)]
    da.polygon(P(pts + lower), 255)
    dc.line(P(core), 255, width=2 * S)
    da.rectangle(P([(20, 22), (26, 38)]), 255); da.rectangle(P([(4, 27), (20, 32)]), 255)
    finish(a, c, "saber", w, h)


def fist():
    w, h = 80, 64; a, c, da, dc = canvas(w, h)
    da.ellipse(P([(26, 14), (66, 50)]), 255)
    for k in range(4):
        y = 18 + k * 8.5
        da.ellipse(P([(56, y), (74, y + 9)]), 255)
    dc.ellipse(P([(40, 24), (62, 40)]), 255)
    for k, y in enumerate([20, 32, 44]):
        da.line(P([(4 + k * 4, y), (24, y)]), 255, width=3 * S)
    finish(a, c, "fist", w, h)


def palm():
    w, h = 96, 80; a, c, da, dc = canvas(w, h)
    da.ellipse(P([(20, 18), (58, 62)]), 255)                                                          # palm
    for ang, ln in [(-55, 22), (-22, 30), (0, 33), (20, 30), (48, 24)]:
        r = math.radians(ang); x0, y0 = 46 + math.cos(r) * 10, 40 + math.sin(r) * 16
        x1, y1 = x0 + math.cos(r) * ln, y0 + math.sin(r) * ln
        da.line(P([(x0, y0), (x1, y1)]), 255, width=8 * S); da.ellipse(P([(x1 - 4, y1 - 4), (x1 + 4, y1 + 4)]), 255)
    dc.ellipse(P([(30, 30), (50, 50)]), 255)
    finish(a, c, "palm", w, h)


def claw():
    w, h = 96, 64; a, c, da, dc = canvas(w, h)
    for k in range(3):
        pts = [(10 + t * 80, 14 + k * 16 + math.sin(t * math.pi) * -10) for t in [i / 20 for i in range(21)]]
        for j in range(len(pts) - 1):
            t = j / 20; wd = max(1, 6 * math.sin(t * math.pi))
            da.line(P([pts[j], pts[j + 1]]), 255, width=int(wd * S)); dc.line(P([pts[j], pts[j + 1]]), 255, width=int(max(1, wd * 0.4) * S))
    finish(a, c, "claw", w, h)


def shard():
    w, h = 96, 32; a, c, da, dc = canvas(w, h); m = h / 2
    da.polygon(P([(4, m), (30, m - 11), (92, m), (30, m + 11)]), 255)
    dc.polygon(P([(30, m - 3), (84, m), (30, m + 3), (14, m)]), 255)
    finish(a, c, "shard", w, h)


def bolt():
    w, h = 128, 40; a, c, da, dc = canvas(w, h)
    pts = [(2, 20), (26, 12), (44, 26), (64, 10), (84, 24), (102, 14), (126, 20)]
    da.line(P(pts), 255, width=7 * S, joint="curve"); dc.line(P(pts), 255, width=3 * S, joint="curve")
    da.line(P([(44, 26), (52, 36)]), 255, width=3 * S); da.line(P([(84, 24), (92, 6)]), 255, width=3 * S)
    finish(a, c, "bolt", w, h, 1)


def leaf():
    w, h = 64, 32; a, c, da, dc = canvas(w, h); m = h / 2
    pts = [(4 + t * 58, m - math.sin(t * math.pi) * 12) for t in [i / 20 for i in range(21)]]
    pts += [(4 + t * 58, m + math.sin(t * math.pi) * 12) for t in [i / 20 for i in range(20, -1, -1)]]
    da.polygon(P(pts), 255); dc.line(P([(6, m), (58, m)]), 255, width=2 * S)
    finish(a, c, "leaf", w, h)


def rock():
    w, h = 64, 56; a, c, da, dc = canvas(w, h)
    da.polygon(P([(8, 30), (16, 10), (36, 4), (56, 14), (60, 36), (44, 52), (18, 50)]), 255)
    dc.polygon(P([(20, 18), (36, 12), (48, 20), (34, 28)]), 255)
    finish(a, c, "rock", w, h, 3)


def drop():
    w, h = 80, 40; a, c, da, dc = canvas(w, h); m = h / 2
    da.ellipse(P([(40, m - 15), (72, m + 15)]), 255)
    da.polygon(P([(4, m), (48, m - 13), (48, m + 13)]), 255)
    dc.ellipse(P([(50, m - 7), (64, m + 3)]), 255)
    finish(a, c, "drop", w, h)


def puff(name, kind):
    w, h = 64, 64; a, c, da, dc = canvas(w, h)
    if kind == "flame":
        da.polygon(P([(6, 32), (30, 14), (52, 20), (62, 32), (52, 44), (30, 50)]), 255)
        dc.ellipse(P([(34, 24), (56, 40)]), 255)
        a = a.filter(ImageFilter.GaussianBlur(3 * S)); c = c.filter(ImageFilter.GaussianBlur(3 * S))
    elif kind == "spark":
        for ang in range(0, 180, 45):
            r = math.radians(ang); da.line(P([(32 - math.cos(r) * 28, 32 - math.sin(r) * 28), (32 + math.cos(r) * 28, 32 + math.sin(r) * 28)]), 255, width=(4 if ang % 90 == 0 else 2) * S)
        dc.ellipse(P([(26, 26), (38, 38)]), 255); a = a.filter(ImageFilter.GaussianBlur(1 * S))
    else:  # soft mist blob
        da.ellipse(P([(8, 8), (56, 56)]), 255); a = a.filter(ImageFilter.GaussianBlur(7 * S))
    a = a.resize((w, h), Image.LANCZOS); c = c.resize((w, h), Image.LANCZOS)
    Image.merge("RGBA", (c, Image.new("L", (w, h), 0), Image.new("L", (w, h), 0), a)).save(os.path.join(OUT, name + ".png"))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for f in (sword, spear, saber, fist, palm, claw, shard, bolt, leaf, rock, drop):
        f()
    puff("trail_flame", "flame"); puff("trail_spark", "spark"); puff("trail_mist", "mist")
    print("wrote", len(os.listdir(OUT)), "textures to", os.path.relpath(OUT))
