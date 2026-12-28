"""Bevels and engraves the flat blades of the sword and saber guides, a pattern for every element, so that they are not painted as plain colour.
Writes guides/combo_<form>_<element>_cut.png, which sets.py prefers. Run after sets.py guides."""
import sys
import numpy as np
from PIL import Image, ImageFilter
import comfy, sets
G = comfy.RAW + "/guides"
KIND = {"none": "cloud", "fire": "flame", "water": "wave", "wood": "vein", "metal": "scale", "earth": "cell", "ice": "cell", "lightning": "bolt", "wind": "wave", "blood": "vein", "poison": "scale", "dark": "flame", "light": "cloud", "illusion": "scale"}
def noise(h, w, ky, kx, r): return np.asarray(Image.fromarray(r.integers(0, 256, (h // ky + 2, w // kx + 2), "uint8")).resize((w, h), Image.BICUBIC)).astype(np.float32) / 255
def line(f, w): return np.clip(1.4 - np.abs(f) / w, 0, 1)
def pattern(kind, h, w, r):
    y, x = np.mgrid[0:h, 0:w].astype(np.float32); y -= h / 2
    if kind in ("wave", "scale"):   # overlapping arcs in rows
        R = 34 if kind == "wave" else 24; o = np.zeros((h, w), np.float32); done = np.zeros((h, w), bool)
        for j in range(int(h / R) + 3, -1, -1):
            cy = -h / 2 + j * R * .5; cx = np.round((x - (j % 2) * R) / (2 * R)) * 2 * R + (j % 2) * R; d = np.hypot(x - cx, y - cy); inside = (d < R) & (y < cy + 1) & ~done; v = np.maximum(line(d - R * .94, 2.4), line(d - R * .55, 1.6)); o[inside] = v[inside]; done |= inside
        return o
    if kind == "vein": n = noise(h, w, 26, 80, r) + .5 * noise(h, w, 12, 34, r); return np.maximum(line((n * 5) % 1 - .5, .09), line(y - 7 * np.sin(x / 46), 3))
    if kind == "flame": n = noise(h, w, 34, 60, r); f = (y / 26 + 2.2 * n + np.sin(x / 38) * .8); return line(f % 1 - .5, .1)
    if kind == "lattice": return np.maximum(np.maximum(line((x + y * 1.6) % 58 - 29, 2), line((x - y * 1.6) % 58 - 29, 2)), line(np.hypot((x + 29) % 58 - 29, y) - 8, 2))
    if kind == "bolt": z = np.abs((x / 44) % 2 - 1) * 34 - 17; return np.maximum(line(y - z, 3.4), np.maximum(line(y + z * .6 - 16, 1.8), line(y + z * .6 + 16, 1.8)))
    if kind == "cell":
        p = np.stack([r.random(90) * w, (r.random(90) - .5) * 150], 1); d = np.full((2, h, w), 1e9, np.float32)
        for a, b in p: q = np.hypot((x - a) * .8, y - b); near = q < d[0]; d[1] = np.where(near, d[0], np.minimum(d[1], q)); d[0] = np.where(near, q, d[0])
        return line(d[1] - d[0], 3)
    u, v = (x % 92) - 46, y; a = np.arctan2(v, u); q = np.hypot(u, v * 1.2); return np.maximum(line((q / 11 - a / (2 * np.pi)) % 1 - .5, .13) * (q < 25), line(np.abs(y) - 27, 1.8))   # cloud scrolls
def cut(f, e):
    a = np.asarray(Image.open(f"{G}/combo_{f}_{e}.png").convert("RGB")).astype(np.float32); c, dark = (np.array(v, np.float32) for v in sets.EL[e][:2]); h, w = a.shape[:2]
    m = (np.abs(a - c).max(2) < 14) | (np.abs(a - dark).max(2) < 14); m[:, :440] = False; r = np.random.default_rng(5); rows = np.where(m.any(0))[0]
    if len(rows) < 200: print(f, e, "no blade found"); return
    lo = np.array([np.argmax(m[:, i]) if m[:, i].any() else 0 for i in range(w)]); hi = np.array([h - 1 - np.argmax(m[::-1, i]) if m[:, i].any() else 1 for i in range(w)]); y, x = np.mgrid[0:h, 0:w].astype(np.float32); t = (y - lo) / np.maximum(hi - lo, 1); mid = (lo + hi) / 2
    k = np.clip(np.minimum(t, 1 - t) / .2, 0, 1); sheen = .62 + .5 * np.exp(-((t - .3) / .16) ** 2) + .16 * np.sin(x / 90 + t * 3); bevel = np.where(k < 1, np.where(t < .5, 1.28, .74), sheen); ridge = line(k - .98, .07)
    px = pattern(KIND.get(e, "cloud"), h, w, r); gy = np.clip(np.round(y - mid[None] + h / 2), 0, h - 1).astype(int); p = px[gy, x.astype(int)] * (k >= 1); low = np.roll(p, 2, 0) * (1 - p)
    col = c * bevel[..., None]; col = col * (1 - .75 * p[..., None]) + dark * .55 * .75 * p[..., None]; col += (np.minimum(255, c * 1.25 + 30) - col) * (.38 * low + .4 * ridge)[..., None]
    ink = a.max(2) < 60; o = np.where((m & ~ink)[..., None], col, a); Image.fromarray(o.clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(.8)).save(f"{G}/combo_{f}_{e}_cut.png")
if __name__ == "__main__": [cut(f, e) for f in ("sword", "saber") for e in sets.EL if not sys.argv[1:] or e in sys.argv[1:]]
