#!/usr/bin/env python3
"""Simple things of the scene kit that are drawn, not painted: dark outline, flat colour, one soft light from the upper left.
  python3 tools/scene_kit/drawn.py   -> project/art/scene/obj_anvil.png, obj_talisman.png"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "project", "art", "scene")
Z = 3
LINE = (24, 20, 26, 255)


def shape(im, pts, col, dark=0.62, lw=5):
    """A filled outline: lighter towards the upper left, darker towards the lower right."""
    m = Image.new("L", im.size, 0)
    p = [(x * Z, y * Z) for x, y in pts]
    ImageDraw.Draw(m).polygon(p, fill=255)
    xs, ys = zip(*p)
    yy, xx = np.mgrid[0:im.height, 0:im.width].astype(np.float32)
    t = np.clip(((xx - min(xs)) / max(1, max(xs) - min(xs)) * 0.4 + (yy - min(ys)) / max(1, max(ys) - min(ys)) * 0.6), 0, 1)
    t = np.round(t * 5) / 5 * 0.5 + t * 0.5
    k = (1.14 - (1.14 - dark) * t)[..., None]
    a = np.clip(np.array(col, np.float32) * k, 0, 255)
    im.paste(Image.fromarray(np.dstack([a, np.full(im.size[::-1], 255)]).astype(np.uint8), "RGBA"), (0, 0), m)
    ImageDraw.Draw(im).line(p + [p[0], p[1]], fill=LINE, width=lw * Z, joint="curve")


def save(im, name, w):
    im = im.crop(im.getbbox())
    k = w / im.width
    im = im.convert("RGBa").resize((w, round(im.height * k)), Image.LANCZOS).convert("RGBA")
    im.save(os.path.join(OUT, name + ".png"), optimize=True)
    print(name, im.size)


def anvil():
    """A block of black iron on a tree stump."""
    im = Image.new("RGBA", (620 * Z, 560 * Z), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    wood = (142, 96, 60)
    shape(im, [(150, 270), (470, 270), (500, 500), (470, 528), (380, 540), (300, 530), (220, 542), (140, 524), (118, 500)], wood)
    for x, y0, y1 in ((190, 300, 500), (236, 290, 420), (300, 310, 520), (352, 296, 470), (410, 300, 515), (446, 330, 480)):
        d.line([(x * Z, y0 * Z), ((x + 5) * Z, (y0 + y1) / 2 * Z), ((x - 4) * Z, y1 * Z)], fill=(74, 46, 32, 255), width=4 * Z)
    shape(im, [(128, 262), (150, 236), (468, 236), (494, 262), (470, 290), (150, 290)], (182, 134, 88), 0.8)
    iron = (92, 98, 116)
    shape(im, [(196, 260), (212, 224), (252, 204), (252, 160), (370, 160), (370, 204), (410, 224), (426, 260)], iron)
    shape(im, [(60, 112), (150, 84), (520, 84), (520, 128), (470, 160), (214, 172), (160, 150), (96, 134)], iron, 0.5)
    shape(im, [(150, 84), (176, 66), (540, 66), (520, 86)], (150, 158, 178), 0.85)
    d.line([(190 * Z, 96 * Z), (500 * Z, 96 * Z)], fill=(178, 188, 208, 255), width=5 * Z)
    save(im, "obj_anvil", 460)


def talisman():
    """Three strips of yellow paper with red strokes: signs of the art, no real writing."""
    im = Image.new("RGBA", (560 * Z, 520 * Z), (0, 0, 0, 0))
    r = np.random.default_rng(5)
    for n, (cx, cy, ang) in enumerate(((150, 280, 14), (410, 270, -13), (280, 250, 1))):
        t = Image.new("RGBA", im.size, (0, 0, 0, 0))
        shape(t, [(200, 40), (360, 40), (360, 460), (200, 460)], (238, 200, 96), 0.82)
        d = ImageDraw.Draw(t)
        red = (178, 34, 30, 255)
        d.rectangle([214 * Z, 54 * Z, 346 * Z, 446 * Z], outline=red, width=3 * Z)
        d.arc([236 * Z, 72 * Z, 324 * Z, 142 * Z], 180, 360, fill=red, width=8 * Z)
        d.line([(280 * Z, 70 * Z), (280 * Z, 400 * Z)], fill=red, width=7 * Z)
        y = 150
        for k in range(5):
            w = r.uniform(26, 48)
            d.line([((280 - w) * Z, y * Z), ((280 + w) * Z, (y + r.uniform(-8, 8)) * Z)], fill=red, width=7 * Z)
            s = r.choice([-1, 1])
            d.arc([(280 - 30 + s * 10) * Z, (y + 6) * Z, (280 + 30 + s * 10) * Z, (y + 46) * Z], 0 if s > 0 else 90, 190 if s > 0 else 280, fill=red, width=6 * Z)
            y += 50
        d.ellipse([258 * Z, 396 * Z, 302 * Z, 440 * Z], outline=red, width=7 * Z)
        t = t.rotate(ang, Image.BICUBIC, center=(280 * Z, 250 * Z))
        im.alpha_composite(t.transform(im.size, Image.AFFINE, (1, 0, -(cx - 280) * Z, 0, 1, -(cy - 250) * Z)))
    save(im, "obj_talisman", 330)


if __name__ == "__main__":
    anvil(); talisman()
