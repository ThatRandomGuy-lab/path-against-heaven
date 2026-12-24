#!/usr/bin/env python3
"""V3 (DESIGN/43): the props of the fight arenas, made from the parts of the story scenes. python3 tools/places/arena_props.py"""
import json, os, numpy as np
from PIL import Image, ImageEnhance
R = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")) + "/project/art/"; O = R + "props/kit/"; os.makedirs(O, exist_ok=True)
# name: part, height, radius (0 = one walks through), tint, saturation
P = {"broad": ("obj_tree_broad", 640, 46, (1, 1, 1), 1), "pine": ("obj_tree_pine", 620, 38, (1, 1, 1), 1), "fir": ("obj_fir", 560, 34, (1, 1, 1), 1), "maple": ("obj_tree_maple", 430, 36, (1, 1, 1), .95), "gold": ("obj_tree_gold", 480, 30, (1, 1, 1), .95),
 "larch": ("obj_tree_larch", 520, 32, (1, 1, 1), .9), "bare": ("obj_tree_bare", 560, 34, (1.05, 1, 1), 1), "bare_red": ("obj_tree_bare", 540, 34, (1.5, .75, .7), 1), "crag": ("obj_crag", 480, 66, (1, 1, 1), 1), "rocks": ("obj_rock", 210, 70, (1, 1, 1), 1),
 "rocks_dark": ("obj_rock", 220, 70, (.62, .64, .74), .8), "red_crag": ("obj_crag_red", 380, 80, (.8, .66, .66), .7), "pillar": ("obj_pillar_broken", 330, 44, (1, 1, 1), 1), "stele": ("obj_stele", 280, 40, (1, 1, 1), 1), "bones": ("obj_bones", 130, 0, (1, .98, .92), 1),
 "reeds": ("obj_reeds", 190, 0, (1, 1, 1), 1), "reeds_dark": ("obj_reeds", 230, 0, (.72, .62, .66), .7), "herb": ("obj_herb", 150, 0, (1, 1, 1), 1), "crystal": ("obj_crystal", 170, 40, (1, 1, 1), 1), "plum": ("obj_plum_white", 470, 36, (1, 1, 1), 1), "log": ("obj_log", 74, 0, (.8, .8, .8), .9),
 "peb_a": ("obj_rock", 34, 0, (.8, .84, .84), .8), "peb_b": ("obj_rock", 24, 0, (.7, .74, .76), .8), "peb_c": ("obj_herb", 44, 0, (.8, .8, .8), .8)}
meta = {}
for n, (part, h, rad, tint, sat) in P.items():
    im = Image.open(R + "scene/%s.png" % part).convert("RGBA"); im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()); w = round(im.width * h / im.height); im = im.resize((w, h), Image.LANCZOS)
    a = np.asarray(im).astype(np.float32); rgb = np.asarray(ImageEnhance.Color(im.convert("RGB")).enhance(sat)).astype(np.float32) * np.array(tint); Image.fromarray(np.dstack([np.clip(rgb, 0, 255), a[..., 3]]).astype("uint8"), "RGBA").save(O + n + ".png", optimize=True)
    meta[n] = {"size": [w, h], "anchor": [w / 2, h], "radius": rad, "solid": rad > 0, "decal": n.startswith("peb_"), "vary": True}
json.dump(meta, open(O + "props.json", "w")); print(len(meta))
