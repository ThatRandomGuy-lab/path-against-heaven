#!/usr/bin/env python3
"""M0.5 cut-out rig slicer.

  python3 tools/rig_slice.py tools/rigs/m_base.json

Removes a flat light background (flood fill from the borders), cuts body parts by polygon
masks, patches holes left in the torso, and writes project/art/rigs/<name>/<part>.png plus
rig.json (pivot, parent, z) for the Godot loader. A preview with pivots goes to art/rig_previews.
"""
import json, os, sys
from collections import deque
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


def remove_bg(im, tol):
    px = im.load()
    w, h = im.size
    seen = bytearray(w * h)
    q = deque()
    for x in range(w):
        q.append((x, 0)); q.append((x, h - 1))
    for y in range(h):
        q.append((0, y)); q.append((w - 1, y))
    ref = px[2, 2][:3]
    while q:
        x, y = q.popleft()
        i = y * w + x
        if seen[i]:
            continue
        seen[i] = 1
        r, g, b, a = px[x, y]
        # background = light and low-saturation (also catches the soft floor shadow)
        light = min(r, g, b) > 255 - tol * 4 and max(r, g, b) - min(r, g, b) < 18
        if not (light or (abs(r - ref[0]) + abs(g - ref[1]) + abs(b - ref[2]) < tol)):
            continue
        px[x, y] = (r, g, b, 0)
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                q.append((nx, ny))
    # soften the matte edge by one pixel
    a = im.getchannel("A").filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    im.putalpha(a)
    return im


def main(spec_path):
    spec = json.load(open(spec_path))
    src = Image.open(os.path.join(ROOT, spec["source"])).convert("RGBA")
    # erase (before the flood fill): paint regions with the background colour so the fill reaches
    # pockets that inset sketches, calligraphy or a painted ground line would otherwise seal off
    bgc = src.getpixel((2, 2))
    for poly in spec.get("erase", []):
        ImageDraw.Draw(src).polygon([tuple(v) for v in poly], fill=bgc)
    src = remove_bg(src, spec.get("bg_tolerance", 30))
    # enclosed background pockets the flood fill cannot reach: clear light pixels inside these polygons
    for poly in spec.get("clear", []):
        m = Image.new("L", src.size, 0)
        ImageDraw.Draw(m).polygon([tuple(v) for v in poly], fill=255)
        px, mp = src.load(), m.load()
        for y in range(src.height):
            for x in range(src.width):
                if mp[x, y]:
                    r, g, b, a = px[x, y]
                    if min(r, g, b) > 200 and max(r, g, b) - min(r, g, b) < 20:
                        px[x, y] = (r, g, b, 0)
    out = os.path.join(ROOT, "project", "art", "rigs", spec["name"])
    os.makedirs(out, exist_ok=True)
    parts = {}
    layers = {}
    for name, p in spec["parts"].items():
        mask = Image.new("L", src.size, 0)
        ImageDraw.Draw(mask).polygon([tuple(v) for v in p["poly"]], fill=255)
        mask = mask.filter(ImageFilter.GaussianBlur(1.2))
        layer = Image.new("RGBA", src.size, (0, 0, 0, 0))
        layer.paste(src, (0, 0), Image.composite(src.getchannel("A"), Image.new("L", src.size, 0), mask))
        layers[name] = layer
    # patch: paint holes that a moving part would reveal on its parent
    for name, p in spec["parts"].items():
        for patch in p.get("patch", []):
            ImageDraw.Draw(layers[name]).polygon([tuple(v) for v in patch["poly"]], fill=tuple(patch["color"]))
    for name, layer in layers.items():
        bbox = layer.getchannel("A").getbbox()
        crop = layer.crop(bbox)
        crop.save(os.path.join(out, name + ".png"))
        p = spec["parts"][name]
        parts[name] = {"parent": p.get("parent"), "z": p.get("z", 0), "pivot": p["pivot"],
                       "origin": [bbox[0], bbox[1]], "size": [crop.width, crop.height]}
    json.dump({"name": spec["name"], "facing": spec.get("facing", "left"), "parts": parts},
              open(os.path.join(out, "rig.json"), "w"), indent=1)
    # preview: reassembled rest pose + pivots
    prev = Image.new("RGBA", src.size, (40, 40, 48, 255))
    for name in sorted(parts, key=lambda n: parts[n]["z"]):
        prev.alpha_composite(layers[name])
    d = ImageDraw.Draw(prev)
    for name, p in parts.items():
        x, y = p["pivot"]
        d.ellipse((x - 6, y - 6, x + 6, y + 6), outline=(255, 60, 60), width=3)
        d.text((x + 8, y - 6), name, fill=(255, 220, 120))
    os.makedirs(os.path.join(ROOT, "art", "rig_previews"), exist_ok=True)
    prev.convert("RGB").save(os.path.join(ROOT, "art", "rig_previews", spec["name"] + ".jpg"), quality=88)
    print("wrote", len(parts), "parts to", os.path.relpath(out, ROOT))


if __name__ == "__main__":
    main(sys.argv[1])
