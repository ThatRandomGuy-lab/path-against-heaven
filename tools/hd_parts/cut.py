"""Cuts the paintings of people.py into layers of the kit at 1248x1824 (twice the 624x912 frame).
  cut.py hair <name>-<take> ... | robe <name>-<take> ...      writes art/raw/hd1/cut/<slot>_<name>[_back].png"""
import os, sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import comfy
RAW, G = comfy.RAW, os.path.join(comfy.RAW, "guides"); OUT = os.path.join(RAW, "cut"); W, H = 1248, 1824
yy, xx = np.mgrid[0:H, 0:W]; AX = {"f": 636, "m": 651}
disk = lambda r: np.hypot(*np.mgrid[-r:r + 1, -r:r + 1]) <= r + .3
near = lambda m, r: nd.distance_transform_edt(~m) <= r
inner = lambda m, r: nd.distance_transform_edt(m) > r
soft = lambda m, s=.8: nd.gaussian_filter(m.astype(np.float32), s)
def hsv(a): return np.moveaxis(np.asarray(Image.fromarray(a.clip(0, 255).astype("uint8")).convert("HSV")).astype(np.float32) / 255, 2, 0)
def pieces(m, least):
    lab, c = nd.label(m); return np.isin(lab, 1 + np.where(nd.sum(m, lab, range(1, c + 1)) >= least)[0])
class Pic:
    def __init__(s, path):
        s.a = np.asarray(Image.open(path).convert("RGB")).astype(np.float32); r, g, b = np.moveaxis(s.a, 2, 0)
        over = g - np.maximum(r, b); full = np.median(over[20:120, 20:120]); s.al = np.clip(1.12 - 1.25 * over / full, 0, 1)   # how much of the pixel is not backdrop
        s.solid = s.al > .5; s.a[..., 1] = np.minimum(g, np.maximum(r, b) + np.where(s.al < .97, 0, 255))
        s.h, s.s, s.v = hsv(s.a)
        s.blue = pieces((s.h > .52) & (s.h < .74) & (s.s > .28) & (s.v > .16) & s.solid, 60)
        s.ink = (s.v < .42) & s.solid & ~s.blue; s.skin = ((s.h < .11) | (s.h > .95)) & (s.s > .1) & (s.v > .5) & s.solid & ~s.blue
def bleed(a, core):
    """every pixel outside the core gets the colour of the nearest one inside: no fringe of what was behind"""
    i = nd.distance_transform_edt(~core, return_distances=False, return_indices=True); return a[i[0], i[1]]
def write(name, a, al):
    os.makedirs(OUT, exist_ok=True); Image.fromarray(np.dstack([a, al * 255]).clip(0, 255).round().astype("uint8")).save(f"{OUT}/{name}.png", optimize=True)
def layer(name, p, m, al=None):
    core = inner(m, 1.5); a = np.where(core[..., None], p.a, bleed(p.a, core if core.any() else m)); write(name, a, soft(m) * np.where(inner(m, 3), 1, np.maximum(p.al, .0)) if al is None else al)
def big(path): return np.asarray(Image.open(path).resize((W, H), Image.LANCZOS))
TAIL = {'f_phoenix_tail': 352}   # hair that hangs behind the shoulder: everything further right of the axis than this
def hair(name):
    n = name.rsplit("-", 1)[0]; g = n[0]; ax = AX[g]; p = Pic(f"{RAW}/hair_{name}.png"); orn = big(f"{G}/{n}_orn.png") > 100
    guide = big(f"{G}/{n}.png").astype(np.float32); gh, gs, gv = hsv(guide); gb = (gh > .52) & (gh < .74) & (gs > .3) & (gv > .4)
    p.blue &= (yy < 1000) | near(gb, 46); p.blue = pieces(p.blue, 60) & ((yy < 1000) | near(pieces(p.blue, 5000), 4))   # not the indigo of a collar
    dark = gb & (np.abs(guide - np.array((32, 60, 120))).max(2) < 14); far = pieces(nd.binary_opening(dark, disk(7)), 3000)   # the curtain behind the head
    if n in TAIL: far = gb & (xx > ax + TAIL[n]) & (yy > 120)
    # ornaments: what is neither skin nor backdrop near the drawn ones, and joined to them
    o = near(orn, 26) & p.solid & ~p.blue & ~((yy > 640) & (np.abs(xx - ax) < 250)); o &= ~(p.skin & (p.s < .42) & (p.h > .02) & near(pieces(p.skin & (p.s < .42), 40000), 3)); o &= (yy < 960) | (p.s > .35) | p.ink; o |= p.solid & ~p.blue & (yy < 270) & (np.abs(xx - ax) < 330); o = pieces(o, 90)   # above the head all that is not backdrop is crown
    eyes = (yy > 670) & (yy < 880) & (np.abs(xx - ax) < 290); brim = near(p.blue, 7) & p.ink & (~eyes | near(pieces(p.blue & ~(eyes & (np.abs(xx - ax) < 200)), 900), 5))
    m = p.blue | brim | o; m = nd.binary_closing(m, disk(2)) & p.solid; m |= nd.binary_fill_holes(m) & ~p.skin & p.solid & ~nd.binary_opening(p.skin, disk(2)) & (yy < 640)
    iris = (yy > 720) & (yy < 860) & (np.abs(xx - ax) < 215); m &= ~(iris & ~near(pieces(p.blue, 4000), 6)); m = pieces(m, 700)
    m &= ~((yy > 1080) & ~near(p.blue | o, 7))
    shine = m & ~near(o & ~p.blue, 1) & (((p.h > .36) & (p.h < .56) & (p.s > .06)) | ((p.h >= .56) & (p.h < .74) & (p.s < .28) & (p.s > .05)))   # one blue, so that recolouring leaves no patches
    v = p.v[..., None] * 255; p.a = np.where(shine[..., None], v * np.array((.42, .66, 1.)), p.a)
    # which visible hair is the curtain: nearest to the drawn curtain and not to a drawn front lock
    front = gb & ~near(far, 4) | orn; d1, d2 = nd.distance_transform_edt(~far) if far.any() else np.full((H, W), 9e3), nd.distance_transform_edt(~front)
    back = m & (d1 < d2) & ((yy > 560) | (n in TAIL)) & (np.abs(xx - ax) > 170); back = nd.binary_opening(back, disk(5)); fr = pieces(m & ~back, 700)
    if n in TAIL:   # only its lower half hangs behind the shoulder; both layers share a strip, so no seam shows
        tail = m & near(far, 30) & (xx > ax + 250); tail = near(pieces(tail & (yy > 900) & (xx > ax + 330), 3000), 4) & m
        layer("hair_" + n, p, pieces(m & ~(tail & (yy > 1000)), 700)); b = tail & (yy > 930); a = p.a.copy(); clean = inner(b, 2) & p.blue; cols = np.where(clean.sum(0) > 160)[0]; src = a.copy(); al = np.zeros((H, W), np.float32)
        for x in range(cols.min() - 2, cols.max() + 3):
            c = min(max(x, cols.min()), cols.max()); e = np.where(clean[:, c])[0].max() - 14; al[930:1640, x] = 1; a[930:e, x] = src[930:e, x]; a[e:, x] = src[e, c]
        out = ~b & (al > 0) & (yy < 1300) & (nd.distance_transform_edt(~b) > 2); al[out & (yy < 1200)] = 0; write("hair_" + n + "_back", a, nd.gaussian_filter(al, .8)); return
    layer("hair_" + n, p, fr)
    if far.any():   # behind face and robe the curtain is whole; its hidden part takes the colour of the dark hair near it
        whole = near(back | far & (near(back, 40) | ((np.abs(xx - ax) < 260))), 1); deep = np.median(p.a[back & p.blue], 0) * .8 if back.sum() > 500 else np.array((34, 66, 122))
        a = np.where((back & inner(m, 2))[..., None], p.a, deep); a = np.where((whole & ~inner(whole, 5))[..., None], (18, 22, 40), a); write("hair_" + n + "_back", a, soft(whole, 1))
def robe(name):
    n = name.rsplit("-", 1)[0]; g = n[1]; ax = AX[g]; p = Pic(f"{RAW}/robe_{name}.png"); k = {"f": "female", "m": "male"}[g]; y0 = 1185 if g == "f" else 1209
    flat = nd.gaussian_filter(p.a, (1, 1, 0)); seed = flat[y0 + 45:y0 + 60, ax - 12:ax + 12].reshape(-1, 3).mean(0); like = p.skin & (p.s > .16) & ~p.ink
    lab, c = nd.label(nd.binary_erosion(like, disk(1))); ids = np.unique(lab[(yy > 500) & (yy < y0 + 90) & (np.abs(xx - ax) < 60)]); neck = near(np.isin(lab, ids[ids > 0]), 3)
    head = nd.binary_fill_holes(near(neck, 6) & (yy < y0 + 10)); jaw = near(neck, 7) & (yy < y0 + 6)
    m = p.solid & (yy > y0 - 130) & ~neck & ~head & ~jaw & ~(p.blue & (yy < y0 + 30)); m &= ~((np.abs(xx - ax) < 150) & (yy < y0 - 60)); m = pieces(nd.binary_opening(m, disk(3)), 20000); m = near(m, 2) & p.solid & ~neck
    layer("robe_" + n[3:] + "_" + k, p, m)
if __name__ == "__main__":
    for x in sys.argv[2:]: {"hair": hair, "robe": robe}[sys.argv[1]](x); print(x, "cut")
    import comfy; comfy.done()
