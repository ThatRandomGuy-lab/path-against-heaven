"""Takes stray gold off the edges of two robes: from the top of each outer column down to the first dark or white cloth."""
import numpy as np
from PIL import Image
import comfy
for n, side in (("goldbrocade", .2), ("snowflame", .04)):
    p = f"{comfy.RAW}/cut/robe_{n}_male.png"; a = np.asarray(Image.open(p).convert("RGBA")).copy(); H, W = a.shape[:2]; f = a[..., :3].astype(int); gold = (f[..., 0] - f[..., 2] > 45) | ((n == "goldbrocade") & (f.max(2) > 95)); gone = 0
    for x in list(range(int(W * side))) + list(range(int(W * (1 - side)), W)):
        ys = np.flatnonzero(a[:, x, 3] > 20)
        if not len(ys): continue
        cloth = np.flatnonzero((a[:, x, 3] > 20) & ~gold[:, x]); run = [y for y in cloth if (~gold[y:y + 12, x]).all() and (a[y:y + 12, x, 3] > 20).all()]; y1 = run[0] if run else H; gone += (a[:y1, x, 3] > 20).sum(); a[:y1, x, 3] = 0
    Image.fromarray(a).save(p); print(n, "cleared", gone)
