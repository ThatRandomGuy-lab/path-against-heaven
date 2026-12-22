#!/usr/bin/env python3
"""Draws the light and air parts of the scene kit (DESIGN/33): no painting needed, no Buzz.
  python3 tools/scene_kit/fx.py [name ...]   -> project/art/scene/fx_*.png
Falling and rising things (snow, embers, leaves) join at all four edges, because the game rolls them endlessly."""
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "project", "art", "scene")


def save(name, rgb, al):
    h, w = al.shape
    rgb = np.broadcast_to(np.asarray(rgb, np.float32), (h, w, 3)) if np.asarray(rgb).ndim == 1 else rgb
    Image.fromarray(np.dstack([np.clip(rgb, 0, 255), np.clip(al, 0, 1) * 255]).astype(np.uint8), "RGBA").save(os.path.join(OUT, name + ".png"), optimize=True)
    print(name, w, h)


def grid(w, h):
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    return x, y


def clouds(w, h, seed, size, octaves=5, stretch=2.5):
    """Soft noise between 0 and 1 that joins left and right."""
    r = np.random.default_rng(seed)
    out = np.zeros((h, w), np.float32)
    amp = 1.0
    for o in range(octaves):
        n = r.random((h, w)).astype(np.float32)
        s = size / 2 ** o
        g = ndi.gaussian_filter(n, (s / stretch, s), mode=("reflect", "wrap"))
        g = (g - g.min()) / (g.max() - g.min())
        out += g * amp
        amp *= 0.5
    return (out - out.min()) / (out.max() - out.min())


def glow():
    x, y = grid(512, 512)
    d = np.hypot(x - 256, y - 256) / 256
    save("fx_glow", [255, 255, 255], np.clip(1 - d, 0, 1) ** 2.2)


def shadow():
    x, y = grid(512, 128)
    d = np.hypot((x - 256) / 256, (y - 64) / 64)
    save("fx_shadow", [14, 12, 24], np.clip(1.15 - d, 0, 1) ** 1.3 * 0.9)


def haze():
    x, y = grid(64, 256)
    save("fx_haze", [255, 255, 255], np.exp(-((y - 128) / 52) ** 2) * np.clip(np.minimum(y, 255 - y) / 30, 0, 1))


def dark():
    x, y = grid(64, 256)
    save("fx_dark", [10, 9, 20], (y / 255) ** 1.4)


def mist():
    w, h = 1216, 420
    x, y = grid(w, h)
    n = clouds(w, h, 5, 120)
    band = np.exp(-((y - 230) / 95) ** 2)
    a = np.clip((n - 0.33) * 1.9, 0, 1) * band
    a *= np.clip(np.minimum(y, h - 1 - y) / 50, 0, 1) * np.clip(np.minimum(x, w - 1 - x) / 180, 0, 1)
    save("fx_mist", [255, 255, 255], a ** 1.1 * 0.95)


def room():
    """The dark corners of a room, with the light in the upper middle."""
    x, y = grid(340, 497)
    d = np.hypot((x - 170) / 200, (y - 190) / 320)
    save("fx_room", [12, 9, 20], np.clip((d - 0.42) * 1.15, 0, 0.88))


def fall():
    """Falling water; joins above and below."""
    w, h = 300, 700
    r = np.random.default_rng(17)
    n = ndi.gaussian_filter(r.random((h, w)).astype(np.float32), (46, 2.2), mode="wrap")
    m = ndi.gaussian_filter(r.random((h, w)).astype(np.float32), (90, 7), mode="wrap")
    n, m = [(q - q.min()) / (q.max() - q.min()) for q in (n, m)]
    v = np.clip((n * 0.65 + m * 0.6 - 0.42) * 2.6, 0, 1)
    v = np.floor(v * 4) / 4 * 0.6 + v * 0.4
    x, y = grid(w, h)
    edge = np.clip(np.minimum(x, w - 1 - x) / 26, 0, 1)
    c = np.array([120, 176, 205]) * (1 - v[..., None]) + np.array([246, 252, 255]) * v[..., None]
    save("fx_fall", c, edge * (0.72 + 0.28 * v))


def smoke():
    w, h = 420, 900
    x, y = grid(w, h)
    n = clouds(w, h, 9, 60, 5, 0.8)
    t = 1 - y / h                                   # 0 at the foot
    mid = 210 + np.sin(t * 5.2) * 46 * t + np.sin(t * 11) * 14 * t
    wide = 20 + 130 * t ** 0.8
    a = np.exp(-((x - mid) / wide) ** 2 * 1.4) * np.clip((n - 0.3) * 2.2, 0, 1)
    a *= np.clip(t * 9, 0, 1) * np.clip((1 - t) * 2.4, 0, 1)
    shade = 120 + 110 * ndi.gaussian_filter(n, 3)
    save("fx_smoke", np.dstack([shade] * 3), ndi.gaussian_filter(a, 1.5) * 0.9)


def rays():
    w, h = 1024, 900
    x, y = grid(w, h)
    ang = np.arctan2(x - 512, y + 60)
    r = np.random.default_rng(3)
    a = np.zeros((h, w), np.float32)
    for _ in range(15):
        m, s = r.uniform(-0.85, 0.85), r.uniform(0.012, 0.055)
        a += np.exp(-((ang - m) / s) ** 2) * r.uniform(0.3, 0.8)
    a = np.clip(a, 0, 1) * np.clip(1 - y / h, 0, 1) ** 1.2 * np.clip(1.1 - np.abs(ang) / 0.95, 0, 1)
    save("fx_rays", [255, 255, 255], a)


def beam():
    """Light through a small window: from the upper right to the floor on the left."""
    w, h = 700, 800
    x, y = grid(w, h)
    t = y / h
    left = 420 - 400 * t
    right = 560 - 190 * t
    a = np.clip((x - left) / 14, 0, 1) * np.clip((right - x) / 14, 0, 1) * (0.62 - 0.45 * t)
    save("fx_beam", [255, 255, 255], ndi.gaussian_filter(a, 2))


def sunburst():
    w = 1000
    x, y = grid(w, w)
    dx, dy = x - 500, y - 500
    d = np.hypot(dx, dy) / 500
    ang = np.arctan2(dy, dx)
    r = np.random.default_rng(8)
    a = np.zeros((w, w), np.float32)
    for i in range(40):
        m = i / 40 * 2 * np.pi - np.pi + r.uniform(-0.05, 0.05)
        dd = np.abs(np.angle(np.exp(1j * (ang - m))))
        a = np.maximum(a, np.clip(1 - dd / r.uniform(0.012, 0.035), 0, 1) * np.clip(1 - d / r.uniform(0.6, 1.0), 0, 1))
    save("fx_sunburst", [255, 255, 255], np.clip(ndi.gaussian_filter(a, 1.2) * 0.8 + np.clip(1 - d * 1.6, 0, 1) ** 2, 0, 1))


def dots(name, w, h, n, seed, small, big, col, star=False, streak=1.0):
    r = np.random.default_rng(seed)
    a = np.zeros((h, w), np.float32)
    k = np.zeros((h, w), np.float32)
    for i in range(n):
        cx, cy, s = r.uniform(0, w), r.uniform(0, h), small + (big - small) * r.random() ** 4
        rad = int(s * 6 * max(1, streak)) + 3
        ys, xs = np.arange(int(cy) - rad, int(cy) + rad + 1), np.arange(int(cx) - rad, int(cx) + rad + 1)
        dx, dy = np.meshgrid(xs - cx, ys - cy)
        v = np.clip(1.4 - np.hypot(dx, dy / streak) / s, 0, 1)
        v = np.maximum(v, 0.35 * np.exp(-(np.hypot(dx, dy / streak) / (s * 2.2)) ** 2))
        if star and s > (small + big) * 0.45:
            v = np.maximum(v, np.clip(1 - np.abs(dx) / (s * 5), 0, 1) * np.clip(1 - np.abs(dy) / (s * 0.5), 0, 1))
            v = np.maximum(v, np.clip(1 - np.abs(dy) / (s * 5), 0, 1) * np.clip(1 - np.abs(dx) / (s * 0.5), 0, 1))
        v = v * r.uniform(0.45, 1.0)
        ix = np.ix_(ys % h, xs % w)
        a[ix] = np.maximum(a[ix], v)
    save(name, col, a)


def leaves():
    from PIL import ImageDraw
    w, h, z = 800, 900, 3
    r = np.random.default_rng(12)
    im = Image.new("RGBA", (w * z, h * z), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im)
    for _ in range(24):
        cx, cy, s, a = r.uniform(30, w - 30), r.uniform(30, h - 30), r.uniform(6, 13), r.uniform(0, 6.28)
        thin = r.uniform(0.25, 0.6)
        pts = []
        for i in range(24):
            q = i / 24 * 2 * np.pi
            px, py = np.cos(q) * s * (1 + 0.25 * np.cos(q)), np.sin(q) * s * thin * (1 - 0.35 * np.cos(q))
            pts.append(((cx + px * np.cos(a) - py * np.sin(a)) * z, (cy + px * np.sin(a) + py * np.cos(a)) * z))
        v = r.uniform(0.75, 1.0)
        dr.polygon(pts, fill=(int(255 * v), int(255 * v), int(255 * v), 235), outline=(60, 50, 50, 255), width=3)
        dr.line([((cx - np.cos(a) * s * 0.8) * z, (cy - np.sin(a) * s * 0.8) * z), ((cx + np.cos(a) * s * 1.1) * z, (cy + np.sin(a) * s * 1.1) * z)], fill=(110, 95, 95, 200), width=3)
    im = im.convert("RGBa").resize((w, h), Image.LANCZOS).convert("RGBA")
    im.save(os.path.join(OUT, "fx_leaves.png"), optimize=True)
    print("fx_leaves", w, h)


def bolt(pts, r, spread, depth):
    """Breaks a line in the middle again and again."""
    for _ in range(depth):
        new = [pts[0]]
        for p, q in zip(pts, pts[1:]):
            l = np.hypot(q[0] - p[0], q[1] - p[1])
            n = np.array([-(q[1] - p[1]), q[0] - p[0]]) / max(l, 1e-3)
            m = (np.array(p) + q) / 2 + n * r.normal(0, spread) * l
            new += [tuple(m), q]
        pts = new
    return pts


def lightning():
    from PIL import ImageDraw
    w, h = 460, 1000
    r = np.random.default_rng(21)
    im = Image.new("L", (w * 2, h * 2), 0)
    dr = ImageDraw.Draw(im)
    main_ = bolt([(260, 0), (210, 480), (240, 1000)], r, 0.13, 6)
    dr.line([(x * 2, y * 2) for x, y in main_], fill=255, width=12, joint="curve")
    for _ in range(9):
        i = int(r.integers(8, len(main_) - 20))
        x, y = main_[i]
        s = r.choice([-1, 1])
        b = bolt([(x, y), (x + s * r.uniform(60, 190), y + r.uniform(60, 210))], r, 0.16, 5)
        dr.line([(p * 2, q * 2) for p, q in b], fill=int(r.uniform(150, 230)), width=int(r.integers(3, 6)), joint="curve")
    core = np.asarray(im.resize((w, h), Image.LANCZOS)).astype(np.float32) / 255
    halo = ndi.gaussian_filter(core, 9) * 2.4 + ndi.gaussian_filter(core, 28) * 2.2
    a = np.clip(core + halo * 0.7, 0, 1)
    k = np.clip(core * 1.3, 0, 1)[..., None]
    save("fx_lightning", np.array([150, 170, 255]) * (1 - k) + 255 * k, a)


def crack():
    """The wound in the sky, Tianhen: a long jagged white opening."""
    from PIL import ImageDraw
    w, h = 1400, 560
    r = np.random.default_rng(33)
    im = Image.new("L", (w * 2, h * 2), 0)
    dr = ImageDraw.Draw(im)
    mid = bolt([(10, 400), (420, 270), (840, 300), (1390, 120)], r, 0.085, 5)
    n = len(mid)
    up, dn = [], []
    for i, (x, y) in enumerate(mid):
        t = np.sin(np.pi * i / (n - 1)) ** 0.8
        up.append((x * 2, (y - t * r.uniform(26, 62)) * 2))
        dn.append((x * 2, (y + t * r.uniform(24, 66)) * 2))
    dr.polygon(up + dn[::-1], fill=255)
    for _ in range(18):
        i = int(r.integers(6, n - 6))
        x, y = mid[i]
        s = r.choice([-1, 1])
        b = bolt([(x, y), (x + r.uniform(-90, 90), y + s * r.uniform(60, 210))], r, 0.14, 4)
        for j in range(len(b) - 1):
            dr.line([(b[j][0] * 2, b[j][1] * 2), (b[j + 1][0] * 2, b[j + 1][1] * 2)], fill=235, width=max(2, int(13 * (1 - j / len(b)))))
    core = np.asarray(im.resize((w, h), Image.LANCZOS)).astype(np.float32) / 255
    halo = ndi.gaussian_filter(core, 7) * 1.3 + ndi.gaussian_filter(core, 34) * 1.5
    e = np.clip(np.minimum(grid(w, h)[0], w - 1 - grid(w, h)[0]) / 60, 0, 1)
    a = np.clip(core + halo * 0.62, 0, 1) * e * np.clip(np.minimum(grid(w, h)[1], h - 1 - grid(w, h)[1]) / 40, 0, 1)
    k = np.clip(core * 1.2, 0, 1)[..., None]
    save("fx_crack", np.array([165, 205, 255]) * (1 - k) + 255 * k, a)


def rune():
    """A circle of signs on the ground (drawn round; the scene presses it flat)."""
    from PIL import ImageDraw
    w = 900
    z = 2
    im = Image.new("L", (w * z, w * z), 0)
    dr = ImageDraw.Draw(im)
    c = w * z / 2
    def ring(r, t):
        dr.ellipse([c - r * z, c - r * z, c + r * z, c + r * z], outline=255, width=t * z)
    for r, t in [(430, 7), (408, 3), (330, 4), (318, 2), (170, 5), (70, 4)]:
        ring(r, t)
    for i in range(8):   # the eight trigrams
        q = i / 8 * 2 * np.pi
        for j in range(3):
            rr = 350 + j * 20
            broken = (i >> j) & 1
            tx, ty = -np.sin(q), np.cos(q)
            px, py = c + np.cos(q) * rr * z, c + np.sin(q) * rr * z
            for a0, a1 in ([(-42, -8), (8, 42)] if broken else [(-42, 42)]):
                dr.line([(px + tx * a0 * z, py + ty * a0 * z), (px + tx * a1 * z, py + ty * a1 * z)], fill=255, width=9 * z)
    for i in range(8):
        q, q2 = i / 8 * 2 * np.pi + np.pi / 8, (i + 3) / 8 * 2 * np.pi + np.pi / 8
        dr.line([(c + np.cos(q) * 318 * z, c + np.sin(q) * 318 * z), (c + np.cos(q2) * 318 * z, c + np.sin(q2) * 318 * z)], fill=230, width=3 * z)
    core = np.asarray(im.resize((w, w), Image.LANCZOS)).astype(np.float32) / 255
    save("fx_rune", [255, 255, 255], np.clip(core + ndi.gaussian_filter(core, 7) * 1.1, 0, 1))


ALL = {"glow": glow, "shadow": shadow, "haze": haze, "dark": dark, "mist": mist, "smoke": smoke, "room": room, "fall": fall, "rays": rays, "beam": beam, "sunburst": sunburst,
       "stars": lambda: dots("fx_stars", 1216, 760, 330, 4, 0.7, 2.6, [255, 255, 255], star=True),
       "snow": lambda: dots("fx_snow", 900, 1000, 300, 6, 1.3, 5.5, [255, 255, 255]),
       "embers": lambda: dots("fx_embers", 800, 1000, 90, 7, 1.2, 3.6, [255, 176, 70], streak=1.5),
       "leaves": leaves, "lightning": lightning, "crack": crack, "rune": rune}

if __name__ == "__main__":
    for k in sys.argv[1:] or ALL:
        ALL[k]()
