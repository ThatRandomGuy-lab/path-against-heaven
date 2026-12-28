"""The men's faces, straight from the owner's two sheets (ref/mature_1.png, mature_2.png), with their OWN outline, eye size and neck.
mature.py had shrunk them and drawn the cheeks out to our wide bald head; that looked goofy.  Only what the hair hides is filled in here: skull and ears of our head.
  true_heads.py [names]   -> art/raw/hd1/face_m_<name>-10.png (with alpha), cut with faces.py <name>-10 like the others"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw
import comfy
from mature_join import clean, g as gauss
R = comfy.RAW; W, H, AX = 1248, 1824, 648; SLIM = .95; TONE = np.array((238, 197, 171), np.float32); SHADE = np.array((186, 136, 110), np.float32); INK = np.array((34, 24, 28), np.float32); NECK = 212
#         face: (sheet, cell), or two of them: eyes, brows and nose of one, mouth and jaw of the other; slant of the eyes, grey brows
C = ["calm", "calm_mature", "calm_middle", "calm_old", "gentle", "gentle_mature", "gentle_middle", "gentle_old", "rough", "rough_mature", "rough_middle"]
FACE = {n: ((2, i), None, 0, 0) for i, n in enumerate(C)}
FACE.update(noble=((1, 4), (2, 0), -4, 0), noble_mature=((1, 5), None, -2, 0), noble_middle=((1, 10), None, -2, 0), noble_old=((1, 10), (2, 7), -2, 1), gentle_old=((1, 7), (2, 7), -4, 0),
            proud=((1, 0), (2, 8), 3, 0), proud_mature=((1, 2), None, 3, 0), proud_middle=((1, 6), None, 2, 0), proud_old=((1, 3), (2, 3), 2, 0),
            sharp=((1, 8), None, 4, 0), sharp_mature=((1, 1), None, 4, 0), sharp_middle=((1, 9), None, 3, 0), sharp_old=((1, 6), (2, 10), 4, 1),
            sly=((1, 4), (2, 1), 6, 0), sly_mature=((1, 8), (2, 1), 6, 0), sly_middle=((1, 6), (2, 9), 5, 0), sly_old=((2, 10), (2, 9), 5, 1), rough_old=((2, 6), (2, 3), 0, 1))
LOCK = {(1, 1): -1, (1, 7): -1, (1, 9): -1, (2, 1): -1, (2, 7): -1, (2, 9): -1, (2, 10): -1, (2, 3): 1}   # which brow and eye come from the other side, mostly because of a lock of hair
y, x = np.mgrid[0:H, 0:W].astype(np.float32); far = np.abs(x - AX); rows = np.arange(H)
def step(v, a, b): t = np.clip((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def take(a, sx, sy):
    sx, sy = np.asarray(sx, np.float32), np.asarray(sy, np.float32); sx = np.clip(sx, 0, W - 1.01); sy = np.clip(sy, 0, H - 1.01); i, j = sx.astype(int), sy.astype(int); p, q = (sx - i)[..., None], (sy - j)[..., None]
    return (a[j, i] * (1 - p) + a[j, i + 1] * p) * (1 - q) + (a[j + 1, i] * (1 - p) + a[j + 1, i + 1] * p) * q
def smooth(e, n): return np.convolve(np.pad(e, n, mode="edge"), np.ones(2 * n + 1) / (2 * n + 1), "valid")
def cell(s, i):
    im = Image.open(f"{R}/ref/mature_{s}.png").convert("RGB"); w, h = im.width / 6, im.height / 2; a, b = i % 6 * w, i // 6 * h
    return im.crop((int(a + 2), int(b + 2), int(a + w - 1), int(b + h - 1))).resize((W, H), Image.LANCZOS)
def chin(a, ax):
    """lower outline under each column, from the first dark line below the lip"""
    d = a[1125:1260].max(2) < 100; c = np.arange(-100, 101); v = d[:, ax + c]; q = np.where(v.any(0), 1125 + v.argmax(0), 0); return c, q
_done = {}
def face(s, i):
    """one face of a sheet, upright in the middle of our frame: picture and half width of every row"""
    if (s, i) in _done: return _done[s, i]
    im = cell(s, i); a = np.asarray(im).astype(np.float32); ax = AX
    for _ in range(3):   # the middle: halfway between the outlines of the jaw
        v = []
        for q in range(1060, 1130, 5):
            d = a[q].max(1) < 100; l = [k for k in range(110, 300) if d[ax - k]]; r = [k for k in range(110, 300) if d[ax + k]]
            if l and r: v.append((r[0] - l[0]) / 2)
        ax = int(round(ax + np.median(v)))
    a = np.asarray(im.transform((W, H), Image.AFFINE, (SLIM, 0, ax - AX * SLIM, 0, 1, 0), Image.BICUBIC)).astype(np.float32)
    f = f"{R}/cut/sheet_{s}_{i}.npy"   # only the face is sharpened, once
    if os.path.exists(f): a[600:1270, 330:966] = np.load(f)
    else: p = clean(a[600:1270, 330:966]); np.save(f, p.astype(np.float16)); a[600:1270, 330:966] = p
    a = a * (TONE / np.median(a[900:960, AX - 190:AX - 120].reshape(-1, 3), 0))
    own = {}
    for side in (-1, 1):
        e = np.zeros(H)
        for q in range(860, 1125):
            d = a[q].max(1) < 100; k = np.flatnonzero(d[AX + side * np.arange(150, 330)]); e[q] = 150 + k[0] if len(k) else 0
        own[side] = e
    c, low = chin(a, AX); ok = low > 0; tip = int(np.median(low[np.abs(c) < 20])); e = np.maximum(own[-1], own[1]); good = np.where((own[-1] > 0) & (own[1] > 0) & (np.abs(own[1] - own[-1]) < 16), (own[-1] + own[1]) / 2, e)
    pts = [(q, good[q]) for q in range(880, 1121, 8) if good[q] > 0]; pts = [p for k, p in enumerate(pts) if k == 0 or p[1] <= pts[k - 1][1] + 3]   # a jaw never widens on the way down
    q = [list(p) for p in pts]   # near the chin the neck or a lock can pass for the jaw: there it must go on narrowing as it did
    for k in range(6, len(q)):
        if q[k][0] > 1030: q[k][1] = min(q[k][1], q[k - 1][1] - .75 * (q[k - 6][1] - q[k - 1][1]) / 5)
    pts = [tuple(p) for p in q]
    for w in range(98, 0, -7):
        v = [low[c == t][0] for t in (-w, w) if low[c == t][0] > 1125]
        if v and max(v) > pts[-1][0]: pts.append((max(v), w * 1.))
    pts.append((tip + 1, 0.)); py, pw = np.array(pts).T; edge = np.interp(rows, py, pw); m = smooth(np.interp(rows, py[py <= 1130], pw[py <= 1130]), 9); t = np.clip((1118 - rows) / 20, 0, 1); edge = np.where(rows < 1125, m * t + edge * (1 - t), edge)
    edge[880:tip + 2] = np.minimum.accumulate(edge[880:tip + 2]); k = np.exp(-np.arange(-24, 25) ** 2 / 200.); sm = np.convolve(np.pad(edge, 24, mode="edge"), k / k.sum(), "valid"); t = np.clip((tip - 14 - rows) / 14, 0, 1); edge = sm * t + edge * (1 - t)
    edge[880:tip + 2] = np.minimum.accumulate(edge[880:tip + 2]); top = float(np.median(edge[900:915])); edge = np.minimum(np.where(rows < 905, top, edge), 292)
    # what a lock of hair hides comes from the other side
    flip = a[:, np.clip(2 * AX - np.arange(W), 0, W - 1)]
    if (s, i) in LOCK: m = (((x - AX) * LOCK[s, i] > 0) * step(far, 40, 56) * (1 - step(y, 800, 860)))[..., None]; a = a * (1 - m) + flip * m; flip = a[:, np.clip(2 * AX - np.arange(W), 0, W - 1)]
    for side in (-1, 1):
        short = ((edge - own[side] > 16) & (rows > 860) & (rows < 1125)).astype(float); short = smooth(np.convolve(short, np.ones(25), "same").clip(0, 1), 8); m = (((x - AX) * side > 0) * step(far, 170, 190) * short[:, None])[..., None]; a = a * (1 - m) + flip * m
    _done[s, i] = a, edge, tip; return _done[s, i]
_ear = []
def ears(o, al, edge):
    """the ears of the sheet, set against the cheek line of this face"""
    from ref_cells import whole
    from mature import grow, shrink, flood
    if not _ear:
        r = whole(2, 1); r = r * (TONE / np.median(r[900:960, AX - 190:AX - 120].reshape(-1, 3), 0)); d = r.max(2) < 100; p = [(q, 268 + np.flatnonzero(d[q, AX + 268:AX + 330])[0]) for q in range(800, 915, 5) if d[q, AX + 268:AX + 330].any()]; s = np.median([(v - p[0][1]) / (q - p[0][0]) for q, v in p[8:]]); c = np.median([v - s * q for q, v in p]); line = s * rows + c
        m = (r.max(2) > 95) & (r[..., 0] > r[..., 2] + 34) & (x - AX > line[:, None] + 6) & (x < AX + 420) & (y > 690) & (y < 965); m = shrink(grow(m, 17), 5) & (x - AX > line[:, None]); _ear.extend([r, m, line])
    r, m, line = _ear
    for side in (-1, 1):
        u = (x - AX) * side; src = AX + u - edge[:, None] + line[:, None]; k = take(m[..., None].astype(np.float32), src, y)[..., 0] * (u > edge[:, None] - 1) * (y > 692) * (y < 975); o = o * (1 - k[..., None]) + take(r, src, y) * k[..., None]; al = np.maximum(al, k)
    return o, al
JAW = (1, 0)
_skull = []
def skull():
    if not _skull: _skull.extend(_paint())
    return _skull[0].copy(), _skull[1]
def _paint():
    """our bald head: skin, ears and the outline above the jaw"""
    a = np.asarray(Image.open(f"{R}/face_m_calm-9.png").convert("RGB").resize((W, H))).astype(np.float32); green = a[..., 1] > a[..., [0, 2]].max(2) + 40; a = a * (TONE / np.median(a[560:620, AX - 100:AX + 100].reshape(-1, 3), 0)); a[(y > 600) & (y < 760) & (far < 262)] = TONE; return a, ~green
def lips(a): d = (a[1000:1110, AX - 95:AX + 96].max(2) < 125).sum(1); return 1000 + int(np.argmax(d))
def head(n):
    up, low, slant, grey = FACE[n]; u, edge, tip = face(*up)
    if low:
        l, edge, tip = face(*low); mu, ml = lips(u), lips(l); s = ml - mu; u = take(u, x, np.interp(y, [0, 860, ml, H], [0, 860, mu, H])); cut = ml - 62   # the nose goes down to the right place
        line = np.where(far < 70, cut, np.maximum(cut - (far - 70) * 1.5, 880)); m = (1 - step(y, line - 7, line + 7)) * (1 - step(far, 214, 236)); m = np.where(y < 860, 1 - step(far, 236, 256), m)[..., None]; a = l * (1 - m) + u * m
    else: a = u
    if slant: b = step(y, 640, 700) * (1 - step(y, 830, 890)) * (1 - step(far, 215, 265)); a = take(a, x, y + b * slant * (np.clip(far, 0, 220) - 120) / 100)
    if grey: lum = a.mean(2); k = np.clip((128 - lum) / 40, 0, 1) * step(y, 640, 660) * (1 - step(y, 748, 758)) * (far < 252); v = np.array((166, 164, 168), np.float32) + (lum[..., None] - 45) * .9; a = a * (1 - k[..., None]) + v * k[..., None]
    if JAW != (1, 0):   # another jaw: wider or slimmer, longer or shorter (true_women.py); the neck does not move
        wide = 1 + (JAW[0] - 1) * step(rows.astype(np.float32), 900, 1060); sy = np.interp(rows, [0, 880, 1040 + JAW[1] * .4, tip + JAW[1], tip + JAW[1] + 60, H], [0, 880, 1040, tip, tip + 60, H]); a = take(a, AX + (x - AX) / wide[:, None], sy[:, None] + 0 * x); edge = np.interp(sy, rows, edge) * wide; tip = tip + JAW[1]
    base, solid = skull(); d = base.max(2) < 110; wall = np.zeros(H)   # the line between cheek and ear on our head; the jaw starts from it
    for q in range(780, 925): v = [np.flatnonzero(d[q, AX + s * np.arange(256, 312)]) for s in (-1, 1)]; wall[q] = 256 + np.median([z[0] for z in v if len(z)]) if any(len(z) for z in v) else 0
    q = np.flatnonzero(wall); wall = smooth(np.interp(rows, q, wall[q]), 12); edge = np.where(rows < 935, edge[935] + (935 - np.maximum(rows, 720)) * .13, edge)   # down from the temple in one line
    o = base.copy(); o[(y > 600) & (y < 1010)] = TONE; o[(y < 700) & (y > 600)] = base[(y < 700) & (y > 600)]; al = (solid & (y < 700)) | ((y > 600) & (y < 1010) & (far < edge[:, None]))
    # neck: lit, with the shadow of the chin
    neck = (y > 1000) & (y < 1640) & (far < NECK + 34 * step(y, 1290, 1640)); curve = 1352 - (far / 150) ** 2 * 70; k = step(y, curve - 2, curve + 2)[..., None]; k = np.maximum(k, step((x - AX) - 60 - (y - 1130) * -.55, 60, 64)[..., None] * (x > AX)[..., None]); o[neck] = (SHADE * (1 - k) + TONE * k)[neck]; 
    for sd, x0, y0, x1, y1 in ((-1, 150, 1150, 58, 1400), (1, 128, 1200, 50, 1400)):   # the two tendons
        t = np.clip((y - y0) / (y1 - y0), 0, 1); ln = neck & (y > y0) & (y < y1) & (np.abs((x - AX) * sd - (x0 + (x1 - x0) * t)) < 2.6 * np.sin(np.pi * np.clip(t, .05, .95)) + .6); o[ln] = o[ln] * np.array((.82, .74, .70))
    rim = neck & (far > NECK + 34 * step(y, 1290, 1640) - 6); o[rim] = INK; al |= neck
    inside = (y > 600) & (y < tip + 4); w = edge[:, None]
    # hair at the temples is not ours: there the skin is plain; from the ears down the face keeps its own line
    ink = a.max(2) < 135; hair = np.zeros((H, W)); lim = np.interp(rows, [600, 690, 760, 850, 905, 940], [190, 246, 256, 262, 268, 400])[:, None]
    m = np.where(y < 940, 1 - step(far, lim - 8, lim + 8), 1.) * step(y, 632, 652)
    if n.endswith(("_middle", "_old")) and up not in LOCK: m = np.maximum(m, step(y, 540, 565) * (1 - step(far, 165, 190)) * (y < 660))   # lines of the forehead
    m = m * (far <= w); a = np.where((far > w - 9)[..., None] & (y > 860)[..., None], np.where(ink[..., None], TONE, a), a); skin = np.where((far < w)[..., None] & inside[..., None], TONE, o)
    o = np.where(inside[..., None] & (far < w)[..., None], skin * (1 - m[..., None]) + a * m[..., None], o); al |= inside & (far < w)
    # the outline
    S = 2; q = Image.new("L", (W * S, H * S)); d = ImageDraw.Draw(q); ys = [t for t in range(740, tip + 1, 3)]; pl = [(AX - edge[t], t) for t in ys] + [(AX, tip + 1)] + [(AX + edge[t], t) for t in ys[::-1]]; d.line([(p[0] * S, p[1] * S) for p in pl], fill=255, width=15, joint="curve"); ln = np.asarray(q.resize((W, H), Image.LANCZOS)).astype(np.float32)[..., None] / 255
    temple = (y > 685) & (y < 860) & (far > edge[:, None]) & (far < edge[:, None] + 46 - np.maximum(y - 780, 0) * .4); o[temple] = SHADE; al |= temple   # between hair and ear
    ln *= step(y, 748, 800)[..., None]   # fades in under the hair
    o, al = ears(o, gauss(al.astype(np.float32), .9), edge); o = o * (1 - ln) + INK * ln; al = np.maximum(al, ln[..., 0]); return np.dstack([o, al * 255]).clip(0, 255), edge, tip
if __name__ == "__main__":
    for n in sys.argv[1:] or FACE: o, e, t = head(n); Image.fromarray(o.astype("uint8")).save(f"{R}/face_m_{n}-10.png"); print(n, "chin", t, "jaw", [int(e[q]) for q in (900, 1000, 1100)], flush=True)
