"""Two new sets for the building kit (bays, ends, roofs) with 1.5 times the pixels, on the grid of tools/building_parts/guide_house.py.
  houses.py guides | paint | cut <set> <take walls> <take roof>"""
import json, os, sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); sys.path.append(os.path.join(HERE, "..", "building_parts"))
import comfy, guide_house as gh
from cut import soft, inner, bleed, pieces
from scenes import FILM, KEYS, NEG
RAW = comfy.RAW; K = 1.5; PINK = (226, 40, 214)
gh.STYLES["lac"] = dict(wall=(226, 210, 180), wood=(58, 34, 36), dark=(38, 22, 26), tile=(196, 146, 62), line=(134, 90, 36), stone=(170, 166, 160), ridge=(150, 104, 40))
gh.STYLES["pal"] = dict(wall=(238, 236, 228), wood=(168, 44, 38), dark=(120, 34, 32), tile=(44, 82, 156), line=(24, 44, 96), stone=(226, 230, 232), ridge=(222, 176, 78))
gh.STYLES["dem"] = dict(wall=(66, 58, 68), wood=(96, 22, 30), dark=(30, 24, 30), tile=(58, 54, 68), line=(30, 26, 36), stone=(88, 84, 94), ridge=(150, 34, 38))
gh.STYLES["bam"] = dict(wall=(198, 190, 128), wood=(134, 146, 74), dark=(78, 88, 44), tile=(176, 150, 104), line=(122, 98, 62), stone=(134, 134, 128), ridge=(128, 104, 66))
TEXT = {"lac": "rich merchant's hall of ancient china, black and dark red lacquered wooden pillars and beams with thin gold trim, cream walls, painted blue and gold beam, (golden yellow glazed tile roof:1.3) with upturned eaves, lattice paper windows glowing warm, double lacquered door with gold studs in the middle, white stone foundation",
        "pal": "palace hall of an immortal sect, white jade walls with golden cloud carving, vermilion pillars, painted blue and green beams with rows of golden bracket sets, glazed sapphire blue tile roof, golden ridge with dragon ends and flying eaves, golden lattice windows glowing, tall red double door with golden studs in the middle, white jade foundation",
        "dem": "great hall of a demonic sect, black stone walls with carved beast faces, dark crimson pillars with golden dragons, black iron tile roof, blood red ridge with horned dragon ends and flying eaves, lattice windows glowing red, heavy black double door with golden studs in the middle, dark stone foundation",
        "bam": "hermit's bamboo house of ancient china, walls of bound green and yellow bamboo poles, bamboo posts, thick brown reed thatch roof, lattice paper windows glowing warm, woven bamboo double door in the middle, rough stone foundation"}
ORDER = ("lac", "bam", "pal", "dem")   # fixed, so the seeds stay
def jobs(): return [dict(name=f"house{3 if s == 'lac' else 2}_{s}-{k}", init=f"{RAW}/guides/house_{s}.png", size=(1216, 832), d1=d, d2=.32, seed=282000 + i * 10 + k, prefix=FILM + KEYS, neg_all=NEG + ", perspective, from side, three-quarter view, trees, grass, plants, sky, clouds, signboard, lanterns, chimney, bungalow, western house, flat color, cropped, snow, cast shadow",
    prompt="single building, exterior, straight front view, orthographic, symmetrical, flat elevation, " + TEXT[s] + ", (flat plain bright " + ("green" if s != "bam" else "magenta") + " background:1.4), simple background, firm clean dark outlines") for i, s in enumerate(ORDER) for k, d in ((0, .5), (1, .58), (2, .64))]
GLOW = (255, 120, 84)
def guide(s):
    """the same grid, but drawn with everything that makes the house Chinese: brackets, tile rows with round ends, deep shade under the eaves"""
    from PIL import ImageDraw
    c = gh.STYLES[s]; M = 2; im = Image.new("RGB", (gh.W * M, gh.H * M), (60, 214, 64) if s != "bam" else PINK); d = ImageDraw.Draw(im); X0, B, x1 = gh.X0, gh.BAY, gh.X0 + gh.BAY * gh.N; I = (24, 18, 20)
    mul = lambda q, k: tuple(int(min(255, v * k)) for v in q); lac = s != "bam"; pillar = dict(pal=(178, 44, 38), dem=(98, 20, 28)).get(s, (150, 34, 32)) if lac else (150, 160, 84); gold = (222, 176, 78)
    def box(x, y, u, v, f, w=3): d.rectangle((x * M, y * M, u * M, v * M), fill=f, outline=I if w else None, width=w * M)
    def ln(x, y, u, v, f, w): d.line((x * M, y * M, u * M, v * M), fill=f, width=int(w * M))
    WT, WB, BB, EA, RI = gh.WALL_T, gh.WALL_B, gh.BASE_B, gh.EAVE, gh.RIDGE
    box(X0 - 26, WB, x1 + 26, BB, c["stone"], 4)
    for i in range(int((x1 - X0 + 52) / 44)): ln(X0 - 26 + i * 44, WB + 4, X0 - 26 + i * 44, BB - 3, mul(c["stone"], .72), 2)
    ln(X0 - 24, WB + 8, x1 + 24, WB + 8, mul(c["stone"], 1.25), 5)
    for i in range(gh.N):
        a = X0 + B * i; m = a + B // 2; kind = ["plain", "window", "door", "window", "plain"][i]; box(a, WT, a + B, WB, c["wall"], 0)
        if not lac:
            for k in range(11):
                x = a + k * 16; ln(x + 8, WT, x + 8, WB, ((178, 176, 96), (196, 186, 112), (160, 164, 84))[k % 3], 14); ln(x + 4, WT, x + 4, WB, (222, 214, 146), 3); ln(x, WT, x, WB, (74, 80, 40), 2)
                for y in range(WT + 50 + k * 37 % 60, WB, 66): ln(x + 1, y, x + 15, y, (96, 100, 50), 3)
        else:
            box(a + 12, WB - 60, a + B - 12, WB, dict(pal=(214, 206, 190), dem=(44, 38, 48)).get(s, (92, 30, 32))); 
            for q in range(3): box(a + 22 + q * 46, WB - 50, a + 60 + q * 46, WB - 10, dict(pal=(232, 214, 160), dem=(74, 30, 38)).get(s, (124, 38, 36)), 2)
        if kind == "window":
            box(m - 58, WT + 64, m + 58, WB - 66, c["dark"]); box(m - 50, WT + 72, m + 50, WB - 74, (GLOW if s == "dem" else (255, 226, 158)), 2)
            for q in range(-2, 3): ln(m + q * 19, WT + 72, m + q * 19, WB - 74, c["dark"], 3)
            for y in (WT + 94, WB - 96): ln(m - 50, y, m + 50, y, c["dark"], 3)
            d.ellipse([(m - 17) * M, (WT + 92) * M, (m + 17) * M, (WT + 126) * M], outline=c["dark"], width=4 * M)
        if kind == "door":
            box(m - 70, WT + 50, m + 70, WB, c["dark"], 4)
            for sg in (-1, 1):
                x = m + sg * 33; box(x - 29, WT + 58, x + 29, WB - 4, (112, 30, 32) if lac else (150, 126, 70)); box(x - 21, WT + 68, x + 21, WT + 134, (GLOW if s == "dem" else (255, 226, 158)), 3)
                for q in (-7, 7): ln(x + q, WT + 68, x + q, WT + 134, c["dark"], 3)
                for y in (WT + 90, WT + 112): ln(x - 21, y, x + 21, y, c["dark"], 3)
                d.ellipse([(m + sg * 10 - 5) * M, (WT + 146) * M, (m + sg * 10 + 5) * M, (WT + 156) * M], fill=gold, outline=I, width=M)
            for q in range(3): box(m - 84 - q * 6, WB + q * 13, m + 84 + q * 6, WB + 13 + q * 13, mul(c["stone"], 1.12 - q * .08), 2)
    for i in range(gh.N + 1):
        x = X0 + B * i; box(x - 13, WT, x + 13, WB, pillar, 3); ln(x - 6, WT + 4, x - 6, WB - 3, mul(pillar, 1.45), 4); box(x - 18, WB - 12, x + 18, WB + 2, mul(c["stone"], 1.1), 3)
        if not lac:
            for y in range(WT + 60, WB - 20, 56): ln(x - 13, y, x + 13, y, (96, 62, 34), 7)
    box(X0 - 16, WT + 22, x1 + 16, WT + 46, (54, 84, 112) if lac else (128, 100, 58), 3)
    for i in range(gh.N * 4): (box(X0 + 10 + i * 44, WT + 28, X0 + 34 + i * 44, WT + 40, gold, 1) if lac else ln(X0 + i * 44, WT + 24, X0 + 12 + i * 44, WT + 44, (90, 66, 36), 5))
    shade = Image.new("L", im.size, 0); ImageDraw.Draw(shade).rectangle((X0 * M, WT * M, x1 * M, (WT + 72) * M), fill=120); im.paste((40, 24, 40), (0, 0), shade); d = ImageDraw.Draw(im)
    L, R = X0 - gh.OVER, x1 + gh.OVER; HI = gh.HIP; top0, top1 = L + HI, R - HI
    def side(t, sg):   # the hip: steep at the ridge, sweeping out and up at the eaves
        x = HI * (1 - (1 - t) ** 2 * .55 - .45 * (1 - t)) if False else HI * (t ** 1.7); return (top0 - x if sg < 0 else top1 + x)
    n = 24; edge = [(side(i / n, -1), RI + (EA - RI) * i / n) for i in range(n + 1)]; edr = [(side(i / n, 1), RI + (EA - RI) * i / n) for i in range(n + 1)]
    tipl, tipr = (L - 14, EA - 40), (R + 14, EA - 40); roof = edge[:-3] + [tipl, (L + 26, EA - 6), (L + 70, EA + 2), (R - 70, EA + 2), (R - 26, EA - 6), tipr] + edr[:-3][::-1]
    d.polygon([(x * M, y * M) for x, y in roof], fill=c["tile"]); mask = Image.new("L", im.size, 0); ImageDraw.Draw(mask).polygon([(x * M, y * M) for x, y in roof], fill=255)
    lay = im.copy(); e = ImageDraw.Draw(lay); step = 16 if lac else 11
    for k in range(-40, 110):
        x = X0 + k * step; mid = (X0 + x1) / 2; f = (x - mid) / ((x1 - X0) / 2); sp = 0 if abs(f) < .84 else (abs(f) - .84) * 210 * (1 if f > 0 else -1)
        a, b = (x - sp * .6, RI), (x + sp * .35, EA)
        for w, q in ((step * .62, mul(c["tile"], .68)), (step * .36, c["tile"]), (step * .14, mul(c["tile"], 1.4))): e.line([(a[0] * M, a[1] * M), (b[0] * M, b[1] * M)], fill=q, width=int(w * M))
    rows = range(RI + 24, EA, 22 if lac else 48)
    for y in rows: e.line([(0, y * M), (gh.W * M, y * M)], fill=mul(c["tile"], .55), width=int((2 if lac else 5) * M))
    im.paste(lay, (0, 0), mask); d = ImageDraw.Draw(im); d.line([(x * M, y * M) for x, y in roof + roof[:1]], fill=I, width=5 * M)
    if lac:
        for x in range(L + 74, R - 70, 16): d.ellipse([(x - 6) * M, (EA - 8) * M, (x + 6) * M, (EA + 5) * M], fill=gold, outline=I, width=2 * M)
    else:
        for x in range(L + 70, R - 66, 9): ln(x, EA - 6, x + (x % 3) - 1, EA + 5 + x % 5, mul(c["tile"], .8), 4)
    for q in (edge[:-3] + [tipl], edr[:-3] + [tipr]): d.line([(x * M, y * M) for x, y in q], fill=I, width=20 * M, joint="curve"); d.line([(x * M, y * M) for x, y in q], fill=c["ridge"], width=12 * M, joint="curve")
    box(top0 - 12, RI - 20, top1 + 12, RI + 10, c["ridge"], 4); ln(top0 - 8, RI - 12, top1 + 8, RI - 12, mul(c["ridge"], 1.5), 5)
    for sg, x in ((-1, top0 - 10), (1, top1 + 10)): d.polygon([((x + sg * u) * M, (RI + v) * M) for u, v in ((-14, 10), (-14, -20), (0, -40), (22, -62), (14, -36), (30, -30), (16, -4), (12, 12))], fill=c["ridge"], outline=I, width=4 * M)
    im.resize((gh.W, gh.H), Image.LANCZOS).save(f"{RAW}/guides/house_{s}.png")
def key(path):
    a = np.asarray(Image.open(path).convert("RGB")).astype(np.float32); r, g, b = np.moveaxis(a, 2, 0); over = np.minimum(r, b) - g; over = g - np.maximum(r, b) if np.median(over[10:60, 10:60]) < 0 else over; full = np.median(over[10:60, 10:60]); al = np.clip(1.15 - 1.3 * over / full, 0, 1)
    if np.median((np.minimum(r, b) - g)[10:60, 10:60]) > 0:   # magenta backdrop: take its tint off the straw and the stone
        ex = np.clip(b - .8 * g, 0, None) * np.clip((r - g) / 14, 0, 1); a = np.dstack([r - ex * .55, g + ex * .12, b - ex])
    else: a = np.dstack([r, np.where(g > np.maximum(r, b), np.maximum(r, b) + .15 * (g - np.maximum(r, b)), g), b])   # green light off the white walls
    m = pieces(al > .5, 20000); m = ~pieces(~m, 400); core = inner(m, 2.5); return np.dstack([np.where(core[..., None], a, bleed(a, core)), soft(m) * 255]).clip(0, 255).astype("uint8")
def cut(s, w, r):
    d = f"{RAW}/cut/buildings/{s}"; os.makedirs(d, exist_ok=True); meta = {}; q = lambda v: int(round(v * K))
    def save(n, a, x0, y0, x1, y1, ax, ay):
        Image.fromarray(a[q(y0):q(y1), q(x0):q(x1)]).save(f"{d}/{n}.png", optimize=True); meta[n] = dict(size=[x1 - x0, y1 - y0], anchor=[ax - x0, ay - y0])
    a = key(f"{RAW}/house{3 if s == 'lac' else 2}_{s}-{w}.png"); X0, B = gh.X0, gh.BAY; x1 = X0 + B * gh.N; top, low, wb = gh.WALL_T - 6, gh.BASE_B + 16, gh.WALL_B
    for sg, i in ((1, 2), (-1, 3)):   # the doorstep is wider than its bay: give the neighbours a plain plinth there again
        e = q(X0 + B * i); n = q(16); y0 = q(wb + 4); a[y0:, e - n:e] = a[y0:, e - 3 * n:e - 2 * n].copy() if sg > 0 else a[y0:, e - n:e]; a[y0:, e:e + n] = a[y0:, e + 2 * n:e + 3 * n].copy() if sg < 0 else a[y0:, e:e + n]
    for i, k in enumerate(["plain", "window", "door", "window2", "plain2"]): save("bay_" + k, a, X0 + B * i, top, X0 + B * (i + 1), low, X0 + B * i, wb)
    save("end_l", a, X0 - 34, top, X0, low, X0, wb); save("end_r", a, x1, top, x1 + 34, low, x1, wb)
    a = key(f"{RAW}/house{3 if s == 'lac' else 2}_{s}-{r}.png"); c = gh.EAVE + 16; o = gh.OVER
    if s == "bam":   # one straw colour over the whole roof
        z = a[q(gh.RIDGE + 14):q(gh.EAVE - 12), :, :3].astype(np.float32); lum = z @ np.array([.3, .59, .11], np.float32); w8 = (np.clip((z[..., 0] / (z[..., 1] + 1) - 1.05) / .07, 0, 1) * np.clip((lum - 60) / 40, 0, 1))[..., None]
        a[q(gh.RIDGE + 14):q(gh.EAVE - 12), :, :3] = (z * (1 - w8) + lum[..., None] * np.array([1.07, 1.01, .66]) * w8).clip(0, 255).astype("uint8")
    save("roof_l", a, X0 - o - 20, 130, X0 + B, c, X0, wb)
    for i in (1, 2, 3): save("roof_m%d" % i, a, X0 + B * i, 130, X0 + B * (i + 1), c, X0 + B * i, wb)
    save("roof_r", a, x1 - B, 130, x1 + o + 20, c, x1 - B, wb); json.dump(meta, open(d + "/parts.json", "w"))
if __name__ == "__main__":
    if sys.argv[1] == "guides":
        for s in sys.argv[2:] or TEXT: guide(s)
    if sys.argv[1] == "paint": comfy.run(jobs())
    if sys.argv[1] == "cut": cut(*sys.argv[2:5])
