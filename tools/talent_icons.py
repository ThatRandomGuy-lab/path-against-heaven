#!/usr/bin/env python3
"""M1b.2a: cut the Anima talent icons (TL-<id> → art/icons/talents/<id>.png) and awakened-skill icons
(TS-<skill> → art/icons/skills/<skill>.png) from batch5b, same vignette treatment as skill_icons.py."""
import os, glob
from PIL import Image, ImageDraw, ImageFilter
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "project", "art", "icons")
vig = Image.new("L", (128, 128), 0)
ImageDraw.Draw(vig).ellipse((-30, -30, 158, 158), fill=255)
vig = vig.filter(ImageFilter.GaussianBlur(14))
n = 0
# first pass, then rerolls (TL2- / TS2-) override
files = sorted(glob.glob(os.path.join(ROOT, "art/raw/batch5b_*/T[LS]-*_0.jpg"))) + sorted(glob.glob(os.path.join(ROOT, "art/raw/batch5f_*/T[LS]2-*_0.jpg"))) + sorted(glob.glob(os.path.join(ROOT, "art/raw/batch6e_*/T[LS]2-*_0.jpg")))
for f in files:
    base = os.path.basename(f)[:-6]
    kind = "talents" if base.startswith("TL") else "skills"
    key = base.split("-", 1)[1]
    im = Image.open(f).convert("RGB")
    w, h = im.size
    s = min(w, h)
    im = im.crop(((w - s) // 2, (h - s) // 2, (w + s) // 2, (h + s) // 2)).resize((128, 128), Image.LANCZOS)
    im = Image.composite(im, Image.new("RGB", (128, 128), (8, 8, 10)), vig)
    os.makedirs(os.path.join(OUT, kind), exist_ok=True)
    im.save(os.path.join(OUT, kind, key + ".png"))
    n += 1
print("talent/skill icons:", n)
