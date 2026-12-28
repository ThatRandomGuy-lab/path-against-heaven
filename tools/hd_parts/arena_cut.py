"""Cuts the paintings of arena.py for the fights: arena_cut.py floor_meadow-0 ring_sect-1 prop_lion-0 ...  ->  project/art/ground, project/art/props/kit (with props.json)
Needs scipy (the Python of ComfyUI)."""
import json, os, sys, numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import comfy, scene_cut, arena_ground
ART = comfy.ROOT + "/project/art"; KIT = ART + "/props/kit"
# height in the world, radius of the foot (0 = walk through)
SIZE = {"lion": (330, 52), "sword_mound": (210, 70), "scholar_rock": (380, 56), "lingzhi": (200, 0), "bamboo_grove": (560, 50), "dragon_pillar": (430, 56), "ribs": (300, 0), "spider_lily": (150, 0), "struck_tree": (520, 44), "seal_stone": (290, 92),
        "ice_spire": (440, 72), "blood_crystal": (230, 60), "karst": (640, 86), "red_karst": (560, 80), "sand_rock": (520, 84), "bronze_ding": (230, 66), "mossy_rocks": (200, 86), "jade_crystal": (220, 56), "peach": (560, 42), "jade_tree": (580, 40)}
def seam(a, b, w):   # cheapest path from top to bottom through the overlap of a and b
    e = ((a - b) ** 2).sum(2); h = e.shape[0]; c = e.copy()
    for y in range(1, h):
        p = np.pad(c[y - 1], 1, constant_values=1e18); c[y] += np.minimum(np.minimum(p[:-2], p[1:-1]), p[2:])
    x = np.zeros(h, int); x[-1] = c[-1].argmin()
    for y in range(h - 2, -1, -1): l = max(x[y + 1] - 1, 0); x[y] = l + c[y, l:x[y + 1] + 2].argmin()
    return np.clip((np.arange(w)[None] - x[:, None]) / 5 + .5, 0, 1)[..., None]
def wrap(a, w=260):   # the left edge continues the right one
    k = seam(a[:, -w:], a[:, :w], w); return np.concatenate([a[:, -w:] * (1 - k) + a[:, :w] * k, a[:, w:-w]], 1)
MEND = {"cliffs": (850, 790, 150, 500, 330), "marsh": (630, 850, 130, 330, -560)}   # an odd thing in the middle: x, y, radius, and where its cover comes from
def floor(name):
    n = name.split("_")[1].split("-")[0]; im = (Image.open(f"{comfy.RAW}/guides/floor_{n}.png").resize((1536, 1536), Image.LANCZOS) if n in DRAWN else Image.open(f"{comfy.RAW}/{name}.png")).convert("RGB")
    if n in MEND: x, y, r, dx, dy = MEND[n]; m = Image.new("L", im.size); ImageDraw.Draw(m).ellipse([x - r, y - r, x + r, y + r], fill=255); im = Image.composite(ImageChops.offset(im, -dx, -dy), im, m.filter(ImageFilter.GaussianBlur(9)))
    im = im.crop((20, 20, 1516, 1516)); a = np.asarray(im).astype(np.float32)
    low = np.asarray(im.resize((96, 96), Image.BOX).filter(ImageFilter.GaussianBlur(9)).resize(im.size, Image.BICUBIC)).astype(np.float32); a = a - (low - low.mean((0, 1))) * .8   # no corner lighter than another
    if n in DRAWN: a = np.asarray(Image.open(f"{comfy.RAW}/guides/floor_{n}.png").convert("RGB")).astype(np.float32)   # repeats already
    else: a = wrap(a); a = wrap(a.transpose(1, 0, 2)).transpose(1, 0, 2)
    m = a.mean((0, 1)); a = m + (a - m) * CALM.get(n, .82); a = a * np.array(LIGHT.get(n, (1, 1, 1)))   # a floor stays behind the fighters
    Image.fromarray(a.clip(0, 255).astype("uint8")).resize((1280, 1280), Image.LANCZOS).save(f"{ART}/ground/{name.rsplit('-', 1)[0]}.jpg", quality=93); print(name)
CALM = {"autumn": .62}; LIGHT = {"autumn": (.80, .80, .92), "garden": (.86, .88, .88), "sect": (.80, .80, .80)}; DRAWN = {"desert"}   # the drawn sand was better than its painting
def ring(name):
    im = Image.open(f"{comfy.RAW}/{name}.png").convert("RGB"); W = im.width; y, x = np.mgrid[0:W, 0:W]; r = np.hypot(x - W / 2 + .5, y - W / 2 + .5) / (W / 2); al = np.clip((RIM - r) / .012, 0, 1)
    a = arena_ground.aged(np.asarray(im).astype(np.float32), DARK[name[5:-2]], len(name) * 7); m = a[r < .9].mean(0); a = (m + (a - m) * .86) * np.array(LIGHT.get(name[5:-2], (1, 1, 1)))
    Image.fromarray(np.dstack([a, al * 255]).clip(0, 255).astype("uint8")).save(f"{ART}/ground/{name.rsplit('-', 1)[0]}.png", optimize=True); print(name)
RIM = .968; DARK = {"sect": (84, 84, 74), "death": (52, 30, 24), "storm": (16, 14, 24)}
def prop(name, src=None):
    n = name.rsplit("-", 1)[0]; h, r = SIZE[n[5:] if n.startswith("prop_") else n]
    if src is None: scene_cut.plain(name, 1400); im = Image.open(f"{scene_cut.OUT}/{n}.png").copy(); os.replace(f"{scene_cut.OUT}/{n}.png", f"{comfy.RAW}/cut/{n}.png"); n = n[5:]
    else: im = Image.open(src).convert("RGBA")
    if n == "scholar_rock":   # the brown shadow on the backdrop
        a = np.asarray(im).copy(); q = a.astype(int); warm = (q[..., 0] - q[..., 2] > 22) & (q[..., 0] - q[..., 1] > 8); lab, c = scene_cut.nd.label(scene_cut.nd.binary_dilation(warm, iterations=2)); big = np.bincount(lab.ravel()); big[0] = 0; a[(lab == big.argmax()), 3] = 0; im = Image.fromarray(a); im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox())
    w = round(im.width * h / im.height); k = min(1.5, im.height / h); im.resize((round(w * k), round(h * k)), Image.LANCZOS).save(f"{KIT}/{n}.png", optimize=True)
    d = json.load(open(KIT + "/props.json", encoding="utf8")); d[n] = {"size": [w, h], "anchor": [w / 2, h], "radius": r, "solid": r > 0, "decal": False, "vary": n not in ("lion", "dragon_pillar")}; json.dump(d, open(KIT + "/props.json", "w", encoding="utf8"), ensure_ascii=False)
if __name__ == "__main__":
    for q in sys.argv[1:]:
        if q == "old": [prop(n, f"{ART}/scene/obj_{s}.png") for n, s in (("peach", "peach_immortal"), ("jade_tree", "jade_tree"))]
        else: globals()[q.split("_")[0]](q)
