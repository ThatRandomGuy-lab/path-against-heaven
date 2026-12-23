#!/usr/bin/env python3
"""X2: simple outlines of Chinese things for the painter (DESIGN/58 §2).  python3 tools/scene_kit/draw_chinese.py
 -> art/raw/guides/cn_<name>.png with its mask cn_<name>_m.png"""
import math, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..")); G = ROOT + "/art/raw/guides/"
F = lambda s: ImageFont.truetype(ROOT + "/project/fonts/MaShanZheng-Regular.ttf", s)
K = (22, 20, 28); S1, S2, S3, S4 = (150, 154, 164), (118, 122, 134), (86, 90, 104), (182, 184, 188)
WORDS = []; ALL = {}
class D:
    def __init__(s, w=1024, h=1024): s.im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); s.d = ImageDraw.Draw(s.im); s.w, s.h = w, h
    def p(s, pts, f, lw=6): s.d.polygon(pts, fill=f); s.d.line(list(pts) + [pts[0], pts[1]], fill=K, width=lw, joint="curve")
    def r(s, x0, y0, x1, y1, f, lw=6, rad=0): s.d.rounded_rectangle([x0, y0, x1, y1], rad, fill=f, outline=K, width=lw)
    def e(s, x0, y0, x1, y1, f, lw=6): s.d.ellipse([x0, y0, x1, y1], fill=f, outline=K, width=lw)
    def t(s, x, y, txt, size, f): WORDS.append([x, y, txt, size, list(f)])   # real writing is put on after the painting (words.json)
    def glow(s, fn, col, blur=14):
        l = Image.new("RGBA", s.im.size, (0, 0, 0, 0)); fn(ImageDraw.Draw(l), col); b = l.filter(ImageFilter.GaussianBlur(blur)); s.im.alpha_composite(b); s.im.alpha_composite(l); s.d = ImageDraw.Draw(s.im)
    def save(s, n):
        import numpy as np
        from scipy import ndimage as nd
        ALL[n] = list(WORDS); WORDS.clear()
        q = np.asarray(s.im).astype(np.float32); hh, ww = q.shape[:2]; al = q[..., 3] > 140; ys, xs = np.nonzero(al)
        x = np.clip((np.arange(ww) - xs.min()) / (xs.max() - xs.min()), 0, 1)[None, :]; y = np.clip((np.arange(hh) - ys.min()) / (ys.max() - ys.min()), 0, 1)[:, None]
        lum = q[..., :3].mean(axis=2); ink = nd.gaussian_filter((lum < 45).astype(np.float32) * al, 1)   # light and shade on both sides of every line
        rel = nd.shift(nd.gaussian_filter(ink, 9), (-9, -9), order=1) - nd.shift(nd.gaussian_filter(ink, 11), (11, 11), order=1)
        r = np.random.default_rng(4); n1 = nd.gaussian_filter(r.normal(size=(hh, ww)), 5); n2 = nd.gaussian_filter(r.normal(size=(hh, ww)), 26); tex = 1 + .10 * n1 / n1.std() + .12 * n2 / n2.std()
        k = (1.34 - .52 * x - .34 * y + 1.25 * rel) * tex; m = np.clip(1.15 - 1.0 * x - .6 * y, 0, 1)[..., None]
        lampy = (q[..., 0] > 235) & (q[..., 2] < 140); q[..., :3] = np.where((ink > .4)[..., None] | lampy[..., None], q[..., :3], q[..., :3] * k[..., None] * (np.array([1.16, 1.0, .78]) * m + np.array([.78, .88, 1.16]) * (1 - m)))
        s.im = Image.fromarray(np.clip(q, 0, 255).astype(np.uint8), "RGBA")
        a = s.im.getchannel("A").point(lambda v: 255 if v > 140 else 0); a.save(G + "cn_%s_m.png" % n); h, w = s.h, s.w; t = np.linspace(0, 1, h)[:, None, None]
        bg = Image.fromarray(np.broadcast_to(np.array([[92, 100, 140.]]) * (1 - t) + np.array([[206, 172, 156.]]) * t, (h, w, 3)).astype("uint8")).convert("RGBA"); bg.alpha_composite(s.im); bg.convert("RGB").save(G + "cn_%s.png" % n)
def trig(d, x, y, bits, c, w=70, g=17, t=9):   # a trigram, three lines, broken where the bit is 0
    for i, b in enumerate(bits):
        yy = y + (i - 1) * g
        if b: d.rectangle([x - w / 2, yy - t / 2, x + w / 2, yy + t / 2], fill=c)
        else: d.rectangle([x - w / 2, yy - t / 2, x - w * .1, yy + t / 2], fill=c); d.rectangle([x + w * .1, yy - t / 2, x + w / 2, yy + t / 2], fill=c)
def roof(o, cx, y, half, h, col, tiles=9):   # a small upturned roof seen from the front
    o.p([(cx - half * .5, y), (cx + half * .5, y), (cx + half * .72, y + h * .62), (cx + half * 1.05, y + h * .74), (cx + half, y + h), (cx - half, y + h), (cx - half * 1.05, y + h * .74), (cx - half * .72, y + h * .62)], col)
    for i in range(1, tiles): a = i / tiles; o.d.line([(cx - half * .5 + half * a, y + 4), (cx - half * .95 + half * 1.9 * a, y + h - 6)], fill=K, width=4)
    o.r(cx - half * .56, y - 16, cx + half * .56, y + 6, tuple(int(v * .8) for v in col), 5)
def run():
    o = D(); B = (120, 215, 255, 255)
    for i, (hw, y) in enumerate(((430, 800), (330, 690), (235, 585))): o.p([(512 - hw + 60, y - 60), (512 + hw - 60, y - 60), (512 + hw, y), (512 + hw, y + 90), (512 - hw, y + 90), (512 - hw, y)], (S3, S2, S1)[i]); o.d.line([(512 - hw, y), (512 + hw, y)], fill=K, width=6)
    def bag(d, c):
        for i, b in enumerate(((1,1,1),(0,1,1),(1,0,1),(0,0,1))): trig(d, 512 + (i - 1.5) * 190, 845, b, c)
        for i, b in enumerate(((1,1,0),(0,1,0),(1,0,0))): trig(d, 512 + (i - 1) * 180, 735, b, c)
    o.glow(bag, B); o.p([(400, 330), (624, 330), (600, 470), (424, 470)], (112, 128, 104)); o.r(380, 300, 644, 340, (130, 146, 118)); o.r(385, 240, 415, 310, (112, 128, 104)); o.r(609, 240, 639, 310, (112, 128, 104))
    for x in (430, 512, 594): o.r(x - 16, 465, x + 16, 545, (98, 112, 92))
    o.e(430, 296, 594, 326, (255, 190, 90)); o.save("altar")
    o = D(832, 1216); o.r(190, 960, 642, 1080, S3, rad=30); o.e(120, 940, 330, 1090, S2); o.r(250, 900, 582, 980, S2); o.p([(280, 260), (552, 260), (572, 905), (260, 905)], S1); o.p([(260, 270), (290, 130), (416, 70), (542, 130), (572, 270)], S2); o.e(330, 120, 502, 250, S3)
    for i, ch in enumerate("天地玄黄"): o.t(416, 360 + i * 135, ch, 120, (62, 66, 80))
    o.save("stele")
    o = D(1216, 832); o.d.pieslice([330, 250, 1130, 1190], 180, 360, fill=(104, 138, 78), outline=K, width=6); o.p([(250, 250), (300, 190), (470, 190), (520, 250), (520, 690), (250, 690)], S1); o.r(210, 680, 560, 745, S3); o.t(385, 330, "先", 100, (60, 64, 78)); o.t(385, 440, "人", 100, (60, 64, 78)); o.t(385, 550, "墓", 100, (60, 64, 78)); o.e(330, 700, 440, 770, (120, 92, 60))
    for x in (365, 385, 405): o.d.line([(x, 710), (x - 4, 600)], fill=(150, 60, 40), width=6)
    o.save("grave")
    o = D(832, 1216); o.r(60, 90, 772, 1150, S2); o.r(130, 190, 702, 1150, (142, 30, 30)); o.d.line([(416, 190), (416, 1150)], fill=K, width=12); o.p([(40, 60), (792, 60), (752, 130), (80, 130)], S1)
    for sx in (-1, 1):
        for i in range(3):
            for j in range(7): x = 416 + sx * (70 + i * 85); y = 270 + j * 125; o.e(x - 20, y - 20, x + 20, y + 20, (232, 186, 84), 4)
        x = 416 + sx * 78; o.e(x - 46, 640, x + 46, 732, (206, 158, 66)); o.e(x - 34, 700, x + 34, 790, (0, 0, 0, 0), 12)
    o.save("door")
    o = D(); roof(o, 512, 200, 380, 230, (92, 108, 132)); o.r(260, 430, 764, 800, S4); o.r(360, 500, 664, 800, (58, 40, 38)); o.r(180, 800, 844, 900, S3); o.e(440, 600, 584, 800, (196, 150, 80)); o.r(420, 445, 604, 495, (60, 30, 26)); o.t(512, 470, "土地庙", 44, (240, 200, 110)); o.e(440, 820, 584, 890, (130, 100, 70))
    for x in (485, 512, 539): o.d.line([(x, 838), (x, 740)], fill=(190, 70, 50), width=7)
    for x in (300, 350, 690, 735): o.e(x - 28, 845, x + 28, 900, (236, 140, 80))
    o.save("temple_small")
    o = D(832, 1216); roof(o, 416, 180, 230, 150, S2, 7); o.r(290, 335, 542, 560, S1); o.r(325, 370, 507, 530, (255, 206, 110)); 
    for x in (370, 416, 462): o.d.line([(x, 370), (x, 530)], fill=K, width=8)
    o.d.line([(325, 450), (507, 450)], fill=K, width=8); o.r(260, 555, 572, 605, S2); o.p([(360, 605), (472, 605), (486, 960), (346, 960)], S1); o.r(280, 955, 552, 1040, S3); o.r(230, 1035, 602, 1110, S2)
    o.d.line([(380, 650), (452, 650)], fill=K, width=6); trig(o.d, 416, 720, (1,0,1), S3, 66, 24, 12); trig(o.d, 416, 840, (0,1,0), S3, 66, 24, 12); o.save("lamp")
    o = D(); br = (112, 138, 112); o.p([(230, 380), (794, 380), (740, 700), (640, 770), (384, 770), (284, 700)], br); o.r(190, 330, 834, 395, (134, 160, 130)); 
    for x in (290, 734): o.r(x - 34, 170, x + 34, 335, br); o.r(x - 12, 210, x + 12, 335, (60, 74, 62), 0)
    for x in (340, 512, 684): o.p([(x - 40, 750), (x + 40, 750), (x + 26, 940), (x - 26, 940)], (96, 120, 98))
    o.r(270, 440, 754, 540, (92, 116, 96)); 
    for x in (350, 460, 570, 680): o.e(x - 32, 458, x + 32, 522, (148, 170, 132)); o.e(x - 10, 480, x + 10, 500, K, 0)
    o.e(260, 325, 764, 372, (255, 150, 60)); o.save("ding")
    o = D(); go = (176, 134, 72); o.p([(512, 160), (560, 230), (610, 300), (650, 360), (700, 450), (720, 500), (304, 500), (324, 450), (374, 360), (420, 290), (470, 220)], go)
    for x, y in ((512, 230), (450, 330), (570, 340), (400, 430), (512, 430), (630, 430)): o.p([(x, y - 48), (x + 40, y + 34), (x - 40, y + 34)], (148, 108, 56), 5)
    o.p([(290, 500), (734, 500), (700, 640), (600, 720), (424, 720), (324, 640)], (150, 110, 60)); o.r(470, 715, 554, 830, go); o.e(330, 810, 694, 900, (150, 110, 60)); o.save("censer")
    o = D(832, 1216); o.p([(392, 170), (416, 110), (440, 170), (446, 830), (386, 830)], (214, 222, 232)); o.d.line([(416, 130), (416, 830)], fill=(120, 132, 150), width=7); o.p([(316, 836), (416, 816), (516, 836), (500, 886), (416, 874), (332, 886)], (190, 144, 70)); o.r(392, 880, 440, 1050, (70, 44, 36)); o.e(380, 1040, 452, 1106, (190, 144, 70)); o.d.line([(416, 1100), (440, 1190)], fill=(196, 40, 40), width=26); o.save("jian")
    o = D(832, 1216); o.p([(416, 200), (580, 230), (660, 380), (650, 640), (560, 860), (416, 960), (272, 860), (182, 640), (172, 380), (252, 230)], (178, 44, 38)); 
    for sx in (-1, 1): o.p([(416 + sx * 60, 470), (416 + sx * 200, 420), (416 + sx * 210, 470), (416 + sx * 80, 530)], (246, 214, 130)); o.e(416 + sx * 130 - 34, 450, 416 + sx * 130 + 34, 505, K); o.d.arc([416 + sx * 130 - 110, 340, 416 + sx * 130 + 110, 500], 190, 350, fill=(30, 24, 30), width=26)
    o.p([(416, 500), (460, 640), (372, 640)], (206, 80, 56)); o.p([(300, 730), (416, 700), (532, 730), (500, 810), (332, 810)], (246, 236, 210)); o.e(376, 250, 456, 330, (232, 186, 84)); o.p([(230, 230), (416, 130), (602, 230), (560, 260), (416, 210), (272, 260)], (212, 164, 70)); o.save("mask")
if __name__ == "__main__": os.makedirs(G, exist_ok=True); run(); import json; json.dump(ALL, open(G + "cn_words.json", "w")); print("ok")
