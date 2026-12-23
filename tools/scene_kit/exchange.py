#!/usr/bin/env python3
"""X2 (DESIGN/58): puts the Chinese parts in the place of the wrong ones, in the same frame, so every scene keeps its layout.
  python3 tools/scene_kit/exchange.py"""
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import repaint as R, repaint_things as T
import cut_buildings as B
A = R.ROOT + "/project/art/scene/"
FONT = lambda s: ImageFont.truetype(R.ROOT + "/project/fonts/MaShanZheng-Regular.ttf", s)
def thing(n, i, words=(), glow=None):
    p = np.asarray(Image.open("%s/batch16k_chinese2/CK-%s_%d.jpg" % (R.RAW, n, i)).convert("RGB")).copy(); im = T.cut_one(p, np.asarray(Image.open(R.RAW + "/guides/cn_%s_m.png" % n)), 26, 9)
    for x, y, t, s, c in words:
        l = Image.new("RGBA", im.size, (0, 0, 0, 0)); d = ImageDraw.Draw(l); d.text((x + 3, y + 3), t, font=FONT(s), fill=(230, 232, 238, 120), anchor="mm"); d.text((x, y), t, font=FONT(s), fill=c, anchor="mm")
        if glow: im.alpha_composite(l.filter(ImageFilter.GaussianBlur(16))); im.alpha_composite(l.filter(ImageFilter.GaussianBlur(6)))
        im.alpha_composite(l)
    return im.crop(im.getbbox())
def plan(n):   # a painted building without its sign
    src, b = B.PICK.get(n, "batch16d_buildings/RB-%s_0" % n), B.BOX[n]; p = np.asarray(Image.open("%s/%s.jpg" % (R.RAW, src)).convert("RGB")).copy(); q = R.load("nosign", n).crop(b["crop"])
    q = q.resize((round(q.width * b["k"]), round(q.height * b["k"])), Image.LANCZOS); m = Image.new("L", (R.W, R.H)); m.paste(q.getchannel("A"), tuple(b["at"])); im = T.cut_one(p, np.asarray(m), 15, 7); return im.crop(im.getbbox())
def put(name, im, frame=None, grow=1.0):
    f = A + name + ".png"; w, h = frame or Image.open(f).size; k = min(w / im.width, h / im.height) * grow; im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    o = Image.new("RGBA", (max(w, im.width), max(h, im.height)), (0, 0, 0, 0)); o.paste(im, ((o.width - im.width) // 2, o.height - im.height)); o.save(f, optimize=True); print(name, (w, h), "->", o.size)
def old(name):   # the part as it was before the exchange
    import subprocess, io
    return Image.open(io.BytesIO(subprocess.run(["git", "-C", R.ROOT, "show", "d5354b1:project/art/scene/%s.png" % name], capture_output=True).stdout)).convert("RGBA")
def run():
    ink = (56, 58, 72, 230)
    put("obj_altar", thing("altar", 1)); put("obj_censer", thing("censer", 1)); put("obj_cauldron", thing("ding", 1), (279, 260)); put("obj_door", thing("door", 0))
    put("obj_grave", thing("grave", 0, [[385, 330, "先", 92, ink], [385, 440, "人", 92, ink], [385, 550, "墓", 92, ink]]), (380, 230)); put("obj_mask", thing("mask", 0))
    put("obj_lamp_stone", thing("lamp", 1), (120, 200)); put("obj_stele", thing("stele", 1)); j = thing("jian", 0).rotate(180); put("obj_sword", j)
    put("obj_obelisk", thing("stele", 0, [[416, 430, "归", 150, (255, 150, 60, 255)], [416, 610, "魂", 150, (255, 150, 60, 255)]], True)); put("obj_temple_small", thing("temple_small", 1), (420, 420)) if True else None
    put("obj_hall", plan("c_lord")); put("obj_house", plan("c_house")); put("obj_hut", plan("home")); put("obj_gate", plan("c_gate")); put("obj_shrine", plan("q_herb"))
    # the palace above the clouds: our tower on the old rock
    p = old("obj_palace"); w, h = p.size; a = np.asarray(p).astype(np.float32).copy(); yy, xx = np.mgrid[0:h, 0:w]
    keep = yy > h * .62 + 40 * np.sin(xx / 70.); 
    for x0, x1, y1 in ((.06, .30, .74), (.32, .50, .72), (.76, .96, .74)): keep &= ~((xx > w * x0) & (xx < w * x1) & (yy < h * y1))
    a[..., 3] *= keep; rock = Image.fromarray(a.astype(np.uint8), "RGBA"); t = plan("x_hall"); k = w * .78 / t.width; t = t.resize((round(t.width * k), round(t.height * k)), Image.LANCZOS)
    o = Image.new("RGBA", (w, h), (0, 0, 0, 0)); o.alpha_composite(rock); yb = int(h * .76); o.alpha_composite(t, ((w - t.width) // 2, max(0, yb - t.height)))
    front = np.asarray(rock).astype(np.float32).copy(); front[..., 3] *= (yy > h * .735 + 16 * np.sin(xx / 33.)); o.alpha_composite(Image.fromarray(front.astype(np.uint8), "RGBA")); o.save(A + "obj_palace.png", optimize=True)
if __name__ == "__main__": run()
