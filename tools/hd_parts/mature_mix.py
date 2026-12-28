"""New men out of the eleven mature faces: eyes, brows and nose of one, mouth and jaw of another.  mature_mix.py [names]
Writes art/raw/hd1/face_m_<name>-9.png and guides/mature_<name>.png (its outline, for faces.py)."""
import sys, shutil
import numpy as np
from PIL import Image
import comfy
R = comfy.RAW; AX = 648
#            upper            lower            jaw   slant grey brows
MIX = {"sharp": ("rough", "calm", .95, 9, 0), "sharp_mature": ("gentle_mature", "calm", .97, 7, 0), "sharp_middle": ("rough_middle", "calm_middle", .95, 8, 0), "sharp_old": ("calm_middle", "rough_middle", .96, 6, 1),
       "noble": ("gentle", "rough", .97, -3, 0), "noble_mature": ("calm", "gentle_mature", .97, -2, 0), "noble_middle": ("gentle_middle", "calm_mature", 1., -4, 0), "noble_old": ("calm_old", "gentle_old", 1., 0, 0),
       "proud": ("calm", "rough", 1.05, 6, 0), "proud_mature": ("rough_mature", "rough", 1.04, 4, 0), "proud_middle": ("calm_middle", "rough_middle", 1.05, 3, 0), "proud_old": ("rough_mature", "calm_middle", 1.03, 0, 1),
       "sly": ("gentle", "calm_mature", .94, 10, 0), "sly_mature": ("calm_mature", "rough_mature", .95, 9, 0), "sly_middle": ("rough_middle", "calm_mature", .94, 11, 0), "sly_old": ("rough_middle", "rough_mature", .94, 8, 1),
       "rough_old": ("gentle_middle", "calm_old", 1.06, 0, 1)}
def load(n): return np.asarray(Image.open(f"{R}/face_m_{n}-9.png").convert("RGB")).astype(np.float32)
def marks(a):
    """rows of the nose tip and of the mouth line"""
    d = (a[900:1110, AX - 95:AX + 96].max(2) < 120).sum(1); mouth = 1000 + int(np.argmax(d[100:])); near = (a[900:mouth, AX - 34:AX + 35].max(2) < 112).sum(1); near = np.convolve(near > 2, np.ones(3), "same") > 0
    q = len(near) - 1
    while q > 0 and near[q]: q -= 1   # up through the mouth line itself
    while q > 0 and not near[q]: q -= 1   # and the skin above it, to the nostrils
    return 900 + q + 6, mouth
def take(a, sx, sy):
    H, W = a.shape[:2]; sx = np.clip(sx, 0, W - 1.01); sy = np.clip(sy, 0, H - 1.01); x0, y0 = sx.astype(int), sy.astype(int); fx, fy = (sx - x0)[..., None], (sy - y0)[..., None]
    return (a[y0, x0] * (1 - fx) + a[y0, x0 + 1] * fx) * (1 - fy) + (a[y0 + 1, x0] * (1 - fx) + a[y0 + 1, x0 + 1] * fx) * fy
def tone(a): return np.median(a[880:930, AX - 175:AX - 120].reshape(-1, 3), 0)
def mix(n):
    un, ln, jaw, slant, grey = MIX[n]; u, l = load(un), load(ln); H, W = u.shape[:2]; y, x = np.mgrid[0:H, 0:W].astype(np.float32); far = np.abs(x - AX); (tu, _), (tl, ml) = marks(u), marks(l)
    if grey:
        lum = u.mean(2); k = np.clip((128 - lum) / 40, 0, 1) * np.clip((y - 640) / 10, 0, 1) * np.clip((764 - y) / 8, 0, 1) * (far < 245); g = np.array((164, 163, 168), np.float32) + (lum[..., None] - 45) * .9; u = u * (1 - k[..., None]) + g * k[..., None]
    ramp = np.clip((y - 950) / 130, 0, 1); ramp = ramp * ramp * (3 - 2 * ramp) * np.clip((1262 - y) / 40, 0, 1); l = take(l, AX + (x - AX) / (1 + (jaw - 1) * ramp), y)   # width of the jaw
    tip = min(tl, ml - 30); rows = np.interp(y, [0, 840, tip, tip + 60, H], [0, 840, tu, tu + 60, H]); band = np.clip((y - 640) / 50, 0, 1) * np.clip((900 - y) / 60, 0, 1) * np.clip((262 - far) / 40, 0, 1)   # nose length, slant of eyes and brows
    u = take(u, x, rows + band * slant * (np.clip(far, 0, 220) - 120) / 100); u = u * (tone(l) / tone(u))
    low = np.where(far < 62, tip + 9, np.maximum(tip + 9 - (far - 62) * 1.6, 872)); m = 1 - np.clip((y - low) / 12 + .5, 0, 1); side = np.clip((236 - far) / 14, 0, 1); m = np.where(y > 640, m * side, 0)[..., None]
    o = l * (1 - m) + u * m; im = Image.fromarray(o.clip(0, 255).astype("uint8")); im.save(f"{R}/face_m_{n}-9.png"); im.save(f"{R}/guides/mature_{n}.png"); print(n, un, ln, "tip", tu, tl, "mouth", ml, flush=True)
if __name__ == "__main__": [mix(n) for n in (sys.argv[1:] or MIX)]
