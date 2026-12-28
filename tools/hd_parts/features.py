"""Small parts of a face for mix and match: nose layers taken off the skin, drawn scars and marks, and a test sheet.
  features.py nose <face> ... | marks | sheet <out.jpg>      works on art/raw/hd1/cut (1248x1824)"""
import glob, json, os, sys, numpy as np, random, math
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
import comfy
C = os.path.join(comfy.RAW, "cut"); W, H = 1248, 1824; AX = {"f": 636, "m": 651}
load = lambda n: json.load(open(f"{C}/f/{n}.json")); img = lambda p: np.asarray(Image.open(p).convert("RGBA")).astype(np.float32)
def nose(n):
    """skin = the skin without a nose, nose = its lines and shade alone, so that it sits on any skin"""
    x, y, w, h = [v * 2 for v in load(n)["rects"]["skin"]]; s = img(f"{C}/f/{n}_skin.png"); yy, xx = np.mgrid[0:s.shape[0], 0:s.shape[1]]; yy = yy + y; xx = xx + x; ax = AX[n[0]]
    half = np.interp(yy, [850, 930, 1010], [44, 62, 82]); zone = (np.abs(xx - ax) < half) & (yy > 850) & (yy < 1016); m = nd.gaussian_filter(zone.astype(np.float32), 7) * nd.binary_dilation(zone, iterations=10)
    ring = nd.binary_dilation(zone, iterations=26) & ~nd.binary_dilation(zone, iterations=8); base = s[..., :3].copy(); hole = nd.binary_dilation(zone, iterations=12); lit = np.median(s[ring][:, :3], 0); ok = ring & (np.abs(s[..., :3] - lit).max(2) < 14)
    w8 = nd.gaussian_filter(ok.astype(np.float32), 30) + 1e-4; fill = np.dstack([nd.gaussian_filter(np.where(ok, s[..., i], 0), 30) / w8 for i in range(3)]); fill = np.where((w8 > .01)[..., None], fill, lit)
    a = np.clip((np.abs(s[..., :3] - fill).max(2) - 5) / 16, 0, 1) * m; box = (slice(820 - y, 1050 - y), slice(ax - 120 - x, ax + 120 - x))
    R = load(n)["rects"]   # what the splitter left of brow tails and of the corners of the mouth
    for k, px, py, dy in (("brow", 34, 12, 6), ("mouth", 22, 14, 14)):
        if k not in R: continue
        u, v, p, q = [z * 2 for z in R[k]]; area = (xx > u - px) & (xx < u + p + px) & (yy > v - py) & (yy < v + q + dy); area &= (np.abs(xx - ax) < 262) if k == "brow" else (np.abs(xx - ax) < 146) & (yy < 1074); val = base.max(2); dark = area & (val < np.median(val[ring]) - 34); dark = nd.binary_dilation(dark, iterations=6) & area
        good = ~dark & (s[..., 3] > 250); w9 = nd.gaussian_filter(good.astype(np.float32), 12) + 1e-3; g2 = np.dstack([nd.gaussian_filter(np.where(good, base[..., i], 0), 12) / w9 for i in range(3)]); e = np.clip(nd.gaussian_filter(dark.astype(np.float32), 2.5) * 1.6, 0, 1)[..., None]; base = base * (1 - e) + g2 * e
    out = np.dstack([s[..., :3], a * 255])[box]; Image.fromarray(out.clip(0, 255).astype("uint8")).save(f"{C}/f/{n}_nose.png"); bare = np.dstack([base * (1 - m[..., None]) + fill * m[..., None], s[..., 3]]); Image.fromarray(bare.clip(0, 255).astype("uint8")).save(f"{C}/f/{n}_bare.png")
def face(base, eyes, brow, nos, mouth, iris=(150, 104, 66)):
    im = Image.new("RGBA", (W, H)); b = load(base)["rects"]
    def put(n, k, r): im.alpha_composite(Image.open(f"{C}/f/{n}_{k}.png").convert("RGBA"), (r[0] * 2, r[1] * 2))
    put(base, "bare", b["skin"]); im.alpha_composite(Image.open(f"{C}/f/{nos}_nose.png"), (AX[nos[0]] - 120, 820)); e = load(eyes)["rects"]
    put(eyes, "white", e["white"]); i = img(f"{C}/f/{eyes}_iris.png"); i[..., :3] *= np.array(iris) / 190.; im.alpha_composite(Image.fromarray(i.clip(0, 255).astype("uint8")), (e["iris"][0] * 2, e["iris"][1] * 2)); put(eyes, "lash", e["lash"])
    put(brow, "brow", load(brow)["rects"]["brow"]); put(mouth, "mouth", load(mouth)["rects"]["mouth"]) if "mouth" in load(mouth)["rects"] else None; return im
# ---- scars and marks, drawn at 2x and brought down
SC = (176, 92, 84); DK = (128, 58, 58); PALE = (255, 232, 220)
def scar(d, pts, w=9, c=SC, stitch=0):
    p = [np.array(q, float) for q in pts]; line = [((1 - t) ** 3 * p[0] + 3 * (1 - t) ** 2 * t * p[1] + 3 * (1 - t) * t * t * p[2] + t ** 3 * p[3]) for t in np.linspace(0, 1, 60)]
    nrm = [np.array([-(line[min(i + 1, 59)] - line[max(i - 1, 0)])[1], (line[min(i + 1, 59)] - line[max(i - 1, 0)])[0]]) for i in range(60)]; nrm = [q / (np.hypot(*q) + 1e-6) for q in nrm]; th = [w * math.sin(math.pi * (i + 2) / 63) ** .6 for i in range(60)]
    for off, k, col in ((w * .5, 1.0, PALE), (0, 1.0, c), (-w * .12, .38, DK)): d.polygon([tuple((q + n * (t * k / 2) + n * off) * 2) for q, n, t in zip(line, nrm, th)] + [tuple((q - n * (t * k / 2) + n * off) * 2) for q, n, t in zip(line, nrm, th)][::-1], fill=col + (255 if col != PALE else 150,))
    for i in range(6, 56, stitch) if stitch else (): q, n = line[i], nrm[i]; d.line([tuple((q - n * w * 1.7) * 2), tuple((q + n * w * 1.7) * 2)], fill=DK + (255,), width=7)
def marks():
    os.makedirs(C + "/marks", exist_ok=True)
    for g in "fm":
        a = AX[g]; R = random.Random(8); M = {}
        def new(n): M[n] = Image.new("RGBA", (W * 2, H * 2)); return ImageDraw.Draw(M[n])
        d = new("scar_brow"); scar(d, [(a + 96, 640), (a + 112, 680), (a + 118, 710), (a + 140, 750)], 13)
        d = new("scar_nose"); scar(d, [(a - 120, 868), (a - 40, 896), (a + 40, 884), (a + 122, 912)], 13)
        d = new("scar_lip"); scar(d, [(a + 38, 990), (a + 50, 1030), (a + 40, 1070), (a + 58, 1120)], 11)
        d = new("scar_cross"); scar(d, [(a - 200, 900), (a - 165, 930), (a - 140, 960), (a - 110, 1000)], 13); scar(d, [(a - 110, 896), (a - 140, 930), (a - 165, 960), (a - 196, 1004)], 13)
        d = new("scar_stitched"); scar(d, [(a + 210, 880), (a + 170, 930), (a + 150, 980), (a + 92, 1040)], 11, stitch=8)
        d = new("scar_forehead"); scar(d, [(a - 70, 500), (a - 40, 560), (a - 60, 590), (a - 20, 660)], 14)
        d = new("scar_lightning")
        def bolt(x, y, ang, n, w):
            for i in range(n):
                q = (x + math.cos(ang) * 34, y + math.sin(ang) * 34); d.line([(x * 2, y * 2), (q[0] * 2, q[1] * 2)], fill=(190, 96, 104, 230), width=int(w * 2)); x, y = q; ang += R.uniform(-.7, .7); w *= .84
                if n > 3 and R.random() < .75: bolt(x, y, ang + R.choice((-.9, .9)), n // 2, w * .7)
        bolt(a + 226, 850, 2.6, 8, 6)
        d = new("freckles")
        for _ in range(64): s = R.choice((-1, 1)); x, y, r = a + s * abs(R.gauss(116, 46)), R.gauss(912, 26), R.uniform(2, 4.4); d.ellipse([(x - r) * 2, (y - r) * 2, (x + r) * 2, (y + r) * 2], fill=(188, 122, 92, R.randint(110, 200)))
        d = new("mole"); d.ellipse([(a + 78) * 2, 1012 * 2, (a + 90) * 2, 1024 * 2], fill=(74, 44, 44, 255))
        d = new("demon_veins")
        for s in (-1, 1):
            for k in range(4):
                x, y, an = a + s * (190 + k * 8), 770 + k * 34, (0.5 + k * .28) if s > 0 else math.pi - .5 - k * .28; w = 6
                for i in range(6): q = (x + math.cos(an) * 26, y + math.sin(an) * 26); d.line([(x * 2, y * 2), (q[0] * 2, q[1] * 2)], fill=(96, 26, 58, 225), width=max(2, int(w * 2))); x, y = q; an += R.uniform(-.6, .6); w *= .78
        d = new("lotus_seal")
        for ang, L in ((-1.05, 40), (1.05, 40), (-.55, 54), (.55, 54), (0, 66)):
            c, s = math.sin(ang), -math.cos(ang); P = [(0, 0), (-.24, .45), (0, 1), (.24, .45)]; d.polygon([((a + (u * -s + v * c) * L) * 2, (636 + (u * c + v * s) * L) * 2) for u, v in P], fill=(196, 40, 48, 255), outline=(228, 176, 84, 255))
        d = new("sword_seal"); d.polygon([(a * 2, 540 * 2), ((a + 9) * 2, 580 * 2), ((a + 5) * 2, 636 * 2), ((a - 5) * 2, 636 * 2), ((a - 9) * 2, 580 * 2)], fill=(70, 130, 200, 255)); d.line([((a - 18) * 2, 632 * 2), ((a + 18) * 2, 632 * 2)], fill=(70, 130, 200, 255), width=9)
        d = new("burn"); pts = [(a + 158 + 66 * math.cos(t) * R.uniform(.72, 1.1), 948 + 76 * math.sin(t) * R.uniform(.8, 1.1)) for t in np.linspace(0, 6.28, 26)]; d.polygon([(x * 2, y * 2) for x, y in pts], fill=(206, 124, 108, 170))
        for _ in range(38): t, q = R.uniform(0, 6.28), R.random() ** .5 * .8; x, y = a + 158 + 66 * q * math.cos(t), 948 + 76 * q * math.sin(t); r = R.uniform(6, 17); d.ellipse([(x - r) * 2, (y - r * .6) * 2, (x + r) * 2, (y + r * .6) * 2], fill=R.choice(((178, 86, 80, 170), (232, 158, 140, 170))))
        M["burn"] = M["burn"].filter(ImageFilter.GaussianBlur(5))
        gd = np.asarray(Image.open(f"{comfy.RAW}/guides/face_{g}_calm.png").convert("RGB").resize((W, H))).astype(int); yy, xx = np.mgrid[0:H, 0:W]; inside = nd.binary_erosion(nd.binary_opening((gd[..., 0] > 200) & (gd[..., 1] > 170) & (gd[..., 1] < 236) & (yy < 1200), iterations=2), iterations=3); inside = nd.binary_fill_holes(inside) & (np.abs(xx - a) < 262)   # nothing beyond the cheek
        for n, m in M.items():
            m = np.asarray(m.resize((W, H), Image.LANCZOS)).copy(); m[..., 3] = (m[..., 3] * nd.gaussian_filter(inside.astype(np.float32), 1.5)).astype("uint8"); Image.fromarray(m).save(f"{C}/marks/mark_{n}_{g}.png", optimize=True)
if __name__ == "__main__":
    if sys.argv[1] == "nose": [nose(n) for n in sys.argv[2:]]
    if sys.argv[1] == "marks": marks()
    if sys.argv[1] == "sheet":
        F = ["f_gentle", "f_noble", "f_sly", "f_rough", "f_sharp"]; B = "f_gentle"; Z = (330, 560, 942, 1230); cell = (300, 328); K = [os.path.basename(p)[5:-6] for p in sorted(glob.glob(C + "/marks/*_f.png"))]
        o = Image.new("RGB", (cell[0] * 7, cell[1] * 6), (196, 204, 190)); dr = ImageDraw.Draw(o)
        def show(im, c, r, box=Z): t = Image.new("RGBA", (W, H), (196, 204, 190, 255)); t.alpha_composite(im); o.paste(t.convert("RGB").crop(box).resize((cell[0] - 6, cell[1] - 6), Image.LANCZOS), (c * cell[0], r * cell[1]))
        for r, slot in enumerate(("eyes", "brow", "nose", "mouth")):
            for c, f in enumerate(F): a = dict(base=B, eyes=B, brow=B, nos=B, mouth=B); a["nos" if slot == "nose" else slot] = f; show(face(**a), c, r)
        rnd = random.Random(12)
        for r in range(4):
            for c in (5, 6): show(face(*[rnd.choice(F) for _ in range(5)], iris=rnd.choice(((90, 140, 190), (110, 160, 110), (190, 90, 80), (150, 120, 190), (200, 160, 70)))), c, r)
        for i, k in enumerate(K[:14]): im = face(*[F[i % 5]] * 5); im.alpha_composite(Image.open(f"{C}/marks/mark_{k}_f.png")); show(im, i % 7, 4 + i // 7, (330, 460, 942, 1130))
        o.save(sys.argv[2], quality=92); print(K)
