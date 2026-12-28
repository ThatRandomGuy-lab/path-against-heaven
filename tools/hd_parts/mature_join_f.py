"""Women: the sharpened drawn eyes and brows of the guide on the painted head, lips in a natural rose.  mature_join_f.py <name> ...  -> face_f_<name>-9.png"""
import sys
import numpy as np
from PIL import Image
import mature_join as mj, mature_women as mw
R = mj.R; AX = 640
def join(n):
    p = np.asarray(Image.open(f"{R}/face_f_{n}-8.png").convert("RGB")).astype(np.float32); s = np.asarray(Image.open(f"{mw.G}/mature_f_{n}.png").convert("RGB")).astype(np.float32); H, W = p.shape[:2]; y, x = np.mgrid[0:H, 0:W].astype(np.float32); far = np.abs(x - AX)
    c = s.copy(); c[640:880, 400:880] = mj.g(mj.crisp(s[640:880, 400:880], 12), .9); spot = lambda a, u, v: np.median(a[u:v, AX - 170:AX - 60].reshape(-1, 3), 0); hi, lo = spot(p, 646, 676) / spot(c, 646, 676), spot(p, 866, 892) / spot(c, 866, 892); v = np.clip((y - 660) / 220, 0, 1)[..., None]; c = c * (hi * (1 - v) + lo * v)
    m = np.clip((far - 40) / 14, 0, 1) * np.clip((214 - far) / 14, 0, 1) * np.clip((y - 676) / 12, 0, 1) * np.clip((850 - y) / 16, 0, 1); o = p * (1 - m[..., None]) + c * m[..., None]
    skin = np.median(o[900:950, AX - 150:AX - 90].reshape(-1, 3), 0); zone = (far < 96) & (y > 1010) & (y < 1100); rel = o / skin; lip = np.clip((rel[..., 0] - rel[..., 1] - .05) / .06, 0, 1) * zone + np.clip((rel[..., 1] - rel[..., 2] - .06) / .06, 0, 1) * zone; lip = np.clip(mj.g(np.clip(lip, 0, 1)[960:1140, 520:760], 1.2), 0, 1)
    lum = o[960:1140, 520:760].mean(2, keepdims=True) / skin.mean(); rose = skin * np.array({"calm": (1.03, .59, .71), "plain": (1.03, .66, .62), "plain_old": (1.0, .68, .66)}.get(n, (.93, .70, .70))) * np.clip(lum / .86, .25, 1.22); o[960:1140, 520:760] = o[960:1140, 520:760] * (1 - lip[..., None] * .85) + rose * lip[..., None] * .85
    im = Image.fromarray(o.clip(0, 255).astype("uint8")); im.save(f"{R}/face_f_{n}-9.png"); print(n, "joined", flush=True)
if __name__ == "__main__": [join(n) for n in sys.argv[1:]]
