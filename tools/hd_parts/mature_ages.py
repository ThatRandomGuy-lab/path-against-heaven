"""The later ages of the four women who had only one: her own eyes, nose and mouth on the head of an older one.  mature_ages.py  -> face_f_<name>_<age>-9.png, ready for faces.py"""
import os, shutil, sys
import numpy as np
from PIL import Image
import comfy, mature_women as mw
R, G = mw.R, mw.G; AX = 640
FROM = {"noble": "calm", "sly": "gentle", "rough": "plain", "sharp": "proud"}
AGE = ("mature", "middle", "old")
def guide(n, age):
    a = np.asarray(Image.open(f"{R}/face_f_{FROM[n]}_{age}-9.png").convert("RGB")).astype(np.float32); o = np.asarray(Image.open(f"{R}/face_f_{n}-9.png").convert("RGB")).astype(np.float32); H, W = a.shape[:2]; y, x = np.mgrid[0:H, 0:W].astype(np.float32); far = np.abs(x - AX)
    if age == "old": lum = o.mean(2); q = np.clip((128 - lum) / 40, 0, 1) * np.clip((752 + np.clip((150 - far) / 60, 0, 1) * 34 - y) / 8, 0, 1) * (y > 640) * (far < 245); o = o * (1 - q[..., None]) + (np.array((160, 158, 164), np.float32) + (lum[..., None] - 45) * .9) * q[..., None]
    spot = lambda p, u, v: np.median(p[u:v, AX - 170:AX - 60].reshape(-1, 3), 0); hi, lo = spot(a, 646, 676) / spot(o, 646, 676), spot(a, 900, 950) / spot(o, 900, 950); v = np.clip((y - 660) / 260, 0, 1)[..., None]; o = o * (hi * (1 - v) + lo * v)
    r = lambda v, lo, hi, s: np.clip((v - lo) / s, 0, 1) * np.clip((hi - v) / s, 0, 1)
    m = np.maximum(r(y, 676, 852, 16) * np.clip((222 - far) / 16, 0, 1), r(y, 836, 1112, 22) * np.clip((92 + np.clip((y - 960) / 80, 0, 1) * 14 - far) / 20, 0, 1))[..., None]
    Image.fromarray((a * (1 - m) + o * m).clip(0, 255).astype("uint8")).save(f"{R}/face_f_{n}_{age}-9.png"); shutil.copyfile(f"{G}/face_f_{FROM[n]}_{age}.png", f"{G}/face_f_{n}_{age}.png")
if __name__ == "__main__":
    [guide(n, a) for n in FROM for a in AGE]
