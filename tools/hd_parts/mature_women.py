"""The mature look for women.  mature_women.py guides | paint [names].  Take 8: eyes and brows of the sheet, made slimmer, on her own head."""
import sys, numpy as np
from PIL import Image
import comfy, mature
from mature_mix import take, tone, load
R = comfy.RAW; G = R + "/guides"
#        her painting    eyes of   slant, age and look
WOMEN = {"calm": ("calm-0", "calm", 5, "27 years old, cool elegant beauty, calm cold look"), "calm_mature": ("calm_mature-1", "gentle", 5, "38 years old, cool dignified beauty"), "calm_middle": ("calm_middle-0", "rough_middle", 3, "50 years old, dignified matron, light wrinkles"), "calm_old": ("calm_old-1", "calm_middle", 0, "68 years old, stern elder, wrinkles, grey eyebrows"),
  "gentle": ("gentle-0", "gentle", -4, "26 years old, soft warm beauty, faint smile"), "gentle_mature": ("gentle_mature-1", "gentle", -3, "38 years old, graceful mature beauty, soft warm look, smooth forehead"), "gentle_middle": ("gentle_middle-1", "gentle_middle", -4, "50 years old, kind matron, light wrinkles"), "gentle_old": ("gentle_old-1", "rough_middle", -6, "70 years old, kind elder, wrinkles, grey eyebrows"),
  "proud": ("proud-1", "calm", 9, "30 years old, haughty noble beauty, high cheekbones, eyebrows slanting up"), "proud_mature": ("proud_mature-1", "gentle_mature", 8, "39 years old, haughty noble beauty, high cheekbones"), "proud_middle": ("proud_middle-0", "calm_middle", 7, "52 years old, imperious matron, light wrinkles"), "proud_old": ("proud_old-1", "gentle_middle", 5, "70 years old, imperious elder, wrinkles, grey eyebrows"),
  "plain": ("plain-1", "gentle", 0, "27 years old, honest natural face, no makeup"), "plain_mature": ("plain_mature-0", "calm", 0, "38 years old, honest natural face, no makeup"), "plain_middle": ("plain_middle-1", "gentle_middle", -2, "50 years old, honest hardworking face, light wrinkles"), "plain_old": ("plain_old-0", "calm_middle", -4, "70 years old, honest hardworking elder, wrinkles, grey eyebrows"),
  "noble": ("noble-0", "calm", 2, "32 years old, noble refined beauty, serene look"), "sly": ("sly-0", "gentle", 10, "31 years old, seductive fox-like beauty, knowing smile"), "rough": ("rough-1", "rough", 5, "33 years old, fierce warrior woman, strong eyebrows"), "sharp": ("sharp-2", "gentle_mature", 9, "31 years old, keen swordswoman, sharp look")}
BROW = {"calm": 8, "gentle": 13, "rough": 13, "calm_middle": 15, "gentle_middle": 13, "gentle_mature": 19, "rough_middle": 7}
def guide(n):
    src, eyes, slant, _ = WOMEN[n]; o = np.asarray(Image.open(f"{R}/face_f_{src}.png").convert("RGB")).astype(np.float32); s = load(eyes); H, W = o.shape[:2]; y, x = np.mgrid[0:H, 0:W].astype(np.float32); AX = 640; far = np.abs(x - AX)
    u = take(s, 648 + (x - AX) * 1.05, y - 8 + slant * (np.clip(far, 0, 220) - 120) / 100); brow = np.clip((y - 640) / 10, 0, 1) * np.clip((770 - y) / 8, 0, 1)   # slimmer brows: darkness is kept only where the row above is dark too
    thin = np.maximum(u, np.roll(u, BROW[eyes], 0)); u = u * (1 - brow[..., None]) + thin * brow[..., None]; 
    if n.endswith("_old"):
        lum = u.mean(2); q = np.clip((128 - lum) / 40, 0, 1) * np.clip((760 - y) / 8, 0, 1) * (y > 640) * (far < 245); u = u * (1 - q[..., None]) + (np.array((160, 158, 164), np.float32) + (lum[..., None] - 45) * .9) * q[..., None]
    spot = lambda a, p, q: np.median(a[p:q, AX - 170:AX - 60].reshape(-1, 3), 0); hi, lo = spot(o, 646, 676) / spot(u, 646, 676), spot(o, 866, 892) / spot(u, 866, 892); v = np.clip((y - 660) / 220, 0, 1)[..., None]; u = u * (hi * (1 - v) + lo * v)
    m = np.clip((far - 34) / 16, 0, 1) * np.clip((222 - far) / 14, 0, 1) * np.clip((y - 640) / 16, 0, 1) * np.clip((872 - y) / 20, 0, 1); Image.fromarray((o * (1 - m[..., None]) + u * m[..., None]).clip(0, 255).astype("uint8")).save(f"{G}/mature_f_{n}.png"); print(n, flush=True)
def jobs(names):
    p = mature.constants(); neg = p.NEG.replace("bald, ", "") + "(hair, hairline, topknot:1.3), (big eyes, round eyes, round face, baby face, childish, young girl, teenager, chibi, moe:1.4), 1boy, masculine, earrings, jewelry, open mouth, teeth, sparkling eyes, yellow eyes, glowing eyes, red nose, collar, choker, heavy blush, orange lips, yellow lips, brown lips, green skin, grey skin, frown"
    return [dict(name=f"face_f_{n}-{k}", init=i, d1=d, d2=.24, seed=480000 + q * 10 + k, front=True, prompt="1woman, solo, mature adult woman, " + WOMEN[n][3] + ", (narrow almond eyes, long eyelashes, small warm brown irises, thin elegant eyebrows, long straight slender nose, defined cheekbones, oval jaw, natural full rose pink lips:1.25), manhua, donghua character portrait, realistic proportions, clean fine lineart, (bald, smooth shaved head:1.4), " + p.VIEW + "crisp shading on the skin, plain off-white robe, " + p.BACK, neg=neg)
        for q, n in enumerate(WOMEN) for k, d, i in ((8, .28, f"{G}/mature_f_{n}.png"),) if not names or n in names]
if __name__ == "__main__":
    if sys.argv[1] == "guides": [guide(n) for n in sys.argv[2:] or WOMEN]
    else: comfy.run(jobs(sys.argv[2:]))
