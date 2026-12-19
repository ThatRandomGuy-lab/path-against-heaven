#!/usr/bin/env python3
"""Cut AI-painted props out of their plain background for top-down maps.

  python3 tools/prop_cut.py tools/props/baishou.json

Each prop: source image, optional erase boxes (seals, watermarks), optional crop, target height in px.
Writes project/art/props/<set>/<name>.png and props.json (anchor at the bottom-centre of the base,
collision radius at the base) for the map builder. A preview sheet goes to art/prop_previews/<set>.jpg.
"""
import json, os, sys
from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.dirname(__file__))
from rig_slice import remove_bg  # same flood-fill matte as the rigs


def keep_main(im, frac=0.03):
    """Drop detached specks (seals, ink dots): keep components >= frac of the largest (4x downsampled)."""
    small = im.getchannel("A").resize((im.width // 4, im.height // 4))
    w, h = small.size
    a = small.load()
    label = [[0] * w for _ in range(h)]
    sizes = {}
    n = 0
    for y in range(h):
        for x in range(w):
            if a[x, y] > 40 and not label[y][x]:
                n += 1
                stack = [(x, y)]
                label[y][x] = n
                cnt = 0
                while stack:
                    cx, cy = stack.pop()
                    cnt += 1
                    for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                        if 0 <= nx < w and 0 <= ny < h and a[nx, ny] > 40 and not label[ny][nx]:
                            label[ny][nx] = n
                            stack.append((nx, ny))
                sizes[n] = cnt
    if not sizes:
        return im
    big = max(sizes.values())
    keep = {k for k, v in sizes.items() if v >= big * frac}
    mask = Image.new("L", (w, h), 0)
    mp = mask.load()
    for y in range(h):
        for x in range(w):
            if label[y][x] in keep:
                mp[x, y] = 255
    mask = mask.resize(im.size).point(lambda v: 255 if v > 0 else 0)
    alpha = Image.composite(im.getchannel("A"), Image.new("L", im.size, 0), mask)
    im.putalpha(alpha)
    return im


def main(spec_path):
    spec = json.load(open(spec_path))
    out = os.path.join(ROOT, "project", "art", "props", spec["set"])
    os.makedirs(out, exist_ok=True)
    mp = os.path.join(out, "props.json")
    meta = json.load(open(mp)) if os.path.exists(mp) else {}   # merge: keep decals from other tools
    previews = []
    for name, p in spec["props"].items():
        im = Image.open(os.path.join(ROOT, p["source"])).convert("RGBA")
        if "crop" in p:
            im = im.crop(tuple(p["crop"]))
        bgc = im.getpixel((2, 2))
        for box in p.get("erase", []):
            ImageDraw.Draw(im).rectangle(box, fill=bgc)
        im = remove_bg(im, p.get("tol", 30))
        if p.get("clear_all_light"):
            px = im.load()
            for y in range(im.height):
                for x in range(im.width):
                    r, g, b, a = px[x, y]
                    if a and min(r, g, b) > 215 and max(r, g, b) - min(r, g, b) < 18:
                        px[x, y] = (r, g, b, 0)
        if p.get("keep_main", True):
            im = keep_main(im)
        bbox = im.getchannel("A").getbbox()
        im = im.crop(bbox)
        h = p.get("height", 300)
        im = im.resize((max(1, round(im.width * h / im.height)), h), Image.LANCZOS)
        if p.get("erode", 0):
            from PIL import ImageFilter
            a = im.getchannel("A")
            for _ in range(int(p["erode"])):
                a = a.filter(ImageFilter.MinFilter(3))
            im.putalpha(a)
        if p.get("fade_top", 0):
            n = int(p["fade_top"])
            ach = im.getchannel("A")
            a = ach.load()
            for y in range(min(n, im.height)):
                k = y / n
                for x in range(im.width):
                    a[x, y] = int(a[x, y] * k * k)
            im.putalpha(ach)
        if p.get("fade_left", 0):
            n = int(p["fade_left"])
            ach = im.getchannel("A")
            a = ach.load()
            for x in range(min(n, im.width)):
                k = x / n
                for y in range(im.height):
                    a[x, y] = int(a[x, y] * k * k)
            im.putalpha(ach)
        im.save(os.path.join(out, name + ".png"))
        meta[name] = {"size": [im.width, im.height], "anchor": [im.width / 2, im.height - p.get("base_lift", 0)],
                      "radius": p.get("radius", im.width * 0.28), "solid": p.get("solid", True), "decal": p.get("decal", False)}
        previews.append(im)
    json.dump(meta, open(os.path.join(out, "props.json"), "w"), indent=1)
    W = sum(i.width for i in previews) + 20 * len(previews)
    H = max(i.height for i in previews)
    sheet = Image.new("RGBA", (W, H), (60, 70, 50, 255))
    x = 0
    for i in previews:
        sheet.alpha_composite(i, (x, H - i.height))
        x += i.width + 20
    os.makedirs(os.path.join(ROOT, "art", "prop_previews"), exist_ok=True)
    sheet.convert("RGB").save(os.path.join(ROOT, "art", "prop_previews", spec["set"] + ".jpg"), quality=85)
    print("cut", len(meta), "props ->", os.path.relpath(out, ROOT))


if __name__ == "__main__":
    main(sys.argv[1])
