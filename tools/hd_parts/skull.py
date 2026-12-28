"""The painted heads have a taller skull than the hairstyles of the kit were drawn for: skin showed above the hair.  Everything above the ears is trimmed to the
outline of the kit's own head (aged_skin, one for each gender); lower down the painting keeps its own shape.  trim(<face>, <rect>, <gender>) is used by install.py"""
import json, os
import numpy as np
from PIL import Image
import comfy
P = os.path.join(comfy.ROOT, "project"); FROM, TO = 215, 330   # full trim above, none below (rows of the 912 frame)
_old = {}
def outline(g):
    if g not in _old:
        r = json.load(open(P + "/data/faces.json", encoding="utf8"))[g]["aged"]["rects"]["skin"]; w = Image.new("L", (624, 912)); w.paste(Image.open(f"{P}/art/people/{g}/f/aged_skin.png").convert("RGBA").getchannel("A"), (r[0], r[1]))
        a = np.asarray(w.resize((1248, 1824), Image.BICUBIC)) > 128; _old[g] = [(np.flatnonzero(q)[[0, -1]] if q.any() else None) for q in a]
    return _old[g]
def trim(src, rect, g, dst):
    im = np.asarray(Image.open(src).convert("RGBA")).copy(); o = outline(g); x = np.arange(im.shape[1]) + rect[0] * 2.
    for i in range(im.shape[0]):
        y = i + rect[1] * 2
        if y >= TO * 2: break
        if o[y] is None: im[i, :, 3] = 0; continue
        m = max(0, (y / 2 - FROM) / (TO - FROM)) ** 2 * 60 - 3; im[i, :, 3] = im[i, :, 3] * np.clip(np.minimum(x - o[y][0] + m, o[y][1] + m - x) / 2, 0, 1)
    Image.fromarray(im).save(dst)
if __name__ == "__main__":
    import sys
    d = json.load(open(P + "/data/faces.json", encoding="utf8"))
    for k in sys.argv[2:]: g, n = k.split("/"); trim(f"{comfy.RAW}/cut/f/{g[0]}_{n}_skin.png", d[g][n]["rects"]["skin"], g, f"{sys.argv[1]}/{g}_{n}.png")
