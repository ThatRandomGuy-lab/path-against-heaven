"""The mature faces of the sheet the owner likes (art/raw/hd1/ref/mature_2.png), as parts of our kit: each face is laid over our bald
head and painted at full size. mature.py guides | paint [names]   -> takes 7 and 8 of face_m_*, cut with faces.py like the others."""
import os, shutil, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import comfy
R = comfy.RAW; G = R + "/guides"; W, H, AX = 1248, 1824, 648
CELL = ["calm", "calm_mature", "calm_middle", "calm_old", "gentle", "gentle_mature", "gentle_middle", "gentle_old", "rough", "rough_mature", "rough_middle"]
WHAT = {"calm": "28 years old, slender elegant face, sharp jaw, calm cold look", "calm_mature": "33 years old, lean face, defined jaw, easy confident half smile", "calm_middle": "45 years old, long lean face, strong chin, stern brow, hollow cheeks", "calm_old": "75 years old, gaunt old face, deep wrinkles, white eyebrows, wise look",
 "gentle": "27 years old, fine oval face, quiet gentle look", "gentle_mature": "36 years old, broad heavy square jaw, thick eyebrows, bold confident smile", "gentle_middle": "48 years old, square weathered face, stubble shadow, kind tired eyes", "gentle_old": "72 years old, round kind old face, smiling narrow eyes, laugh lines, grey eyebrows",
 "rough": "29 years old, sharp chiselled face, slanted thick eyebrows, piercing glare", "rough_mature": "38 years old, scarred by hardship, hollow cheeks, crooked smirk, frown lines", "rough_middle": "46 years old, lean tired face, straight long nose, serious look"}
MOVE = {"calm_mature": 27, "calm_old": 23, "gentle": 26, "gentle_old": 8, "rough": -6, "rough_middle": 20}   # how far each face sits off the middle in the sheet, measured between the eyes
def grow(m, n): return np.asarray(Image.fromarray((m * 255).astype("uint8")).filter(ImageFilter.MaxFilter(n))) > 127
def shrink(m, n): return np.asarray(Image.fromarray((m * 255).astype("uint8")).filter(ImageFilter.MinFilter(n))) > 127
def blur(m, n): return np.asarray(Image.fromarray((m * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(n))).astype(np.float32) / 255
def flood(m, at):
    im = Image.fromarray((m * 255).astype("uint8")).convert("L"); ImageDraw.floodfill(im, at, 128); return np.asarray(im) == 128
def guide(n):
    i = CELL.index(n); sheet = Image.open(f"{R}/ref/mature_2.png").convert("RGB"); w, h = sheet.width / 6, sheet.height / 2; x0, y0 = i % 6 * w, i // 6 * h
    ref = sheet.crop((int(x0 + 2), int(y0 + 2), int(x0 + w - 1), int(y0 + h - 1))).resize((W, H), Image.LANCZOS); ref = ref.transform((W, H), Image.AFFINE, (1 / .95, 0, AX + 8 - (AX + MOVE.get(n, 0)) / .95, 0, 1, -12)); r = np.asarray(ref).astype(np.float32)
    base = np.asarray(Image.open(f"{R}/face_m_calm-1.png").convert("RGB").resize((W, H))).astype(np.float32); y, x = np.mgrid[0:H, 0:W]
    v = r.max(2); s = (v - r.min(2)) / np.maximum(v, 1); like = (v > 120) & (s > .12) & (s < .55) & (r[..., 0] > r[..., 1] + 6) & (r[..., 1] > r[..., 2] + 2) & (y > 560) & (y < 1300) & (np.abs(x - AX) < 330)
    small = lambda m: m[::2, ::2]; big = lambda m: np.repeat(np.repeat(m, 2, 0), 2, 1); q = flood(shrink(small(like), 3), (AX // 2 + 40, 960 // 2)); q = grow(q, 5)
    pad = np.pad(q, 1); hole = ~flood(~pad, (0, 0))[1:-1, 1:-1]; face = big(hole); face = (grow(face, 9) | ((y > 655) & (y < 870) & (np.abs(x - AX) < 214))) & (y > 600) & (y < 1290)   # the outline comes with it
    # the cheeks are drawn out to the outline of our head, the features inside stay as they are; below the ears the jaw keeps its own shape
    smooth = lambda e, n: np.convolve(np.pad(np.array([np.median(e[max(0, q - 20):q + 21]) for q in range(H)]), n, mode="edge"), np.ones(2 * n + 1) / (2 * n + 1), "valid")
    body = shrink(face, 5); rows = np.arange(H); src = np.tile(np.arange(W, dtype=np.float32), (H, 1)); own, wall = {}, {}; dark = base.max(2) < 95
    for side in (-1, 1):
        e = np.array([np.abs(np.where(body[q] & ((np.arange(W) - AX) * side > 0))[0] - AX).max(initial=0) if 600 < q < 1230 else 0 for q in rows]).astype(np.float32); e = np.minimum(e, 250); ok = e > 60; own[side] = smooth(np.interp(rows, rows[ok], e[ok]), 15)
        c = np.array([next((p for p in range(222, 285) if dark[q, AX + side * p]), 0) if 560 < q < 960 else 0 for q in rows]); ok = c > 0; wall[side] = smooth(np.interp(rows, rows[ok], c[ok]), 15)
    jawline = np.maximum(own[-1], own[1])   # where hair hid one side of the jaw, the other side is taken
    w8 = np.clip((1075 - rows) / 170, 0, 1); w8 = w8 * w8 * (3 - 2 * w8); goal = {s: jawline * (1 - w8) + wall[s] * w8 for s in (-1, 1)}
    for side in (-1, 1):
        e, g = own[side], goal[side]; u = (x - AX) * side; inner = np.minimum(236., e * .8)[:, None]; inner = np.where((rows < 870)[:, None], np.minimum(236, e[:, None] - 6), inner); z = inner + (u - inner) * ((e[:, None] - 5 - inner) / np.maximum(g[:, None] - inner, 1)); src = np.where(u > inner, AX + side * z, src)
    i0 = np.clip(src.astype(int), 0, W - 2); fr = (src - i0)[..., None]; r = np.take_along_axis(r, i0[..., None].repeat(3, 2), 1) * (1 - fr) + np.take_along_axis(r, (i0 + 1)[..., None].repeat(3, 2), 1) * fr
    edge = np.where(x > AX, goal[1][:, None], goal[-1][:, None]); far = np.abs(x - AX)
    tone = lambda a, m: np.median(a[m], 0); t = tone(r, like & (y > 860) & (y < 960) & (np.abs(x - AX) < 200)); bt = tone(base, (y > 420) & (y < 640) & (np.abs(x - AX) < 150))
    skin = (base[..., 0] > base[..., 2] + 14) & (base[..., 0] > base[..., 1]) & ((y < 1180) ); green = base[..., 1] > base[..., [0, 2]].max(2) + 60; o = np.where((skin & ~green)[..., None], base * (t / bt), base).clip(0, 255)
    plain = (y > 630) & (y < 760) & (np.abs(x - AX) < 262); o[plain] = t   # our own brows go
    neck = ((base.max(2) - base.min(2)) > .22 * base.max(2)) & (base[..., 0] > base[..., 1] + 14) & (y > 1000) & (y < 1560) & (np.abs(x - AX) < 176); o[neck] = t * np.array((.80, .74, .70)) * (base[neck].max(1) / np.median(base[neck].max(1)))[:, None]
    gone = (y > 965) & (y < 1215) & (np.abs(x - AX) < 262) & ~((y > 1080) & (np.abs(x - AX) < 168)); o[gone] = np.median(base[:60].reshape(-1, 3), 0)
    high = (y < 1110); face = np.where(high, far < edge, face & (far < edge + 9)); ink = r.max(2) < t.max() * .74
    strand = ink & (((y < 672) & (far > 150)) | ((y < 860) & (far > 243)) | ((y >= 860) & (y < 1060) & (far > edge - 34))); strand = grow(strand, 7) & (y < 1060) & (far > 140); r[strand] = t   # ends of hair at the temples and along the cheek
    line = (y > 930) & high & (np.abs(far - edge) < 4.2); r[line] = (34, 24, 28); face = face | line
    k = blur(face, 1.5) * np.clip((y - 600) / 60, 0, 1); k = k[..., None]; o = o * (1 - k) + r * k
    # the side without hair in the way is mirrored: brow, eye and cheek; nose, mouth and frown stay as they are
    flip = o[:, np.clip(2 * AX - x[0], 0, W - 1)]; far = np.abs(x - AX); brow_right = n in ("calm_mature", "rough_mature"); start = np.interp(rows, [600, 850, 930, 1100, 1215], [46, 50, 132, 132, 60])[:, None]; stop = np.where(rows < 930, np.minimum(goal[1], goal[-1]) - 5, goal[1] + 14)[:, None]
    m = np.clip((far - start) / 12, 0, 1) * np.clip((stop - far) / 3, 0, 1) * np.clip((y - 604) / 20, 0, 1) * np.clip((1212 - y) / 12, 0, 1); upper = np.clip((752 - y) / 8, 0, 1); right = x > AX
    if n == "gentle_old": m = m * np.clip((y - 900) / 20, 0, 1)   # his smile lifts one side
    m = m * np.where(right, 1 - upper, upper) if brow_right else m * right
    m = m[..., None]; o = o * (1 - m) + flip * m; Image.fromarray(o.clip(0, 255).astype("uint8")).save(f"{G}/mature_{n}.png")
    keep = f"{G}/round_faces"; os.makedirs(keep, exist_ok=True); old = f"{G}/face_m_{n}.png"
    if os.path.exists(old) and not os.path.exists(f"{keep}/face_m_{n}.png"): shutil.copy(old, keep)
def constants():
    """the wording of people.py, without loading scipy"""
    import ast, types
    ns = {}; src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "people.py"), encoding="utf8").read()
    for node in ast.parse(src).body:
        if isinstance(node, ast.Assign) and getattr(node.targets[0], "id", "") in ("VIEW", "BACK", "NEG"): exec(compile(ast.Module([node], []), "people", "exec"), ns)
    return types.SimpleNamespace(**ns)
def jobs(names):
    people = constants()
    return [dict(name=f"face_m_{n}-{k}", init=f"{G}/mature_{n}.png", d1=d, d2=.2, seed=470000 + i * 10 + k, front=True, prompt="1man, solo, mature adult man, " + WHAT[n] + ", (narrow almond eyes, small dark brown irises, long straight nose, sharp angular bone structure, thick neck:1.25), manhua, donghua character portrait, realistic proportions, clean fine lineart, (bald, smooth shaved head:1.4), " + people.VIEW + "crisp shading on the skin, plain off-white robe, " + people.BACK,
        neg=people.NEG.replace("bald, ", "") + "(hair, hairline, topknot:1.3), (big eyes, round eyes, round face, baby face, childish, young boy, teenager, chibi, moe:1.4), earrings, jewelry, open mouth, teeth, sparkling eyes, yellow eyes, glowing eyes, red nose, collar, choker, gloves") for i, n in enumerate(CELL) for k, d in ((7, .2), (8, .28)) if not names or n in names]
if __name__ == "__main__":
    if sys.argv[1] == "guides": [guide(n) for n in sys.argv[2:] or CELL]
    else: comfy.run(jobs(sys.argv[2:]))
