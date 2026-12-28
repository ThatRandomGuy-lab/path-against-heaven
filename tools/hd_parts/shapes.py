"""Shapes that keep the sets apart from each other: blades, battle floors that tile, halls, cuts of clothes, fans of tails."""
import math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import comfy
G = os.path.join(comfy.RAW, "guides"); INK = (24, 22, 28); GOLD = (214, 168, 70)
EDGE = {"none": "plain", "fire": "flame", "water": "wave", "wood": "thorn", "metal": "broad", "earth": "block", "ice": "shard", "lightning": "bolt", "wind": "slim", "blood": "fang", "poison": "wave", "dark": "fang", "light": "broad", "illusion": "slim", "space": "shard", "time": "ring", "gravity": "block", "chaos": "wave", "magma": "shard"}
def edge(kind, t, side, rnd):
    """How far the edge of a blade stands out (1 = as drawn) at t along it"""
    if kind == "flame": return 1 + .34 * math.sin(t * 34 + side)
    if kind == "wave": return 1 + .24 * math.sin(t * 21 + (0 if side > 0 else math.pi))
    if kind == "thorn": return 1 + (.75 * max(0, 1 - ((t * 7 + (.5 if side > 0 else 0)) % 1) * 3))
    if kind == "broad": return 1.28 + .25 * math.sin(t * math.pi)
    if kind == "block": return 1.45 if int(t * 6) % 2 else 1.2
    if kind == "shard": return 1 + .5 * abs(((t * 6.5 + side * .2) % 1) - .5) * 2
    if kind == "bolt": return 1 + (.5 if (t * 6) % 1 < .5 else -.25) * side
    if kind == "slim": return .72 + .2 * math.sin(t * 3)
    if kind == "fang": return 1 + (.6 * (1 - (t * 8) % 1) if side > 0 else .05)
    if kind == "ring": return 1 + (.55 if (t * 4) % 1 < .3 else 0)
    return 1
def blade(x0, x1, y, top, bot, kind):
    n = 90; P = []; r = random.Random(4)
    for side, f in ((-1, top), (1, bot)):
        row = [(x0 + (x1 - x0) * i / n, y + side * abs(f(i / n)) * (edge(kind, i / n, side, r) if i < n - 6 else 1)) for i in range(n + 1)]; P += row if side < 0 else row[::-1]
    return P
# ---- floors: a pattern that repeats exactly, painted over and then made to tile again by the cutter
FL = {   # base, crack or joint, speckles, cells, width of the joints, square slabs?
 "forest": ((92, 142, 70), (70, 116, 56), (190, 210, 110), 90, 0, 0), "hills": ((176, 160, 88), (140, 122, 70), (112, 138, 66), 70, 0, 0), "ravine": ((150, 148, 144), (92, 90, 90), (186, 184, 178), 60, 5, 0), "marsh": ((74, 78, 60), (48, 54, 44), (96, 128, 70), 36, 4, 0), "cliffs": ((120, 132, 150), (74, 84, 102), (176, 190, 176), 30, 6, 0),
 "sect_arena": ((206, 200, 186), (128, 126, 108), (180, 186, 160), 16, 8, 1), "blood_earth": ((86, 62, 56), (132, 28, 30), (58, 44, 44), 44, 5, 0), "snow": ((232, 240, 248), (186, 206, 230), (255, 255, 255), 24, 3, 0), "jade": ((222, 234, 228), (206, 170, 92), (198, 220, 212), 16, 6, 1), "netherworld": ((48, 50, 60), (60, 150, 146), (76, 78, 88), 40, 4, 0),
 "desert": ((226, 192, 126), (200, 160, 98), (244, 216, 158), 60, 0, 0), "bamboo": ((172, 158, 98), (130, 116, 68), (206, 196, 130), 130, 3, 0), "autumn": ((178, 92, 48), (128, 58, 38), (226, 170, 66), 130, 3, 0), "lava": ((54, 46, 48), (246, 120, 36), (78, 66, 66), 34, 6, 0), "temple": ((104, 96, 92), (62, 56, 54), (134, 122, 108), 25, 7, 1), "bronze": ((112, 104, 72), (66, 60, 46), (86, 140, 118), 16, 8, 1)}
def floor(name, N=1024):
    base, joint, spot, cells, w, square = FL[name]; r = np.random.default_rng(sum(map(ord, name))); yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
    if square: k = int(cells ** .5); s = N // k; pts = None; d = np.minimum(np.minimum(xx % s, s - xx % s), np.minimum(yy % s, s - yy % s)); idx = (yy // s * k + xx // s).astype(int)
    else:
        pts = r.random((cells, 2)) * N; D = np.full((2, N, N), 1e9, np.float32); idx = np.zeros((N, N), int)
        for i, (px, py) in enumerate(pts):
            dx = np.abs(xx - px); dy = np.abs(yy - py); q = np.hypot(np.minimum(dx, N - dx), np.minimum(dy, N - dy)); near = q < D[0]; D[1] = np.where(near, D[0], np.minimum(D[1], q)); idx = np.where(near, i, idx); D[0] = np.where(near, q, D[0])
        d = (D[1] - D[0]) / 2
    tone = r.uniform(.88, 1.1, cells)[idx % cells][..., None]; a = np.array(base, np.float32) * tone
    if w: m = np.clip(1.4 - d / w, 0, 1)[..., None]; a = a * (1 - m) + np.array(joint, np.float32) * m
    im = Image.fromarray(a.clip(0, 255).astype("uint8")); dr = ImageDraw.Draw(im); R = random.Random(name)
    for _ in range(900 if not w else 380):
        x, y, s, t = R.random() * N, R.random() * N, R.uniform(3, 11), R.uniform(0, 3.14)
        for ox in (-N, 0, N):
            for oy in (-N, 0, N): c, v = math.cos(t) * s, math.sin(t) * s; dr.polygon([(x + ox - c, y + oy - v), (x + ox + v * .4, y + oy - c * .4), (x + ox + c, y + oy + v), (x + ox - v * .4, y + oy + c * .4)], fill=spot if R.random() < .6 else joint)
    im.filter(ImageFilter.GaussianBlur(1.2)).save(f"{G}/ground_tex_{name}.png")
def halls():
    W, H = 1344, 768
    for n, wall, wood, light in (("wall_scroll_hall", (226, 214, 188), (92, 48, 38), (246, 232, 196)), ("wall_demon_hall", (58, 48, 58), (34, 28, 34), (200, 60, 40))):
        im = Image.new("RGB", (W, H), wall); d = ImageDraw.Draw(im); L = dict(outline=INK, width=4); d.rectangle([0, 0, W, 96], fill=wood, **L); d.rectangle([0, 640, W, H], fill=tuple(int(v * .7 + 20) for v in wood), **L); d.rectangle([0, 600, W, 646], fill=wood, **L)
        for x in (40, 330, 954, 1244): d.rectangle([x, 60, x + 60, 640], fill=(150, 40, 36) if n == "wall_scroll_hall" else (28, 26, 32), **L); d.rectangle([x - 14, 604, x + 74, 646], fill=(150, 146, 140), **L); [d.polygon([(x - 60 + k * 20, 96 + k * 14), (x + 120 - k * 20, 96 + k * 14), (x + 110 - k * 20, 110 + k * 14), (x - 50 + k * 20, 110 + k * 14)], fill=(50, 110, 120) if n == "wall_scroll_hall" else GOLD, **L) for k in range(3)]
        cx, cy, r = 672, 350, 196; d.ellipse([cx - r - 22, cy - r - 22, cx + r + 22, cy + r + 22], fill=wood if n == "wall_scroll_hall" else GOLD, **L); d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=light, **L)
        if n == "wall_scroll_hall":
            for k in range(-3, 4): h = int((r * r - (k * 52) ** 2) ** .5); d.line([(cx + k * 52, cy - h), (cx + k * 52, cy + h)], fill=wood, width=7); d.line([(cx - h, cy + k * 52), (cx + h, cy + k * 52)], fill=wood, width=7)
            for x in (150, 1070): d.rectangle([x, 170, x + 124, 500], fill=(240, 234, 216), **L); d.rectangle([x - 8, 160, x + 132, 176], fill=wood, **L); d.rectangle([x - 8, 494, x + 132, 510], fill=wood, **L); d.polygon([(x + 14, 420), (x + 46, 270), (x + 72, 360), (x + 96, 300), (x + 112, 420)], fill=(120, 126, 130))
        else:
            d.ellipse([cx - 90, cy - 70, cx - 24, cy - 14], fill=(250, 200, 80)); d.ellipse([cx + 24, cy - 70, cx + 90, cy - 14], fill=(250, 200, 80)); d.polygon([(cx - 100, cy + 50), (cx + 100, cy + 50), (cx + 60, cy + 120), (cx - 60, cy + 120)], fill=(28, 20, 26))
            for x in (160, 1080): d.polygon([(x, 110), (x + 110, 110), (x + 110, 470), (x + 55, 520), (x, 470)], fill=(140, 24, 30), **L)
        im.save(f"{G}/{n}.png")
def smooth(m): return m.resize((m.width // 3, m.height // 3)).filter(ImageFilter.MedianFilter(5)).resize(m.size, Image.LANCZOS)   # wipes laces and buttons
def cut_of(m, part, fit):
    """Draws the cut of an outfit over a limb: crossed collar, trims, plates, patches"""
    a = m.getchannel("A"); w, h = m.size; o = m.copy(); d = ImageDraw.Draw(o); T = {"sect": (110, 170, 176), "noble": GOLD, "demon": (190, 150, 90), "warrior": (190, 140, 74), "wander": (90, 72, 56)}[fit]
    if part.startswith("shin"): o = smooth(o); d = ImageDraw.Draw(o); d.line([(0, h * .12), (w, h * .12)], fill=T, width=9)
    if part == "chest":
        base = m.resize((1, 1)).getpixel((0, 0))[:3]; o = smooth(o); d = ImageDraw.Draw(o); d.line([(w * .34, 0), (w * .3, h * .45), (w * .5, h)], fill=(236, 232, 224), width=22); d.line([(w * .4, 0), (w * .36, h * .45), (w * .58, h)], fill=T, width=13)
        if fit == "warrior": [d.arc([x, y, x + 34, y + 34], 0, 180, fill=T, width=5) for y in range(int(h * .3), h, 24) for x in range(int(w * .25) + (y // 24 % 2) * 17, w, 34)]
        if fit in ("noble", "demon"): d.ellipse([w * .55, h * .35, w * .85, h * .75], outline=T, width=8); d.arc([w * .6, h * .42, w * .8, h * .68], 20, 300, fill=T, width=8)
    if part == "apron":
        d.line([(6, 0), (6, h - 8), (w - 8, h - 8), (w - 8, 0)], fill=T, width=12)
        if fit == "demon": [d.polygon([(x, h), (x + 14, h - 34), (x + 28, h)], fill=(0, 0, 0)) for x in range(0, w, 28)]
        elif fit == "warrior": [d.rectangle([x, y, x + 24, y + 30], outline=T, width=5) for y in range(8, h - 40, 34) for x in range(14, w - 30, 28)]
        elif fit == "wander": [d.rectangle([w * p, h * q, w * p + 46, h * q + 40], fill=(112, 92, 70), outline=INK, width=4) for p, q in ((.2, .25), (.5, .55))]
        else: [d.arc([w * .2, h * q, w * .8, h * (q + .3)], 180, 360, fill=T, width=7) for q in (.2, .4, .6)]
    if part.startswith("arm_lo"): d.line([(0, h * .2), (w, h * .2)], fill=T, width=9); fit == "warrior" and [d.line([(0, h * q), (w, h * q)], fill=T, width=5) for q in (.35, .5, .65)]
    if part.startswith("arm_up") and fit in ("warrior", "demon"): d.pieslice([-10, -h * .1, w + 10, h * .42], 0, 360, fill=T, outline=INK, width=5); d.arc([4, 0, w - 4, h * .34], 20, 160, fill=INK, width=4)
    if part.startswith("thigh") and fit in ("noble", "sect"): [d.line([(w * p, 0), (w * (p - .1), h)], fill=tuple(int(v * .8) for v in T), width=5) for p in (.4, .62)]
    o.putalpha(a); return o
def plumes(pivot, n=9, long=430):
    """n separate, bushy fox tails behind the root, thick in the middle, with furry edges and a pale blue tip; same answer as tails()"""
    S = 1400; c = Image.new("RGBA", (S, S)); o = S // 2; rnd = random.Random(9); order = sorted(range(n), key=lambda i: -abs(i - (n - 1) / 2))
    for i in order:
        u = i / (n - 1); a = math.radians(-78 + 112 * u + rnd.uniform(-5, 5)); L = long * rnd.uniform(.78, 1.05); turn = rnd.choice((-1, 1)) * rnd.uniform(.5, .9); x = y = o; pts = []
        for s in range(61):
            q = s / 60; b = a + turn * math.sin(q * 5) * .7; x += math.cos(b) * L / 60; y += math.sin(b) * L / 60; pts.append((x, y, b, 10 + 46 * math.sin(math.pi * min(1, q ** 1.15)) ** .8))
        shade = 1 - .2 * (i % 2); d = ImageDraw.Draw(c)
        for layer in (0, 1):   # tufts first in shadow, then in the light, all lying towards the tip
            for s, (x, y, b, w) in enumerate(pts):
                q = s / 60; base = (238, 236, 246) if q + rnd.uniform(-.06, .06) < .78 else (150, 205, 245)
                for side in ((-1, 1) if layer == 0 else (-.55, -.15, .2, .6)):
                    k = shade * (.72 if layer == 0 else rnd.uniform(.9, 1.03)); nx, ny = -math.sin(b) * side, math.cos(b) * side; tx, ty = x + nx * w * (1.15 if layer == 0 else .8) + math.cos(b) * rnd.uniform(26, 48), y + ny * w * (1.15 if layer == 0 else .8) + math.sin(b) * rnd.uniform(26, 48)
                    d.polygon([(x - nx * w * .3, y - ny * w * .3), (x + nx * w * .9 - math.cos(b) * 14, y + ny * w * .9 - math.sin(b) * 14), (tx, ty)], fill=tuple(min(255, round(v * k)) for v in base) + (255,))
    px, py = pivot; b = c.getbbox(); return c.crop(b), (o - px - b[0], o - py - b[1])
def tails(m, pivot, angles, k=1):
    """A fan of tails turned about the root; gives the picture and how far it grew to the left and the top"""
    S = 1700; c = Image.new("RGBA", (S, S)); px, py = pivot; m = m.resize((round(m.width * k), round(m.height * k)), Image.LANCZOS); qx, qy = round(px * k), round(py * k); one = Image.new("RGBA", (S, S)); one.paste(m, (round(S // 2 - qx), round(S // 2 - qy)))
    for a in angles: c.alpha_composite(one.rotate(a, Image.BICUBIC, center=(S // 2, S // 2)))
    b = c.getbbox(); return c.crop(b), (S // 2 - px - b[0], S // 2 - py - b[1])
