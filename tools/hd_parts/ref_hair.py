"""The hair of the owner's sheet as parts of the kit: front and back layer, painted blue so that the game can colour it.
  ref_hair.py <name> ...   -> art/raw/hd1/cut/ref/hair_<name>.png, _back.png"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw
import true_heads as th
from ref_cells import whole
from mature_join import g as gauss
from mature import grow, shrink, flood
W, H, AX = th.W, th.H, th.AX; y, x = np.mgrid[0:H, 0:W]; far = np.abs(x - AX); OUT = th.R + "/cut/ref"
#  cell, line of the shoulders (hair below it is behind the robe), locks that hang in front, ornaments with dark parts of their own
S = {"heaven_crown": (0, [(0, 1405), (280, 1310), (440, 1205), (853, 1205), (1000, 1325), (1248, 1435)], [[(280, 900), (372, 900), (362, 1300), (338, 1520), (318, 1300)], [(925, 900), (1005, 900), (1000, 1300), (985, 1740), (945, 1400)]], None),
     "swept_short": (1, [(0, 1000), (1248, 1000)], [], None),
     "ribbon_knot": (2, [(0, 1325), (187, 1190), (410, 1160), (893, 1160), (1080, 1205), (1248, 1285)], [], None),
     "silver_fall": (3, [(0, 1420), (400, 1200), (900, 1200), (1248, 1420)], [[(290, 900), (420, 900), (372, 1300), (318, 1500), (285, 1300)], [(900, 900), (1010, 900), (1040, 1300), (1012, 1480), (960, 1300)]], None),
     "one_shoulder": (4, [(0, 1105), (420, 1105), (860, 1080), (1248, 1080)], [[(850, 960), (1092, 960), (1085, 1200), (1100, 1500), (1040, 1823), (900, 1823), (890, 1500), (900, 1200)]], None),
     "horn_crown": (5, [(0, 1455), (293, 1270), (380, 1195), (947, 1195), (1015, 1230), (1248, 1260)], [[(968, 1000), (1025, 1000), (1022, 1420), (1005, 1540), (980, 1420)]], (470, 0, 790, 262)),
     "gold_clasp": (9, [(0, 1440), (187, 1360), (410, 1195), (893, 1195), (1248, 1425)], [], None)}
def key(n):
    """which pixels are hair (and what is worn in it)"""
    i, line, locks, box = S[n]; a = whole(2, i); bg = np.median(a[20:120, 20:120].reshape(-1, 3), 0); v = a.max(2); s = (v - a.min(2)) / np.maximum(v, 1)
    empty = (np.abs(a - bg).max(2) < 26) & (a[..., 1] >= a[..., 0] - 3); outside = empty   # also the gaps between strands
    skin = (v > 95) & (s > .2) & (s < .62) & (a[..., 0] > a[..., 1] + 14) & (a[..., 1] > a[..., 2] + 2) & (y > 440); f = flood(shrink(skin[::2, ::2], 3), (AX // 2 + 40, 480)); f = grow(f, 5); hole = ~flood(~np.pad(f, 1), (0, 0))[1:-1, 1:-1]; face = np.repeat(np.repeat(hole, 2, 0), 2, 1)
    hair = ~outside & ~face & ~skin; hair &= ~((far < 236) & (y > (668 if i in (1, 9) else 640)) & (y < 1190)); hair &= ~((far < 262) & (y > 700) & (y < 870))
    thin = hair & (y > 640) & (y < 760) & (far < 300); full = grow(shrink(hair, 21), 23); hair &= ~(thin & ~full)   # tips of the brows
    hair &= ~((far < np.interp(y, [700, 760, 930, 948], [278, 292, 268, 262])) & (y > 700) & (y < 948))
    if i == 1: hair &= ~((y > 948) & (far > 306 - (y - 948) * 1.3))
    below = y > np.interp(x[0], *zip(*line))[None]; q = Image.new("L", (W, H)); d = ImageDraw.Draw(q); [d.polygon(p, fill=255) for p in locks]; lock = np.asarray(q) > 0
    colour = (v < 125) if i != 3 else (v > 105) & (s < .2)
    hair = np.where(below, grow(shrink(hair, 7), 9) & hair & lock & grow(colour, 5) & (colour | (v < 60)), hair)
    if i in (0, 1, 2, 4, 5, 9): hair &= ~((y > 860) & (v > 135) & (i != 2))
    ear = (far > 236) & (y > 700) & (y < 985) & skin; hair &= ~ear
    m = hair[::2, ::2]; keep = np.zeros_like(m)   # one piece, without crumbs
    for p in [(AX // 2, 170), (AX // 2, 60)] + [(int(np.mean([c[0] for c in l])) // 2, int(np.mean([c[1] for c in l])) // 2) for l in locks]:
        if m[p[1], p[0]]: keep |= flood(m, p)
    side = m & (y[::2, ::2] > 900); keep |= side & grow(shrink(side, 5), 7); hair &= np.repeat(np.repeat(grow(keep, 3), 2, 0), 2, 1)
    return a, hair, lock, line, box, i
def blue(a, i, box):
    """hair becomes blue as in the kit (person_look: colour * (.25 + 1.15 * brightness)); metal, ribbons and stones keep their colours"""
    v = a.max(2); s = (v - a.min(2)) / np.maximum(v, 1); lum = a.mean(2)
    if i == 3: hair = (s < .16) ; z = np.clip(lum / 232 * .82, .06, 1)
    else: hair = (lum < 128) & ((s < .36) | (lum < 46)); z = np.clip(.06 + lum / 62 * .60, .06, 1.)
    hair = hair & (y > (185 if i in (0, 5) else 0)); low = (y > 860) & ~((i == 2) & (v > 135)); hair = hair | low; z = np.where(low & (i != 3) & (lum > 80), .5, z); worn = np.zeros_like(hair)
    if box: worn = (x > box[0]) & (y > box[1]) & (x < box[2]) & (y < box[3])
    if i in (3, 9): worn = np.hypot(x - AX + 6, (y - 158) * 1.05) < 112
    k = gauss((hair & ~worn).astype(np.float32), 1.)[..., None]; b = np.dstack([z * .42, z * .62, z]) * 255; return a * (1 - k) + b * k
def cut(n):
    a, hair, lock, line, box, i = key(n); c = blue(a, i, box); al = gauss(hair.astype(np.float32), 1.3); al = np.clip((al - .35) / .5, 0, 1)
    sh = np.interp(x[0], *zip(*line)); front = al * np.where(lock | (n in ("swept_short", "one_shoulder")), 1, np.clip((965 - y) / 40, 0, 1)); os.makedirs(OUT, exist_ok=True); save = lambda p, q: Image.fromarray(np.dstack([c if p is None else p, q * 255]).clip(0, 255).astype("uint8"))
    save(None, front).save(f"{OUT}/hair_{n}.png")
    if n in ("swept_short", "one_shoulder"): return
    b = np.where((y > 760) & ~(y > sh[None]), hair, False); cb = c.copy(); r = np.arange(H)   # behind the robe the strands run on; towards the neck too
    c0 = np.arange(W); side = np.sign(c0 - AX).astype(int)
    if i == 2: b &= (a.max(2) < 125) | (y < 1060)   # the ribbons end where they end
    for q in range(int(sh.min()) - 12, min(H, int(sh.max()) + 260)):
        m = (q > sh - 12) & (q < sh + 260); f = np.clip(c0 - side * (q % 4 == 0), 0, W - 1); cb[q, m] = cb[q - 1, f[m]]; b[q, m] = b[q - 1, f[m]]
    inner = (y > 830) & (y < 1300) & (far > 120) & (far < np.interp(y, [830, 950], [345, 330])) & ~shrink(b, 5); cb[inner] = np.array((.42, .62, 1)) * 255 * .13; b = b | inner   # the dark behind the neck
    q = gauss(b.astype(np.float32), 1.3); save(cb, np.clip((q - .35) / .5, 0, 1)).save(f"{OUT}/hair_{n}_back.png")
# the other hairstyles of the kit keep their crowns, buns, tails and braids, but their flat cap and stiff long hair give way to those of the sheet
#        cap (up: pulled back, part: middle parting, mess: short and wild; "-" mirrored), long hair behind, what stays of the kit
CAP = {**{n: ("up", 0, "top") for n in ("topknot", "liu_knot", "crown_knot")}, **{n: ("up", 1, "top") for n in ("half_up", "qin_long", "jade_crown", "xiao_crown", "flame_crown")},
       **{n: ("up", 0, "tail") for n in ("high_tail", "zhou_crown")}, "headband": ("up", 0, "band"), "fang_cap": ("up", 0, "top"), "low_tail": ("part", 0, "low"), "side_braid": ("part", 0, "low"), "long_loose": ("part", 1, ""), "parted_long": ("part", 1, "worn"),
       "ku_thorns": ("part", 1, "thorns"), "war_braids": ("up", 1, "braids"), "short": ("-mess", 0, ""), "wolf_tail": ("mess", 1, ""), "wild": ("-mess", 1, ""), "half_shaved": ("mess", 0, "lock")}
def cap(kind, long):
    n = {"up": "horn_crown", "part": "one_shoulder", "mess": "swept_short"}[kind.strip("-")]; a = np.asarray(Image.open(f"{OUT}/hair_{n}.png")).astype(np.float32); c, q = a[..., :3], a[..., 3] / 255
    if n == "horn_crown":
        q = q * (y < 966) * np.where(far < 240, y > 262, ~((far < 345) & (y < 286))); r = np.arange(H); top = np.interp(far, [0, 60, 118, 190, 247, 300], [186, 192, 208, 234, 262, 300]); dome = (far < 300) & (y > top) & (y < np.where(far < 238, 268, 296)) & ((far < 238) | (q < .5))   # under the crown: the strands run on to the knot
        c = np.where(dome[..., None], c[np.clip(2 * 294 - r, 0, H - 1)], c); c = np.where((dome & (y < top + 6))[..., None], np.array((10, 14, 24.)), c); q = np.where(dome, 1, q)
        if not long: q = q * (y < 900) * (1 - np.clip((far - 288) / 6, 0, 1) * np.clip((y - 762 - (far - 288) * .12) / 10, 0, 1))
    if n == "one_shoulder": e = 902 if long else 1030; q = q * (1 - np.clip((x - AX - 200) / 6, 0, 1) * np.clip((y - e) / 40, 0, 1))
    if kind[0] == "-": r = np.clip(2 * AX - np.arange(W), 0, W - 1); c, q = c[:, r], q[:, r]
    return c, q
def recap(n, im):
    """im: hairstyle of the kit, front layer.  Returns front and, for long hair, back"""
    kind, long, stay = CAP[n]; c, q = cap(kind, long); a = np.asarray(im.convert("RGBA").resize((W, H), Image.LANCZOS)).astype(np.float32); k, ka = a[..., :3].copy(), a[..., 3] / 255; mx, mn = k.max(2), k.min(2)
    isblue = (k[..., 2] >= mx - 1) & (mx - mn > .14 * mx); k[isblue] *= .84; ka = ka * ~((n in ("side_braid", "war_braids")) & (y > 900) & ((mx > 150) & (mx - mn < .2 * mx))); none = np.zeros((H, W), np.float32); under, over = none, none
    if stay in ("top", "tail", "band"): over = ka * np.where(far < 150, np.clip((292 - y) / 14, 0, 1), np.clip((236 - y) / 14, 0, 1))
    if stay in ("tail", "band"): under = ka * (x > AX + 90) * ((x > AX + 268) | (y < 420))
    if stay in ("band", "worn"): m = (ka > .5) & ~isblue & (mx > 90) & (y > 180) & (y < 660); m = grow(shrink(m, 5), 11); over = np.maximum(over, gauss(m.astype(np.float32), 1.) * ka)
    if stay == "thorns": m = (ka > .5) & (mx < 52) & (y > 330) & (y < 560); over = np.maximum(over, gauss(grow(m, 3).astype(np.float32), .8) * ka)
    if stay == "low": over = ka * (x > AX) * np.clip((y - (935 if n == "side_braid" else 1015)) / 20, 0, 1)
    if stay == "braids": over = ka * (far > 262) * (far < 372) * np.clip((y - 770) / 30, 0, 1) * (y < 1720)
    if stay == "lock": under = ka * (x > AX + 200) * (y > 300)
    al = np.maximum(np.maximum(q, under), over); o = k * (1 - q[..., None]) + c * q[..., None]; o = o * (1 - over[..., None]) + k * over[..., None]; f = Image.fromarray(np.dstack([o, al * 255]).clip(0, 255).astype("uint8"))
    return f, Image.open(f"{OUT}/hair_horn_crown_back.png") if long else None
# the women: the same cap, a little narrower on their slimmer heads
WOMEN = {**{n: ("up", 0, 0) for n in ("high_bun", "shen_bun", "mei_bun", "cloud_bun", "high_tail")}, **{n: ("up", 1, 1) for n in ("bun_half", "bai_pins", "chi_lilies", "ink_pin", "twin_loops", "crown_braid", "empress")}, "phoenix_tail": ("up", 0, 1),
         "long_loose": ("part", 1, 0), "wavy": ("part", 1, 1), "low_ribbon": ("part", 0, 0)}
def squeeze(a, k=1.055):   # their middle line is 640
    im = Image.fromarray(a.clip(0, 255).astype("uint8")); return np.asarray(im.convert("RGBa").transform((W, H), Image.AFFINE, (k, 0, AX - 640 * k, 0, 1, 0), Image.BICUBIC).convert("RGBA")).astype(np.float32)
def rewoman(n, im):
    kind, long, locks = WOMEN[n]; c, q = cap(kind, long); s = squeeze(np.dstack([c, q * 255])); c, q = s[..., :3], s[..., 3] / 255; a = np.asarray(im.convert("RGBA").resize((W, H), Image.LANCZOS)).astype(np.float32); k, ka = a[..., :3].copy(), a[..., 3] / 255; f = np.abs(x - 640)
    mx, mn = k.max(2), k.min(2); isblue = (k[..., 2] >= mx - 1) & (mx - mn > .14 * mx); k[isblue] *= .8 if mx[isblue].mean() > 120 else .95
    over = ka * np.where(f < 150, np.clip((285 - y) / 16, 0, 1), np.clip((232 - y) / 16, 0, 1)); worn = (ka > .5) & ~isblue & ((mx > 120) | ((mx - mn > .45 * mx) & (mx > 70))) & (y > 150) & ~((f < 226) & (y > 390)) & (y < 760); worn = grow(shrink(worn, 3), 9); over = np.maximum(over, gauss(worn.astype(np.float32), 1.) * ka)
    q0 = ka * (kind == "up") * (y < 312) * (f > 140)
    if n == "wavy": q0 = ka * (f > 240) * (y > 560)
    elif locks: over = np.maximum(over, ka * (f > 256) * np.clip((y - 745) / 14, 0, 1) * (isblue | (y < 1000)) * ~((mx > 170) & ~isblue))
    if n == "low_ribbon": ka = ka * ~((mx > 140) & (mx - mn < .25 * mx))
    if n in ("high_tail", "phoenix_tail"): s = (640 - x) if n == "high_tail" else (x - 640); q0 = np.maximum(q0, ka * (s > 262))
    c = c * q[..., None] + k * (1 - q[..., None]); q = np.maximum(q, q0)
    if n == "low_ribbon": over = np.maximum(over, ka * (x > 640) * np.clip((y - 990) / 14, 0, 1))
    if n == "crown_braid": m = ka * (y < 330) * np.clip((330 - y) / 12, 0, 1); over = np.maximum(over, m)
    o = k * (1 - q[..., None]) + c * q[..., None]; o = o * (1 - over[..., None]) + k * over[..., None]; al = np.maximum(q, over)
    return Image.fromarray(np.dstack([o, al * 255]).clip(0, 255).astype("uint8")), Image.fromarray(squeeze(np.asarray(Image.open(f"{OUT}/hair_horn_crown_back.png")).astype(np.float32)).astype("uint8")) if long else None
# nine with a fringe, a side braid or a bun at the side:  cap (or "own": the kit's fringe stays and only gets strands), long hair behind, what of the kit lies over and under the cap
SIDE = {"wild": ("-mess", 1), "long_braid": ("part", 0), "flower_bun": ("part", 0), "fallen_cloud": ("up", 0), "silk_fall": ("-part", 1), "side_braid": ("own", 0), "suwan_braid": ("own", 0), "red_braids": ("own", 1), "short_crop": ("own", 0)}
def reside(n, im):
    kind, long = SIDE[n]; a = np.asarray(im.convert("RGBA").resize((W, H), Image.LANCZOS)).astype(np.float32); k, ka = a[..., :3].copy(), a[..., 3] / 255; u = x - 640; f = np.abs(u); mx, mn = k.max(2), k.min(2)
    isblue = (k[..., 2] >= mx - 1) & (mx - mn > .14 * mx); pale = (mn > 120) & (mx - mn < .3 * mx)
    if n == "long_braid": ka = ka * ~((y > 1560) & (((mx - mn < .3 * mx) & (mx > 60)) | (np.abs(u + 325) > 75))); ka = ka * grow(shrink(ka > .3, 5), 7)
    if n in ("side_braid", "flower_bun"): ka = ka * ~(pale & (f < (296 if n == "side_braid" else 300)) & (y < 940))   # slivers of paper beside the face
    if n == "flower_bun": ka = ka * ~((f < 226) & (y > 640))
    if n == "red_braids": ka = ka * (y < 1495)
    k[isblue] *= {"wild": .82, "long_braid": .95, "flower_bun": .85, "fallen_cloud": .8, "silk_fall": .66, "side_braid": .8, "suwan_braid": .85, "red_braids": .78, "short_crop": .62}[n]
    back = Image.fromarray(squeeze(np.asarray(Image.open(f"{OUT}/hair_horn_crown_back.png")).astype(np.float32)).astype("uint8")) if long else None
    if kind == "own":   # strands and a firm outline
        from true_heads import take
        c = squeeze(np.asarray(Image.open(f"{OUT}/hair_one_shoulder.png")).astype(np.float32)); m = (c[..., 3] > 250) & (y > 150); lum = np.where(m, c[..., :3].mean(2), 0).astype(np.float32); w = m.astype(np.float32)
        d = np.where(m, lum / np.maximum(gauss(lum, 14.) / np.maximum(gauss(w, 14.), .05), 1), 1); d = np.clip(d, .45, 1.45); fade = np.clip((760 - y) / 120, 0, 1) * gauss(shrink(m, 9).astype(np.float32), 3.); d = 1 + (d - 1) * fade
        k = np.where(isblue[..., None], k * d[..., None], k); rim = (ka > .5) & ~shrink(ka > .5, 7) & (y < 1500) & isblue; r = gauss(rim.astype(np.float32), .8)[..., None]; k = k * (1 - r) + np.array((10, 14, 24.)) * r
        return Image.fromarray(np.dstack([k, ka * 255]).clip(0, 255).astype("uint8")), back
    c, q = cap(kind, long); s = squeeze(np.dstack([c, q * 255])); c, q = s[..., :3], s[..., 3] / 255; over = under = np.zeros((H, W), np.float32)
    if n in ("long_braid", "flower_bun"): q = q * (1 - np.clip((u - 180) / 10, 0, 1) * np.clip((y - 880 + (u - 230) * .5) / 6, 0, 1))
    if n == "wild": under = ka * (f > 236) * (y > 520)
    if n == "long_braid": over = ka * (u < -200) * np.clip((y - 880) / 14, 0, 1)
    if n == "flower_bun": over = ka * (u > 268) * (y > 560); worn = ka * (u > 240) * (~isblue & (mx > 120)); over = np.maximum(over, worn)
    if n == "fallen_cloud": over = ka * (((u > -30) & (y < 300)) | ((u > 210) & (y < 560))); over = np.maximum(over, ka * (u < -256) * np.clip((y - 745) / 14, 0, 1))
    if n == "silk_fall": worn = grow(shrink((ka > .5) & pale & (y < 700), 5), 13); over = np.maximum(ka * (u > 236) * np.clip((y - 730) / 14, 0, 1), gauss(worn.astype(np.float32), 1.) * ka)
    al = np.maximum(np.maximum(q, under), over); o = k * (1 - q[..., None]) + c * q[..., None]; o = o * (1 - over[..., None]) + k * over[..., None]
    return Image.fromarray(np.dstack([o, al * 255]).clip(0, 255).astype("uint8")), back
if __name__ == "__main__": [cut(n) for n in sys.argv[1:] or S]
