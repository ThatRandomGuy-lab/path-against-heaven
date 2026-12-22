"""Colour guides for the sect people's second painting round (batch 13c): simple shapes drawn on a painted kit head,
so robe colour, fur collar, beard and ornaments land in the right place. Run from the repo root."""
import sys, numpy as np
sys.path.insert(0, "tools/portrait_parts")
from kit_cut import poly, yy, xx, nd, Image
from PIL import ImageDraw, ImageFilter
D = "art/raw/guides/"
AX = {"m": 434, "f": 424}
def load(n): return np.asarray(Image.open(D + "kit_%s.png" % n).convert("RGB")).astype(np.float32)
def robe(a, col, ax=430):
    hi, lo = a.max(2), a.min(2); neck = (np.abs(xx - ax) < 100) & (yy < 850)
    m = nd.gaussian_filter((((hi - lo < 45) & (yy > 800) | (hi - lo < 45) & (hi > 120) & (yy > 770)) & ~neck).astype(np.float32), 1.2)[..., None]
    lum = a.mean(2, keepdims=True) / 235
    return a * (1 - m) + np.clip(lum * np.array(col, np.float32), 0, 255) * m
def shape(a, pts, col, ax, line=6, hole=None):
    m = poly(pts, ax)
    if hole is not None: m &= ~poly(hole, ax)
    a = a.copy(); a[m] = col
    a[m & ~nd.binary_erosion(m, iterations=line)] = (18, 16, 22)
    return a
def strands(a, pts, ax, col, n, seed, hole=None):
    m = poly(pts, ax)
    if hole is not None: m &= ~poly(hole, ax)
    im = Image.fromarray(a.clip(0, 255).astype("uint8")); d = ImageDraw.Draw(im); r = np.random.default_rng(seed); ys, xs = np.nonzero(m)
    for i in r.integers(0, len(ys), n):
        x, y = xs[i], ys[i]; dx = (x - ax) * .16; d.line((x, y, x + dx, y + 46), fill=col, width=3)
    b = np.asarray(im).astype(np.float32); b[~nd.binary_dilation(m, iterations=6)] = a[~nd.binary_dilation(m, iterations=6)]; return b
BLUE, DARK = (52, 128, 196), (28, 74, 132)
MOUTH = [(434, 700), (384, 702), (378, 716), (410, 730), (434, 731)]
FULL = [(434, 668), (372, 684), (330, 700), (300, 640), (276, 592), (270, 690), (300, 800), (360, 880), (434, 905)]
LONG = [(434, 668), (372, 684), (330, 700), (300, 640), (276, 592), (270, 690), (306, 800), (345, 930), (385, 1080), (434, 1170)]
LAPEL = [(330, 800), (255, 850), (300, 1000), (400, 1216), (434, 1216), (434, 1060)]
def save(a, n): Image.fromarray(a.clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(1.2)).save(D + "pp_%s.png" % n)
def flower(a, x, y, r):
    im = Image.fromarray(a.clip(0, 255).astype("uint8")); d = ImageDraw.Draw(im)
    for k in range(12):
        t = k * np.pi / 6; d.line((x, y, x + r * np.cos(t), y + r * np.sin(t)), fill=(18, 16, 22), width=17); d.line((x, y, x + r * np.cos(t), y + r * np.sin(t)), fill=(214, 28, 36), width=11)
    d.ellipse((x - 14, y - 14, x + 14, y + 14), fill=(250, 200, 80)); return np.asarray(im).astype(np.float32)
if __name__ == "__main__":
    m = 434
    for n, p in (("full", FULL), ("long", LONG)): save(strands(shape(load("m_plain"), p, BLUE, m, 5, MOUTH), p, m, DARK, 130, 3, MOUTH), "beard_" + n)
    a = shape(robe(load("m_plain"), (44, 58, 104)), LAPEL, (26, 26, 34), m)                                             # Fang Ji
    a = shape(a, [(434, 8), (370, 14), (346, 60), (340, 172), (434, 150)], (30, 30, 38), m)
    a = shape(a, [(434, 772), (414, 778), (404, 806), (434, 880)], BLUE, m, 4); save(a, "fang")
    a = shape(robe(load("m_half"), (246, 240, 228)), [(326, 770), (262, 812), (300, 980), (434, 1130), (434, 1040)], (222, 172, 62), m); save(a, "qin")
    a = shape(robe(load("m_loose"), (52, 46, 56)), [(330, 760), (228, 800), (262, 960), (434, 1150), (434, 1030)], (150, 24, 34), m); save(a, "kurong")
    fur = [(330, 770), (210, 806), (120, 900), (170, 1010), (300, 1090), (434, 1190), (434, 1030)]                       # Xue Lang
    a = shape(robe(load("m_loose"), (140, 34, 44)), fur, (150, 152, 160), m); save(strands(a, fur, m, (92, 92, 102), 260, 5), "xuelang")
    a = robe(load("f_bunhalf"), (64, 46, 58)); a = shape(a, [(352, 800), (280, 880), (330, 1216), (424, 1216), (424, 1010)], (168, 26, 44), 424)
    save(flower(flower(a, 232, 306, 62), 212, 418, 50), "chiyao")
    a = robe(load("f_plain"), (120, 74, 116)); save(shape(a, [(330, 850), (150, 930), (60, 1216), (240, 1216), (300, 1010)], (176, 160, 150), 424), "mei")
    # Xue Lang's wild mane: spikes all around the head, drawn behind and over the short-topknot head
    im = Image.fromarray(load("m_plain").astype("uint8")); d = ImageDraw.Draw(im); r = np.random.default_rng(8)
    d.rectangle((250, 0, 620, 158), fill=(62, 218, 78))
    for t in list(np.linspace(-2.75, -.39, 17)) + [-3.3, -3.6, -3.05, .16, .46, -.1]:
        L = 300 + r.integers(0, 90); cx, cy = 434, 400; q = .17; px = lambda a, l: (cx + l * np.cos(a), cy + l * 1.02 * np.sin(a))
        if np.sin(t) > .05: L = 330
        d.polygon([px(t - q, 218), px(t + .08, L), px(t + q, 218)], fill=BLUE, outline=(18, 16, 22), width=6)
    for x0, x1, y1 in ((300, 330, 420), (350, 392, 452), (420, 452, 430), (490, 500, 455), (560, 560, 410)):
        d.polygon([(x0 - 34, 250), (x1, y1), (x0 + 44, 250)], fill=BLUE, outline=(18, 16, 22), width=5)
    save(np.asarray(im).astype(np.float32), "wild")
