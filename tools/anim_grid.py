#!/usr/bin/env python3
"""Grid GIF: several clips side by side, all playing (shorter ones hold their last frame).
  python3 tools/anim_grid.py out.gif cols clip [clip ...]"""
import glob, os, sys
from PIL import Image, ImageDraw
SRC = "/root/.local/share/godot/app_userdata/Path Against Heaven/anim"
out, cols, clips = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
tw, th = 312, 240
seqs = {}
for c in clips:
    fs = sorted(glob.glob(os.path.join(SRC, c + "_[0-9][0-9][0-9].png")))
    seqs[c] = [Image.open(f).convert("RGB").crop((20, 120, 980, 860)).resize((tw, th)) for f in fs]
n = max(len(v) for v in seqs.values())
rows = (len(clips) + cols - 1) // cols
frames = []
for i in range(n):
    F = Image.new("RGB", (cols * tw, rows * th), (222, 214, 192))
    d = ImageDraw.Draw(F)
    for k, c in enumerate(clips):
        seq = seqs[c]
        im = seq[min(i, len(seq) - 1)]
        x, y = (k % cols) * tw, (k // cols) * th
        F.paste(im, (x, y))
        d.text((x + 6, y + 4), c.replace("_", " "), fill=(40, 30, 20))
    frames.append(F.quantize(colors=160, method=Image.Quantize.MEDIANCUT))
frames[0].save(out, save_all=True, append_images=frames[1:], duration=33, loop=0, optimize=True)
print(out, n, "frames", os.path.getsize(out) // 1024, "KB")
