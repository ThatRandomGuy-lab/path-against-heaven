#!/usr/bin/env python3
"""X2: trees and ships for the towns.  python3 tools/scene_kit/cut_nature.py  -> project/art/scene/obj_{fir,plum_white,bamboo,willow_green,...}.png"""
import os, numpy as np
from PIL import Image
from scipy import ndimage as nd
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); RAW = ROOT + "/art/raw/batch16h_nature/NT-"; OUT = ROOT + "/project/art/scene/"
def cut(src, name, box, h, floor=1.0, grade=(1, 1, 1), sat=0):
    p = np.asarray(Image.open(RAW + src + ".jpg").convert("RGB")).astype(np.float32); H, W = p.shape[:2]; x0, y0, x1, y1 = [int(v * s) for v, s in zip(box, (W, H, W, H))]; p = p[y0:y1, x0:x1]
    bg = np.array([246, 245, 246.]); d = np.abs(p - bg).max(axis=2); s = p.max(axis=2) - p.min(axis=2); al = np.clip((d - 22) / 46, 0, 1)
    yy = np.arange(p.shape[0])[:, None] / p.shape[0]
    low = (yy > floor); dark = np.clip((105 - p.mean(axis=2)) / 40, 0, 1); al = np.where(low, al * dark, al)   # below the foot only the dark trunk stays, not its shadow
    lab, n = nd.label(al > .3); 
    if n > 1: z = nd.sum(al > .3, lab, range(1, n + 1)); keep = np.isin(lab, 1 + np.nonzero(z > max(60, z.max() * .002))[0]); al = al * nd.binary_dilation(keep, iterations=2)
    a = np.clip(al, .05, 1)[..., None]; c = np.clip((p - (1 - a) * bg) / a, 0, 255) * np.array(grade)
    im = Image.fromarray(np.dstack([np.clip(c, 0, 255), al * 255]).astype(np.uint8), "RGBA"); im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()); k = h / im.height; im = im.resize((round(im.width * k), h), Image.LANCZOS); im.save(OUT + name + ".png", optimize=True); print(name, im.size)
cut("fir_0", "obj_fir", (.15, .08, .85, .86), 820, .955)
cut("plum_1", "obj_plum_white", (.0, .0, 1, .96), 820, .93, (1.0, 1.02, 1.02))
cut("bamboo_0", "obj_bamboo", (.0, .0, 1, .93), 860, .94)
cut("willow_0", "obj_willow_green", (.0, .0, 1, 1), 1100, .985, (.86, .95, .8))
