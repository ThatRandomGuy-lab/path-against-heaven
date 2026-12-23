#!/usr/bin/env python3
"""V5 (DESIGN/43): the grounds of the clickable towns in the look of the story scenes, by mix and match: sky, mountains, city
silhouettes, water, trees and ships from the kit; the old flat ground (tag d5354b1) gives the shapes of paths and terraces and
gets grass, earth and stone from textures, and a golden light.  python3 tools/places/town_dusk.py [town ...]"""
import io, os, subprocess, sys
import numpy as np
from PIL import Image, ImageChops, ImageEnhance, ImageFilter
from scipy import ndimage as nd
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); A = ROOT + "/project/art/"; P = A + "scene/"; W, H = 1920, 1080
sys.path.insert(0, ROOT + "/DESIGN/samples/43-one-look")
def flat(n): return Image.open(io.BytesIO(subprocess.run(["git", "-C", ROOT, "show", "fc14a3c:project/art/towns/%s.jpg" % n], capture_output=True).stdout)).convert("RGB")
def load(n):
    for f in (P + n + ".png", P + n + ".jpg", A + "buildings/plans/" + n + ".webp"):
        if os.path.exists(f): return Image.open(f).convert("RGBA")
    raise SystemExit("no part " + n)
def noise(seed, s, sx=None): r = nd.gaussian_filter(np.random.default_rng(seed).normal(size=(H, W)), (s, sx or s)); return r / r.std()
class T:
    def __init__(s, name, sky, tint=(1, 1, 1), y=0.0):
        s.name = name; im = load(sky); k = max(W / im.width, 700 / im.height); im = im.resize((int(im.width * k) + 1, int(im.height * k) + 1), Image.LANCZOS); y = int(y * im.height); im = im.crop((0, y, W, y + 700)); s.im = Image.new("RGB", (W, H)); s.im.paste(im.convert("RGB")); s.mul(tint)
    def arr(s): return np.asarray(s.im).astype(np.float32)
    def set(s, a): s.im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
    def mul(s, t): s.set(s.arr() * np.array(t, np.float32))
    def put(s, n, x, foot, h=None, w=None, tint=(1, 1, 1), haze=None, flip=False, a=1.0, add=0, shade=0, shadow=0, side=0, top=0, blur=0, clip=None):
        im = load(n) if isinstance(n, str) else n
        if flip: im = im.transpose(Image.FLIP_LEFT_RIGHT)
        if h and w: im = im.resize((int(w), int(h)), Image.LANCZOS)
        elif h: im = im.resize((max(1, int(im.width * h / im.height)), int(h)), Image.LANCZOS)
        else: im = im.resize((int(w), max(1, int(im.height * w / im.width))), Image.LANCZOS)
        if blur: im = im.filter(ImageFilter.GaussianBlur(blur))
        q = np.asarray(im).astype(np.float32).copy(); c = q[..., :3] * np.array(tint, np.float32); y = np.linspace(0, 1, im.height)[:, None]; xx = np.linspace(0, 1, im.width)[None, :]
        if haze: c = c * (1 - haze[1]) + np.array(haze[0], np.float32) * haze[1]
        c = c * (1 - shade * y)[..., None]; al = q[..., 3] * a
        if side: al = al * np.clip(np.minimum(xx, 1 - xx) / side, 0, 1)
        if top: al = al * np.clip(y / top, 0, 1)
        if clip is not None: al[int(clip * im.height):] = 0
        if shadow: s.shadow(x, foot, im.width * shadow, im.width * shadow * .16)
        o = Image.fromarray(np.dstack([np.clip(c, 0, 255), np.clip(al, 0, 255)]).astype(np.uint8), "RGBA"); X, Y = int(x - im.width / 2), int(foot - im.height)
        if add: l = Image.new("RGB", (W, H)); l.paste(o.convert("RGB"), (X, Y), o); s.set(s.arr() + np.asarray(l).astype(np.float32) * add)
        else: s.im.paste(o, (X, Y), o)
        return s
    def shadow(s, x, y, rx, ry, k=.55):   # long, towards the lower right
        yy, xx = np.mgrid[0:H, 0:W]; d = ((xx - x - rx * .5) / rx) ** 2 + ((yy - y - ry * .35) / ry) ** 2; m = np.clip(1 - d, 0, 1) ** .7 * k; s.set(s.arr() * (1 - m[..., None] * np.array([.72, .66, .5])))
    def water(s, y0, y1, tint=(1.0, .9, .84), sun=900):
        im = load("ground_water").convert("RGB").resize((W, y1 - y0), Image.LANCZOS); q = np.asarray(im).astype(np.float32) * np.array(tint); t = np.linspace(0, 1, y1 - y0)[:, None, None]; sky = s.arr()[max(0, y0 - (y1 - y0) * 1):y0][::-1]; sky = sky[:q.shape[0]] if sky.shape[0] >= q.shape[0] else np.resize(sky, q.shape)
        sky = nd.gaussian_filter(sky, (2, 14, 0)); q = q * (.42 + .3 * t) + sky * (.58 - .3 * t); xx = np.arange(W)[None, :, None]; g = np.exp(-((xx - sun) / 210.) ** 2) * (noise(5, 1.2, 9)[y0:y1, :, None] > .75); q = q + g * np.array([255, 214, 140]) * .55; o = s.arr(); o[y0:y1] = q; s.set(o)
    def ground(s, y0, soft=10, seed=1, grassy=1.0):
        f = flat(s.name); o = np.asarray(f).astype(np.float32); h = np.asarray(f.convert("HSV")).astype(int); lum = o.mean(axis=2)
        green = (h[..., 0] > 40) & (h[..., 0] < 112) & (h[..., 1] > 55); tan = (h[..., 0] < 40) & (h[..., 1] > 52) & (lum > 95); G = nd.gaussian_filter(green.astype(np.float32), 3.0)[..., None]; E = nd.gaussian_filter((tan & ~green).astype(np.float32), 2.0)[..., None]
        tile = np.asarray(Image.open(A + "ground/dh_grass.jpg").convert("RGB").resize((760, 520), Image.LANCZOS)).astype(np.float32); grass = np.tile(tile, (3, 4, 1))[:H, :W]
        d = np.clip(lum / nd.gaussian_filter(lum, 40), .55, 1.35)[..., None]; n1, n2, n3 = noise(seed, 3, 7)[..., None], noise(seed + 1, 26, 60)[..., None], noise(seed + 2, 70, 170)[..., None]
        grass = grass * (.80 + .42 * d - .22) * np.array([1.02, .96, .80]); earth = np.array([146, 118, 90.]) * (d ** 1.2) * (1 + .022 * n1 + .05 * n2); stone = o * (d ** .5) * np.array([.86, .82, .80]) * (1 + .018 * n1 + .045 * n2); moss = np.clip((n2 - 1.3) * 1.2, 0, 1) * .16; stone = stone * (1 - moss) + np.array([96, 118, 70.]) * moss * (stone / 190)
        a = grass * G * grassy + earth * E + stone * np.clip(1 - G - E, 0, 1) if grassy == 1.0 else earth * np.clip(G + E, 0, 1) + stone * np.clip(1 - G - E, 0, 1)
        yy, xx = np.mgrid[0:H, 0:W]; x, y = xx / W, yy / H; sunny = np.clip(.62 + .30 * n3[..., 0] + .25 - .5 * x, 0, 1); sunny = np.clip((sunny - .38) * 2.6, 0, 1); sunny = nd.gaussian_filter(sunny, 26)[..., None]
        a = a * (np.array([1.24, 1.09, .86]) * sunny + np.array([.66, .70, .86]) * (1 - sunny)); w = np.clip((yy - y0) / soft, 0, 1)[..., None]; b = s.arr(); s.set(b * (1 - w) + a * w)
    def light(s, x=.12, k=.42, col=(255, 196, 104), rays=.30):
        yy, xx = np.mgrid[0:H, 0:W]; d = np.hypot((xx / W - x) * 1.25, yy / H * .95); g = np.clip(1 - d / .95, 0, 1)[..., None] ** 1.5; s.set(s.arr() + np.array(col) * g * k)
        if rays: s.put("fx_rays", W * (x + .22), 960, h=1250, w=1700, add=rays, tint=(1, .84, .5))
    def finish(s, sat=1.10, con=1.05, vig=.42):
        s.im = ImageEnhance.Contrast(ImageEnhance.Color(s.im).enhance(sat)).enhance(con); yy, xx = np.mgrid[0:H, 0:W]; d = np.hypot(xx / W - .5, (yy / H - .5) * 1.05); m = (np.clip((d - .36) / .42, 0, 1) ** 1.4 * vig)[..., None]; s.set(s.arr() * (1 - m) + np.array([18, 16, 40]) * m); s.im.save(A + "towns/%s.jpg" % s.name, quality=92); print(s.name)
WARM = (236, 190, 150)
def skyline(t, y, seed, tower, tx):
    r = np.random.default_rng(seed); names = ["c_house", "c_store", "c_guild", "c_clinic", "c_house2", "c_inn", "q_side", "c_pills", "w_inn", "x_side", "m_inn"]
    for row, (dy, h, hz) in enumerate(((-34, 96, .62), (-8, 112, .50), (22, 128, .36))):
        x = -40
        while x < W + 60:
            n = names[r.integers(len(names))]; im = load(n); two = im.height / im.width > .66; hh = h * (1.35 if two else 1.0) * r.uniform(.92, 1.08); t.put(n, x + 60, y + dy, h=hh, haze=(WARM, hz), flip=bool(r.integers(2)), tint=(.9, .86, .95)); x += im.width * hh / im.height * .74
        if row == 1: t.put(tower, tx, y + 14, h=330, haze=(WARM, .30))
def willow_ferry():
    t = T("willow_ferry", "sky_dusk", (1.10, 1.10, 1.0), .46); t.put("fx_glow", 360, 520, w=1500, h=1100, add=.55, tint=(1, .74, .42)); t.put("far_karst", 960, 300, w=2100, h=300, haze=((226, 164, 150), .55), side=.05); t.put("far_hills", 960, 330, w=2200, h=170, tint=(.55, .62, .62), haze=((206, 150, 140), .42))
    t.water(262, 430, sun=420); t.put("fx_mist", 960, 330, w=2300, h=150, a=.7, tint=(1.1, .92, .84)); t.ground(424, 14, 3)
    t.put("obj_boat", 560, 372, w=250); t.put("obj_boat_small", 330, 330, h=74); t.put("obj_bridge", 330, 560, w=190, h=170)
    for x, y, h, f in ((70, 640, 640, 0), (1430, 640, 560, 1), (1850, 690, 700, 0)): t.put("obj_willow_green", x, y, h=h, flip=bool(f), shadow=.42, tint=(.90, .88, .80), clip=.93, side=.10, top=.13)
    t.put("obj_reeds", 30, 1100, h=330, tint=(.8, .74, .6)); t.put("obj_reeds", 1890, 1090, h=260, flip=True, tint=(.7, .66, .58)); t.light(); t.finish()
def qinghe_city():
    t = T("qinghe_city", "sky_dusk", (1.10, 1.10, 1.0), .46); t.put("fx_glow", 420, 560, w=1700, h=1100, add=.5, tint=(1, .74, .42)); t.put("far_karst", 960, 250, w=2100, h=250, haze=((228, 170, 152), .6)); skyline(t, 300, 4, "w_tower", 1000); t.ground(300, 6, 5); t.water(404, 484, sun=520)
    t.put("fx_mist", 960, 450, w=2300, h=130, a=.5, tint=(1.1, .92, .84))
    for x, y, h, f in ((56, 566, 470, 0), (1510, 560, 380, 1), (1880, 648, 620, 0)): t.put("obj_tree_broad", x, y, h=h, flip=bool(f), shadow=.36, tint=(1.0, .92, .80))
    t.light(); t.finish()
def qinghe_upper():
    t = T("qinghe_upper", "sky_dawn", (1.12, 1.0, .96)); t.put("fx_glow", 420, 560, w=1700, h=1100, add=.42, tint=(1, .72, .50)); t.put("far_peaks", 420, 330, w=900, haze=((236, 196, 190), .62)); t.put("far_karst", 1300, 280, w=1500, h=260, haze=((236, 192, 180), .62), side=.08); skyline(t, 306, 9, "c_lord", 1036); t.ground(306, 6, 7); t.water(438, 504, (1.0, .92, .95), sun=600)
    for x, y, h, f in ((70, 560, 480, 0), (1500, 520, 330, 1), (1850, 560, 520, 0), (330, 520, 210, 1)): t.put("obj_plum_white", x, y, h=h, flip=bool(f), shadow=.34)
    t.put("fx_leaves", 960, 1000, w=1800, h=1000, tint=(1, .72, .82)); t.light(col=(255, 190, 130), k=.36); t.finish()
def qinghe_harbour():
    t = T("qinghe_harbour", "sky_dusk", (1.10, 1.10, 1.0), .46); t.put("fx_glow", 700, 560, w=1700, h=1000, add=.55, tint=(1, .72, .40)); t.put("far_karst", 960, 300, w=2100, h=270, haze=((224, 160, 148), .55)); t.put("far_hills", 960, 340, w=2300, h=160, tint=(.52, .58, .62), haze=((200, 146, 140), .40)); t.water(312, 500, sun=720)
    t.put("obj_junk_red", 1580, 412, h=170, haze=(WARM, .34)); t.put("obj_junk_cream", 640, 396, h=130, haze=(WARM, .42), flip=True); t.put("obj_junk_red", 190, 508, h=400); t.put("obj_junk_cream", 1230, 506, h=350); t.put("obj_boat", 860, 470, w=230); t.put("fx_mist", 960, 420, w=2300, h=140, a=.55, tint=(1.1, .9, .82))
    t.ground(500, 5, 11, grassy=0.0); t.light(x=.3); t.finish()
def qingxu_sect():
    t = T("qingxu_sect", "sky_dawn", (1.10, 1.02, .96)); t.put("fx_glow", 640, 520, w=1700, h=1000, add=.5, tint=(1, .78, .46)); t.put("far_peaks", 1500, 330, w=1000, haze=((232, 196, 186), .55)); t.put("far_karst", 520, 320, w=1500, h=300, haze=((234, 192, 172), .55), side=.08); t.put("fx_mist", 960, 330, w=2300, h=170, a=.9, tint=(1.1, .98, .92)); t.ground(262, 26, 13)
    for x, y, h, f in ((40, 330, 330, 0), (140, 318, 270, 1), (300, 322, 320, 0), (560, 296, 200, 1), (1290, 300, 220, 0), (1390, 306, 190, 1), (1660, 330, 300, 0), (1760, 318, 260, 1), (1870, 332, 360, 0)): t.put("obj_fir", x, y, h=h, flip=bool(f), haze=((222, 190, 168), .22), shadow=.3)
    for x, y, h, f in ((30, 570, 520, 0), (1890, 560, 560, 1), (1800, 520, 360, 0)): t.put("obj_fir", x, y, h=h, flip=bool(f), shadow=.34)
    t.put("obj_rock", 90, 730, h=90, tint=(.8, .8, .78)); t.put("obj_rock", 1880, 1040, h=120, tint=(.7, .7, .74)); t.put("obj_well", 828, 850, h=135, shadow=.6); t.light(x=.25); t.finish()
if __name__ == "__main__":
    for n in sys.argv[1:] or ["willow_ferry", "qinghe_city", "qinghe_upper", "qinghe_harbour", "qingxu_sect"]: globals()[n]()
