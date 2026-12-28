"""Puts the drawn eyes, brows, nose and mouth of the sheet, sharpened, on the painted head. mature_join.py <face>-<take> ...  -> take 9"""
import sys
import numpy as np
from PIL import Image
import comfy
R = comfy.RAW; AX = 648
def g(a, s):
    k = int(s * 3 + 1); w = np.exp(-np.arange(-k, k + 1) ** 2 / (2 * s * s)).astype(np.float32); w /= w.sum()
    for ax in (0, 1): p = np.pad(a, [(k, k) if v == ax else (0, 0) for v in range(a.ndim)], mode="edge"); n = a.shape[ax]; a = sum(w[q] * np.take(p, range(q, q + n), ax) for q in range(2 * k + 1))
    return a
def crisp(a, n=26):
    """shock filter: soft enlarged edges become clean drawn lines, flat colour stays flat"""
    a = g(a.astype(np.float32), 1.6)
    for _ in range(n):
        l = a @ np.array((.3, .59, .11), np.float32); s = g(l, 2.2); gy, gx = np.gradient(s); gyy, gyx = np.gradient(gy); _, gxx = np.gradient(gx); e = np.tanh((gx * gx * gxx + 2 * gx * gy * gyx + gy * gy * gyy) / (gx * gx + gy * gy + 1e-3) * 1.6)[..., None]
        up, dn, lf, rt = (np.roll(a, k, ax) for k, ax in ((1, 0), (-1, 0), (1, 1), (-1, 1))); minmod = lambda p, q: np.where(p * q > 0, np.sign(p) * np.minimum(np.abs(p), np.abs(q)), 0); m = np.sqrt(minmod(a - up, dn - a) ** 2 + minmod(a - lf, rt - a) ** 2); a = a - .45 * e * m
    return a
def clean(a):
    """no pale rim beside the lines (the whites of the eyes stay), lines sharpened, then their steps smoothed"""
    skin = np.median(a[340:400, 158:218].reshape(-1, 3), 0); lum = a.mean(2); warm = a[..., 0] - a[..., 2] > 22
    rim = (warm & (lum > skin.mean() + 3))[..., None]; a = np.where(rim, np.minimum(a, skin + 2), a)
    return g(crisp(a, 14), .9)
def dots(o):
    """single dark specks on the skin (ends of hair, moles nobody asked for) become skin"""
    o = o.copy(); y0, y1, x0, x1 = 560, 1120, AX - 262, AX + 263; d = o[y0:y1, x0:x1].max(2) < 105; d[870 - y0:] = False; seen = np.zeros(d.shape, bool); H, W = d.shape
    for sy, sx in zip(*np.where(d)):
        if seen[sy, sx]: continue
        heap, got = [(sy, sx)], []; seen[sy, sx] = True
        while heap:
            q, w = heap.pop(); got.append((q, w))
            for a, b in ((q - 1, w), (q + 1, w), (q, w - 1), (q, w + 1)):
                if 0 <= a < H and 0 <= b < W and d[a, b] and not seen[a, b]: seen[a, b] = True; heap.append((a, b))
        g_ = np.array(got); (ya, xa), (yb, xb) = g_.min(0), g_.max(0)
        if len(got) > 330 or max(yb - ya, xb - xa) > 26 or (abs((xa + xb) / 2 + x0 - AX) < 60 and ya + y0 > 860): continue   # nostrils and lines stay
        cy, cx = (ya + yb) / 2 + y0, (xa + xb) / 2 + x0; r = max(yb - ya, xb - xa) / 2 + 6; yy, xx = np.mgrid[int(cy - r - 9):int(cy + r + 10), int(cx - r - 9):int(cx + r + 10)]; dist = np.hypot(yy - cy, xx - cx); part = o[yy, xx]; ring = part[(dist > r) & (dist < r + 7)]
        if (ring.max(1) < 150).mean() > .24 or (ring.min(1) > 205).mean() > .1: continue   # part of an eye or a brow
        k = np.clip((r + 2 - dist) / 4, 0, 1)[..., None]; o[yy, xx] = part * (1 - k) + np.median(ring, 0) * k
    return o
def one_jaw(o):
    """going down each column, the first dark line is the jaw; a second one below it becomes neck, or backdrop beside the neck"""
    dark = o.max(2) < 120; neck = np.median(o[1236:1262, AX - 40:AX + 40].reshape(-1, 3), 0); green = np.median(o[1000:1100, 60:160].reshape(-1, 3), 0); o = o.copy()
    for x in range(AX - 232, AX + 233):
        c = dark[:, x]; top = int(np.interp(abs(x - AX), [0, 112, 150, 232], [1130, 1112, 1070, 985])); run = np.where(c[top:1235])[0] + top   # below the mouth
        if not len(run): continue
        end = run[0]
        while c[end]: end += 1
        if end - run[0] > 40: continue
        low = end + 1; stop = 1228; second = np.where(c[low:stop])[0]
        if len(second): o[low + 1:low + second[-1] + 5, x] = neck if abs(x - AX) < 168 else green
    return o
def join(name):
    n = name.rsplit("-", 1)[0]; p = np.asarray(Image.open(f"{R}/face_{name}.png").convert("RGB")).astype(np.float32); s = np.asarray(Image.open(f"{R}/guides/mature_{n[2:]}.png").convert("RGB")).astype(np.float32); H, W = p.shape[:2]
    c = s.copy(); c[560:1260, 340:960] = clean(s[560:1260, 340:960]); y, x = np.mgrid[0:H, 0:W].astype(np.float32); far = np.abs(x - AX)
    if n == "m_gentle_old":   # nearly closed eyes: those of the painting, with an iris that can be seen
        q = p * (np.median(c[900:960, AX - 150:AX - 90].reshape(-1, 3), 0) / np.median(p[900:960, AX - 150:AX - 90].reshape(-1, 3), 0)); u = np.clip((846 - y) / 34, 0, 1)[..., None] * (y > 560)[..., None]; c = c * (1 - u) + q * u; d = np.hypot((x - 497) / 21, (y - 757) / 17); l = c.mean(2); hit = (d < 1) & (l < 150); ring = np.clip(1.15 - np.abs(d - .62) * .5, .6, 1.2)[..., None]; c = np.where((hit & (d > .36))[..., None], np.array((122, 74, 36), np.float32) * ring, c); c[hit & (d <= .36)] = (26, 16, 14)
    if n in ("m_rough", "m_rough_mature", "m_gentle_old"):   # one side of brow and eye is clean: it serves for both
        k = np.clip((far - np.interp(y, [764, 782], [5, 60])) / 12, 0, 1) * np.clip((y - 600) / 20, 0, 1) * np.clip((872 - y) / 24, 0, 1) * (x > AX); c = c * (1 - k[..., None]) + c[:, np.clip(2 * AX - np.arange(W), 0, W - 1)] * k[..., None]
    half = np.interp(np.arange(H), [600, 640, 900, 1020, 1100, 1160, 1185], [215, 236, 232, 176, 128, 84, 40])[:, None]; m = np.clip((half - far) / 16, 0, 1) * np.clip((y - 632) / 24, 0, 1) * np.clip((1180 - y) / 16, 0, 1)
    lit = lambda a: np.median(a[900:960, AX - 150:AX - 90].reshape(-1, 3), 0); p2 = p * np.where(((p[..., 0] > p[..., 2] + 14) & (p[..., 0] > p[..., 1]) & (y < 1215) & (far < 330))[..., None], lit(c) / lit(p), 1)
    o = p2 * (1 - m[..., None]) + c * m[..., None]; o = dots(o)
    if n in ("m_calm", "m_gentle"): o = one_jaw(o)   # only these two were drawn with a second line under the jaw
    Image.fromarray(o.clip(0, 255).astype("uint8")).save(f"{R}/face_{n}-9.png"); print(n, "joined")
if __name__ == "__main__": [join(v) for v in sys.argv[1:]]
