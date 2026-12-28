"""Drawn guides for the wide floors (true perspective, open sky, no walls): floors.py"""
import os, numpy as np
from PIL import Image
import comfy
W, H, HZ = 1344, 768, 250; G = os.path.join(comfy.RAW, "guides")
FLOORS = {"ground_courtyard": ((206, 200, 188), (140, 132, 122), (214, 226, 234), (170, 160, 146)), "ground_jade_terrace": ((226, 234, 230), (208, 170, 92), (228, 234, 240), (214, 178, 98))}
if __name__ == "__main__":
    y, x = np.mgrid[0:H, 0:W].astype(float); d = np.maximum(y - HZ, 1); Z = 260 / d; X = (x - W / 2) / d
    for n, (stone, line, sky, ring) in FLOORS.items():
        f = np.ones((H, W, 3)) * np.array(stone, float); f *= (.965 + .014 * ((np.floor(X * 1.4 + .5) * 7 + np.floor(Z * 1.9 + .5) * 13) % 5))[..., None]
        a = np.clip(1.4 - np.abs((X * 1.4) % 1 - .5) / 1.4 / (2.4 / d), 0, 1); b = np.clip(1.4 - np.abs((Z * 1.9) % 1 - .5) / 1.9 / (416 / d ** 2), 0, 1); m = (np.maximum(a, b) * np.clip((d - 30) / 90, 0, 1))[..., None]; f = f * (1 - m) + np.array(line) * m
        r = np.hypot(X, (Z - .95) * 1.6)
        for R, w in ((.6, .014), (.5, .008), (.2, .009)): k = np.clip(1.5 - np.abs(r - R) / w, 0, 1)[..., None]; f = f * (1 - k) + np.array(ring) * k
        haze = np.exp(-d / 46)[..., None]; f = f * (1 - haze) + np.array(sky, float) * haze; Image.fromarray(np.where((y > HZ)[..., None], f, sky).clip(0, 255).astype("uint8")).save(f"{G}/{n}.png")
