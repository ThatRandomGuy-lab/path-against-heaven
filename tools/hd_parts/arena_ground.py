"""Drawn guides for the fight floors (arena.py floor_*): they repeat without a seam and nothing stands in the middle. Also stone grain for the rings."""
import os, numpy as np
from PIL import Image, ImageDraw, ImageFilter
import comfy
N = 1024; G = os.path.join(comfy.RAW, "guides")
def noise(seed, lo, hi, n=N):   # periodic noise with details between lo and hi waves per picture, 0..1 by rank
    r = np.random.default_rng(seed); f = np.hypot(np.fft.fftfreq(n)[:, None], np.fft.fftfreq(n)[None]) * n; a = np.fft.ifft2(np.fft.fft2(r.normal(size=(n, n))) * ((f >= lo) & (f <= hi)) / np.maximum(f, 1) ** 1.1).real
    a = a / a.std(); return 1 / (1 + np.exp(-1.7 * a))
def slabs(seed, k, warp=26):   # periodic irregular stones: distance to the nearest joint, number of the stone
    r = np.random.default_rng(seed); s = int(round(k ** .5)); p = np.array([((i + .5 + (.25 if j % 2 else -.25) + r.uniform(-.3, .3)) / s, (j + .5 + r.uniform(-.3, .3)) / s) for i in range(s) for j in range(s)]) * N
    y, x = np.mgrid[0:N, 0:N].astype(np.float32); x = x + (noise(seed + 1, 2, 14) - .5) * warp * 2; y = y + (noise(seed + 2, 2, 14) - .5) * warp * 2; best = np.full((N, N), 1e9, np.float32); two = best.copy(); who = np.zeros((N, N), int)
    for i, (a, b) in enumerate(p):
        dx = np.abs(x - a) % N; dy = np.abs(y - b) % N; d = np.hypot(np.minimum(dx, N - dx), np.minimum(dy, N - dy)); near = d < best; two = np.where(near, best, np.minimum(two, d)); who = np.where(near, i, who); best = np.minimum(best, d)
    return two - best, who, r.uniform(-1, 1, len(p))
mix = lambda a, b, k: a * (1 - k[..., None]) + b * k[..., None]
C = lambda *v: np.ones((N, N, 3), np.float32) * np.array(v, np.float32)
def stone(seed, k, body, joint, gap, vary=16):
    d, who, tone = slabs(seed, k); a = C(*body) + (tone[who] * vary)[..., None] + ((noise(seed + 5, 6, 90) - .5) * 44)[..., None]; j = np.clip((gap - d) / 5 + .5, 0, 1); lit = np.clip(1 - np.abs(d - gap - 8) / 8, 0, 1); return mix(a + (lit * 14)[..., None], C(*joint) + ((noise(seed + 6, 20, 120) - .5) * 50)[..., None], j), j, d
def dabs(a, seed, n, cols, size, long=1.0, where=None):   # n small strokes, wrapped around the edges
    im = Image.fromarray(a.clip(0, 255).astype("uint8")); d = ImageDraw.Draw(im); r = np.random.default_rng(seed)
    for _ in range(n):
        x, y = r.uniform(0, N, 2)
        if where is not None and not where[int(y), int(x)]: continue
        s = r.uniform(.6, 1.3) * size; c = tuple(int(v) for v in cols[r.integers(len(cols))]); t = r.uniform(-.7, .7) - 1.57 if long > 1 else r.uniform(0, 6.3); u, v = np.cos(t) * s * long, np.sin(t) * s * long; w = s * .42
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                if -60 < x + ox < N + 60 and -60 < y + oy < N + 60: d.polygon([(x + ox - v / long * .5, y + oy + u / long * .5), (x + ox + u, y + oy + v), (x + ox + v / long * .5, y + oy - u / long * .5)] if long > 1 else [(x + ox + s * np.cos(q), y + oy + s * .8 * np.sin(q)) for q in np.linspace(0, 6.28, 7)[:-1]], fill=c)
    return np.asarray(im).astype(np.float32)
def make(n):
    if n == "meadow":
        a = mix(C(66, 116, 54), C(104, 152, 66), noise(1, 2, 9)); a = dabs(a, 2, 5200, [(52, 100, 48), (88, 142, 60), (124, 172, 76), (74, 126, 58)], 5, 4.2); d, w, t = slabs(4, 81); rock = (t[w] > .72) & (d > 16); e = np.asarray(Image.fromarray((rock * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(3))) / 255.
        a = mix(a, C(134, 142, 124) + ((noise(6, 8, 60) - .5) * 60)[..., None], e.astype(np.float32)); a = dabs(a, 7, 300, [(240, 244, 236), (150, 184, 236), (240, 226, 140)], 5)
    elif n == "ravine": a, j, _ = stone(11, 36, (128, 126, 124), (78, 76, 72), 9); a = dabs(a, 12, 1300, [(104, 116, 74), (128, 132, 88), (84, 94, 62)], 5, 3.4, j > .5)
    elif n == "garden": a, j, _ = stone(21, 49, (156, 172, 162), (84, 124, 70), 10); a = dabs(a, 22, 1200, [(96, 146, 74), (70, 112, 60)], 5, 1, j > .4); a = dabs(a, 23, 260, [(242, 176, 200), (250, 206, 220)], 5)
    elif n == "blood": a, j, _ = stone(31, 64, (88, 48, 46), (34, 14, 18), 7, 12); v = np.clip(1 - np.abs(noise(33, 2, 9) - .5) / .02, 0, 1); a = mix(a, C(150, 26, 30), v * .8); a = dabs(a, 34, 90, [(196, 180, 156)], 5, 3)
    elif n == "cliffs": a, j, _ = stone(41, 30, (104, 120, 142), (52, 62, 82), 7, 12); f = np.clip((noise(42, 2, 12) - .6) * 5, 0, 1); a = mix(a, C(196, 214, 232), f * .75); a = dabs(a, 43, 150, [(170, 214, 244), (220, 238, 250)], 6)
    elif n == "storm": a, j, _ = stone(51, 42, (58, 58, 74), (20, 18, 30), 7, 9); f = np.clip((noise(52, 2, 10) - .66) * 5, 0, 1); a = mix(a, C(28, 26, 36), f); k = np.clip((noise(53, 2, 5) - .62) * 8, 0, 1) * np.clip(j, 0, 1); a = mix(a, C(140, 104, 220), k * .8)
    elif n == "desert":
        y, x = np.mgrid[0:N, 0:N] / N; r = np.sin(2 * np.pi * (22 * y + 3 * x) + (noise(61, 1, 6) - .5) * 11); a = C(212, 184, 138) + (r * 11)[..., None] + ((noise(62, 40, 200) - .5) * 24)[..., None]; p, j, _ = stone(63, 144, (194, 160, 118), (136, 102, 72), 6, 10); k = np.clip((noise(64, 1, 5) - .62) * 9, 0, 1); a = mix(a, p, k); a = dabs(a, 65, 130, [(238, 226, 200), (150, 128, 104)], 5)
    elif n == "marsh":
        a = mix(C(50, 56, 42), C(78, 98, 58), noise(71, 3, 14)); a = dabs(a, 72, 3600, [(64, 88, 48), (92, 116, 62), (44, 56, 38), (74, 66, 48)], 5, 3.2); q = noise(73, 2, 7); w = np.clip((q - .74) * 26, 0, 1); a = mix(a, C(38, 34, 30), np.clip((q - .69) * 26, 0, 1)); a = mix(a, C(46, 70, 74) + ((noise(74, 3, 20) - .5) * 40)[..., None], w); a = dabs(a, 75, 1500, [(112, 146, 74), (92, 128, 66)], 6, 1, (q > .75) & (noise(76, 4, 12) > .6))
    Image.fromarray(a.clip(0, 255).astype("uint8")).save(f"{G}/floor_{n}.png")
def aged(a, dark, seed, k=1.0):   # stone grain, stains and cracks over a painted ring (float array 1536x1536)
    f = lambda s, lo, hi: np.asarray(Image.fromarray(noise(s, lo, hi).astype(np.float32)).resize(a.shape[1::-1], Image.BICUBIC)); a = a * (1 + (f(seed, 60, 400) - .5) * .3 * k + (f(seed + 1, 3, 16) - .5) * .42 * k)[..., None]
    c = np.clip(1 - np.abs(f(seed + 2, 3, 40) - .5) / .011, 0, 1) * np.clip((f(seed + 3, 2, 6) - .5) * 5, 0, 1); lit = np.roll(c, (3, 3), (0, 1)); return mix(a * (1 + .22 * (lit * (1 - c))[..., None]), np.ones_like(a) * np.array(dark, np.float32), c * .85)
if __name__ == "__main__":
    os.makedirs(G, exist_ok=True)
    for n in ("meadow", "ravine", "garden", "blood", "cliffs", "storm", "desert", "marsh"): make(n)
