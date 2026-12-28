"""Drawn guides for scene things the painter does not know: the three legged pill furnace and the scroll shelf."""
import numpy as np
from PIL import Image, ImageDraw
import comfy
G = comfy.RAW + "/guides"; S = 2; INK = (34, 26, 26)
def start(bg): im = Image.new("RGB", (1024 * S, 1024 * S), bg); return im, ImageDraw.Draw(im), lambda *v: [int(k * S) for k in v]
def finish(im, bg, name, seed):
    a = np.asarray(im.resize((1024, 1024), Image.LANCZOS)).astype(np.float32); r = np.random.default_rng(seed); y, x = np.mgrid[0:1024, 0:1024]; keep = np.abs(a - np.array(bg)).max(2) < 40; hot = (a[..., 0] > 235) & (a[..., 1] > 130) & (a[..., 2] < 120)
    fog = sum(np.asarray(Image.fromarray(r.integers(0, 256, (1024 // k + 1, 1024 // k + 1), "uint8")).resize((1024, 1024), Image.BICUBIC)).astype(np.float32) / 255 - .5 for k in (8, 40)); k = np.where(keep | hot, 1, 1.28 - .6 * x / 1024 - .12 * y / 1024 + fog * .2); Image.fromarray((a * k[..., None]).clip(0, 255).astype("uint8")).save(f"{G}/{name}.png")
def furnace():
    bg = (60, 200, 60); im, d, q = start(bg); B, D, O = (150, 104, 58), (104, 68, 40), (222, 170, 76); L = dict(outline=INK, width=6)
    for x, t in ((330, -40), (512, 0), (694, 40)): d.polygon(q(x - 46, 690, x + 46, 690, x + 34 + t, 900, x + 54 + t, 930, x - 54 + t, 930, x - 30 + t, 900), fill=D, **L); d.ellipse(q(x - 44, 690, x + 44, 770), fill=O, **L)
    for s in (-1, 1): d.arc(q(512 + s * 300 - 90, 380, 512 + s * 300 + 90, 560), 0, 360, fill=INK, width=74); d.arc(q(512 + s * 300 - 84, 386, 512 + s * 300 + 84, 554), 0, 360, fill=O, width=50)
    d.ellipse(q(212, 390, 812, 800), fill=B, **L); d.rectangle(q(226, 380, 798, 440), fill=O, **L); d.rectangle(q(214, 560, 810, 590), fill=O, **L)
    for x in (350, 512, 674): d.pieslice(q(x - 56, 610, x + 56, 740), 180, 360, fill=(255, 170, 50), **L); d.rectangle(q(x - 56, 672, x + 56, 700), fill=O, **L)
    for x in range(260, 790, 66): d.arc(q(x - 26, 476, x + 26, 528), 20, 330, fill=O, width=14); d.arc(q(x - 12, 490, x + 12, 514), 0, 260, fill=O, width=10)
    d.polygon(q(250, 380, 774, 380, 690, 290, 334, 290), fill=B, **L); d.polygon(q(290, 292, 734, 292, 640, 226, 384, 226), fill=O, **L); d.rectangle(q(404, 160, 620, 228), fill=D, **L)
    for x in (436, 484, 532, 580): d.rectangle(q(x - 14, 172, x + 14, 220), fill=(255, 170, 50), outline=INK, width=4)
    d.polygon(q(350, 164, 674, 164, 580, 104, 444, 104), fill=O, **L); d.ellipse(q(476, 44, 548, 112), fill=(214, 60, 44), **L); finish(im, bg, "obj_pill_furnace", 1)
def shelf():
    bg = (230, 60, 220); im, d, q = start(bg); W, D, O = (134, 66, 42), (52, 28, 24), (216, 164, 72); L = dict(outline=INK, width=6); r = np.random.default_rng(6)
    d.polygon(q(150, 130, 874, 130, 830, 80, 610, 74, 512, 44, 414, 74, 194, 80), fill=W, **L); d.arc(q(452, 66, 572, 126), 180, 360, fill=O, width=16); d.rectangle(q(176, 126, 848, 930), fill=D, **L); [d.rectangle(q(x, 126, x + 36, 960), fill=W, **L) for x in (166, 822)]; d.rectangle(q(150, 916, 874, 960), fill=W, **L)
    rows = (330, 526, 722, 916)
    for i, y in enumerate(rows[:3]): d.rectangle(q(196, y, 828, y + 24), fill=W, **L); d.line(q(204, y + 12, 820, y + 12), fill=O, width=8)
    for i, y in enumerate(rows):
        x = 226
        while x < 716:
            if (i + int(x / 200)) % 3 == 2 and x < 730: c = ((120, 176, 160), (196, 206, 210))[r.integers(0, 2)]; d.ellipse(q(x, y - 104, x + 84, y - 8), fill=c, **L); d.rectangle(q(x + 24, y - 130, x + 60, y - 96), fill=c, **L); x += 100
            else:   # rolled scrolls seen from the end, in a pile
                for k, (u, v) in enumerate(((0, 0), (52, 0), (26, -44))): c = ((232, 214, 172), (206, 180, 130), (188, 70, 56), (70, 104, 140))[r.integers(0, 4)]; d.ellipse(q(x + u, y - 52 + v, x + u + 50, y - 2 + v), fill=c, **L); d.ellipse(q(x + u + 15, y - 37 + v, x + u + 35, y - 17 + v), fill=O, outline=INK, width=4)
                x += 118
    finish(im, bg, "obj_scroll_shelf", 2)
furnace(); shelf()
