#!/usr/bin/env python3
"""X2 (DESIGN/58): our own flat buildings (Chinese in shape, from the building kit) get strong light and shadow by rule and
become guides; the painter paints over them in the look of the story scenes. Shape and signs stay ours.
  python3 tools/scene_kit/repaint.py guides [plan ...]     -> art/raw/guides/rp_<plan>.png, rp_boxes.json
First, for each VARIANT in "" nosign roof: FULL=1 VARIANT=.. OUT=art/raw/plans<variant> godot -s res://tests/render_plans.gd   (with FLAT=1)"""
import json, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
RAW = os.path.join(ROOT, "art/raw")
W, H = 1216, 832

def load(kind, name):
    return Image.open(os.path.join(RAW, "plans" + kind, name + ("_full" if kind == "" else "") + ".png")).convert("RGBA")

def light(a, roof):
    """a: float rgb 0..255 with alpha; warm sun from the upper left, deep cool shade under the eaves."""
    h, w = roof.shape; al = a[..., 3] / 255.; c = a[..., :3].copy(); hsv = np.asarray(Image.fromarray(c.astype(np.uint8)).convert("HSV")).astype(float)
    lamp = (hsv[..., 2] > 225) & (hsv[..., 1] > 60) & (hsv[..., 0] < 50) & ~roof
    red = (hsv[..., 0] < 14) & (hsv[..., 1] > 170) & (hsv[..., 2] > 190) & ~roof
    # where in its own slope a roof point lies, 0 top .. 1 eaves
    run = np.zeros((h, w)); acc = np.zeros(w)
    for y in range(h): acc = np.where(roof[y], acc + 1, 0); run[y] = acc
    tot = np.zeros((h, w)); last = np.zeros(w)
    for y in range(h - 1, -1, -1): last = np.where(roof[y], np.maximum(last, run[y]), 0); tot[y] = last
    t = np.where(roof, run / np.maximum(tot, 1), 0)
    x = np.linspace(0, 1, w)[None, :]; ys, xs = np.nonzero(al > .5); x0, x1 = xs.min(), xs.max(); x = np.clip((np.arange(w) - x0) / max(1, x1 - x0), 0, 1)[None, :]
    k = np.where(roof, 1.38 - .72 * t, 1.12) * (1.13 - .36 * x)
    warm = np.clip(1.15 - .9 * t - .5 * x, 0, 1) * roof + (~roof) * np.clip(.8 - x, 0, 1) * .7
    # deep shade under every eave
    r = nd.binary_opening(roof, iterations=2).astype(float); sh = np.zeros((h, w))
    for i, d in enumerate((14, 30, 50, 72)): sh = np.maximum(sh, nd.shift(r, (d, 10 + d * .25), order=0) * (1 - i * .2))
    sh = nd.gaussian_filter(sh, 5) * ~roof
    k = k * (1 - .66 * np.clip(sh, 0, 1)); warm = warm * (1 - np.clip(sh, 0, 1))
    yb = ys.max(); k = k * np.clip(.72 + (yb - np.arange(h)) / 150., 0, 1)[:, None]
    # old tiles, old plaster
    n = nd.gaussian_filter(np.random.default_rng(3).normal(size=(h, w)), 9); k = k * (1 + .9 * n / n.std() * .09)
    cool = np.array([.82, .92, 1.22]); sun = np.array([1.16, 1.03, .80]); m = warm[..., None]
    c = c * k[..., None] * (cool * (1 - m) + sun * m)
    gl = np.zeros((h, w, 3)); gl[lamp] = (255, 170, 70); gl[red] = (255, 90, 40)
    c[lamp] = np.minimum(255, a[..., :3][lamp] * np.array([1.05, .96, .72])); c[red] = np.minimum(255, a[..., :3][red] * 1.1)
    g = nd.gaussian_filter(gl, (22, 22, 0)) * .75 + nd.gaussian_filter(gl, (6, 6, 0)) * .35
    c = c + g * ~lamp[..., None]
    return np.dstack([np.clip(c, 0, 255), a[..., 3]])

def guide(name, bg="dusk"):
    im = load("nosign", name); ro = load("roof", name)
    a, b = np.asarray(im).astype(float), np.asarray(ro).astype(float)
    roof = nd.binary_closing((np.abs(a[..., :3] - b[..., :3]).max(axis=2) > 22) & (a[..., 3] > 120), iterations=5)
    if roof.sum() < 2000:   # gates: one picture, blue tiles
        hsv = np.asarray(im.convert("RGB").convert("HSV")).astype(int)
        roof = nd.binary_closing((hsv[..., 0] > 135) & (hsv[..., 0] < 175) & (hsv[..., 1] > 50) & (a[..., 3] > 120), iterations=5)
    lit = Image.fromarray(light(a, roof).astype(np.uint8), "RGBA"); box = im.getbbox(); lit = lit.crop(box)
    k = min(1090 / lit.width, 740 / lit.height); lit = lit.resize((round(lit.width * k), round(lit.height * k)), Image.LANCZOS)
    t = np.linspace(0, 1, H)[:, None, None]
    top, low = (np.array([52, 60, 110.]), np.array([214, 160, 140.])) if bg == "dusk" else (np.array([250, 250, 250.]), np.array([250, 250, 250.]))
    out = Image.fromarray(np.broadcast_to(top * (1 - t) + low * t, (H, W, 3)).astype(np.uint8)); x, y = (W - lit.width) // 2, H - 46 - lit.height
    out.paste(lit, (x, y), lit); os.makedirs(RAW + "/guides", exist_ok=True); out.save("%s/guides/rp_%s%s.png" % (RAW, name, "" if bg == "dusk" else "_w"))
    return {"at": [x, y], "k": k, "crop": list(box)}

if __name__ == "__main__":
    p = RAW + "/guides/rp_boxes.json"; b = {}
    if os.path.exists(p): b = json.load(open(p))
    for n in sys.argv[2:]:
        b[n] = guide(n); guide(n, "white")
    json.dump(b, open(p, "w"), indent=1); print(len(sys.argv) - 2, "guides")
