#!/usr/bin/env python3
"""X2: cuts the painted buildings out along the outline of our own drawing, takes the sky out of the edges and puts our real
signs back.  python3 tools/scene_kit/cut_buildings.py [plan ...]  -> project/art/buildings/plans/<plan>.webp, plans.json"""
import json, os, sys
import numpy as np, cv2
from PIL import Image
from scipy import ndimage as nd
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import repaint as R
OUT = os.path.join(R.ROOT, "project/art/buildings/plans")
PICK = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "buildings.json")))
BOX = json.load(open(R.RAW + "/guides/rp_boxes.json"))
FLOOR = 1420; MID = 900   # the ground point in render_plans.gd

def one(n):
    src = PICK.get(n, "batch16d_buildings/RB-%s_0" % n); b = BOX[n]; k = b["k"]; x0, y0 = b["at"]; c = b["crop"]
    p = np.asarray(Image.open("%s/%s.jpg" % (R.RAW, src)).convert("RGB")).copy()
    def place(im):   # a picture in the frame of render_plans -> the frame of the painting
        q = im.crop(c); q = q.resize((round(q.width * k), round(q.height * k)), Image.LANCZOS); o = Image.new("RGBA", (R.W, R.H)); o.paste(q, (x0, y0)); return np.asarray(o).astype(np.float32)
    plan, full = place(R.load("nosign", n)), place(R.load("", n)); m = plan[..., 3] > 128
    sure = nd.binary_erosion(m, iterations=7); far = ~nd.binary_dilation(m, iterations=15)
    g = np.where(m, cv2.GC_PR_FGD, cv2.GC_PR_BGD).astype(np.uint8); g[sure] = cv2.GC_FGD; g[far] = cv2.GC_BGD
    cv2.grabCut(p[..., ::-1].copy(), g, None, np.zeros((1, 65)), np.zeros((1, 65)), 5, cv2.GC_INIT_WITH_MASK)
    f = (g == cv2.GC_FGD) | (g == cv2.GC_PR_FGD); f = nd.binary_opening(nd.binary_closing(f, iterations=1), iterations=1)
    lab, cnt = nd.label(f); 
    if cnt > 1:
        s = nd.sum(f, lab, range(1, cnt + 1)); f = np.isin(lab, 1 + np.nonzero(s > max(s) * .004)[0])
    al = nd.gaussian_filter(nd.binary_erosion(f).astype(np.float32), .8); solid = al > .97
    ix = nd.distance_transform_edt(~solid, return_distances=False, return_indices=True); a = p.astype(np.float32); near = a[ix[0], ix[1]]
    a = a * (al[..., None] > .97) + near * (al[..., None] <= .97)
    # our signs: what the full drawing has and the one without signs has not
    d = np.abs(full - plan); s = (d[..., :3].max(axis=2) > 26) | (d[..., 3] > 60)
    if s.sum() > 60:
        s = nd.binary_closing(s, iterations=4); s = nd.binary_fill_holes(s)
        if n.endswith('gate') or n in ('h_yurt',):   # the board of a gate belongs to the drawing: take it whole
            ys, xs = np.nonzero(s); s[ys.min() - 7:ys.max() + 8, xs.min() - 16:xs.max() + 17] = True
        w = nd.gaussian_filter(s.astype(np.float32), 1.0)[..., None]; t = full[..., :3] * np.array([1.04, .95, .82])
        a = a * (1 - w) + t * w; al = np.maximum(al, w[..., 0] * full[..., 3] / 255)
    im = Image.fromarray(np.dstack([np.clip(a, 0, 255), al * 255]).astype(np.uint8), "RGBA"); q = im.getbbox(); im = im.crop(q); im.save("%s/%s.webp" % (OUT, n), quality=93, method=5)
    return n, {"k": round(1 / k, 4), "at": [round((MID - c[0]) * k + x0 - q[0], 1), round((FLOOR - c[1]) * k + y0 - q[1], 1)], "size": list(im.size)}

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); names = sys.argv[1:] or sorted(BOX); j = {}
    if os.path.exists(OUT + "/plans.json"): j = json.load(open(OUT + "/plans.json"))
    with Pool(6) as pool: j.update(dict(pool.map(one, names)))
    json.dump(j, open(OUT + "/plans.json", "w"), indent=0, sort_keys=True); print(len(names), "cut")
