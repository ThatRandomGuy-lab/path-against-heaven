#!/usr/bin/env python3
"""X2: things of the kit that are drawn flat are lit by rule and painted over, like the buildings.
  python3 tools/scene_kit/repaint_things.py guides | cut      -> art/raw/guides/ot_*.png | project/art/scene/<name>.png"""
import json, os, sys
import numpy as np, cv2
from PIL import Image
from scipy import ndimage as nd
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); RAW = ROOT + "/art/raw"; ART = ROOT + "/project/art/"
# name: [source, what it is, strength, new name]
T = {
 "boat": ["scene/obj_boat", "old chinese wooden river boat with a round woven bamboo canopy and an oar", .55, "obj_boat"],
 "well": ["scene/obj_well", "old chinese stone well with a small thatched roof on wooden posts, bucket on a rope", .55, "obj_well"],
 "board": ["scene/obj_board", "chinese wooden notice board with a small tiled roof, pinned blank yellowed papers", .5, "obj_board"],
 "bridge": ["scene/obj_bridge", "old wooden plank bridge with rope railings going away from the viewer", .5, "obj_bridge"],
 "stall_red": ["buildings/city/stall_red", "ancient chinese market stall with a red and white cloth roof, baskets of peaches and vegetables", .52, "obj_stall"],
 "stall_blue": ["buildings/city/stall_blue", "ancient chinese market stall with a blue and white cloth roof, bowls and clay pots", .52, "obj_stall_blue"],
 "bed": ["scene/obj_bed", "simple old chinese wooden bed with a blue blanket and a porcelain pillow", .55, "obj_bed"],
 "goboard": ["scene/obj_goboard", "old stone table with a carved go board, black and white stones", .5, "obj_goboard"],
 "screen": ["scene/obj_screen", "chinese folding screen of dark wood with painted green mountains in mist", .6, "obj_screen"],
 "stakes": ["scene/obj_stakes", "old fence of pointed wooden stakes tied with rope", .5, "obj_stakes"],
 "table": ["scene/obj_table_low", "low dark red lacquered chinese table", .5, "obj_table_low"],
 "cage": ["scene/obj_cage", "heavy wooden cage door with bars and an iron lock", .5, "obj_cage"],
 "cell": ["scene/obj_cell_window", "stone cell window with iron bars", .5, "obj_cell_window"],
 "puppet": ["scene/obj_puppet", "faceless wooden chinese puppet doll in a dark red robe hanging on strings", .5, "obj_puppet"],
 "pillar": ["scene/obj_pillar_broken", "broken old stone pillar with cracks and moss", .55, "obj_pillar_broken"],
 "anvil": ["scene/obj_anvil", "black iron anvil on a tree stump", .5, "obj_anvil"],
 "cart": ["scene/obj_cart", "old chinese wooden two wheeled cart loaded with crates and sacks", .5, "obj_cart"],
 "teststone": ["scene/obj_teststone", "tall standing spirit testing stone of dark jade with glowing cloud patterns, on a stone base", .58, "obj_teststone"],
 "rail": ["scene/obj_rail", "white marble balustrade with carved cloud panels", .5, "obj_rail"],
 "crane": ["buildings/city/crane", "old wooden harbour crane with rope", .5, "obj_crane"],
 "talisman": ["scene/obj_talisman", "three yellow paper talismans with red brush strokes", .45, "obj_talisman"],
}
W, H = 1024, 1024
def size(im): return (1216, 832) if im.width > im.height * 1.15 else (832, 1216) if im.height > im.width * 1.3 else (1024, 1024)
def guides():
    out = {}
    for n, (src, what, s, new) in T.items():
        im = Image.open(ART + src + ".png").convert("RGBA"); im = im.crop(im.getbbox()); w, h = size(im)
        k = min((w - 130) / im.width, (h - 110) / im.height); im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
        a = np.asarray(im).astype(np.float32); hh, ww = a.shape[:2]; x = np.linspace(0, 1, ww)[None, :]; y = np.linspace(0, 1, hh)[:, None]; m = np.clip(1.1 - .9 * x - .5 * y, 0, 1)[..., None]
        a[..., :3] *= (1.22 - .34 * x - .26 * y)[..., None] * (np.array([1.12, 1.0, .82]) * m + np.array([.84, .9, 1.12]) * (1 - m)); r = np.random.default_rng(2).normal(size=(hh, ww)); r = nd.gaussian_filter(r, 8); a[..., :3] *= (1 + .08 * r / r.std())[..., None]
        im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA"); t = np.linspace(0, 1, h)[:, None, None]
        bg = Image.fromarray(np.broadcast_to(np.array([[92, 100, 140.]]) * (1 - t) + np.array([[206, 172, 156.]]) * t, (h, w, 3)).astype(np.uint8)); at = ((w - im.width) // 2, (h - im.height) // 2); bg.paste(im, at, im)
        bg.save("%s/guides/ot_%s.png" % (RAW, n)); mk = Image.new("L", (w, h)); mk.paste(im.getchannel("A"), at); mk.save("%s/guides/ot_%s_m.png" % (RAW, n)); out[n] = [w, h]
    return out
def cut_one(p, m, grow=14, sure=6):
    m = m > 128; g = np.where(m, cv2.GC_PR_FGD, cv2.GC_PR_BGD).astype(np.uint8); g[nd.binary_erosion(m, iterations=sure)] = cv2.GC_FGD; g[~nd.binary_dilation(m, iterations=grow)] = cv2.GC_BGD
    cv2.grabCut(p[..., ::-1].copy(), g, None, np.zeros((1, 65)), np.zeros((1, 65)), 5, cv2.GC_INIT_WITH_MASK); f = (g == 1) | (g == 3); lab, c = nd.label(f)
    if c > 1: s = nd.sum(f, lab, range(1, c + 1)); f = np.isin(lab, 1 + np.nonzero(s > max(s) * .006)[0])
    al = nd.gaussian_filter(nd.binary_erosion(f).astype(np.float32), .8); solid = al > .97; ix = nd.distance_transform_edt(~solid, return_distances=False, return_indices=True); a = p.astype(np.float32); near = a[ix[0], ix[1]]
    a = np.where((al > .97)[..., None], a, near); return Image.fromarray(np.dstack([a, al * 255]).clip(0, 255).astype(np.uint8), "RGBA")
def cut():
    pick = json.load(open(ROOT + "/tools/scene_kit/things.json"))
    for n, (src, what, s, new) in T.items():
        i = pick.get(n, 0)
        if i < 0: continue
        p = np.asarray(Image.open("%s/batch16i_things/OT-%s_%d.jpg" % (RAW, n, i)).convert("RGB")).copy(); m = np.asarray(Image.open("%s/guides/ot_%s_m.png" % (RAW, n)))
        im = cut_one(p, m); im = im.crop(im.getbbox()); old = ART + "scene/" + new + ".png"
        if os.path.exists(old):   # the same size as before, so that every scene keeps its layout
            o = Image.open(old); im = im.resize(o.size, Image.LANCZOS)
        im.save(old, optimize=True)
if __name__ == "__main__":
    if sys.argv[1] == "guides":
        sz = guides(); S = "(no humans:1.3), (%s:1.35), single object, simple dusk gradient background, detailed anime film background, donghua, painterly, warm sunlight from the upper left, deep cool shadows, weathered textures, rich colours, ancient china"
        J = [{"id": "OT-" + n, "size": {1216: "landscape", 832: "portrait", 1024: "square"}[sz[n][0]], "quantity": 2, "seed": 168000 + 10 * i, "recipe": "manhua", "init_image": "art/raw/guides/ot_%s.png" % n, "strength": v[2], "prompt": S % v[1], "mature": False, "neg_extra": ", people, person, face, hand, torii, japanese, european, modern, text, letters, watermark, signature, frame, border, flat colors, vector, mountains, landscape"} for i, (n, v) in enumerate(T.items())]
        json.dump({"batch": "batch16i_things", "buzz_cap": 200, "jobs": J}, open(ROOT + "/art/batches/batch16i_things.json", "w"), indent=1); print("\n".join(j["id"] for j in J))
    else: cut()
