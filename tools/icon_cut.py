#!/usr/bin/env python3
"""Cut AI-painted loot icons off their backdrop and save game-ready PNGs.

  python3 tools/icon_cut.py tools/icons/loot.json

Flood fill from the border that follows gradients: a pixel joins the background when it is close to
the pixel it was reached from (step) and not too far from the border's average colour (tol). Detached
specks (seals, splashes) are dropped, the item is cropped, padded square and scaled to `size`.
Writes project/art/items/<name>.png and a preview sheet art/prop_previews/icons.jpg.
"""
import json, os, sys
from collections import deque
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.dirname(__file__))
from prop_cut import keep_main


def wand(im, tol, step):
    px = im.load()
    w, h = im.size
    border = [px[x, 0] for x in range(0, w, 8)] + [px[x, h - 1] for x in range(0, w, 8)]
    border += [px[0, y] for y in range(0, h, 8)] + [px[w - 1, y] for y in range(0, h, 8)]
    ref = [sum(c[i] for c in border) / len(border) for i in range(3)]
    seen = bytearray(w * h)
    q = deque()
    for x in range(w):
        q.append((x, 0, None)); q.append((x, h - 1, None))
    for y in range(h):
        q.append((0, y, None)); q.append((w - 1, y, None))
    while q:
        x, y, prev = q.popleft()
        i = y * w + x
        if seen[i]:
            continue
        r, g, b, a = px[x, y]
        far = abs(r - ref[0]) + abs(g - ref[1]) + abs(b - ref[2])
        if far > tol:
            continue
        if prev is not None and abs(r - prev[0]) + abs(g - prev[1]) + abs(b - prev[2]) > step:
            continue
        seen[i] = 1
        px[x, y] = (r, g, b, 0)
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                q.append((nx, ny, (r, g, b)))
    a = im.getchannel("A").filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.9))
    im.putalpha(a)
    return im


def grow(im, white, cols):
    """Second pass: from the transparent area, eat connected leftovers of the backdrop: near-white,
    low-saturation pixels (painted floor shadows, glows) and any colour listed in `cols` ([r,g,b,dist])."""
    px = im.load()
    w, h = im.size
    def bgish(c):
        if white and min(c[:3]) > 188 and max(c[:3]) - min(c[:3]) < 30:
            return True
        return any(abs(c[0] - k[0]) + abs(c[1] - k[1]) + abs(c[2] - k[2]) < k[3] for k in cols)
    seen = bytearray(w * h)
    q = deque((x, y) for y in range(h) for x in range(w) if px[x, y][3] < 40)
    for x, y in q:
        seen[y * w + x] = 1
    while q:
        x, y = q.popleft()
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                seen[ny * w + nx] = 1
                c = px[nx, ny]
                if c[3] >= 40 and bgish(c):
                    px[nx, ny] = c[:3] + (0,)
                    q.append((nx, ny))
    a = im.getchannel("A").filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.9))
    im.putalpha(a)
    return im


def colour_key(im, cols):
    """Clear every pixel near a key colour (enclosed backdrop pockets the border fill cannot reach)."""
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            c = px[x, y]
            if c[3] and any(abs(c[0] - k[0]) + abs(c[1] - k[1]) + abs(c[2] - k[2]) < k[3] for k in cols):
                px[x, y] = c[:3] + (0,)
    return im


def main(spec_path):
    spec = json.load(open(spec_path))
    out = os.path.join(ROOT, spec["out"])
    os.makedirs(out, exist_ok=True)
    size = spec.get("size", 128)
    tiles = []
    for name, it in spec["icons"].items():
        im = Image.open(os.path.join(ROOT, it["source"])).convert("RGBA")
        # erase boxes are in SOURCE coordinates and are applied before the crop
        bg = im.getpixel((3, 3))
        for box in it.get("erase", []):
            ImageDraw.Draw(im).rectangle(box, fill=bg)
        if "crop" in it:
            im = im.crop(tuple(it["crop"]))
        im = wand(im, it.get("tol", 90), it.get("step", 14))
        if it.get("white_pass", True) or it.get("grow"):
            im = grow(im, it.get("white_pass", True), it.get("grow", []))
        if it.get("key"):
            im = colour_key(im, it["key"])
        if "keep_poly" in it:
            # hand-traced outline (source coords) for items whose edge melts into a similar backdrop
            ox, oy = (it["crop"][0], it["crop"][1]) if "crop" in it else (0, 0)
            m = Image.new("L", im.size, 0)
            ImageDraw.Draw(m).polygon([(x - ox, y - oy) for x, y in it["keep_poly"]], fill=255)
            m = m.filter(ImageFilter.GaussianBlur(1.2))
            im.putalpha(ImageChops.multiply(im.getchannel("A"), m))
        im = keep_main(im, it.get("keep", 0.05))
        bb = im.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
        im = im.crop(bb)
        side = int(max(im.size) * 1.08)
        sq = Image.new("RGBA", (side, side), (0, 0, 0, 0))
        sq.paste(im, ((side - im.width) // 2, (side - im.height) // 2), im)
        sq = sq.resize((size, size), Image.LANCZOS)
        sq.save(os.path.join(out, name + ".png"))
        tiles.append((name, sq))
    # preview: each icon on the game's paper ground and on dark grey
    cols = 5
    rows = (len(tiles) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * (size * 2 + 24), rows * (size + 24)), (255, 255, 255))
    for i, (name, t) in enumerate(tiles):
        x = (i % cols) * (size * 2 + 24)
        y = (i // cols) * (size + 24)
        for j, col in enumerate(((222, 214, 192), (60, 60, 64))):
            tile = Image.new("RGB", (size, size), col)
            tile.paste(t, (0, 0), t)
            sheet.paste(tile, (x + j * size, y))
        ImageDraw.Draw(sheet).text((x + 2, y + size + 4), name, fill=(0, 0, 0))
    os.makedirs(os.path.join(ROOT, "art", "prop_previews"), exist_ok=True)
    sheet.save(os.path.join(ROOT, "art", "prop_previews", "icons.jpg"), quality=90)
    print("wrote", len(tiles), "icons to", spec["out"])


if __name__ == "__main__":
    main(sys.argv[1])
