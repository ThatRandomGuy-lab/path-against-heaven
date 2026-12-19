#!/usr/bin/env python3
"""Cut painted effect sprites (projectiles, streaks, spells) off their plain dark backdrop.

  python3 tools/fx_cut.py tools/fx/fx_gen.json [name ...]

Alpha comes from the colour distance to the backdrop (median of the border), then the backdrop is
"un-mixed" out of the soft edges so no grey fringe shows on the pale battlefield. Sprites are cropped,
turned to face +x (direction of flight), scaled to `width` and written to project/art/fx/gen/<name>.png.
A preview sheet on the game ground goes to art/prop_previews/fx_gen.jpg.
"""
import json, math, os, sys
from PIL import Image, ImageChops, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


def backdrop(im):
    px = im.load()
    w, h = im.size
    bs = [px[x, 0] for x in range(0, w, 4)] + [px[x, h - 1] for x in range(0, w, 4)]
    bs += [px[0, y] for y in range(0, h, 4)] + [px[w - 1, y] for y in range(0, h, 4)]
    return tuple(sorted(c[i] for c in bs)[len(bs) // 2] for i in range(3))


def cut(im, lo, hi):
    bg = backdrop(im)
    d = ImageChops.difference(im, Image.new("RGB", im.size, bg))
    # strongest channel difference, so a saturated glow on grey still counts fully
    r, g, b = d.split()
    m = ImageChops.lighter(ImageChops.lighter(r, g), b)
    a = m.point(lambda v: max(0, min(255, int((v - lo) * 255 / max(1, hi - lo)))))
    src = im.load()
    al = a.load()
    out = Image.new("RGBA", im.size)
    op = out.load()
    for y in range(im.height):
        for x in range(im.width):
            k = al[x, y]
            if k == 0:
                continue
            f = k / 255.0
            c = src[x, y]
            op[x, y] = tuple(max(0, min(255, int((c[i] - bg[i] * (1 - f)) / f))) for i in range(3)) + (k,)
    return out


def principal_angle(s):
    """Angle (degrees, PIL rotate sign) that levels the sprite's main axis (diagonal weapons)."""
    a = s.getchannel("A").resize((s.width // 4 or 1, s.height // 4 or 1))
    px = a.load()
    n = sx = sy = sxx = syy = sxy = 0.0
    for y in range(a.height):
        for x in range(a.width):
            w = px[x, y] / 255.0
            if w > 0.3:
                n += w; sx += w * x; sy += w * y; sxx += w * x * x; syy += w * y * y; sxy += w * x * y
    if n < 4:
        return 0.0
    mx, my = sx / n, sy / n
    cxx, cyy, cxy = sxx / n - mx * mx, syy / n - my * my, sxy / n - mx * my
    return math.degrees(0.5 * math.atan2(2 * cxy, cxx - cyy))


def main(spec_path, only):
    spec = json.load(open(spec_path))
    out_dir = os.path.join(ROOT, spec["out"])
    os.makedirs(out_dir, exist_ok=True)
    tiles = []
    for name, it in spec["sprites"].items():
        if only and name not in only:
            continue
        im = Image.open(os.path.join(ROOT, it["source"])).convert("RGB")
        if "crop" in it:
            im = im.crop(tuple(it["crop"]))
        s = cut(im, it.get("lo", 16), it.get("hi", 80))
        # bbox from clearly visible pixels only, so a faint trail line across the canvas does not set the size
        bb = s.getchannel("A").point(lambda v, t=it.get("bbox_alpha", 40): 255 if v > t else 0).getbbox()
        s = s.crop(bb)
        if it.get("flip"):
            s = s.transpose(Image.FLIP_LEFT_RIGHT)
        rot = it.get("rotate", 0.0)
        if it.get("level", True):
            rot += principal_angle(s)
        if abs(rot) > 6.0:
            s = s.rotate(rot, expand=True, resample=Image.BICUBIC)
            s = s.crop(s.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox())
        wdt = it.get("width", 256)
        s = s.resize((wdt, max(8, round(s.height * wdt / s.width))), Image.LANCZOS)
        s.save(os.path.join(out_dir, name + ".png"))
        tiles.append((name, s))
        print(name, s.size)
    if not tiles:
        return
    W = max(t.width for _, t in tiles) + 20
    H = sum(t.height + 26 for _, t in tiles) + 10
    sheet = Image.new("RGB", (W * 2, H), (222, 214, 192))
    dark = Image.new("RGB", (W, H), (60, 60, 64))
    sheet.paste(dark, (W, 0))
    y = 6
    dr = ImageDraw.Draw(sheet)
    for name, t in tiles:
        dr.text((10, y), name, fill=(0, 0, 0))
        sheet.paste(t, (10, y + 16), t)
        sheet.paste(t, (W + 10, y + 16), t)
        y += t.height + 26
    sheet.save(os.path.join(ROOT, "art", "prop_previews", "fx_gen.jpg"), quality=90)


if __name__ == "__main__":
    main(sys.argv[1], set(sys.argv[2:]))
