#!/usr/bin/env python3
"""Extract small separate decals (pebbles, moss clumps) from an AI 'sheet' painted on a pale ground.

  python3 tools/decal_extract.py <out_set> <prefix> <image> [<image> ...]

Foreground = pixels far (colour distance) from the sampled ground colour. Connected components that
do not touch the image border and have a reasonable size become separate PNG decals with soft alpha.
Writes project/art/props/<set>/<prefix>_<n>.png and merges entries into props.json (decal, non-solid).
"""
import json, os, sys
import numpy as np
from PIL import Image, ImageFilter
from collections import deque

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


def components(mask):
    h, w = mask.shape
    lab = np.zeros((h, w), np.int32)
    n = 0
    out = []
    for y in range(h):
        for x in range(w):
            if mask[y, x] and not lab[y, x]:
                n += 1
                q = deque([(y, x)])
                lab[y, x] = n
                pts = []
                while q:
                    cy, cx = q.popleft()
                    pts.append((cy, cx))
                    for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                        if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not lab[ny, nx]:
                            lab[ny, nx] = n
                            q.append((ny, nx))
                out.append((n, pts))
    return lab, out


def main():
    out_set, prefix, imgs = sys.argv[1], sys.argv[2], sys.argv[3:]
    out = os.path.join(ROOT, "project", "art", "props", out_set)
    meta_path = os.path.join(out, "props.json")
    meta = json.load(open(meta_path)) if os.path.exists(meta_path) else {}
    k = 0
    for path in imgs:
        im = Image.open(os.path.join(ROOT, path)).convert("RGB")
        small = im.resize((im.width // 2, im.height // 2))
        a = np.asarray(small).astype(np.float32)
        # ground colour = median of the brightest half of pixels
        lum = a.mean(axis=2)
        ground = np.median(a[lum > np.percentile(lum, 50)], axis=0)
        dist = np.sqrt(((a - ground) ** 2).sum(axis=2))
        mask = dist > 38
        mask_img = Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))
        mask = np.asarray(mask_img) > 0
        lab, comps = components(mask)
        h, w = mask.shape
        for n, pts in comps:
            ys = [p[0] for p in pts]; xs = [p[1] for p in pts]
            y0, y1, x0, x1 = min(ys), max(ys), min(xs), max(xs)
            area = len(pts)
            if y0 <= 1 or x0 <= 1 or y1 >= h - 2 or x1 >= w - 2:
                continue
            if area < 250 or area > 40000:
                continue
            # soft alpha from the colour distance, restricted to this component (+2 px)
            comp = (lab == n).astype(np.uint8) * 255
            comp_img = Image.fromarray(comp).filter(ImageFilter.MaxFilter(5))
            alpha = np.clip((dist - 20) / 30, 0, 1) * (np.asarray(comp_img) / 255.0)
            pad = 6
            box = (max(0, x0 - pad), max(0, y0 - pad), min(w, x1 + pad), min(h, y1 + pad))
            rgba = np.dstack([a, alpha * 255]).astype(np.uint8)
            crop = Image.fromarray(rgba, "RGBA").crop(box)
            name = "%s_%d" % (prefix, k)
            crop.save(os.path.join(out, name + ".png"))
            meta[name] = {"size": [crop.width, crop.height], "anchor": [crop.width / 2, crop.height],
                          "radius": 0, "solid": False, "decal": True}
            k += 1
    json.dump(meta, open(meta_path, "w"), indent=1)
    print("extracted", k, "decals")


if __name__ == "__main__":
    main()
