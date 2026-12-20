#!/usr/bin/env python3
"""M0.5 cut-out rig slicer.

  python3 tools/rig_slice.py tools/rigs/m_base.json

Removes a flat light background (flood fill from the borders), cuts body parts by polygon
masks, patches holes left in the torso, and writes project/art/rigs/<name>/<part>.png plus
rig.json (pivot, parent, z) for the Godot loader. A preview with pivots goes to art/rig_previews.
"""
import json, os, sys
from collections import deque
from PIL import Image, ImageChops, ImageDraw, ImageFilter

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


def _border_median(im):
    px = im.load()
    w, h = im.size
    bs = [px[x, 0][:3] for x in range(0, w, 4)] + [px[x, h - 1][:3] for x in range(0, w, 4)]
    bs += [px[0, y][:3] for y in range(0, h, 4)] + [px[w - 1, y][:3] for y in range(0, h, 4)]
    return tuple(sorted(c[i] for c in bs)[len(bs) // 2] for i in range(3))


def _bg_pockets(im, bgc, dist, min_area):
    """Enclosed background pockets (between legs, under a belly): large connected regions of the backdrop colour."""
    px = im.load()
    w, h = im.size
    seen = bytearray(w * h)
    def bgish(c):
        return c[3] > 40 and abs(c[0] - bgc[0]) + abs(c[1] - bgc[1]) + abs(c[2] - bgc[2]) < dist and max(c[:3]) - min(c[:3]) < 16
    for y0 in range(0, h, 2):
        for x0 in range(0, w, 2):
            if seen[y0 * w + x0] or not bgish(px[x0, y0]):
                continue
            comp = [(x0, y0)]
            seen[y0 * w + x0] = 1
            i = 0
            while i < len(comp):
                x, y = comp[i]
                i += 1
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx] and bgish(px[nx, ny]):
                        seen[ny * w + nx] = 1
                        comp.append((nx, ny))
            if len(comp) >= min_area:
                for x, y in comp:
                    c = px[x, y]
                    px[x, y] = (c[0], c[1], c[2], 0)
    return im


def subtract(layer, mask, fill):
    hole = mask.point(lambda v: 255 if v > 90 else 0)
    a = layer.getchannel("A")
    if fill == "clear":
        layer.putalpha(ImageChops.subtract(a, mask))
        return layer
    if fill == "inpaint":
        # diffuse colours from the solid surroundings into the hole; the layer keeps its own outline
        bb = hole.getbbox()
        if not bb:
            return layer
        x0, y0, x1, y1 = max(0, bb[0] - 8), max(0, bb[1] - 8), min(layer.width, bb[2] + 8), min(layer.height, bb[3] + 8)
        reg = layer.crop((x0, y0, x1, y1)).convert("RGBA")
        hm = hole.crop((x0, y0, x1, y1))
        solid = reg.getchannel("A").point(lambda v: 255 if v > 200 else 0)
        known = ImageChops.multiply(ImageChops.invert(hm), solid)
        rgb = reg.convert("RGB")
        # start unknown pixels at the mean known colour so nothing diffuses in from black
        stat = [0, 0, 0]
        kp, rp = known.load(), rgb.load()
        n = 0
        for yy in range(0, rgb.height, 2):
            for xx in range(0, rgb.width, 2):
                if kp[xx, yy]:
                    c = rp[xx, yy]; stat[0] += c[0]; stat[1] += c[1]; stat[2] += c[2]; n += 1
        mean = tuple(int(v / max(1, n)) for v in stat)
        base = Image.composite(rgb, Image.new("RGB", rgb.size, mean), known)
        for _ in range(60):
            base = Image.composite(rgb, base.filter(ImageFilter.BoxBlur(2)), known)
        out = layer.copy()
        patch = base.convert("RGBA")
        patch.putalpha(reg.getchannel("A"))
        out.paste(patch, (x0, y0), hm)
        # restore the original outline alpha inside the hole region
        a2 = out.getchannel("A")
        a2.paste(reg.getchannel("A"), (x0, y0), hm)
        out.putalpha(a2)
        return out
    col = Image.new("RGBA", layer.size, tuple(fill))
    keep_alpha = a  # only paint where the layer had content
    painted = Image.composite(col, layer, hole)
    painted.putalpha(keep_alpha)
    return painted


def main(spec_path):
    spec = json.load(open(spec_path))
    src = Image.open(os.path.join(ROOT, spec["source"])).convert("RGBA")
    # erase (before the flood fill): paint regions with the background colour so the fill reaches
    # pockets that inset sketches, calligraphy or a painted ground line would otherwise seal off
    bgc = src.getpixel((2, 2))
    for poly in spec.get("erase", []):
        ImageDraw.Draw(src).polygon([tuple(v) for v in poly], fill=bgc)
    if spec.get("matte") == "wand":
        # gradient-following matte (grey gradients, white feathers with dark outlines): see tools/frame_cut.py
        sys.path.insert(0, os.path.dirname(__file__))
        from icon_cut import wand
        from frame_cut import white_pass, unmix_white
        bgc0 = _border_median(src)
        src = wand(src, spec.get("wand_tol", 70), spec.get("wand_step", 9))
        if spec.get("pockets", False):
            src = _bg_pockets(src, bgc0, spec.get("pocket_dist", 30), spec.get("pocket_area", 300))
        src = white_pass(src, spec.get("white_lo", 236))
        if spec.get("light_pockets"):
            from frame_cut import white_pockets
            src = white_pockets(src, spec.get("light_pockets"), 90)
        src = unmix_white(src)
    else:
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
    masks = {}
    for name, p in spec["parts"].items():
        if "copy_of" in p:
            continue
        mask = Image.new("L", src.size, 0)
        ImageDraw.Draw(mask).polygon([tuple(v) for v in p["poly"]], fill=255)
        if p.get("mask") == "dark":
            # only the dark pixels inside the polygon (sash tassels over a light robe)
            lum = src.convert("L").point(lambda v, t=p.get("dark_max", 70): 255 if v < t else 0)
            lum = lum.filter(ImageFilter.MaxFilter(3))
            mask = ImageChops.multiply(mask, lum)
        mask = mask.filter(ImageFilter.GaussianBlur(1.2))
        masks[name] = mask
        layer = Image.new("RGBA", src.size, (0, 0, 0, 0))
        layer.paste(src, (0, 0), Image.composite(src.getchannel("A"), Image.new("L", src.size, 0), mask))
        layers[name] = layer
    # subtract: a cut-out piece (hair, hand, sash, apron) leaves its pixels on the layers below it;
    # remove them there and fill the hole (flat colour, "clear" or "inpaint" from the surroundings)
    for name, p in spec["parts"].items():
        for other, fill in p.get("subtract", {}).items():
            layers[other] = subtract(layers[other], masks[name], fill)
    # copies (placeholder back arm = darkened front arm moved to the far shoulder)
    for name, p in spec["parts"].items():
        if "copy_of" in p:
            dx, dy = p["offset"]
            srcl = layers[p["copy_of"]]
            k = p.get("darken", 0.6)
            r, g, b, a = srcl.split()
            dark = Image.merge("RGBA", (r.point(lambda v: int(v * k)), g.point(lambda v: int(v * k)),
                                        b.point(lambda v: int(v * k)), a))
            lay = Image.new("RGBA", src.size, (0, 0, 0, 0))
            lay.paste(dark, (dx, dy), dark)
            layers[name] = lay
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
        if "attach" in p:
            parts[name]["attach"] = p["attach"]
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
