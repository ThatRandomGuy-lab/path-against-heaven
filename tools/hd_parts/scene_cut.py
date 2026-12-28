"""Cuts the paintings of scenes.py into parts of art/scene.  scene_cut.py <part>-<take>[:longest side] ...   ->  art/raw/hd1/cut/scene"""
import os, sys, numpy as np
from PIL import Image, ImageChops, ImageDraw
from scipy import ndimage as nd
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import comfy
from cut import soft, pieces, inner, bleed
OUT = os.path.join(comfy.RAW, "cut", "scene")
def thing(name, side):
    n = name.rsplit("-", 1)[0]; a = np.asarray(Image.open(f"{comfy.RAW}/{name}.png").convert("RGB")).astype(np.float32); h, w = a.shape[:2]; yy, xx = np.mgrid[0:h, 0:w]
    rim = np.concatenate([a[4:24].reshape(-1, 3), a[:, 4:24].reshape(-1, 3), a[:, -24:-4].reshape(-1, 3)]); bg = np.median(rim, 0); green = bg[1] > bg[0]
    # how much of the backdrop's colour is in each pixel; the backdrop itself may be a soft gradient
    over = a[..., 1] - np.maximum(a[..., 0], a[..., 2]) if green else np.minimum(a[..., 0], a[..., 2]) - a[..., 1]; full = max(np.median(over[4:24]), 40)
    al = np.clip(1.15 - 1.3 * over / full, 0, 1); m = al > .5; m = pieces(m, 500); m = ~pieces(~m, 24); core = inner(m, 2)
    c = np.where(core[..., None], a, bleed(a, core)); lim = np.maximum(c[..., 0], c[..., 2]) if green else c[..., 1]
    if green: c[..., 1] = np.where(~inner(m, 5), np.minimum(c[..., 1], lim), c[..., 1])
    al = np.minimum(soft(m, .7), np.where(inner(m, 3), 1, np.maximum(al, .0))); ys, xs = np.where(al > .05); box = (max(xs.min() - 3, 0), max(ys.min() - 3, 0), min(xs.max() + 4, w), min(ys.max() + 4, h))
    edge = [s for s, v in (("left", xs.min() < 3), ("top", ys.min() < 3), ("right", xs.max() > w - 4), ("bottom", ys.max() > h - 4)) if v]
    im = Image.fromarray(np.dstack([c, al * 255]).clip(0, 255).round().astype("uint8")).crop(box); im.thumbnail((side, side), Image.LANCZOS); im.save(f"{OUT}/{n}.png", optimize=True); print(name, im.size, "CUT OFF " + " ".join(edge) if edge else "")
def fit(a, m, k=4):
    """a smooth backdrop (any colour, soft glow or gradient) as a low polynomial through the pixels of m"""
    h, w = m.shape; y, x = np.mgrid[-1:1:h * 1j, -1:1:w * 1j]; B = np.stack([x ** i * y ** j for i in range(k + 1) for j in range(k + 1 - i)], -1).astype(np.float32); s = np.zeros_like(m); s[::4, ::4] = True; s &= m
    return B @ np.linalg.lstsq(B[s], a[s], rcond=None)[0]
SHADOW = {"obj_array_disc": [(-.01, .666), (.044, .666), (.278, .916), (.685, .928), (.985, .539), (1.01, .539), (1.01, 1.01), (-.01, 1.01)],   # cast shadows, erased by hand: shares of the cut-out's width and height
          "obj_ghost_lanterns": [(-.01, .845), (.42, .845), (.42, .925), (.62, .925), (.62, .845), (1.01, .845), (1.01, 1.01), (-.01, 1.01)],
          "obj_spirit_ship": [(-.01, .86), (.22, .86), (.37, .928), (.84, .928), (.885, .86), (1.01, .86), (1.01, 1.01), (-.01, 1.01)],
          "obj_peach_immortal": [(.38, -.01), (.38, .075), (.42, .115), (.52, .115), (.57, .07), (.57, -.01)],
          "obj_pagoda_jade": [(-.01, .9), (.366, .9), (.366, .979), (.646, .999), (.646, 1.01), (-.01, 1.01)]}; TOL = {"obj_jade_tree": 44}
def plain(name, side, tol=20):
    """for a painting whose backdrop is not key green or magenta: what differs from the fitted backdrop, inside its dark outline, is the thing"""
    n = name.rsplit("-", 1)[0]; tol = TOL.get(n, tol); a = np.asarray(Image.open(f"{comfy.RAW}/{name}.png").convert("RGB")).astype(np.float32); h, w = a.shape[:2]
    m = np.zeros((h, w), bool); m[:30] = m[:, :30] = m[:, -30:] = True; m[-30:] = True; b = fit(a, m, 2)
    for i in range(9):
        near = np.abs(a - b).max(2) < (34 if i < 6 else tol + 6); near = nd.binary_opening(near, iterations=2); lab, _ = nd.label(near); rim = np.unique(np.concatenate([lab[2], lab[-3], lab[:, 2], lab[:, -3]])); m = np.isin(lab, rim[rim > 0]); b = fit(a, m, 2 if i < 3 else 4)
    d = np.abs(a - b).max(2); back = d < tol; lab, c = nd.label(back); size = np.bincount(lab.ravel()); keep = size > 260; keep[0] = False; back = keep[lab]
    lab, _ = nd.label(~back); size = np.bincount(lab.ravel()); size[0] = 0; main = size.argmax(); rim = np.unique(np.concatenate([lab[:6].ravel(), lab[-6:].ravel(), lab[:, :6].ravel(), lab[:, -6:].ravel()])); drop = np.zeros(len(size), bool); drop[rim] = True
    if n in SHADOW or n == "obj_scroll_shelf": drop[:] = True
    drop[main] = False; drop[0] = False; back |= drop[lab]
    body = pieces(~back, 900); body = ~pieces(~body, 60); core = inner(body, 2); al = np.clip((d - tol * .5) / (tol * 1.6), 0, 1); al = np.where(core, 1, np.minimum(al, soft(body, .8))); c = np.where(core[..., None], a, bleed(a, core))
    ys, xs = np.where(al > .05); box = (max(xs.min() - 3, 0), max(ys.min() - 3, 0), min(xs.max() + 4, w), min(ys.max() + 4, h)); im = Image.fromarray(np.dstack([c, al * 255]).clip(0, 255).round().astype("uint8")).crop(box); im.thumbnail((side, side), Image.LANCZOS); 
    if n in SHADOW:
        W, H = im.size; mask = Image.new("L", (W * 4, H * 4), 255); ImageDraw.Draw(mask).polygon([(x * W * 4, y * H * 4) for x, y in SHADOW[n]], fill=0); im.putalpha(ImageChops.multiply(im.getchannel("A"), mask.resize((W, H), Image.LANCZOS))); im = im.crop(im.getchannel("A").getbbox())
    if n == "obj_spider_lilies": q = np.asarray(im).copy(); q[..., 3] = np.where(nd.binary_dilation(q[..., 1].astype(int) > q[..., 0].astype(int) + 8, iterations=1), 0, q[..., 3]); im = Image.fromarray(q)
    im.save(f"{OUT}/{n}.png", optimize=True); print(name, im.size, "plain backdrop", f"{(al > .5).mean():.2f} of the picture")
def wide(name, top=None):
    """a sky or an inside wall is a plain picture; a far range or a floor loses what is above it, with a soft upper edge"""
    n = name.rsplit("-", 1)[0]; im = Image.open(f"{comfy.RAW}/{name}.png").convert("RGB")
    if top is None: im.save(f"{OUT}/{n}.jpg", quality=93); print(name, im.size); return
    a = np.asarray(im).astype(np.float32); h = a.shape[0]; al = np.clip((np.arange(h) - top) / 60., 0, 1); al = al * al * (3 - 2 * al); k = np.repeat(al[:, None], a.shape[1], 1) * 255
    Image.fromarray(np.dstack([a, k]).round().astype("uint8")).crop((0, top, a.shape[1], h)).save(f"{OUT}/{n}.png", optimize=True); print(name, "from", top)
if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for x in sys.argv[1:]:
        n, _, k = x.partition(":")
        if n.startswith("obj_") or k.startswith("sky"):   # far_x:sky takes the sky away
            r = np.asarray(Image.open(f"{comfy.RAW}/{n}.png").convert("RGB")).astype(int); r = np.median(np.concatenate([r[4:24].reshape(-1, 3), r[:, 4:24].reshape(-1, 3), r[:, -24:-4].reshape(-1, 3)]), 0); key = max(r[1] - max(r[0], r[2]), min(r[0], r[2]) - r[1])
            (thing if key > 90 else plain)(n, int(k.replace("sky", "") or 1000))
        else: wide(n, int(k) if k else None)
