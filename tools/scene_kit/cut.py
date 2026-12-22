#!/usr/bin/env python3
"""Cuts the parts of the scene kit (DESIGN/33 §2) out of raw images. The list of all cuts is tools/scene_kit/cuts.json.

  python3 tools/scene_kit/cut.py [name or prefix ...]     # all, or the named ones  -> project/art/scene/<name>.png|jpg
  python3 tools/scene_kit/cut.py --sheet out.jpg [prefix]  # look at the finished parts on a chequered ground

A cut: src (from the repo root), and
  how    plain   the picture as it is (skies, walls) -> jpg
         net     an object on a plain background: matte from a net (isnet-general-use) + the plain background colour taken out of the edges
         flood   the same, but only by filling the background from the border (thin things: branches, bamboo, ropes)
         both    net, and whatever is background by flood fill is taken away too (holes between spokes, bars)
         sam     an object inside a painting: box [x0,y0,x1,y1] and points [[x,y,1 = in, 0 = out], ...]
         poly    a hand-drawn outline [[x,y], ...], smoothed
         black   light on black: the brightness becomes the alpha
         key     white clouds on a blue sky: red [lo, hi] becomes the alpha
         band    ground or far things: crop, the top edge fades over `soft` pixels, or follows `line` [[x,y], ...]
         copy    a part of another kit, as it is
  crop   [x0,y0,x1,y1] first (all other numbers are measured after it)
  mirror  the picture and its mirror image side by side (first the crop)
  more, less   for sam: polygons or {"oval": box} to add or take away
  heal   [[x0,y0,x1,y1,green], ...] paints out bright signs in a box
  drop   [[r,g,b,tolerance], ...] takes away a colour of the old background between leaves
  erase  boxes that become background;  keep: keep only pieces bigger than this share of the biggest one
  h, w   largest height and width of the result;  flip;  grade {sat, light, tint}
  fade   {"left","right","top","bottom": pixels} soft sides;  feet: rows to trim at the bottom
Needs pip packages: rembg, onnxruntime, pillow, numpy, scipy, opencv-python-headless."""
import json, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "project", "art", "scene")
LIST = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cuts.json")
_nets = {}


def net(name):
    if name not in _nets:
        _nets.clear()                        # one at a time: they are big
        from rembg import new_session
        _nets[name] = new_session(name)
    return _nets[name]


def bg_colour(a):
    """Median of the border."""
    h, w = a.shape[:2]
    b = np.concatenate([a[:6].reshape(-1, 3), a[-6:].reshape(-1, 3), a[:, :6].reshape(-1, 3), a[:, -6:].reshape(-1, 3)])
    return np.median(b, axis=0)


def flood(a, bg, tol, holes=0):
    """True where the plain background is: like the border colour and reached from the border (or a hole of > holes px)."""
    d = np.abs(a - bg).max(axis=2)
    like = d < tol
    lab, n = ndi.label(like)
    if n == 0:
        return like
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    ok = np.zeros(n + 1, bool)
    ok[edge[edge > 0]] = True
    if holes:
        size = ndi.sum(like, lab, np.arange(n + 1))
        tight = ndi.mean(d, lab, np.arange(n + 1))
        ok |= (size > holes) & (tight < tol * 0.55)
        ok[0] = False
    return ok[lab]


def clean_edges(a, al, bg):
    """Take the background colour out of half transparent pixels, then let the colour of the inside run outwards."""
    x = np.clip(al, 0.05, 1.0)[..., None]
    c = np.clip((a - (1 - x) * bg) / x, 0, 255) if bg is not None else a.copy()
    solid = al > 0.92
    if solid.any() and (~solid).any():
        idx = ndi.distance_transform_edt(~solid, return_distances=False, return_indices=True)
        near = a[idx[0], idx[1]]
        k = np.clip((0.92 - al) / 0.6, 0, 1)[..., None]
        c = c * (1 - k) + near * k
    return c


def pieces(al, share):
    lab, n = ndi.label(al > 0.15)
    if n < 2:
        return al
    size = ndi.sum(al > 0.15, lab, np.arange(1, n + 1))
    ok = np.concatenate([[False], size >= size.max() * share])
    return al * ok[lab]


def area(q, W, H):
    """A polygon [[x, y], ...] or an oval {"oval": [x0, y0, x1, y1]} as a mask."""
    from PIL import ImageDraw
    m = Image.new("L", (W, H), 0)
    if isinstance(q, dict):
        ImageDraw.Draw(m).ellipse(q["oval"], fill=255)
    else:
        ImageDraw.Draw(m).polygon([tuple(p) for p in q], fill=255)
    return np.asarray(m).astype(np.float32) / 255


def cut(name, d):
    if d.get("how") == "copy":               # already a part, from another kit
        im = Image.open(os.path.join(ROOT, d["src"])).convert("RGBA")
        im.save(os.path.join(OUT, name + ".png"), optimize=True)
        return print("%-22s %4d x %4d  copied" % (name, im.width, im.height))
    im = Image.open(os.path.join(ROOT, d["src"])).convert("RGB")
    if "crop" in d:
        im = im.crop(tuple(d["crop"]))
    if d.get("flip"):
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    if d.get("mirror"):                      # the left half again on the right: floors with a light in the middle
        t = Image.new("RGB", (im.width * 2, im.height))
        t.paste(im, (0, 0))
        t.paste(im.transpose(Image.FLIP_LEFT_RIGHT), (im.width, 0))
        im = t
    a = np.asarray(im).astype(np.float32)
    H, W = a.shape[:2]
    for x0, y0, x1, y1, lo in d.get("heal", []):   # paint out signs: everything in the box with more green than `lo`
        import cv2
        m = np.zeros((H, W), np.uint8)
        m[y0:y1, x0:x1] = (a[y0:y1, x0:x1, 1] > lo) * 255
        m = cv2.dilate(m, np.ones((7, 7), np.uint8))
        a = cv2.inpaint(a.astype(np.uint8), m, 7, cv2.INPAINT_TELEA).astype(np.float32)
        im = Image.fromarray(a.astype(np.uint8))
    how = d.get("how", "both")
    al = None
    bg = None
    if how in ("net", "flood", "both"):
        bg = np.array(d["bg"], np.float32) if "bg" in d else bg_colour(a)
        for x0, y0, x1, y1 in d.get("erase", []):
            a[y0:y1, x0:x1] = bg
        im = Image.fromarray(a.astype(np.uint8))
        if how != "flood":
            al = np.asarray(net(d.get("net", "isnet-general-use")).predict(im)[0].convert("L")).astype(np.float32) / 255
            al = np.clip((al - 0.08) / 0.84, 0, 1)
        if how != "net":
            out = flood(a, bg, d.get("tol", 26), d.get("holes", 60))
            if d.get("eat", 1):
                out = ndi.binary_dilation(out, iterations=d.get("eat", 1))
            f = 1 - ndi.gaussian_filter(out.astype(np.float32), 0.7)
            al = f if al is None else np.minimum(al, f)
    elif how == "sam":
        import cv2
        s = net("sam")
        pr = []
        if "box" in d:
            b = d["box"]
            pr.append({"type": "rectangle", "label": 1, "data": b})
        for x, y, k in d.get("points", []):
            pr.append({"type": "point", "label": k, "data": [x, y]})
        m = s.predict(im, sam_prompt=pr)[0]
        al = np.asarray(m.convert("L")).astype(np.float32) / 255
        for q in d.get("more", []):          # what the net missed: polygons, or {"oval": box}
            al = np.maximum(al, area(q, W, H))
        al = ndi.binary_fill_holes(al > 0.5) if d.get("fill", False) else al > 0.5
        al = ndi.binary_erosion(al, iterations=d.get("eat", 1)) if d.get("eat", 1) else al
        al = np.clip(ndi.gaussian_filter(al.astype(np.float32), 1.2) * 1.6 - 0.3, 0, 1)
        for q in d.get("less", []):
            al = al * (1 - area(q, W, H))
        for x0, y0, x1, y1 in d.get("erase", []):
            al[y0:y1, x0:x1] = 0
    elif how == "poly":
        import cv2
        m = np.zeros((H * 2, W * 2), np.uint8)
        cv2.fillPoly(m, [(np.array(d["poly"], np.float32) * 2).astype(np.int32)], 255)
        al = ndi.gaussian_filter(np.asarray(Image.fromarray(m).resize((W, H), Image.LANCZOS)).astype(np.float32) / 255, d.get("soft", 1.0))
    elif how == "black":
        m = a.max(axis=2)
        lo = d.get("low", 10)
        al = np.clip((m - lo) / (255 - lo), 0, 1)
        a = np.clip(a / np.maximum(m, 1)[..., None] * 255, 0, 255)
    elif how == "key":                       # white clouds on blue: the red channel is the alpha
        lo, hi = d["red"]
        al = ndi.gaussian_filter(np.clip((a[..., 0] - lo) / (hi - lo), 0, 1), 0.8)
        y = np.arange(H)[:, None] / H
        al = np.maximum(al, np.clip((y - d.get("full", 0.75)) * 8, 0, 1) * (a[..., 2] > 0))
    elif how == "band":
        al = np.ones((H, W), np.float32)
        y = np.arange(H)[:, None].astype(np.float32)
        top = np.zeros(W, np.float32)
        if "line" in d:
            xs, ys = zip(*d["line"])
            top = np.interp(np.arange(W), xs, ys).astype(np.float32)
        al = np.clip((y - top[None, :]) / max(1.0, d.get("soft", 4)), 0, 1) * np.ones((H, W), np.float32)
    if al is not None:
        for r, g, b, tol in d.get("drop", []):   # a colour of the old background that still shows between leaves
            q = np.abs(a - np.array([r, g, b], np.float32)).max(axis=2)
            al = al * np.clip((q - tol) / 14, 0, 1)
        if "keep" in d:
            al = pieces(al, d["keep"])
        for side, n in d.get("fade", {}).items():
            r = np.clip(np.arange(W if side in ("left", "right") else H) / n, 0, 1)
            r = r[::-1] if side in ("right", "bottom") else r
            al = al * (r[None, :] if side in ("left", "right") else r[:, None])
        if how not in ("black", "band", "key"):
            al = np.where(al < 0.12, 0, al)
            a = clean_edges(a, al, bg)
    if "grade" in d:
        g = d["grade"]
        l = a @ np.array([0.3, 0.59, 0.11], np.float32)
        a = l[..., None] + (a - l[..., None]) * g.get("sat", 1.0)
        a = np.clip(a * np.array(g.get("tint", [1, 1, 1]), np.float32) * g.get("light", 1.0), 0, 255)
    if al is None:
        out = Image.fromarray(a.astype(np.uint8))
    else:
        out = Image.fromarray(np.dstack([a, al * 255]).astype(np.uint8), "RGBA")
        if how != "band" and d.get("trim", True):
            ys, xs = np.where(al > 0.06)
            out = out.crop((max(0, xs.min() - 2), max(0, ys.min() - 2), min(W, xs.max() + 3), min(H, ys.max() + 2 - d.get("feet", 0))))
    k = min(1.0, d.get("h", 900) / out.height, d.get("w", 1920) / out.width)
    if k < 1.0:
        out = scaled(out, k)
    ext = "jpg" if al is None else "png"
    os.makedirs(OUT, exist_ok=True)
    p = os.path.join(OUT, "%s.%s" % (name, ext))
    out.save(p, quality=91) if ext == "jpg" else out.save(p, optimize=True)
    print("%-22s %4d x %4d  %4d KB" % (name, out.width, out.height, os.path.getsize(p) // 1024))


def scaled(im, k):
    """Resize with premultiplied alpha, so that no edge colour creeps in."""
    size = (max(1, round(im.width * k)), max(1, round(im.height * k)))
    if im.mode != "RGBA":
        return im.resize(size, Image.LANCZOS)
    return im.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA")


def sheet(out, want):
    from PIL import ImageDraw
    fs = sorted(f for f in os.listdir(OUT) if f.endswith((".png", ".jpg")) and (not want or any(f.startswith(w) for w in want)))
    w, h, cols = 230, 220, 8
    S = Image.new("RGB", (cols * w, -(-len(fs) // cols) * h), (0, 0, 0))
    dr = ImageDraw.Draw(S)
    yy, xx = np.mgrid[0:h, 0:w]
    ch = np.where(((xx // 14 + yy // 14) % 2)[..., None] == 0, np.array([205, 90, 170]), np.array([150, 60, 125])).astype(np.uint8)
    for i, f in enumerate(fs):
        im = Image.open(os.path.join(OUT, f)).convert("RGBA")
        k = min((w - 6) / im.width, (h - 20) / im.height)
        im = scaled(im, k) if k < 1 else im
        t = Image.fromarray(ch).convert("RGBA")
        t.alpha_composite(im, ((w - im.width) // 2, 16 + (h - 18 - im.height) // 2))
        S.paste(t.convert("RGB"), (i % cols * w, i // cols * h))
        dr.text((i % cols * w + 3, i // cols * h + 2), f, fill=(255, 255, 90))
    S.save(out, quality=90)


def main():
    a = sys.argv[1:]
    if a and a[0] == "--sheet":
        return sheet(a[1], a[2:])
    cuts = json.load(open(LIST))
    for name, d in cuts.items():
        if not a or any(name == w or name.startswith(w) for w in a):
            cut(name, d)


if __name__ == "__main__":
    main()
