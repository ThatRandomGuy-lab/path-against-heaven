#!/usr/bin/env python3
"""M1b.1b: painted skill and basic-art icons (Anima, dark background) → project/art/icons/{skills,forms}/<id>.png.
The pilot's thunder / frost_ring / qi_barrier come from batch4p; the rest from batch4b."""
import os, glob
from PIL import Image, ImageDraw, ImageFilter
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "project", "art", "icons")
src = {}
for k in ["thunder", "frost_ring", "qi_barrier"]:
    src[("skills", k)] = os.path.join(ROOT, "art/raw/batch4p_icon_pilot/PIL-anima-%s_0.jpg" % k)
for f in glob.glob(os.path.join(ROOT, "art/raw/batch4b_icons/SK-*_0.jpg")):
    src[("skills", os.path.basename(f)[3:-6])] = f
for f in glob.glob(os.path.join(ROOT, "art/raw/batch4b_icons/FM-*_0.jpg")):
    src[("forms", os.path.basename(f)[3:-6])] = f
vig = Image.new("L", (128, 128), 0)
ImageDraw.Draw(vig).ellipse((-30, -30, 158, 158), fill=255)
vig = vig.filter(ImageFilter.GaussianBlur(14))
for (kind, k), f in sorted(src.items()):
    im = Image.open(f).convert("RGB")
    w, h = im.size
    s = min(w, h)
    im = im.crop(((w - s) // 2, (h - s) // 2, (w + s) // 2, (h + s) // 2)).resize((128, 128), Image.LANCZOS)
    dark = Image.new("RGB", (128, 128), (8, 8, 10))
    im = Image.composite(im, dark, vig)
    os.makedirs(os.path.join(OUT, kind), exist_ok=True)
    im.save(os.path.join(OUT, kind, k + ".png"))
print("icons:", len(src))
