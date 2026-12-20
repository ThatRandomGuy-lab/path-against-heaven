#!/usr/bin/env python3
"""Assemble frames from tests/render_anim.gd into looping GIFs (+ a contact strip).
  python3 tools/anim_gif.py [clip ...]   ->  art/anim_previews/<clip>.gif"""
import glob, os, re, sys
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC = "/root/.local/share/godot/app_userdata/Path Against Heaven/anim"
OUT = os.path.join(ROOT, "art", "anim_previews")
os.makedirs(OUT, exist_ok=True)
CROP = (20, 140, 980, 860)   # around the figure (holder at 340,600 in render_anim.gd)
clips = sorted({re.sub(r"_\d{3}\.png$", "", os.path.basename(f)) for f in glob.glob(os.path.join(SRC, "*.png"))})
want = sys.argv[1:]
for c in clips:
    if want and c not in want:
        continue
    fs = sorted(glob.glob(os.path.join(SRC, c + "_[0-9][0-9][0-9].png")))
    if not fs:
        continue
    frames = [Image.open(f).convert("RGB").crop(CROP) for f in fs]
    frames = [f.resize((f.width * 3 // 4, f.height * 3 // 4)) for f in frames]   # 75%
    pal = [f.quantize(colors=128, method=Image.Quantize.MEDIANCUT) for f in frames]
    pal[0].save(os.path.join(OUT, c + ".gif"), save_all=True, append_images=pal[1:], duration=33, loop=0, optimize=True)
    print(c, len(fs), "frames")
