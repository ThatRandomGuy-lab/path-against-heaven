#!/usr/bin/env python3
"""Review sheet: N evenly spaced frames per clip, one row per clip.
  python3 tools/anim_sheet.py out.jpg clip [clip ...] [--n 10] [--skip 9]"""
import glob, os, sys
from PIL import Image, ImageDraw
SRC = "/root/.local/share/godot/app_userdata/Path Against Heaven/anim"
args = sys.argv[1:]
n = int(args[args.index("--n") + 1]) if "--n" in args else 10
skip = int(args[args.index("--skip") + 1]) if "--skip" in args else 0
args = [a for i, a in enumerate(args) if not a.startswith("--") and not (i > 0 and args[i - 1] in ("--n", "--skip"))]
out, clips = args[0], args[1:]
tw, th = 140, 126
S = Image.new("RGB", (n * tw + 90, len(clips) * th), (255, 255, 255))
d = ImageDraw.Draw(S)
for r, c in enumerate(clips):
    fs = sorted(glob.glob(os.path.join(SRC, c + "_[0-9][0-9][0-9].png")))[skip:]
    if not fs:
        continue
    pick = [fs[round(i * (len(fs) - 1) / (n - 1))] for i in range(n)]
    d.text((4, r * th + 50), c, fill=(0, 0, 0))
    for i, f in enumerate(pick):
        im = Image.open(f).convert("RGB").crop((20, 20, 720, 650)).resize((tw, th))
        S.paste(im, (90 + i * tw, r * th))
S.save(out, quality=88)
print(out)
