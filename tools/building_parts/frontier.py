#!/usr/bin/env python3
"""Building parts for the places beyond Qinghe (DESIGN/41 §1), no Buzz: walls and roofs in new materials made from the painted
bays, and things drawn in the same line style (dark outline, flat colours, one shade, one light). Run from the repo root:
  python3 tools/building_parts/frontier.py [camp|mist|marsh ...]     -> project/art/buildings/<set>/*.png and parts.json"""
import sys, os, json, math, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
D = 'project/art/buildings/'; K = 3; INK = (26, 20, 18, 255)
rng = np.random.default_rng(41)


# ---------------------------------------------------------------- a pencil
def canvas(w, h): im = Image.new('RGBA', (w * K, h * K), (0, 0, 0, 0)); return im, ImageDraw.Draw(im)
def done(im): return im.convert('RGBa').resize((im.width // K, im.height // K), Image.LANCZOS).convert('RGBA')
def tone(c, k): return tuple(int(max(0, min(255, v * k))) for v in c[:3]) + (255,)
def L(d, p, f=INK, w=2.): d.line([(x * K, y * K) for x, y in p], fill=f, width=max(1, round(w * K)), joint='curve')
def P(d, p, f, w=2.8):
    d.polygon([(x * K, y * K) for x, y in p], fill=f)
    if w: L(d, list(p) + [p[0], p[1]], INK, w)
def R(d, x0, y0, x1, y1, f, w=2.8): P(d, [(x0, y0), (x1, y0), (x1, y1), (x0, y1)], f, w)
def E(d, x, y, rx, ry, f, w=2.8): d.ellipse(((x - rx) * K, (y - ry) * K, (x + rx) * K, (y + ry) * K), fill=f, outline=INK if w else None, width=max(1, round(w * K)))
def curve(p, n=14):
    """a smooth line through points (Catmull-Rom)"""
    p = [np.array(q, float) for q in p]; p = [2 * p[0] - p[1]] + p + [2 * p[-1] - p[-2]]; o = []
    for a, b, c, e in zip(p, p[1:], p[2:], p[3:]):
        for t in np.linspace(0, 1, n, endpoint=False): o.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3)))
    return o + [tuple(p[-2])]
def beam(d, a, b, w, col, grain=3, cut=False, lw=2.6):
    """a round log or a post from a to b: shade below or on the right, a light edge, some grain, a sawn end"""
    a, b = np.array(a, float), np.array(b, float); u = b - a; l = np.hypot(*u); u /= l; n = np.array((-u[1], u[0])); n = n if (n[1] > .3 or (abs(n[1]) <= .3 and n[0] > 0)) else -n
    q = lambda t, s: tuple(a + u * l * t + n * w * s)
    P(d, [q(0, -.5), q(1, -.5), q(1, .5), q(0, .5)], col, 0); P(d, [q(0, .14), q(1, .14), q(1, .5), q(0, .5)], tone(col, .72), 0); L(d, [q(.02, -.28), q(.98, -.28)], tone(col, 1.2), w * .1)
    for _ in range(grain): t = rng.uniform(.05, .75); s = rng.uniform(-.2, .34); L(d, [q(t, s), q(min(.97, t + rng.uniform(.08, .22)), s + rng.uniform(-.05, .05))], tone(col, .55), 1.3)
    L(d, [q(0, -.5), q(1, -.5), q(1, .5), q(0, .5), q(0, -.5), q(1, -.5)], INK, lw)
    if cut:
        e = np.array(q(1, 0)); E(d, e[0], e[1], w * .5, w * .5, tone(col, 1.3), lw); E(d, e[0], e[1], w * .28, w * .28, tone(col, 1.12), 1.2)
def rope(d, a, b, w=7, col=(196, 160, 104)):
    L(d, [a, b], INK, w + 4); L(d, [a, b], col + (255,), w); a, b = np.array(a, float), np.array(b, float); n = max(2, int(np.hypot(*(b - a)) / 7))
    for i in range(n): c = a + (b - a) * (i + .5) / n; L(d, [(c[0] - 2, c[1] - w * .45), (c[0] + 2, c[1] + w * .45)], tone(col, .62), 1.4)
def ribbon(d, x, y, l, col=(186, 44, 36), s=1):
    p = curve([(x, y), (x + 7 * s, y + l * .35), (x - 3 * s, y + l * .7), (x + 6 * s, y + l)]); q = [(a + 9, b + 2) for a, b in p]; P(d, p + q[::-1], col + (255,), 2)
def arr(im): return np.asarray(im.convert('RGBA')).astype(np.float32)
def img(a): return Image.fromarray(a.clip(0, 255).astype('uint8'), 'RGBA')
def hsv(a): return np.asarray(Image.fromarray(a[..., :3].clip(0, 255).astype('uint8')).convert('HSV')).astype(int)
def rgb(h): return np.asarray(Image.fromarray(h.clip(0, 255).astype('uint8'), 'HSV').convert('RGB')).astype(np.float32)
def part(p): return Image.open(D + p + '.png').convert('RGBA')
META = {}
def save(st, name, im, anchor=None):
    os.makedirs(D + st, exist_ok=True); im.save(D + '%s/%s.png' % (st, name), optimize=True)
    META.setdefault(st, {})[name] = dict(size=list(im.size), anchor=list(anchor or (im.width // 2, im.height - 4)))


BAYS = ('bay_plain', 'bay_window', 'bay_door', 'bay_window2', 'bay_plain2', 'end_l', 'end_r')
WALL = {n: ([0, 226] if n != 'end_l' else [34, 226]) for n in BAYS}
ROOF = {'roof_l': [112, 560], 'roof_m1': [0, 560], 'roof_m2': [0, 560], 'roof_m3': [0, 560], 'roof_r': [0, 560]}


def shingles(col, moss=None, ridge=(104, 74, 50), seed=3, row=36):
    """the thatched roof's shape under wooden shingles: {part: image}. One long roof is drawn and cut like the painted one."""
    r = np.random.default_rng(seed); W, H = 1104, 372; im, d = canvas(W, H); P(d, [(0, 0), (W, 0), (W, H), (0, H)], tone(col, .8), 0)
    for j in range(int(H / row), -1, -1):   # from the eaves up: each row lies on the one below
        y = 24 + j * row; x = -r.uniform(0, 20)
        while x < W:
            w = r.uniform(19, 36); k = r.uniform(.8, 1.16) * (1 - .1 * (j % 2)); e = y + row + r.uniform(-3, 5); c = tone(col, k)
            if moss and math.sin(x * .013 + j * .9) + math.sin(x * .031 - j) > 1.05 - j * .03: c = tone(moss, r.uniform(.8, 1.08))
            P(d, [(x, y - 6), (x + w, y - 6), (x + w, e), (x + w * .5, e + r.uniform(0, 3)), (x, e)], c, 1.9); L(d, [(x + w * .3, y + 4), (x + w * .33, e - 8)], tone(c, .78), 1.2); L(d, [(x + 3, y), (x + 3, e - 5)], tone(c, 1.2), 1.3); x += w
    a = arr(done(im)); out = {}
    for n, x0 in (('roof_l', 0), ('roof_m1', 288), ('roof_m2', 464), ('roof_m3', 640), ('roof_r', 816)):
        src = arr(part('thatch/' + n)); al = src[..., 3]; w = src.shape[1]; q = a[:, x0:x0 + w].copy(); y = np.arange(H)[:, None]
        solid = al > 128; side = lambda k: 'edge' if n.startswith('roof_m') or n == k else 'constant'   # no line where two pieces meet
        b = np.pad(np.pad(solid, ((4, 4), (0, 0))), ((0, 0), (4, 0)), mode=side('roof_r')); b = np.pad(b, ((0, 0), (0, 4)), mode=side('roof_l')); edge = solid & ~nd.binary_erosion(b, iterations=3)[4:-4, 4:-4]
        q[..., :3] *= np.clip(1.08 - .3 * (y / H), .7, 1.1)[..., None]; q[edge, :3] = np.array(INK[:3])
        dark = (src[..., :3].mean(-1) < 60) & (y > H - 62); q[dark, :3] = src[dark, :3]   # the shadow line of the eaves stays
        low = y[:, 0] > H - 28; q[low] = src[low] * np.array((.66, .66, .62, 1)); q[..., 3] = al; q[:81] = src[:81] * np.array([v / u for v, u in zip(ridge, (140, 88, 62))] + [1])   # the ridge pole
        out[n] = img(q)
    return out
def save_roof(st, parts):
    for n, im in parts.items(): save(st, n, im, ROOF[n])


# ---------------------------------------------------------------- Hunters' Camp
BARK = (134, 92, 58, 255); PALE = (176, 130, 84, 255); BONE = (232, 222, 196, 255); HIDE = (196, 158, 112, 255); IRON = (96, 100, 108, 255)
def log_bay(n):
    """the thatched house's bay with a wall of round logs"""
    src = part('thatch/' + n); a = arr(src); w = src.width; im, d = canvas(w, 280); edge = n.startswith('end')
    ys = np.linspace(30, 228, 10)
    for i, (y0, y1) in enumerate(zip(ys[:-1], ys[1:])):
        c = tone(BARK, rng.uniform(.9, 1.12)); R(d, -4, y0, w + 4, y1, c, 0); R(d, -4, y0 + (y1 - y0) * .62, w + 4, y1, tone(c, .74), 0); L(d, [(-4, y0 + 5), (w + 4, y0 + 5)], tone(c, 1.2), 2.2); L(d, [(-4, y1), (w + 4, y1)], INK, 2.4)
        for _ in range(3): x = rng.uniform(0, w - 20); y = rng.uniform(y0 + 7, y1 - 6); L(d, [(x, y), (x + rng.uniform(12, 40), y + rng.uniform(-1, 1))], tone(c, .6), 1.2)
        if rng.random() < .35 and not edge: x = rng.uniform(22, w - 22); E(d, x, (y0 + y1) / 2, 5, 4, tone(c, .6), 1.4)
    q = arr(done(im)); q[:, :, :3] *= np.where(np.arange(280)[:, None, None] < 104, .62, 1.)
    if edge:   # the logs' ends, stacked at the corner
        im, d = canvas(34, 280); cx = 20 if n == 'end_l' else 14
        for i, (y0, y1) in enumerate(zip(ys[:-1], ys[1:])):
            y = (y0 + y1) / 2; r0 = (y1 - y0) * .5; k = .62 if y < 104 else 1.; x0, x1 = (cx, 36) if n == 'end_l' else (-2, cx); R(d, x0, y0, x1, y1, tone(BARK, .9 * k), 2.4); E(d, cx, y, r0 + 1, r0 + .5, tone(PALE, k), 2.6); E(d, cx, y, r0 * .56, r0 * .56, tone(PALE, .84 * k), 1.4); E(d, cx, y, 1.6, 1.6, tone(PALE, .5 * k), 0)
        e = done(im); o = a.copy(); o[34:226] = 0; o = img(o); o.alpha_composite(e.crop((0, 0, 34, 226))); f = arr(o); f[:34] = a[:34]; f[226:] = a[226:]; return img(f)
    o = a.copy(); box = [(0, 34, w, 228)]
    keep = {'bay_window': (38, 62, 141, 170), 'bay_window2': (38, 62, 141, 170), 'bay_door': (18, 30, 158, 280)}.get(n)
    for x0, y0, x1, y1 in box: o[y0:y1, x0:x1] = q[y0:y1, x0:x1]
    if keep: x0, y0, x1, y1 = keep; o[y0:y1, x0:x1] = a[y0:y1, x0:x1]
    o[:36] = np.where((a[:36, :, 3:] > 0) & (np.arange(36)[:, None, None] < 36), a[:36], o[:36]); o[226:] = a[226:]; o[:, :, 3] = a[:, :, 3]; return img(o)
def palisade(w=352, h=236):
    im, d = canvas(w, h); n = 15; s = w / n
    for i in range(n):
        x0, x1 = i * s, (i + 1) * s; t = 10 + rng.uniform(0, 16); c = tone(BARK, rng.uniform(.84, 1.1)); P(d, [(x0, t + 24), ((x0 + x1) / 2, t), (x1, t + 24), (x1, h - 3), (x0, h - 3)], c, 0); P(d, [(x0 + s * .62, t + 14), (x1, t + 24), (x1, h - 3), (x0 + s * .62, h - 3)], tone(c, .7), 0); L(d, [(x0 + 5, t + 26), (x0 + 5, h - 8)], tone(c, 1.2), 2)
        P(d, [(x0 + 2, t + 23), ((x0 + x1) / 2, t + 2), (x1 - 2, t + 23), ((x0 + x1) / 2, t + 27)], tone(PALE, 1.05), 0)
        for _ in range(2): y = rng.uniform(t + 40, h - 60); L(d, [(x0 + rng.uniform(7, s - 6), y), (x0 + rng.uniform(7, s - 6), y + rng.uniform(14, 40))], tone(c, .56), 1.3)
        L(d, [(x0, h - 3), (x0, t + 24), ((x0 + x1) / 2, t), (x1, t + 24), (x1, h - 3)], INK, 2.8)
    for y in (86, 170):
        R(d, -4, y, w + 4, y + 15, tone(BARK, .8), 2.4); L(d, [(-4, y + 4), (w + 4, y + 4)], tone(BARK, 1.1), 1.8)
        for i in range(1, n, 2): x = i * s; [L(d, [(x - 5 + j * 5, y - 2), (x - 5 + j * 5, y + 17)], (196, 160, 104, 255), 3) for j in range(3)]; R(d, x - 8, y - 3, x + 8, y + 18, (0, 0, 0, 0), 0) if False else L(d, [(x - 9, y - 2), (x - 9, y + 17)], INK, 1.4); L(d, [(x + 9, y - 2), (x + 9, y + 17)], INK, 1.4)
    L(d, [(0, h - 3), (w, h - 3)], INK, 3); return done(im)
def antlers(d, x, y, s, col=BONE, w=2.4):
    for m in (-1, 1):
        q = lambda a, b: (x + m * a * s, y - b * s)
        main = curve([q(6, 0), q(26, 22), q(40, 52), q(36, 84)]); t = np.linspace(7, 2.4, len(main)) * s; P(d, [(a - k, b) for (a, b), k in zip(main, t)] + [(a + k, b + k * .5) for (a, b), k in zip(main[::-1], t[::-1])], col, w)
        for p0, p1, p2 in ((q(26, 22), q(44, 30), q(56, 48)), (q(38, 46), q(56, 58), q(64, 80)), (q(16, 12), q(14, 30), q(20, 44))):
            c = curve([p0, p1, p2]); t = np.linspace(4.6, 1.2, len(c)) * s; P(d, [(a - k, b - k * .4) for (a, b), k in zip(c, t)] + [(a + k, b + k * .4) for (a, b), k in zip(c[::-1], t[::-1])], col, w * .85)
def skull(d, x, y, s, horns=True):
    """a great beast's skull, from the front; (x, y) = between the eyes"""
    if horns: antlers(d, x, y - 26 * s, s * 1.15)
    q = lambda a, b: (x + a * s, y + b * s)
    P(d, curve([q(-30, -18), q(-22, -36), q(0, -42), q(22, -36), q(30, -18), q(27, 4), q(17, 20), q(14, 52), q(8, 64), q(-8, 64), q(-14, 52), q(-17, 20), q(-27, 4), q(-30, -18)], 6), BONE, 2.8)
    P(d, curve([q(8, -40), q(24, -34), q(30, -18), q(27, 4), q(17, 20), q(14, 52), q(6, 63), q(5, 30), q(12, 6), q(16, -16), q(8, -40)], 6), tone(BONE, .78), 0)
    for m in (-1, 1): P(d, curve([q(m * 8, -8), q(m * 20, -14), q(m * 23, -3), q(m * 14, 6), q(m * 8, -8)], 5), (54, 38, 36, 255), 2); P(d, [q(m * 2.5, 38), q(m * 8, 44), q(m * 3, 52)], (54, 38, 36, 255), 1.4)
    for i in range(5): L(d, [q(-8 + i * 4, 55), q(-8 + i * 4, 64)], (110, 92, 78, 255), 1.4)
    L(d, [q(-3, -38), q(2, -28), q(-2, -20)], tone(BONE, .62), 1.6)
def tower(w=400, h=860):
    """the watchtower: four legs, a ladder, a railed platform with a bell, a small shingled roof"""
    im, d = canvas(w, h); G = h - 4; cx = w / 2; T = 322
    for s in (-1, 1): beam(d, (cx + s * 108, T), (cx + s * 124, G - 12), 17, tone(BARK, .66))
    for y0, y1 in ((T + 24, T + 190), (T + 200, T + 366)): beam(d, (cx - 112, y0), (cx + 122, y1), 11, tone(BARK, .62), 1); beam(d, (cx + 112, y0), (cx - 122, y1), 11, tone(BARK, .62), 1)
    for s in (-1, 1): beam(d, (cx + s * 86, T), (cx + s * 152, G), 26, BARK, 7)
    for y0, y1, a, b in ((T + 40, T + 210, 92, 120), (T + 226, T + 400, 124, 144)):
        beam(d, (cx - a, y0), (cx + b, y1), 15, tone(BARK, 1.02), 2); beam(d, (cx + a, y0), (cx - b, y1), 15, tone(BARK, 1.02), 2)
    for y, a in ((T + 218, 122), (T + 408, 146)): beam(d, (cx - a - 12, y), (cx + a + 12, y), 18, tone(PALE, .92), 3)
    for x in (-24, 24): beam(d, (cx + x * .86, T - 8), (cx + x, G), 8, PALE, 3, lw=2.2)
    for i in range(13): y = T + 24 + i * 40; beam(d, (cx - 25, y), (cx + 25, y), 7, tone(PALE, .9), 0, lw=2)
    for s in (-1, 1): R(d, cx + s * 152 - 24, G - 14, cx + s * 152 + 24, G, (150, 148, 146, 255))
    # the room under the roof
    R(d, cx - 104, 128, cx + 104, T - 4, (70, 48, 40, 255), 0)
    for x in (-78, -40, 0, 40, 78): L(d, [(cx + x, 132), (cx + x, T - 8)], (54, 36, 32, 255), 2)
    L(d, [(cx, 128), (cx, 168)], INK, 5); b = curve([(cx - 9, 168), (cx - 19, 184), (cx - 22, 214), (cx - 32, 232), (cx + 32, 232), (cx + 22, 214), (cx + 19, 184), (cx + 9, 168), (cx - 9, 168)], 6); P(d, b, (196, 142, 62, 255)); P(d, [(cx + 6, 170), (cx + 19, 186), (cx + 22, 214), (cx + 31, 231), (cx + 8, 231), (cx + 10, 200)], (146, 98, 44, 255), 0); L(d, [(cx - 12, 182), (cx - 16, 212)], (246, 206, 120, 255), 3); L(d, [(cx - 27, 222), (cx + 27, 222)], INK, 1.8); E(d, cx, 238, 6, 6, (120, 80, 40, 255), 2)
    for s in (-1, 1): beam(d, (cx + s * 98, 112), (cx + s * 98, T), 18, BARK, 4)
    R(d, cx - 128, 262, cx + 128, T + 4, tone(BARK, .92))   # the parapet: hides and planks
    for i in range(8): x = cx - 128 + i * 32; L(d, [(x, 264), (x, T)], INK, 1.8); R(d, x + 3, 266, x + 9, T, tone(BARK, 1.12), 0)
    P(d, curve([(cx + 26, 254), (cx + 52, 258), (cx + 84, 252), (cx + 90, 276), (cx + 78, 300), (cx + 82, 330), (cx + 62, 316), (cx + 54, 338), (cx + 44, 314), (cx + 24, 324), (cx + 32, 296), (cx + 22, 276), (cx + 26, 254)], 6), HIDE); P(d, curve([(cx + 44, 262), (cx + 70, 262), (cx + 72, 288), (cx + 56, 300), (cx + 42, 284), (cx + 44, 262)], 6), tone(HIDE, 1.18), 0)
    beam(d, (cx - 142, 262), (cx + 142, 262), 15, PALE, 3); beam(d, (cx - 148, T + 6), (cx + 148, T + 6), 22, tone(PALE, .94), 5)
    # the roof
    ro = [(cx - 28, 14), (cx + 28, 14), (cx + 168, 134), (cx - 168, 134)]; m = Image.new('L', im.size, 0); ImageDraw.Draw(m).polygon([(x * K, y * K) for x, y in ro], fill=255)
    t, e = canvas(w, h); r = np.random.default_rng(8)
    for j in range(5, -1, -1):
        y = 10 + j * 23; x = -r.uniform(0, 16) + 10
        while x < w: ww = r.uniform(15, 27); k = r.uniform(.8, 1.14); P(e, [(x, y - 4), (x + ww, y - 4), (x + ww, y + 24 + r.uniform(-2, 3)), (x, y + 24 + r.uniform(-2, 3))], tone((104, 100, 74, 255), k), 1.8); x += ww
    im.paste(t, (0, 0), m); L(d, ro + ro[:2], INK, 3.4); beam(d, (cx - 40, 12), (cx + 40, 12), 13, tone(BARK, .9), 1)
    L(d, [(cx, 8), (cx, 2)], INK, 4); P(d, [(cx - 168, 134), (cx + 168, 134), (cx + 160, 142), (cx - 160, 142)], tone(BARK, .5), 2)
    return done(im)
def yurt(w=560, h=400):
    """the healer's round tent of hides: a warm light in the door, herbs drying on a line"""
    im, d = canvas(w, h); G = h - 4; cx = w / 2; y0 = 176; W1 = 224
    side = [(cx - W1, y0)] + [(cx - W1 - 6, G - 16)] + [(cx - W1 * math.cos(t) * 1.02, G - 16 + 14 * math.sin(t)) for t in np.linspace(0, math.pi, 20)] + [(cx + W1 + 6, G - 16), (cx + W1, y0)]
    P(d, side, (214, 188, 146, 255)); P(d, [(cx + 60, y0), (cx + W1, y0), (cx + W1 + 6, G - 16), (cx + W1 * .8, G - 6), (cx + 84, G - 4)], (176, 146, 108, 255), 0)
    P(d, [(cx - W1, y0), (cx + W1, y0), (cx + W1 + 1, y0 + 42), (cx - W1 - 1, y0 + 42)], (150, 120, 88, 255), 0)   # the roof's shadow
    P(d, [(cx - W1 - 3, y0 + 62), (cx + W1 + 3, y0 + 62), (cx + W1 + 4, y0 + 84), (cx - W1 - 4, y0 + 84)], (86, 128, 96, 255), 2.2)
    for i in range(17): x = cx - W1 + 14 + i * 26.4; P(d, [(x - 7, y0 + 73), (x, y0 + 66), (x + 7, y0 + 73), (x, y0 + 80)], (224, 206, 150, 255), 0)
    for x in (-150, -96, 104, 160): L(d, curve([(cx + x, y0 + 86), (cx + x * 1.01 + 3, y0 + 140), (cx + x * 1.02, G - 10)]), (128, 100, 74, 255), 1.8)
    for i in range(4): x = cx - 176 + i * 9; L(d, [(x, y0 + 118 + i * 5), (x + 7, y0 + 124 + i * 5)], (110, 82, 60, 255), 2)
    # door
    dr = [(cx - 52, G - 5), (cx - 50, y0 + 44), (cx - 30, y0 + 22), (cx + 30, y0 + 22), (cx + 50, y0 + 44), (cx + 52, G - 5)]; P(d, dr, (74, 46, 34, 255)); P(d, [(cx - 40, G - 6), (cx - 36, y0 + 66), (cx + 34, y0 + 66), (cx + 38, G - 6)], (240, 178, 88, 255), 0); P(d, [(cx - 24, G - 6), (cx - 20, y0 + 104), (cx + 20, y0 + 104), (cx + 26, G - 6)], (255, 222, 138, 255), 0)
    E(d, cx + 4, G - 34, 13, 11, (84, 60, 52, 255), 2.2); R(d, cx - 12, G - 24, cx + 20, G - 10, (110, 74, 50, 255), 2.2)   # a kettle on a stand
    P(d, curve([(cx - 54, G - 5), (cx - 52, y0 + 40), (cx - 30, y0 + 20), (cx - 10, y0 + 26), (cx - 34, y0 + 80), (cx - 40, y0 + 130), (cx - 34, G - 5)], 8), HIDE); L(d, curve([(cx - 44, G - 12), (cx - 44, y0 + 70), (cx - 30, y0 + 36)]), tone(HIDE, .7), 2); rope(d, (cx - 53, y0 + 118), (cx - 36, y0 + 122), 5)
    # roof: a flat cone with seams and a smoke hole
    ro = curve([(cx - W1 - 34, y0 + 10), (cx - 150, y0 - 62), (cx - 34, 44)], 12) + curve([(cx + 34, 44), (cx + 150, y0 - 62), (cx + W1 + 34, y0 + 10)], 12) + [(cx + W1 + 34 - 2 * (W1 + 34) * i / 24, y0 + 14 + (9 if i % 2 else 0)) for i in range(1, 24)]
    P(d, ro, (204, 172, 126, 255)); P(d, curve([(cx + 34, 46), (cx + 150, y0 - 60), (cx + W1 + 30, y0 + 9)], 10) + [(cx + 120, y0 + 20), (cx + 70, y0 - 50), (cx + 18, 50)], (164, 130, 92, 255), 0)
    for a in (-1.02, -.62, -.24, .14, .5, .84): L(d, curve([(cx + a * 28, 48), (cx + a * 150, y0 - 60 + 20 * (1 - abs(a))), (cx + a * (W1 + 26), y0 + 14)]), (126, 96, 66, 255), 2)
    P(d, curve([(cx - 150, y0 - 40), (cx - 104, y0 - 62), (cx - 84, y0 - 30), (cx - 104, y0 - 6), (cx - 146, y0 - 10), (cx - 150, y0 - 40)], 6), (152, 116, 82, 255), 2); [L(d, [(cx - 146 + i * 12, y0 - 46 - i * 3), (cx - 142 + i * 12, y0 - 38 - i * 3)], (232, 214, 170, 255), 1.8) for i in range(5)]
    L(d, ro + ro[:2], INK, 3); 
    for s in (-1, 0, 1): beam(d, (cx + s * 12, 52), (cx + s * 34, 4), 8, BARK, 0, lw=2.2)
    E(d, cx, 48, 38, 11, (92, 64, 48, 255)); rope(d, (cx - 34, 56), (cx + 34, 56), 6)
    # herbs on a line
    for x in (22, w - 22): beam(d, (x, 214), (x, G), 11, BARK, 2)
    for x0, x1 in ((22, cx - 66), (cx + 66, w - 22)):
        L(d, curve([(x0, 224), ((x0 + x1) / 2, 236), (x1, 226)]), INK, 2.6)
        for i in range(5):
            x = x0 + (x1 - x0) * (i + .6) / 5.4; c = ((104, 146, 78), (150, 168, 84), (178, 92, 112), (92, 132, 104), (196, 160, 78))[(i + (x0 > cx) * 2) % 5]; l = 36 + (i * 17) % 20; L(d, [(x, 232), (x, 242)], INK, 2)
            P(d, curve([(x - 3, 242), (x - 12, 242 + l * .55), (x - 5, 242 + l), (x + 4, 242 + l * .9), (x + 12, 242 + l * .5), (x + 3, 242), (x - 3, 242)], 6), c + (255,), 2.2); L(d, [(x - 4, 252), (x - 5, 240 + l * .8)], tone(c, .7), 1.6); L(d, [(x + 3, 252), (x + 5, 238 + l * .7)], tone(c, 1.25), 1.6)
    return done(im)
def tent(w=330, h=230, col=HIDE, seed=1):
    im, d = canvas(w, h); G = h - 4; r = np.random.default_rng(seed); t = (w * .4, 24)
    for s in (-1, 1): beam(d, (t[0] - s * 4, 34), (t[0] + s * 20, 3), 7, BARK, 0, lw=2.2)
    P(d, [t, (w * .97, G - 26), (w * .66, G), (w * .4, G)], tone(col, .74)); L(d, curve([(t[0] + 3, t[1] + 6), (w * .66, h * .52), (w * .84, G - 14)]), tone(col, .56), 2)
    P(d, [t, (w * .66, G), (w * .03, G)], col); P(d, [(t[0], t[1] + 8), (w * .52, G), (w * .22, G)], (54, 38, 34, 255), 2.4); P(d, [(t[0], t[1] + 8), (w * .22, G), (w * .13, G), (w * .3, h * .5)], tone(col, 1.16), 2.2); P(d, [(t[0], t[1] + 8), (w * .52, G), (w * .58, G), (w * .46, h * .5)], tone(col, .9), 2.2)
    for i in range(4): x = w * .8 + r.uniform(-34, 24); y = h * .72 + r.uniform(-20, 20); L(d, [(x, y), (x + 8, y + 5)], (236, 218, 176, 255), 1.8)
    for x, y in ((w * .03, G - 2), (w * .97, G - 26)): L(d, [(x, y), (x + (9 if x < w / 2 else -4), y - 14)], INK, 5); L(d, [(x, y), (x + (9 if x < w / 2 else -4), y - 14)], tone(PALE, 1), 2.4)
    rope(d, (t[0] - 12, 30), (t[0] + 13, 30), 5); return done(im)
def frame(w=210, h=220, col=(150, 142, 140), seed=0):
    """a beast's hide stretched in a frame"""
    im, d = canvas(w, h); G = h - 4
    for x in (22, w - 22): beam(d, (x, 6), (x + (4 if x > 99 else -4), G), 13, BARK, 3)
    for y in (24, h - 48): beam(d, (6, y), (w - 6, y), 12, PALE, 2)
    c = w / 2; p = curve([(c - 16, 44), (c, 36), (c + 16, 44), (c + 50, 40), (c + 62, 56), (c + 42, 78), (c + 46, 112), (c + 64, 138), (c + 54, 154), (c + 26, 140), (c + 10, 146), (c, 168), (c - 10, 146), (c - 26, 140), (c - 54, 154), (c - 64, 138), (c - 46, 112), (c - 42, 78), (c - 62, 56), (c - 50, 40), (c - 16, 44)], 6); P(d, p, col + (255,)); P(d, curve([(c - 14, 60), (c + 14, 60), (c + 22, 96), (c + 12, 128), (c - 12, 128), (c - 22, 96), (c - 14, 60)], 6), tone(col, 1.22), 0); L(d, curve([(c, 48), (c + 3, 90), (c, 136)]), tone(col, .62), 3)
    for x, y, a, b in ((c - 52, 42, c - 74, 24), (c + 52, 42, c + 74, 24), (c - 56, 150, c - 74, h - 48), (c + 56, 150, c + 74, h - 48), (c - 4, 38, c - 4, 24), (c, 166, c, h - 48)): L(d, [(x, y), (a, b)], INK, 3.4); L(d, [(x, y), (a, b)], (214, 186, 134, 255), 1.6)
    return done(im)
def bone_shrine(w=460, h=470):
    """two tusks like a gate, a great skull on a post, stones, ribbons and small lights"""
    im, d = canvas(w, h); G = h - 4; cx = w / 2
    for m in (-1, 1):   # tusks
        c = curve([(cx + m * 150, G - 30), (cx + m * 190, G - 150), (cx + m * 170, G - 290), (cx + m * 84, G - 398), (cx + m * 30, G - 428)], 16); t = np.linspace(25, 3, len(c)); n = [(c[min(i + 1, len(c) - 1)][0] - c[max(i - 1, 0)][0], c[min(i + 1, len(c) - 1)][1] - c[max(i - 1, 0)][1]) for i in range(len(c))]; n = [(-b / math.hypot(a, b), a / math.hypot(a, b)) for a, b in n]
        o = [(x + u * k, y + v * k) for (x, y), (u, v), k in zip(c, n, t)]; q = [(x - u * k, y - v * k) for (x, y), (u, v), k in zip(c, n, t)]; P(d, o + q[::-1], BONE); s = o if m > 0 else o; P(d, [(x + u * k * .1, y + v * k * .1) for (x, y), (u, v), k in zip(c, n, t)] + (o if m < 0 else o)[::-1], tone(BONE, .78), 0); L(d, o + q[::-1] + o[:1], INK, 3)
        for i in range(8, 60, 9): L(d, [o[i], ((o[i][0] + c[i][0]) / 2, (o[i][1] + c[i][1]) / 2 - 3)], tone(BONE, .6), 1.6)
        rope(d, (cx + m * 142, G - 96), (cx + m * 200, G - 104), 8); rope(d, (cx + m * 142, G - 84), (cx + m * 200, G - 92), 8)
        ribbon(d, cx + m * 176, G - 90, 46, s=m); ribbon(d, cx + m * 160, G - 90, 34, (214, 176, 92), -m)
    c = curve([(cx - 118, G - 372), (cx, G - 350), (cx + 118, G - 372)], 16); L(d, c, INK, 6.5); L(d, c, (196, 160, 104, 255), 3)
    for i in range(3, len(c) - 2, 4): x, y = c[i]; (ribbon(d, x - 4, y + 2, 26 + (i * 7) % 22, ((186, 44, 36), (232, 222, 196), (214, 160, 70))[i % 3], 1 if i % 2 else -1))
    beam(d, (cx, G - 214), (cx, G - 40), 24, BARK, 5); skull(d, cx, G - 236, 1.18)
    rope(d, (cx - 14, G - 158), (cx + 14, G - 158), 8); ribbon(d, cx - 18, G - 154, 60); ribbon(d, cx + 8, G - 154, 48, s=-1)
    r = np.random.default_rng(6)   # the stones
    S = [(cx - 142, G - 4, 46, 34), (cx + 146, G - 4, 50, 32), (cx - 72, G - 34, 44, 34), (cx + 70, G - 36, 46, 32), (cx, G - 44, 46, 34), (cx - 104, G, 44, 34), (cx - 34, G, 46, 38), (cx + 42, G, 48, 36), (cx + 112, G, 44, 32)]
    for x, y, a, b in S:
        k = r.uniform(.9, 1.1); g = tone((152, 150, 144), k); p = [(x - a, y), (x - a * .92, y - b * .6), (x - a * .5, y - b * r.uniform(.95, 1.1)), (x + a * .4, y - b * r.uniform(.95, 1.15)), (x + a * .92, y - b * .55), (x + a, y)]; P(d, p, g); P(d, [p[3], p[4], p[5], (x + a * .3, y), (x + a * .2, y - b * .5)], tone(g, .74), 0); P(d, [p[1], p[2], p[3], (x + a * .1, y - b * .66)], tone(g, 1.16), 0); L(d, p + [p[0]], INK, 2.8)
    for x, y in ((cx - 86, G - 66), (cx + 6, G - 78), (cx + 88, G - 66)):
        R(d, x - 5, y - 16, x + 5, y, (240, 230, 204, 255), 2); P(d, curve([(x, y - 34), (x + 6, y - 23), (x, y - 16), (x - 6, y - 23), (x, y - 34)], 5), (255, 196, 84, 255), 1.8)
    P(d, curve([(cx - 60, G - 40), (cx - 54, G - 22), (cx - 30, G - 22), (cx - 24, G - 40)], 5), (120, 78, 54, 255), 2.4); E(d, cx - 42, G - 40, 18, 5, (96, 140, 150, 255), 2.2)
    return done(im)
def camp_gate(w=720, h=600):
    """two great posts, a beam with skull and spears, open leaves of logs"""
    im, d = canvas(w, h); G = h - 4; cx = w / 2; pal = palisade()
    for x in (0, w - 116): im.alpha_composite(pal.crop((0, 0, 118, 236)).resize((118 * K, 236 * K), Image.LANCZOS), (x * K, (G - 232) * K))
    for m in (-1, 1):   # the open leaves
        x0, x1 = cx + m * 176, cx + m * 104; P(d, [(x0, G - 236), (x1, G - 206), (x1, G - 14), (x0, G)], tone(BARK, .8))
        for i in range(1, 5): t = i / 5; L(d, [(x0 + (x1 - x0) * t, G - 236 + 30 * t), (x0 + (x1 - x0) * t, G - 14 * t)], INK, 2)
        for a, b in ((190, 168), (58, 60)): beam(d, (x0, G - a), (x1, G - b), 12, tone(PALE, .84), 1)
    for m in (-1, 1):
        x = cx + m * 200; beam(d, (x, 120), (x, G), 46, BARK, 12, lw=3); P(d, [(x - 23, 122), (x, 80), (x + 23, 122), (x, 130)], PALE, 3); P(d, [(x + 2, 128), (x, 84), (x + 22, 122)], tone(PALE, .78), 0)
        for y in (212, 226, 240): rope(d, (x - 26, y), (x + 26, y), 9)
        for y in (G - 52, G - 34): R(d, x - 28, y, x + 28, y + 12, IRON, 2.4)
        P(d, [(x - 40, G), (x - 32, G - 24), (x + 30, G - 26), (x + 42, G)], (150, 148, 144, 255))
        beam(d, (x - m * 14, 300), (x - m * 78, 222), 17, tone(BARK, .9), 2)
    beam(d, (cx - 262, 200), (cx + 262, 200), 38, tone(BARK, 1.06), 14, lw=3); beam(d, (cx - 226, 158), (cx + 226, 158), 20, tone(PALE, .9), 6)
    for m in (-1, 1): E(d, cx + m * 262, 200, 12, 19, PALE, 2.6); E(d, cx + m * 262, 200, 6, 10, tone(PALE, .8), 1.4)
    for m in (-1, 1):   # crossed spears behind the skull
        a, b = (cx + m * 142, 196), (cx - m * 126, 34); L(d, [a, b], INK, 9); L(d, [a, b], (168, 116, 70, 255), 5); u = np.array(b) - np.array(a); u = u / np.hypot(*u); n = np.array((-u[1], u[0])); e = np.array(b); P(d, [tuple(e + n * 9), tuple(e + u * 38), tuple(e - n * 9), tuple(e - u * 8)], (206, 212, 218, 255), 2.4); ribbon(d, b[0] + (0 if m < 0 else -8), b[1] + 8, 34, s=m)
    skull(d, cx, 122, 1.02); 
    for x, l in ((cx - 128, 44), (cx - 92, 34), (cx + 94, 38), (cx + 130, 48)): L(d, [(x, 220), (x, 232)], INK, 2.4); P(d, curve([(x - 5, 230), (x - 8, 230 + l * .5), (x, 230 + l), (x + 8, 230 + l * .5), (x + 5, 230), (x - 5, 230)], 5), BONE, 2.2)
    R(d, cx - 88, 224, cx + 88, 288, tone(BARK, .84)); R(d, cx - 78, 233, cx + 78, 279, (46, 30, 26, 255), 2)
    for x in (cx - 70, cx + 70): L(d, [(x, 214), (x, 226)], INK, 5)
    return done(im)
def drying(w=260, h=190):
    """meat and small hides over a smoking fire"""
    im, d = canvas(w, h); G = h - 4
    for x in (24, w - 24): beam(d, (x - 14, G), (x + 6, 12), 10, BARK, 2); beam(d, (x + 14, G), (x - 6, 12), 10, BARK, 2)
    beam(d, (4, 30), (w - 4, 30), 11, PALE, 3)
    for i, (x, l, c) in enumerate(((56, 62, (170, 72, 58)), (84, 48, (150, 60, 52)), (112, 66, (178, 82, 62)), (142, 52, (158, 66, 54)), (172, 64, (172, 74, 60)), (202, 46, (150, 60, 52)))):
        L(d, [(x, 32), (x, 42)], INK, 2.4); P(d, curve([(x - 6, 40), (x - 12, 40 + l * .6), (x - 4, 40 + l), (x + 6, 40 + l * .92), (x + 12, 40 + l * .5), (x + 5, 40), (x - 6, 40)], 6), c + (255,), 2.4); L(d, curve([(x - 3, 50), (x - 6, 40 + l * .55), (x - 1, 34 + l)]), (228, 176, 150, 255), 2.4)
    for a, b in ((92, 150), (106, 166)): beam(d, (a, G - 8), (b, G - 14), 10, tone(BARK, .7), 1)
    P(d, curve([(112, G - 12), (118, G - 34), (128, G - 24), (134, G - 46), (142, G - 24), (150, G - 32), (150, G - 12), (112, G - 12)], 6), (238, 130, 48, 255), 2.2); P(d, curve([(122, G - 12), (128, G - 24), (134, G - 32), (141, G - 12), (122, G - 12)], 5), (255, 214, 110, 255), 0)
    return done(im)
def pelt(col=(128, 122, 124), w=120, h=170):
    """a pelt that hangs on a wall"""
    im, d = canvas(w, h); c = w / 2; p = curve([(c - 14, 12), (c + 14, 12), (c + 44, 10), (c + 52, 30), (c + 34, 48), (c + 38, 88), (c + 52, 116), (c + 40, 130), (c + 20, 118), (c + 6, 124), (c + 4, h - 6), (c - 4, h - 6), (c - 6, 124), (c - 20, 118), (c - 40, 130), (c - 52, 116), (c - 38, 88), (c - 34, 48), (c - 52, 30), (c - 44, 10), (c - 14, 12)], 6)
    P(d, p, col + (255,)); P(d, curve([(c + 6, 16), (c + 40, 14), (c + 30, 46), (c + 34, 90), (c + 40, 118), (c + 12, 110), (c + 16, 60), (c + 6, 16)], 6), tone(col, .76), 0); L(d, curve([(c - 8, 26), (c - 14, 64), (c - 10, 104)]), tone(col, 1.3), 4); L(d, p + p[:1], INK, 2.8); E(d, c, 12, 4, 4, IRON, 1.8); return done(im)
def camp():
    for n in BAYS: save('log', n, log_bay(n), WALL[n])
    save_roof('bark', shingles((122, 110, 84), (98, 112, 70)))
    save('camp', 'palisade', palisade()); save('camp', 'tower', tower()); save('camp', 'yurt', yurt()); save('camp', 'tent', tent()); save('camp', 'tent2', tent(300, 210, (150, 148, 108, 255), 4)); save('camp', 'frame', frame()); save('camp', 'frame2', frame(col=(178, 128, 84)))
    save('camp', 'shrine', bone_shrine()); save('camp', 'gate', camp_gate(), (360, 596)); save('camp', 'drying', drying()); save('camp', 'pelt', pelt(), (60, 12)); save('camp', 'pelt2', pelt((170, 116, 74)), (60, 12)); im, d = canvas(150, 130); antlers(d, 75, 112, 1.2); E(d, 75, 114, 20, 12, BARK); save('camp', 'antlers', done(im), (75, 118))


if __name__ == '__main__':
    want = sys.argv[1:] or ['camp', 'mist', 'marsh']
    for w in want: globals()[w]()
    M = json.load(open(D + 'parts.json')); M.update({k: {**M.get(k, {}), **v} for k, v in META.items()}); json.dump(M, open(D + 'parts.json', 'w'), indent=1); print({k: list(v) for k, v in META.items()})
