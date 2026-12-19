#!/usr/bin/env python3
"""Contact sheet of a raw effect batch for review: python3 tools/fx/review.py <batch> [cols]
Writes art/prop_previews/review_<batch>.jpg (label = job id without the FXC-combo_ prefix)."""
import glob, os, sys
from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
batch = sys.argv[1]
cols = int(sys.argv[2]) if len(sys.argv) > 2 else 4
fs = sorted(glob.glob(os.path.join(ROOT, "art", "raw", batch, "*.jpg")))
tw, th = 384, 256
rows = (len(fs) + cols - 1) // cols
S = Image.new("RGB", (cols * (tw + 6), rows * (th + 22)), (255, 255, 255))
d = ImageDraw.Draw(S)
for i, f in enumerate(fs):
    im = Image.open(f).convert("RGB").resize((tw, th))
    x, y = (i % cols) * (tw + 6), (i // cols) * (th + 22)
    S.paste(im, (x, y + 18))
    d.text((x + 2, y + 3), os.path.basename(f).replace("FXC-combo_", "").replace("_0.jpg", ""), fill=(0, 0, 0))
out = os.path.join(ROOT, "art", "prop_previews", f"review_{batch}.jpg")
S.save(out, quality=88)
print(out, len(fs))
