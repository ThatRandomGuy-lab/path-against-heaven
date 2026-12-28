"""Fist and palm techniques out of parts: a spirit hand + a motif of its own + a trail, fused by a light last pass.
  motifs.py hands | paint [form_element ...] | build <form_element> ... | fuse <form_element> ..."""
import math, os, random, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
def filled(mask):
    """closes small gaps and fills the holes of a shape"""
    m = Image.fromarray((mask * 255).astype("uint8")).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.MinFilter(9)); p = Image.new("L", (m.width + 2, m.height + 2)); p.paste(m, (1, 1)); ImageDraw.floodfill(p, (0, 0), 128)
    return Image.fromarray(np.where(np.asarray(p)[1:-1, 1:-1] == 128, 0, 255).astype("uint8"))
import comfy
from gear import KEYS, NEG
from techniques import TECH
import sets
R = comfy.RAW; G = os.path.join(R, "guides")
M = {   # the motif alone, always bright, always one thing
"fist": {"none": "roaring white tiger head", "fire": "fire qilin head with burning mane", "water": "curling sea wave with foam claws", "wood": "ring of twisted roots with leaves and blossoms", "metal": "roaring golden chinese guardian lion head with curled mane", "earth": "floating mountain peak with pine trees", "ice": "roaring ice crystal bear head", "lightning": "roaring violet chinese thunder dragon head with forked lightning mane", "wind": "snarling leopard head with teal wind ribbon mane", "blood": "horned red demon skull", "poison": "striking green cobra with open jaws and purple venom", "dark": "snarling asura ghost general in a horned black iron helmet with violet flame eyes and burning violet beard", "light": "golden sun wheel with flame rays", "illusion": "pink nine tailed fox spirit head with butterflies around it", "space": "blue cosmic whale filled with stars and galaxies", "time": "golden chinese dragon biting its own tail in a ring", "gravity": "black tortoise and snake with violet star rings", "chaos": "white dragon and grey dragon chasing each other in a circle", "magma": "erupting volcano with lava"},
"palm": {"none": "glowing blue white taiji disc with cloud scrolls", "fire": "vermilion phoenix with spread wings", "water": "blue sea dragon curled in a ring", "wood": "wreath of pink flower branches", "metal": "golden eight petal lotus wheel", "earth": "five stone mountain peaks above clouds", "ice": "blooming ice crystal lotus", "lightning": "violet thundercloud with lightning dragon", "wind": "azure giant roc bird with spread wings", "blood": "crimson blood lotus", "poison": "purple orchids with green moths", "dark": "horned ghost king mask with violet flames", "light": "white and gold lotus flower with a flame shaped halo", "illusion": "full moon with peach blossom branches and butterflies", "space": "spinning spiral galaxy", "time": "golden crane with wings of flowing sand", "gravity": "violet elephant head with armour and huge tusks", "chaos": "roaring chinese taotie beast head, white mane on one side and black mane on the other side", "magma": "molten lava ox head with burning horns"}}
black = ", (pure black background:1.5), centered, whole subject inside the frame, fills the picture"
FLIP = {"fist_ice", "fist_metal", "fist_chaos", "fist_illusion", "palm_chaos"}   # motifs painted looking left
HAND = {"fist": 6, "palm": 7}   # the chosen takes
def hands():
    out = []
    for f, src, box in (("fist", "combo_fist_dark", .5), ("palm", "combo_palm_blood", .55)):
        a = Image.open(f"{sets.ART}/fx/gen/{src}.png").convert("RGBA"); a = a.crop((int(a.width * box), 0, a.width, a.height)); q = np.asarray(a).copy(); q[..., 3] = np.where((f == "fist") & (q[..., 2].astype(int) < q[..., 1].astype(int) + 60), 0, q[..., 3]); a = Image.fromarray(q); a = a.crop(a.getchannel("A").point(lambda v: 255 if v > 120 else 0).getbbox()); k = 700 / max(a.size); a = a.resize((int(a.width * k), int(a.height * k)), Image.LANCZOS); im = Image.new("RGB", (896, 896)); im.paste(a, ((896 - a.width) // 2, (896 - a.height) // 2), a); im.save(f"{G}/hand_{f}.png")
        what = {"fist": "(one giant clenched fist seen from the side, knuckles pointing right:1.4)", "palm": "(one giant open hand seen from the side, palm and five fingers pointing right:1.4)"}[f]
        for i in (range(3, 6) if f == 'fist' else range(3)): out.append(dict(name=f"hand_{f}-{i}", prompt=what + ", statue hand of a buddha carved from glowing white jade, engraved cloud lines, golden bracelet at the wrist, no arm" + black, size=(896, 896), d2=0, seed=350000 + i + 10 * (f == "palm"), prefix=KEYS.replace("(no humans:1.3), ", ""), neg_all=NEG.replace(", hand", "") + ", six fingers, extra fingers, two hands, face, body, glove", init=f"{G}/hand_{f}.png", d1=(.6, .7, .8)[i % 3], front=True))
    comfy.run(out)
def paint(names):
    out = []
    for i, (f, D) in enumerate(M.items()):
        for k, (e, t) in enumerate(D.items()):
            if not names or f"{f}_{e}" in names: out.append(dict(name=f"motif_{f}_{e}-0", prompt=f"(one single {t}:1.4), made of {sets.EL[e][3]}, xuanhuan martial technique, glowing, brightly lit, fully coloured, intricate, dynamic" + black, size=(896, 896), d2=0, seed=351000 + i * 50 + k, prefix=KEYS, neg_all=NEG + ", black body, unlit, ground, landscape, puddle, machine, gadget, watch, screen, paw, weapon, full body human, muscular man, cute, chibi", front=bool(names)))
    comfy.run(out)
def light(p):   # what shines on black becomes see-through; what is enclosed by light stays solid
    a = np.asarray(Image.open(p).convert("RGB")).astype(np.float32); v = a.max(2); al = np.clip((v - 14) / 70, 0, 1); solid = np.asarray(filled(v > 60).filter(ImageFilter.GaussianBlur(1.5))).astype(np.float32) / 255; al = np.maximum(al, solid * np.clip(v / 24, .75, 1)); return a, al
def ramp(v, e):
    c, acc, _, _ = sets.EL[e]; c, acc = np.array(c, np.float32), np.array(acc, np.float32); v = v[..., None]; return np.where(v < .5, acc * (.35 + 1.3 * v), acc + (np.minimum(255, c * 1.05 + 14) - acc) * np.clip((v - .5) * 2.4, 0, 1)) + 255 * np.clip((v - .86) * 4, 0, 1)
def seal(a, al):
    """the open hand gets volume, an eight-trigram seal in the palm, all in the light of its element"""
    h, w = al.shape; y, x = np.mgrid[0:h, 0:w].astype(np.float32); fat = np.asarray(Image.fromarray((al * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(w * .035))).astype(np.float32) / 255; gy, gx = np.gradient(fat); lit = np.clip(1.0 + (gy * 1.0 + gx * .5) * w * .05, .42, 1.35); lit = lit * (1.12 - .5 * (y / h) ** 1.5); a = a * lit[..., None]
    S = 3; m = Image.new("L", (w * S, h * S)); d = ImageDraw.Draw(m); cx, cy, r = w * S * .315, h * S * .53, h * S * .19; ring = lambda k, t: d.ellipse([cx - r * k, cy - r * k, cx + r * k, cy + r * k], outline=255, width=int(t * S))
    ring(1, 5); ring(.9, 2); ring(.42, 4); d.pieslice([cx - r * .4, cy - r * .4, cx + r * .4, cy + r * .4], 90, 270, fill=255); [d.ellipse([cx - r * .2, cy + s * r * .2 - r * .2, cx + r * .2, cy + s * r * .2 + r * .2], fill=c) for s, c in ((-1, 255), (1, 0))]; [d.ellipse([cx - r * .06, cy + s * r * .2 - r * .06, cx + r * .06, cy + s * r * .2 + r * .06], fill=c) for s, c in ((-1, 0), (1, 255))]
    for n, bits in enumerate((7, 3, 5, 1, 0, 6, 2, 4)):   # the eight trigrams: whole and broken lines
        t = n * math.pi / 4; c, s = math.cos(t), math.sin(t)
        for b in range(3):
            q = r * (.53 + .12 * b)
            for u, v in (((-.17, .17),) if bits >> b & 1 else ((-.17, -.04), (.04, .17))): d.line([(cx + c * q - s * u * r, cy + s * q + c * u * r), (cx + c * q - s * v * r, cy + s * q + c * v * r)], fill=255, width=int(5 * S))
    m = m.resize((w, h), Image.LANCZOS); g = np.asarray(m).astype(np.float32) / 255 * (al > .8); glow = np.asarray(m.filter(ImageFilter.GaussianBlur(8))).astype(np.float32) / 255 * al
    top = a.reshape(-1, 3)[al.reshape(-1) > .9]; hue = np.percentile(top, 80, axis=0); a = a * (1 - .45 * np.clip(glow * 2.2, 0, 1))[..., None]; return (a + glow[..., None] * hue * .55) * (1 - g[..., None]) + g[..., None] * (hue * .25 + 191)
def build(key, take):
    f, e = key.split("_"); W, H = 1152, 704; rnd = random.Random(key); o = np.zeros((H, W, 3), np.float32)
    def over(rgb, al, x, y): h, w = al.shape; X0, Y0 = max(0, x), max(0, y); X1, Y1 = min(W, x + w), min(H, y + h); s = (slice(Y0 - y, Y1 - y), slice(X0 - x, X1 - x)); A = al[s][..., None]; o[Y0:Y1, X0:X1] = o[Y0:Y1, X0:X1] * (1 - A) + rgb[s] * A
    t = Image.new("L", (W, H)); d = ImageDraw.Draw(t)   # trail: long tongues that narrow to the left
    for i in range(16): y = H / 2 + (i - 7.5) * 26; L = rnd.uniform(330, 720) * (1 - abs(i - 7.5) / 14); w = rnd.uniform(8, 24); d.polygon([(760, y - w), (800, y), (760, y + w), (690 - L, H / 2 + (y - H / 2) * .35 + rnd.uniform(-14, 14))], fill=rnd.randint(90, 230))
    v = np.asarray(t.filter(ImageFilter.GaussianBlur(5))).astype(np.float32) / 255; v = v * np.clip((800 - np.arange(W)) / 160, 0, 1)[None]; over(ramp(v, e), v * .9, 0, 0)
    def part(p, size, tint):
        a, al = light(p)
        n = al.shape[0]; cutoff = [] if tint else [s for s, q in enumerate((al[:4], al[-4:], al[:, :4], al[:, -4:])) if (q > .3).mean() > .03]   # sides where the picture cuts the motif off
        b = np.argwhere(al > .3); (y0, x0), (y1, x1) = b.min(0), b.max(0); a, al = a[y0:y1, x0:x1], al[y0:y1, x0:x1]; k = size / max(al.shape); wh = (int(al.shape[1] * k), int(al.shape[0] * k)); a = np.asarray(Image.fromarray(a.astype("uint8")).resize(wh, Image.LANCZOS)).astype(np.float32); al = np.asarray(Image.fromarray((al * 255).astype("uint8")).resize(wh, Image.LANCZOS)).astype(np.float32) / 255
        h, w = al.shape; y, x = np.arange(h) / h, np.arange(w) / w; soft = lambda v, k: np.clip(v / k, 0, 1) ** 1.5
        for s in cutoff: al = al * (soft(y, .2)[:, None] if s == 0 else soft(1 - y, .3)[:, None] if s == 1 else soft(x, .22)[None] if s == 2 else soft(1 - x, .22)[None])
        if tint and f == "fist": al = al * soft(x, .2)[None]   # the wrist melts into the motif
        return (ramp(a.mean(2) / 255, e) if tint else a), al
    a, al = part(f"{R}/motif_{f}_{e}-0.png", 690, False)
    if key in FLIP: a, al = a[:, ::-1], al[:, ::-1]   # it must look where the strike goes
    over(a, al * .96, 400 - al.shape[1] // 2, H // 2 - al.shape[0] // 2)
    a, al = part(f"{R}/hand_{f}-{HAND[f]}.png", 640, True)
    if f == "palm": a = seal(a, al)
    k = np.asarray(Image.fromarray((al * 255).astype("uint8")).filter(ImageFilter.MaxFilter(15)).filter(ImageFilter.GaussianBlur(9))).astype(np.float32) / 255; over(a * 0, k * .75, W - 24 - al.shape[1], H // 2 - al.shape[0] // 2); over(a, al, W - 24 - al.shape[1], H // 2 - al.shape[0] // 2)
    Image.fromarray(o.clip(0, 255).astype("uint8")).save(f"{G}/tech_{key}.png")
def fuse(keys):
    comfy.run([dict(name=f"combo_{k}-0", prompt=f"({TECH[k.split('_')[0]][k.split('_')[1]][1]}:1.2), made of {sets.EL[k.split('_')[1]][3]}, giant {k.split('_')[0]} flying to the right, long energy trail on the left, xuanhuan martial technique, glowing, intricate" + black, size=(1152, 704), d2=0, seed=352000 + i, prefix=KEYS.replace("(no humans:1.3), ", ""), neg_all=NEG.replace(", hand", "") + ", extra fingers, arm, body, black body, scenery", init=f"{G}/tech_{k}.png", d1=.32 if k.startswith("palm") else .24) for i, k in enumerate(keys)])
def stamp(key):
    """the painter scrambles the eight trigrams, so the correct seal of the guide goes back on top. The painted take is kept in rejected/unstamped"""
    keep = f"{R}/rejected/unstamped"; os.makedirs(keep, exist_ok=True); p, q = f"{R}/combo_{key}-0.png", f"{keep}/combo_{key}-0.png"
    if not os.path.exists(q): os.replace(p, q)
    c, g = (np.asarray(Image.open(v).convert("RGB")).astype(np.float32) for v in (q, f"{G}/tech_{key}.png")); y, x = np.mgrid[0:c.shape[0], 0:c.shape[1]]
    d = np.hypot(x - 690, y - 369); m = np.clip((126 - d) / 10, 0, 1)[..., None]; ring = (d > 118) & (d < 150) & (c.sum(2) > 250) & (g.sum(2) > 250)
    k = np.clip(np.median(c[ring], 0) / np.maximum(np.median(g[ring], 0), 1), .6, 1.6); Image.fromarray((c * (1 - m) + (g * k).clip(0, 255) * m).clip(0, 255).astype("uint8")).save(p)
if __name__ == "__main__":
    c, a = sys.argv[1], sys.argv[2:]
    if c == "hands": hands()
    if c == "paint": paint(a)
    if c == "build": [build(k, 1) for k in a]
    if c == "fuse": fuse(a); [stamp(k) for k in a if k.startswith("palm") and not os.path.exists(f"{R}/rejected/unstamped/combo_{k}-0.png")]
    if c == "stamp": [stamp(k) for k in a]
    comfy.done()
