"""Women in the look of the owner's sheet, made out of its faces without any repainting: slimmer jaw and neck, thin brows, no frown, taller eyes, a small soft nose, full lips.
  true_women.py [names]   -> art/raw/hd1/face_f_<name>[_mature|_middle|_old]-10.png (with alpha), for faces.py"""
import sys
import numpy as np
from PIL import Image
import true_heads as th
from true_heads import R, W, H, x, y, step, take, TONE
AX = 640; far = np.abs(x - AX)
CALM, SOFT = (2, 0), (2, 4)
#             eyes of  lower part  slant  brow  smile  lips (width, height, colour)
LOOK = {"calm": (CALM, CALM, 3, 15, 0, (1., 1.05, (198, 92, 92))), "gentle": (SOFT, SOFT, -6, 13, 7, (1.02, 1.05, (214, 118, 112))), "plain": ((1, 4), SOFT, -5, 12, 2, (.98, .95, (205, 122, 110))), "noble": ((1, 0), CALM, 0, 15, 4, (.98, 1.1, (190, 78, 84))),
        "proud": (CALM, CALM, 11, 13, -2, (1.02, 1.2, (176, 48, 58))), "rough": ((1, 8), CALM, 2, 9, 0, (1.08, 1., (188, 98, 88))), "sharp": ((1, 0), SOFT, 9, 13, 0, (.95, 1.05, (184, 74, 78))), "sly": (SOFT, CALM, 13, 14, 10, (1.12, 1.15, (196, 62, 72)))}
# what tells them apart:  jaw width, chin (rows longer), eye height, eye width, distance of the eyes, brows higher, nose length
SHAPE = {"calm": (1., 0, 1., 1., 0, 0, 0), "gentle": (1.05, -16, 1.24, 1.02, 3, 9, -8), "plain": (1.12, -12, 1.1, .92, 5, 4, 4), "noble": (.96, 12, 1.02, 1.05, 0, 8, 8), "proud": (1.03, 8, .96, 1.07, -3, -2, 4),
         "rough": (1.17, 2, .98, .95, 0, -5, 0), "sharp": (.94, 12, .9, 1.04, -3, -3, 6), "sly": (.93, 2, .88, 1.1, 4, 6, -6)}
def shape(a, al, n, tip):
    """the face takes the shape of its owner; ears, hairline and neck stay"""
    jaw, chin, eh, ew, ed, brow, nose = SHAPE[n]; s = np.sign(x - AX)
    sx = x + 0; sy = np.interp(y[:, 0], [0, 880, 960 + nose, 1035, H], [0, 880, 960, 1035, H])[:, None] + 0 * x
    d = np.hypot((far - 122) / 118, (y - 793) / 62); w = 1 - step(d, .62, 1.25); sx = sx - s * ed * w; cx = AX + s * 122; sx = sx + (cx - x) * (1 - 1 / ew) * w; sy = sy + (793 - y) * (1 - 1 / eh) * w
    b = step(y, 625, 665) * (1 - step(y, 722, 760)) * (1 - step(far, 235, 262)); sy = sy + brow * b
    return take(a, sx, sy), take(al[..., None], sx, sy)[..., 0]
AGED = {"middle": {"calm": (2, 10), "plain": (2, 10), "sly": (2, 10), "noble": (1, 6), "sharp": (1, 6), "proud": (1, 6), "gentle": (1, 10), "rough": (1, 10)},
        "old": {"calm": (1, 7), "gentle": (1, 7), "noble": (1, 7), "plain": (2, 6), "rough": (2, 6), "proud": (1, 6), "sharp": (1, 6), "sly": (2, 10)}}
def mouth():
    """the full lips of the calm face alone, on plain skin"""
    a, _, _ = th.face(*CALM); return a, th.lips(a)
def lay(a, u, v, w): return a * (1 - w[..., None]) + v * w[..., None]
def woman(name):
    n, age = (name.split("_") + ["young"])[:2]; up, low, slant, brow, smile, (lw, lh, col) = LOOK[n]
    if age in AGED: up = low = AGED[age][n]
    if age == "mature": low = (2, 10)   # the first faint lines beside the mouth
    th.NECK = 156; th.JAW = SHAPE[n][:2]; th.FACE["_w"] = (up, low if low != up else None, slant, age == "old"); o, edge, tip = th.head("_w"); a = o[..., :3]; f8 = np.abs(x - 648)
    # skin: no frown, no lines on the forehead; the lines of age fainter than a man's
    keep = {"young": 0, "mature": .3, "middle": .35, "old": .6}[age]; top = (y > 540) & (y < 700) & (f8 < 262); glab = (1 - step(f8, 22, 40)) * step(y, 540, 560) * (1 - step(y, 728, 752)); a = lay(a, 0, TONE + (a - TONE) * keep, glab)
    lum = a.mean(2); d = np.abs(a - TONE).max(2); fine = (d > 5) & (lum > 128); cheek = step(y, 838, 868) * (1 - step(y, 1120, 1150)) * step(f8, 66, 84) * (f8 < edge[:, None] - 8); fore = top & (lum > 128) & (y < 662)
    a = lay(a, 0, TONE + (a - TONE) * keep, np.maximum(fine * cheek, fore.astype(np.float32)))
    ml = th.lips(a); src, sl = mouth(); wide = 40 if low == (2, 6) else 0; wipe = (1 - step(f8, 124 + wide, 138 + wide)) * step(y, ml - 26, ml - 16) * (1 - step(y, ml + 74, ml + 88)); wipe = wipe * (y < tip - 26) * (f8 < edge[:, None] - 11); a = lay(a, 0, np.broadcast_to(TONE, a.shape), wipe)
    u = (x - 648) / lw; bend = smile * np.clip(np.abs(u) / 62, 0, 1.2) ** 2; lip = take(src, 648 + u, sl + (y - ml + bend) / lh); w = (1 - step(np.abs(u), 66, 74)) * step(y, ml - 24, ml - 18) * (1 - step(y, ml + 44, ml + 52)); a = lay(a, 0, lip, w)
    warm = (np.abs(a - TONE).max(2) > 9) & (w > .5) & (np.abs(u) < 60); body = np.clip((a.mean(2) - 60) / 60, 0, 1) * warm; c = np.array(col, np.float32) * (.45 + .68 * a.mean(2, keepdims=True) / 200) if age != "old" else np.array((184, 120, 112), np.float32) * (.5 + .6 * a.mean(2, keepdims=True) / 200)
    a = lay(a, 0, c, body * .5)
    # nose: half the shadow, smaller
    side = (1 - step(f8, 60, 80)) * step(y, 800, 860) * (1 - step(y, ml - 36, ml - 24)) * (a.mean(2) > 95); a = lay(a, 0, TONE + (a - TONE) * .55, side)
    a = a * (o[..., 3:] / 255) + np.array((34, 24, 28)) * (1 - o[..., 3:] / 255); al = o[..., 3]
    slim = 1.03 + .07 * step(y, 860, 1060) - .04 * step(y, 1180, 1300); nose = (1 - step(far, 30, 72)) * step(y, 860, 930) * (1 - step(y, ml - 40, ml - 22)); sx = 648 + (x - AX) * (slim + .26 * nose)
    rows = np.interp(y[:, :1], [0, 840, ml - 74, ml - 14, tip - 20, tip + 40, H], [0, 840, ml - 56, ml, tip, tip + 48, H]) + 0 * x; a = take(a, sx, rows); al = take(al[..., None], sx, rows)[..., 0]
    e = step(y, 742, 772) * (1 - step(y, 800, 850)) * (1 - step(far, 222, 262)) * step(far, 40, 66); a = take(a, x, y - e * (y - 795) * .18)
    # brows: only where the drawing is dark fourteen rows higher too, so they lose their lower half
    b = step(y, 640, 650) * (1 - step(y, 742, 752)) * (1 - step(far, 238, 256)) * step(far, 24, 40); thin = np.maximum(a, np.roll(a, brow, 0)); a = lay(a, 0, thin, b)
    a, al = shape(a, al, n, tip); return np.dstack([a, al]).clip(0, 255)
ALL = [n + a for n in LOOK for a in ("", "_mature", "_middle", "_old")]
if __name__ == "__main__":
    for n in sys.argv[1:] or ALL: Image.fromarray(woman(n).astype("uint8")).save(f"{R}/face_f_{n}-10.png")
