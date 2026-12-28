"""A whole man of the owner's sheet, upright in the frame of the kit and with sharpened lines: ref_cells.whole(sheet, cell).  Kept in cut/whole_<s>_<i>.npy"""
import os, sys
import numpy as np
from PIL import Image
import true_heads as th
from mature_join import crisp, g as gauss
def middle(s, i):
    a = np.asarray(th.cell(s, i)).astype(np.float32); ax = th.AX
    for _ in range(3):
        v = []
        for q in range(1060, 1130, 5):
            d = a[q].max(1) < 100; l = [k for k in range(110, 300) if d[ax - k]]; r = [k for k in range(110, 300) if d[ax + k]]
            if l and r: v.append((r[0] - l[0]) / 2)
        ax = int(round(ax + np.median(v)))
    return ax
def whole(s, i):
    f = f"{th.R}/cut/whole_{s}_{i}.npy"
    if os.path.exists(f): return np.load(f).astype(np.float32)
    ax = middle(s, i); a = np.asarray(th.cell(s, i).transform((th.W, th.H), Image.AFFINE, (th.SLIM, 0, ax - th.AX * th.SLIM, 0, 1, 0), Image.BICUBIC)).astype(np.float32)
    a = gauss(crisp(a, 12), .8).clip(0, 255); np.save(f, a.astype(np.float16)); return a
if __name__ == "__main__":
    for q in sys.argv[1:]: s, i = map(int, q.split("_")); whole(s, i)
