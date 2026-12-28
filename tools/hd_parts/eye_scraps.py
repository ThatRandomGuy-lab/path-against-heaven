"""1. An iris ends at the lower lid (faces.py let it hang below, into the brown line under the eye).  2. Ends of lashes that faces.py left on the skin beside an eye become skin (they would stay there when the eye moves).  Run after faces.py, before install.py people."""
import glob, json, os
import numpy as np
from PIL import Image, ImageFilter
import comfy
C = comfy.RAW + "/cut"; D = json.load(open(C + "/faces.json"))
for n, info in D.items():
    f = f"{C}/f/{n}_skin.png"; a = np.asarray(Image.open(f).convert("RGBA")).astype(np.float32); r = info["rects"]["skin"]; h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; y = y + r[1] * 2; far = np.abs(x + r[0] * 2 - (648 if n[0] == "m" else 640))
    zone = (y > 771) & (y < 842) & (far > 52) & (far < 236); bad = zone & ((a[..., :3].max(2) < 165) | (a[..., 1] < 128) | (a[..., 0] > a[..., 1] + 78.))
    if bad.sum() < 12: continue
    near = np.asarray(Image.fromarray((bad * 255).astype("uint8")).filter(ImageFilter.MaxFilter(13)).filter(ImageFilter.GaussianBlur(2))).astype(np.float32)[..., None] / 255
    tone = np.median(a[zone & ~bad][:, :3], 0); a[..., :3] = a[..., :3] * (1 - near) + tone * near; Image.fromarray(a.clip(0, 255).astype("uint8")).save(f); print(n, int(bad.sum()))

def lids():
    """the lower lid runs from one side of the iris to the other; what hangs below is taken off"""
    for n, info in D.items():
        cut = 0
        for e in info["eyes"]:
            b = e["bot"]; top = np.interp(np.arange(5, 11), [4, 11], [b[4], b[11]]) + 1.2 * np.sin(np.pi * (np.arange(5, 11) - 4) / 7)
            for k, v in zip(range(5, 11), top):
                if b[k] > v: cut = max(cut, b[k] - v); b[k] = round(float(v), 1)
        if cut < 1: continue
        for part in ("iris", "white"):
            f = f"{C}/f/{n}_{part}.png"; a = np.asarray(Image.open(f).convert("RGBA")).astype(np.float32); r = info["rects"][part]; h, w = a.shape[:2]; y = np.arange(h)[:, None] / 2 + r[1]; x = np.arange(w) / 2 + r[0]
            low = np.full(w, 999.)
            for e in info["eyes"]: m = (x > e["x"][0] - 4) & (x < e["x"][1] + 4); low[m] = np.interp(x[m], np.linspace(*e["x"], len(e["bot"])), e["bot"])
            a[..., 3] *= np.clip((low[None] + .5 - y) * 1.5, 0, 1); Image.fromarray(a.clip(0, 255).astype("uint8")).save(f)
        json.dump(info, open(f"{C}/f/{n}.json", "w")); print(n, "lids", round(cut, 1))
    json.dump(D, open(C + "/faces.json", "w"))
lids()
