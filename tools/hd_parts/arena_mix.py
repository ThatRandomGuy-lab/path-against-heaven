"""Fight props put together from parts that the game already has (0 paintings): arena_mix.py  ->  project/art/props/kit"""
import json, numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter
import comfy
ART = comfy.ROOT + "/project/art"; KIT = ART + "/props/kit"
O = lambda n: Image.open(f"{ART}/scene/obj_{n}.png").convert("RGBA")
def tall(im, h): return im.resize((max(1, round(im.width * h / im.height)), round(h)), Image.LANCZOS)
def tint(im, dark, mid, light, gain=1.0):   # the same shading in other colours
    a = np.asarray(im).astype(np.float32); z = np.clip((a[..., :3] @ np.array((.3, .59, .11), np.float32)) / 255 * gain, 0, 1)[..., None]; lo, m, hi = (np.array(c, np.float32) for c in (dark, mid, light)); c = np.where(z < .5, lo + (m - lo) * z * 2, m + (hi - m) * (z * 2 - 1)); return Image.fromarray(np.dstack([c, a[..., 3]]).clip(0, 255).astype("uint8"))
def shade(im, k): a = np.asarray(im).astype(np.float32).copy(); a[..., :3] *= k; return Image.fromarray(a.clip(0, 255).astype("uint8"))
class Board:
    def __init__(s, w, h): s.im = Image.new("RGBA", (w, h))
    def put(s, p, x, foot, turn=0, flip=False):   # x = middle of the foot
        if flip: p = p.transpose(0)
        if turn: w, h = p.size; q = Image.new("RGBA", (w + 2 * h, 2 * h + 40)); q.paste(p, (h, 20)); p = q.rotate(turn, Image.BICUBIC, center=(h + w / 2, h + 20)); s.im.alpha_composite(p.crop((0, 0, p.width, p.height)), (0, 0)) if False else s._at(p, x - (h + w / 2), foot - (h + 20))
        else: s._at(p, x - p.width / 2, foot - p.height)
        return s
    def _at(s, p, x, y): t = Image.new("RGBA", s.im.size); t.paste(p, (round(x), round(y))); s.im.alpha_composite(t)
    def save(s, n, h, r, vary=True):
        im = s.im.crop(s.im.getchannel("A").point(lambda v: 255 if v > 12 else 0).getbbox()); w = round(im.width * h / im.height); k = min(1.5, im.height / h); im.resize((round(w * k), round(h * k)), Image.LANCZOS).save(f"{KIT}/{n}.png", optimize=True)
        d = json.load(open(KIT + "/props.json", encoding="utf8")); d[n] = {"size": [w, h], "anchor": [w / 2, h], "radius": r, "solid": r > 0, "decal": False, "vary": vary}; json.dump(d, open(KIT + "/props.json", "w", encoding="utf8"), ensure_ascii=False); print(n, w, h)
def rubble(h, k=1.0): r = O("rock"); return shade(tall(r, h * 1.35), k)
def crystals(n, cols, h, r, base):
    c = O("crystal_green"); c = c.crop((0, 0, c.width, 590)); b = Board(900, 900); g = lambda k: tint(c, *cols, k)
    for x, s, turn, f, k in ((330, 430, 26, 0, .8), (600, 470, -30, 1, .85), (400, 640, 12, 0, .95), (540, 700, -14, 1, 1.0), (455, 790, 21, 0, 1.12), (300, 300, 40, 0, 1.05), (640, 330, -44, 1, 1.05)): b.put(tall(g(k), s), x, 840, turn - (21 if not f else -21), bool(f))
    b.put(rubble(170, base), 330, 880).put(rubble(150, base), 600, 885, 0, True).save(n, h, r)
def swords():
    b = Board(1000, 900); from_ = ("none", "metal", "dark", "earth", "water", "wind", "blood")
    S = [Image.open(f"{ART}/fx/gen/combo_sword_{e}.png").convert("RGBA").rotate(-90, expand=True) for e in from_]
    for i, (x, s, t) in enumerate(((180, 430, 16), (300, 560, 7), (430, 640, -4), (690, 600, -9), (820, 450, -18), (560, 690, 3))): b.put(shade(tall(S[i], s), .82), x, 810, t)
    b.put(rubble(210, .8), 250, 860).put(rubble(250, .86), 740, 870, 0, True).put(rubble(180, .95), 490, 885); b.put(shade(tall(S[6], 470), .95), 380, 868, 11).put(rubble(90, 1.0), 380, 890); b.save("sword_mound", 270, 74)
def grove():
    c = O("bamboo"); c = c.crop((0, 0, c.width, 962)); b = Board(1100, 1080)
    for i, (x, s, t, k) in enumerate(((330, 800, 7, .62), (470, 930, 3, .66), (620, 880, -3, .62), (760, 780, -8, .66), (400, 960, 4, .86), (560, 1000, 0, .9), (690, 900, -5, .86), (480, 820, 2, 1.12), (640, 760, -4, 1.1))): b.put(shade(tall(c, s), k), x, 1030, t, i % 2 == 1)
    b.put(rubble(130, .8), 430, 1060).put(rubble(150, .9), 650, 1068, 0, True).save("bamboo_grove", 580, 56)
def lilies():
    c = O("spider_lilies"); c = c.crop((0, 0, 1000, 640)); b = Board(1300, 900); d = ImageDraw.Draw(b.im); r = np.random.default_rng(5)
    for _ in range(150): x = r.uniform(180, 1120); h = r.uniform(120, 330); l = r.uniform(-90, 90); g = r.uniform(.6, 1.1); d.polygon([(x - 7, 880), (x + l * .4, 880 - h * .6), (x + l, 880 - h), (x + l * .4 + 9, 880 - h * .58), (x + 7, 880)], fill=(int(38 * g), int(74 * g), int(52 * g), 255), outline=(16, 34, 26, 255))
    for x, s, k, f in ((400, 520, .7, 0), (880, 560, .74, 1), (640, 640, .86, 0), (330, 380, 1.05, 1), (960, 400, 1.05, 0), (650, 420, 1.12, 1)): b.put(shade(tall(c, s), k), x, 885 - (0 if k > 1 else 30), 0, bool(f))
    b.save("spider_lily", 190, 0)
def struck():
    t = tint(O("tree_bare"), (16, 13, 20), (44, 38, 54), (120, 104, 150), 1.5); b = Board(1000, 960); b.put(t, 500, 940); a = b.im.getchannel("A"); d = Image.new("RGBA", b.im.size); g = ImageDraw.Draw(d); r = np.random.default_rng(3); x0 = np.asarray(a).astype(float)
    pts = []
    for y in range(905, 420, -14): row = x0[y, 440:560]; pts.append((440 + (row * np.arange(120)).sum() / max(row.sum(), 1) + r.uniform(-9, 9), y))
    g.line(pts, fill=(150, 90, 255, 255), width=15, joint="curve"); g.line(pts, fill=(236, 220, 255, 255), width=6, joint="curve"); d.putalpha(ImageChops.multiply(d.getchannel("A"), a)); glow = d.filter(ImageFilter.GaussianBlur(16)); b.im.alpha_composite(glow); b.im.alpha_composite(d); b.put(rubble(90, .5), 440, 950).put(rubble(80, .5), 570, 952, 0, True); b.save("struck_tree", 560, 40)
def flags():
    f = O("formation_flag"); b = Board(700, 1080); b.put(shade(tall(f, 880), .8), 440, 1030, -7).put(f, 300, 1040, 4).put(rubble(120, .95), 330, 1066).put(rubble(90, .85), 480, 1060, 0, True); b.save("war_flags", 430, 34)
def rocks():
    clean = comfy.RAW + "/cut/scholar_clean.png"; import os, shutil
    if not os.path.exists(clean): shutil.copyfile(KIT + "/scholar_rock.png", clean)   # as arena_cut.py left it; its round underside goes behind rubble here
    s = Image.open(clean).convert("RGBA"); b = Board(1200, 1100); b.put(tall(s, 860), 600, 1000); a = np.asarray(b.im).copy(); a[930:] = 0; b.im = Image.fromarray(a); b.put(rubble(190, .8), 440, 955).put(rubble(190, .8), 770, 958, 0, True).put(rubble(120, .9), 600, 975).save("scholar_rock", 340, 80)
    c = O("crag");
    b = Board(1300, 1000); b.put(tall(c, 640).transpose(0), 380, 930).put(tall(c, 900), 640, 950).put(tall(c, 480), 860, 940, 0, True).put(rubble(170, .8), 560, 968).put(rubble(130, .85), 820, 965, 0, True).save("karst", 600, 92)
    r = O("crag_red"); a = np.asarray(r).copy(); yy, xx = np.mgrid[0:1:r.height * 1j, 0:1:r.width * 1j]; a[xx < .36 - .36 * yy / .92 + .012 * np.sin(yy * 70)] = 0; a[(xx < .13) & (yy < .86)] = 0; r = Image.fromarray(a); q = lambda k: tint(r, (24, 6, 12), (112, 26, 32), (226, 96, 74), k); b = Board(1300, 1000); b.put(tall(q(.8), 640), 420, 920, 0, True).put(tall(q(1.0), 880), 660, 940).put(tall(q(1.1), 420), 860, 945, 0, True).put(rubble(170, .42), 470, 965).put(rubble(140, .4), 800, 962, 0, True).save("red_karst", 520, 92)
    d = lambda k: tint(r, (92, 56, 34), (196, 144, 88), (250, 222, 170), k); b = Board(1300, 1000); b.put(tall(d(.85), 800), 700, 930, 0, True).put(tall(d(1.05), 620), 480, 945).put(tall(d(1.1), 330), 860, 955).put(tint(rubble(150), (92, 60, 40), (190, 146, 98), (250, 226, 180)), 640, 970).save("sand_rock", 440, 96)
    g = O("rock"); a = np.asarray(g).astype(np.float32).copy(); h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; z = np.random.default_rng(4).normal(size=(24, 34)).astype(np.float32); z = np.asarray(Image.fromarray(z).resize((w, h), Image.BICUBIC)); up = np.asarray(g.getchannel("A").filter(ImageFilter.GaussianBlur(26))).astype(np.float32) / 255
    m = (np.clip((z * .5 + (1 - up) * 2.2 - .35) * 6, 0, 1) * (y < h * .84))[..., None]; lum = a[..., :3].mean(2, keepdims=True) / 255; a[..., :3] = a[..., :3] * (1 - m) + m * (np.array((26, 52, 26)) + lum * np.array((120, 150, 58))); g = Image.fromarray(a.clip(0, 255).astype("uint8"))
    b = Board(1300, 700); b.put(tall(shade(g, .85), 400), 430, 580).put(tall(g, 470), 780, 600, 0, True).put(tall(g, 230), 560, 630).save("mossy_rocks", 220, 92)
    f = O("pill_furnace"); b = Board(1200, 1200); b.put(tall(f, 860), 600, 1080, 5).put(rubble(170, .85), 450, 1110).put(rubble(140, .9), 760, 1112, 0, True).save("bronze_ding", 270, 70)
if __name__ == "__main__":
    rocks()
    crystals("blood_crystal", ((40, 4, 12), (176, 20, 40), (255, 176, 160)), 260, 62, .42); crystals("jade_crystal", ((10, 60, 56), (72, 190, 158), (232, 255, 240)), 250, 60, .9); crystals("ice_spire", ((22, 52, 104), (104, 176, 232), (244, 252, 255)), 430, 74, .8)
    swords(); grove(); lilies(); struck(); flags()
    for n, h, r, k in (("statue_qingxu", 430, 88, 1), ("statue_xuanji", 440, 66, 1), ("statue_xuesha", 440, 62, 1), ("obelisk", 330, 62, 1)): b = Board(900, 960); b.put(O(n), 450, 940); b.save(n, h, r, False)
