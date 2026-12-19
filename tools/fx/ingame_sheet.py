#!/usr/bin/env python3
"""Grid of in-game shots from tests/render_paths.gd: python3 tools/fx/ingame_sheet.py <out.jpg> form:element ...
Each tile is the hero-to-target strip of shot_path_<form>_<element>.png."""
import os, sys
from PIL import Image, ImageDraw

SHOTS = "/root/.local/share/godot/app_userdata/Path Against Heaven"
out, paths = sys.argv[1], sys.argv[2:]
cols = 3
tw, th = 600, 200
rows = (len(paths) + cols - 1) // cols
S = Image.new("RGB", (cols * tw, rows * th), (255, 255, 255))
d = ImageDraw.Draw(S)
for i, p in enumerate(paths):
    f, e = p.split(":")
    im = Image.open(os.path.join(SHOTS, f"shot_path_{f}_{e}.png")).convert("RGB")
    tile = im.crop((960, 460, 1760, 727)).resize((tw, th))
    x, y = (i % cols) * tw, (i // cols) * th
    S.paste(tile, (x, y))
    d.rectangle((x, y, x + 150, y + 16), fill=(255, 255, 255))
    d.text((x + 4, y + 3), f"{f} + {e}", fill=(0, 0, 0))
S.save(out, quality=88)
print(out)
