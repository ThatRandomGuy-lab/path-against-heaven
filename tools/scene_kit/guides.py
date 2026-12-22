#!/usr/bin/env python3
"""Rough drawings that the art generator paints over (img2img), so that floors, walls and things come out in the shape
the scene kit needs.  python3 tools/scene_kit/guides.py  -> art/raw/guides/sk_*.png"""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "art", "raw", "guides")
W, H = 1216, 832
LINE = (30, 28, 34)


def new(col, size=(W, H)):
    im = Image.new("RGB", size, col)
    return im, ImageDraw.Draw(im)


def shade(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c)


def save(im, name):
    im.save(os.path.join(OUT, "sk_%s.png" % name))


def floor(name, base, rows, cols, hor=90, jitter=0.1, brick=True, sky=(250, 250, 250), line=LINE, lw=4, seed=1):
    """Tiles or planks that run to one point on the horizon."""
    r = random.Random(seed)
    im, d = new(sky)
    d.rectangle([0, hor, W, H], fill=base)
    vx, vy = W / 2, hor - 130
    ys = [hor + (H + 60 - hor) * (i / rows) ** 1.75 for i in range(rows + 1)]
    def px(u, y):
        return vx + (u * W * 2.2 - W * 1.1) * (y - vy) / (H - vy)
    for i in range(rows):
        y0, y1 = ys[i], ys[i + 1]
        off = 0.5 / cols if brick and i % 2 else 0
        for j in range(-1, cols + 1):
            u0, u1 = j / cols + off, (j + 1) / cols + off
            c = shade(base, 1 + r.uniform(-jitter, jitter) - 0.18 * (1 - i / rows))
            d.polygon([(px(u0, y0), y0), (px(u1, y0), y0), (px(u1, y1), y1), (px(u0, y1), y1)], fill=c, outline=line, width=max(1, int(lw * (0.3 + 0.7 * i / rows))))
    save(im, name)


def planks_wall():
    r = random.Random(3)
    im, d = new((112, 78, 52))
    for i in range(24):
        x = i * W / 24
        d.rectangle([x, 0, x + W / 24, H], fill=shade((122, 86, 56), r.uniform(0.86, 1.1)), outline=LINE, width=3)
    for x in (0, 380, 780, 1160):
        d.rectangle([x, 0, x + 56, H], fill=(70, 46, 34), outline=LINE, width=5)
    for y, h in ((60, 54), (520, 40), (H - 60, 60)):
        d.rectangle([0, y, W, y + h], fill=(78, 52, 38), outline=LINE, width=5)
    save(im, "wall_wood")


def stone_wall(name="wall_stone", base=(96, 100, 116), top=0):
    r = random.Random(4)
    im, d = new((40, 220, 70) if top else base)
    y, i = top, 0
    while y < H:
        h = r.choice([78, 86, 94])
        x = -r.randint(0, 120)
        while x < W:
            w = r.randint(120, 230)
            d.rectangle([x, y, x + w, y + h], fill=shade(base, r.uniform(0.85, 1.12)), outline=LINE, width=5)
            x += w
        y += h
        i += 1
    if top:
        d.rectangle([0, top - 26, W, top + 20], fill=shade(base, 1.15), outline=LINE, width=5)
        for k in range(7):
            x = 20 + k * 175
            d.rectangle([x, top - 130, x + 110, top - 20], fill=shade(base, 1.05), outline=LINE, width=5)
            d.rectangle([x - 8, top - 152, x + 118, top - 126], fill=shade(base, 1.2), outline=LINE, width=5)
    save(im, name)


def palace_wall():
    im, d = new((58, 30, 26))
    d.rectangle([0, 0, W, 70], fill=(40, 70, 74), outline=LINE, width=5)
    d.rectangle([0, 70, W, 120], fill=(140, 40, 34), outline=LINE, width=5)
    for k in range(20):
        x = k * 64
        d.polygon([(x + 8, 70), (x + 56, 70), (x + 44, 30), (x + 20, 30)], fill=(50, 104, 100), outline=LINE)
    for k in range(4):
        x0 = 60 + k * 300
        d.rectangle([x0, 130, x0 + 220, H - 40], fill=(232, 196, 130), outline=LINE, width=6)
        for i in range(1, 5):
            d.line([(x0 + i * 44, 130), (x0 + i * 44, 560)], fill=(92, 42, 30), width=8)
        for i in range(1, 8):
            d.line([(x0, 130 + i * 54), (x0 + 220, 130 + i * 54)], fill=(92, 42, 30), width=8)
        d.rectangle([x0, 560, x0 + 220, H - 40], fill=(110, 48, 34), outline=LINE, width=6)
        d.rectangle([x0 + 26, 600, x0 + 194, H - 76], outline=(180, 120, 60), width=6)
    for x in (-34, 280, 580, 880, 1180):
        d.rectangle([x, 60, x + 70, H], fill=(168, 44, 36), outline=LINE, width=6)
        d.rectangle([x + 14, 66, x + 26, H], fill=(214, 90, 70))
        d.rectangle([x - 10, H - 50, x + 80, H], fill=(120, 116, 116), outline=LINE, width=5)
    save(im, "wall_palace")


def rock_wall():
    r = random.Random(7)
    im, d = new((58, 62, 78))
    for i in range(260):
        x, y, s = r.uniform(-40, W), r.uniform(-60, H), r.uniform(40, 130)
        n = r.randint(5, 7)
        pts = [(x + s * math.cos(q / n * 6.28 + r.uniform(-.3, .3)) * r.uniform(.6, 1), y + s * 1.5 * math.sin(q / n * 6.28) * r.uniform(.6, 1)) for q in range(n)]
        d.polygon(pts, fill=shade((72, 78, 98), r.uniform(0.6, 1.2)), outline=LINE, width=3)
    save(im.filter(ImageFilter.GaussianBlur(1.5)), "wall_cave")


def water():
    r = random.Random(9)
    im, d = new((250, 250, 250))
    for y in range(90, H):
        t = (y - 90) / (H - 90)
        d.line([(0, y), (W, y)], fill=(int(120 - 50 * t), int(190 - 60 * t), int(205 - 50 * t)))
    for i in range(420):
        t = r.random() ** 1.5
        y = 96 + t * (H - 100)
        w = 14 + 150 * t * r.random()
        x = r.uniform(-50, W)
        d.ellipse([x, y, x + w, y + 2 + 9 * t], fill=(220, 242, 244) if r.random() < 0.5 else (58, 116, 140))
    save(im, "ground_water")


def blobs(name, base, puddle, n, seed, big=1.0, edge=None):
    r = random.Random(seed)
    im, d = new((250, 250, 250))
    for y in range(90, H):
        d.line([(0, y), (W, y)], fill=shade(base, 0.8 + 0.3 * (y - 90) / (H - 90)))
    for i in range(n):
        t = r.random() ** 1.3
        y = 110 + t * (H - 130)
        w, h = (60 + 280 * t) * r.uniform(.5, 1) * big, (8 + 46 * t) * r.uniform(.6, 1) * big
        x = r.uniform(-80, W)
        d.ellipse([x - 4, y - 4, x + w + 4, y + h + 6], fill=edge or shade(base, 0.6))
        d.ellipse([x, y, x + w, y + h], fill=puddle)
    save(im, name)


def pillar(name, col, base):
    im, d = new((255, 255, 255), (512, 768))
    d.rectangle([196, 20, 316, 720], fill=col, outline=LINE, width=6)
    d.rectangle([216, 26, 240, 716], fill=shade(col, 1.35))
    d.rectangle([276, 26, 310, 716], fill=shade(col, 0.7))
    d.rectangle([160, 690, 352, 750], fill=base, outline=LINE, width=6)
    d.rectangle([176, 660, 336, 692], fill=shade(base, 1.1), outline=LINE, width=6)
    save(im, name)


def broken():
    im, d = new((255, 255, 255), (832, 1216))
    c = (150, 154, 166)
    d.polygon([(300, 330), (380, 250), (430, 320), (520, 210), (540, 1060), (300, 1060)], fill=c, outline=LINE, width=7)
    d.polygon([(450, 300), (520, 210), (540, 1060), (450, 1060)], fill=shade(c, 0.68))
    d.rectangle([250, 1050, 590, 1150], fill=shade(c, 0.95), outline=LINE, width=7)
    d.polygon([(600, 1150), (640, 1060), (740, 1050), (790, 1150)], fill=shade(c, 0.8), outline=LINE, width=6)
    d.line([(330, 520), (400, 600), (370, 700)], fill=LINE, width=5)
    save(im, "obj_pillar_broken")


def doll():
    im, d = new((255, 255, 255), (832, 1216))
    d.rectangle([398, 60, 434, 1180], fill=(100, 66, 44), outline=LINE, width=5)
    d.rectangle([90, 380, 742, 412], fill=(100, 66, 44), outline=LINE, width=5)
    st = (222, 178, 92)
    d.polygon([(300, 360), (532, 360), (640, 1010), (192, 1010)], fill=(240, 236, 226), outline=LINE, width=6)
    d.polygon([(110, 350), (330, 350), (330, 470), (90, 560)], fill=(240, 236, 226), outline=LINE, width=6)
    d.polygon([(722, 350), (502, 350), (502, 470), (742, 560)], fill=(240, 236, 226), outline=LINE, width=6)
    r = random.Random(2)
    for i in range(60):
        x = 200 + i * 7.3
        d.line([(x, 990), (x + r.uniform(-14, 14), 1090 + r.uniform(-20, 40))], fill=shade(st, r.uniform(.7, 1.1)), width=8)
    for x0 in (70, 700):
        for i in range(14):
            d.line([(x0 + i * 4, 400), (x0 + i * 4 + (-40 if x0 < 400 else 40) * r.random(), 400 + r.uniform(60, 130))], fill=shade(st, r.uniform(.7, 1.1)), width=7)
    d.ellipse([310, 130, 522, 370], fill=st, outline=LINE, width=6)
    d.ellipse([336, 150, 496, 356], fill=(238, 230, 214), outline=LINE, width=6)
    d.polygon([(366, 236), (406, 246), (370, 256)], fill=LINE)
    d.polygon([(466, 236), (426, 246), (462, 256)], fill=LINE)
    d.arc([376, 260, 456, 320], 20, 160, fill=(170, 40, 36), width=8)
    for i in range(24):
        a = math.pi + i / 23 * math.pi
        d.line([(416 + 100 * math.cos(a), 240 + 110 * math.sin(a)), (416 + 150 * math.cos(a), 236 + 170 * math.sin(a))], fill=shade(st, r.uniform(.7, 1.1)), width=8)
    d.line([(260, 640), (572, 640)], fill=(150, 110, 60), width=18)
    save(im, "obj_doll")


def boat():
    im, d = new((255, 255, 255))
    wd = (128, 84, 54)
    d.polygon([(70, 470), (180, 560), (1040, 560), (1160, 440), (1070, 690), (930, 720), (260, 720), (150, 680)], fill=wd, outline=LINE, width=7)
    d.polygon([(150, 600), (1100, 600), (1080, 640), (170, 640)], fill=shade(wd, 0.75), outline=LINE, width=4)
    d.pieslice([370, 300, 850, 820], 180, 360, fill=(196, 160, 96), outline=LINE, width=7)
    for i in range(9):
        x = 390 + i * 55
        d.line([(x, 560), (610 + (x - 610) * 0.92, 320 + abs(x - 610) * 0.36)], fill=(130, 98, 56), width=6)
    d.rectangle([360, 548, 860, 572], fill=shade(wd, 1.1), outline=LINE, width=5)
    d.line([(960, 240), (1080, 760)], fill=(150, 112, 70), width=14)
    save(im, "obj_boat")


def teststone():
    im, d = new((255, 255, 255), (832, 1216))
    c = (66, 76, 100)
    d.polygon([(220, 1010), (240, 300), (330, 130), (520, 110), (610, 280), (620, 1010)], fill=c, outline=LINE, width=8)
    d.polygon([(290, 960), (300, 330), (360, 210), (490, 196), (550, 320), (556, 960)], fill=(140, 176, 214), outline=(190, 160, 90), width=10)
    d.polygon([(320, 700), (500, 250), (540, 330), (360, 900)], fill=(196, 220, 240))
    d.rectangle([150, 1000, 690, 1070], fill=(150, 150, 158), outline=LINE, width=7)
    d.rectangle([90, 1066, 750, 1150], fill=(124, 124, 134), outline=LINE, width=7)
    save(im, "obj_teststone")


def board():
    im, d = new((255, 255, 255))
    w = (118, 78, 50)
    for x in (210, 960):
        d.rectangle([x, 150, x + 46, 800], fill=shade(w, 0.7), outline=LINE, width=6)
    d.rectangle([180, 210, 1036, 600], fill=w, outline=LINE, width=8)
    for i in range(1, 5):
        d.line([(184, 210 + i * 78), (1032, 210 + i * 78)], fill=shade(w, 0.7), width=4)
    d.polygon([(120, 190), (240, 90), (976, 90), (1096, 190)], fill=(78, 92, 112), outline=LINE, width=8)
    r = random.Random(5)
    for i in range(9):
        x, y = 220 + (i % 5) * 158 + r.randint(-10, 10), 236 + (i // 5) * 180 + r.randint(-8, 8)
        d.rectangle([x, y, x + 112, y + 150], fill=(236, 222, 184), outline=LINE, width=4)
        for k in range(4):
            d.line([(x + 20 + k * 22, y + 18), (x + 20 + k * 22, y + 118)], fill=(120, 104, 88), width=4)
        d.ellipse([x + 80, y + 116, x + 102, y + 138], fill=(190, 50, 40))
    save(im, "obj_board")


def cart():
    im, d = new((255, 255, 255))
    w = (136, 92, 58)
    d.polygon([(60, 640), (1000, 470), (1000, 510), (66, 676)], fill=shade(w, 0.8), outline=LINE, width=6)
    d.polygon([(330, 440), (1090, 440), (1060, 600), (360, 600)], fill=w, outline=LINE, width=8)
    for i in range(1, 6):
        d.line([(330 + i * 126, 440), (356 + i * 118, 600)], fill=shade(w, 0.6), width=6)
    d.rectangle([400, 270, 580, 440], fill=(170, 120, 74), outline=LINE, width=7)
    d.line([(400, 270), (580, 440)], fill=LINE, width=5)
    d.ellipse([590, 290, 790, 450], fill=(206, 186, 146), outline=LINE, width=7)
    d.ellipse([740, 250, 960, 450], fill=(190, 168, 128), outline=LINE, width=7)
    d.rectangle([900, 330, 1060, 440], fill=(150, 104, 66), outline=LINE, width=7)
    for x in (720,):
        d.ellipse([x - 170, 440, x + 170, 780], outline=LINE, width=40)
        d.ellipse([x - 160, 450, x + 160, 770], outline=shade(w, 0.75), width=26)
        for a in range(8):
            q = a / 8 * 6.283
            d.line([(x, 610), (x + 150 * math.cos(q), 610 + 150 * math.sin(q))], fill=shade(w, 0.7), width=16)
        d.ellipse([x - 34, 576, x + 34, 644], fill=(90, 90, 96), outline=LINE, width=6)
    save(im, "obj_cart")


def rail():
    im, d = new((255, 255, 255))
    c = (206, 208, 214)
    d.rectangle([0, 620, W, 690], fill=shade(c, 0.82), outline=LINE, width=7)
    for i in range(5):
        x = -10 + i * 296
        d.rectangle([x + 60, 420, x + 296, 620], fill=c, outline=LINE, width=6)
        d.rectangle([x + 90, 470, x + 266, 590], outline=shade(c, 0.6), width=8)
        d.ellipse([x + 140, 490, x + 216, 570], outline=shade(c, 0.6), width=8)
        d.rectangle([x + 56, 400, x + 300, 436], fill=shade(c, 1.1), outline=LINE, width=6)
    for i in range(5):
        x = -10 + i * 296
        d.rectangle([x, 340, x + 62, 660], fill=shade(c, 1.05), outline=LINE, width=7)
        d.ellipse([x - 4, 268, x + 66, 346], fill=shade(c, 1.12), outline=LINE, width=7)
    save(im, "obj_rail")


def bed():
    im, d = new((255, 255, 255))
    w = (120, 80, 52)
    d.polygon([(120, 420), (1100, 420), (1180, 600), (40, 600)], fill=(214, 184, 116), outline=LINE, width=8)
    for i in range(1, 14):
        d.line([(120 + i * 70, 420), (40 + i * 81.4, 600)], fill=(170, 138, 80), width=4)
    d.rectangle([40, 600, 1180, 740], fill=w, outline=LINE, width=8)
    for i in range(1, 5):
        d.line([(40 + i * 228, 600), (40 + i * 228, 740)], fill=shade(w, 0.6), width=6)
    d.polygon([(150, 350), (370, 340), (400, 450), (140, 470)], fill=(232, 226, 210), outline=LINE, width=7)
    d.polygon([(560, 410), (1080, 410), (1150, 570), (640, 590), (520, 500)], fill=(112, 134, 150), outline=LINE, width=7)
    save(im, "obj_bed")


def screen():
    im, d = new((255, 255, 255))
    for i in range(4):
        x = 110 + i * 250
        a, b = (150, 190) if i % 2 == 0 else (190, 150)
        d.polygon([(x, a), (x + 250, b), (x + 250, b + 560), (x, a + 560)], fill=(96, 48, 38), outline=LINE, width=8)
        d.polygon([(x + 24, a + 24), (x + 226, b + 24), (x + 226, b + 470), (x + 24, a + 470)], fill=(234, 224, 196), outline=LINE, width=5)
        d.polygon([(x + 24, a + 400), (x + 90, a + 220), (x + 150, a + 330), (x + 226, a + 250), (x + 226, b + 470), (x + 24, a + 470)], fill=(120, 150, 150))
    save(im, "obj_screen")


def puppet():
    im, d = new((255, 255, 255), (832, 1216))
    w = (176, 132, 84)
    for x in (300, 416, 532):
        d.line([(x, 0), (x, 330)], fill=(150, 40, 40), width=5)
    d.ellipse([336, 180, 496, 390], fill=w, outline=LINE, width=7)
    d.line([(416, 180), (416, 390)], fill=shade(w, 0.7), width=4)
    d.ellipse([366, 262, 396, 286], fill=LINE)
    d.ellipse([436, 262, 466, 286], fill=LINE)
    d.polygon([(290, 400), (542, 400), (610, 980), (222, 980)], fill=(150, 44, 42), outline=LINE, width=8)
    d.polygon([(290, 400), (190, 640), (250, 700), (330, 520)], fill=(150, 44, 42), outline=LINE, width=8)
    d.polygon([(542, 400), (642, 640), (582, 700), (502, 520)], fill=(150, 44, 42), outline=LINE, width=8)
    d.line([(416, 400), (416, 980)], fill=(60, 20, 22), width=8)
    d.rectangle([262, 620, 570, 660], fill=(40, 30, 34), outline=LINE, width=5)
    for x in (206, 606):
        d.ellipse([x - 26, 690, x + 30, 760], fill=w, outline=LINE, width=6)
    for x in (340, 460):
        d.rectangle([x, 980, x + 40, 1130], fill=w, outline=LINE, width=6)
    save(im, "obj_puppet")


def table():
    im, d = new((255, 255, 255))
    w = (110, 62, 42)
    d.polygon([(170, 380), (1046, 380), (1130, 470), (86, 470)], fill=shade(w, 1.25), outline=LINE, width=7)
    d.rectangle([86, 470, 1130, 510], fill=w, outline=LINE, width=7)
    d.rectangle([140, 510, 1076, 560], fill=shade(w, 0.8), outline=LINE, width=6)
    for x in (120, 1040):
        d.polygon([(x, 510), (x + 56, 510), (x + 50, 740), (x + 6, 740)], fill=w, outline=LINE, width=7)
    save(im, "obj_table_low")


def cell():
    """A small window with iron bars in a stone frame, and a chain beside it."""
    im, d = new((255, 255, 255), (832, 1216))
    d.rectangle([150, 160, 680, 830], fill=(108, 112, 126), outline=LINE, width=9)
    d.rectangle([220, 230, 610, 760], fill=(180, 204, 224), outline=LINE, width=8)
    for i in range(5):
        x = 250 + i * 74
        d.rectangle([x, 224, x + 26, 766], fill=(60, 62, 72), outline=LINE, width=4)
    d.rectangle([214, 470, 616, 500], fill=(60, 62, 72), outline=LINE, width=4)
    d.rectangle([110, 830, 720, 900], fill=(126, 130, 142), outline=LINE, width=8)
    save(im, "obj_cell_window")


def bridge():
    im, d = new((255, 255, 255))
    w = (128, 92, 62)
    d.polygon([(470, 250), (746, 250), (1130, 790), (86, 790)], fill=w, outline=LINE, width=7)
    for i in range(12):
        t = (i / 12) ** 1.5
        y = 250 + 540 * t
        x0, x1 = 470 - 384 * t, 746 + 384 * t
        d.line([(x0, y), (x1, y)], fill=LINE, width=int(3 + 6 * t))
    for s in (-1, 1):
        for i in range(5):
            t = (i / 4) ** 1.4
            x = 608 + s * (150 + 400 * t)
            y = 250 + 520 * t
            h = 70 + 190 * t
            d.rectangle([x - 8 - 14 * t, y - h, x + 8 + 14 * t, y + 20], fill=shade(w, 0.75), outline=LINE, width=5)
        d.line([(608 + s * 150, 200), (608 + s * 550, 560)], fill=shade(w, 0.7), width=16)
    save(im, "obj_bridge")


def goboard():
    im, d = new((255, 255, 255))
    d.polygon([(260, 330), (960, 330), (1060, 520), (160, 520)], fill=(214, 172, 104), outline=LINE, width=7)
    for i in range(10):
        t = i / 9
        d.line([(290 + t * 640, 340), (200 + t * 820, 510)], fill=(90, 60, 40), width=3)
        d.line([(290 - 90 * t, 340 + 170 * t), (930 + 90 * t, 340 + 170 * t)], fill=(90, 60, 40), width=3)
    r = random.Random(4)
    for i in range(22):
        t, u = r.random(), r.random()
        x, y = 290 - 90 * t + u * (640 + 180 * t), 345 + 165 * t
        d.ellipse([x - 17, y - 9, x + 17, y + 9], fill=(30, 30, 34) if i % 2 else (246, 246, 240), outline=LINE, width=3)
    d.polygon([(160, 520), (1060, 520), (1010, 740), (210, 740)], fill=(138, 142, 150), outline=LINE, width=8)
    d.line([(400, 530), (430, 620), (390, 730)], fill=LINE, width=5)
    save(im, "obj_goboard")


def cage():
    """A wooden prison cage, as they stand in Puppet Village: thick posts, bars, a plank floor."""
    im, d = new((255, 255, 255), (1024, 1024))
    w = (130, 92, 60)
    d.rectangle([120, 120, 904, 190], fill=w, outline=LINE, width=8)
    for i in range(8):
        x = 190 + i * 90
        d.rectangle([x, 190, x + 30, 840], fill=shade(w, 0.82), outline=LINE, width=6)
    for y in (420, 640):
        d.rectangle([120, y, 904, y + 40], fill=shade(w, 0.95), outline=LINE, width=6)
    for x in (110, 860):
        d.rectangle([x, 90, x + 56, 900], fill=shade(w, 1.1), outline=LINE, width=8)
    d.rectangle([90, 840, 934, 920], fill=shade(w, 0.9), outline=LINE, width=8)
    d.rectangle([470, 560, 560, 660], fill=(90, 92, 100), outline=LINE, width=6)
    save(im, "obj_cage")


def shelves2():
    """Scroll shelves: heaps of rolled scrolls, flat stacks of thread-bound books, boxes and jars."""
    r = random.Random(16)
    im, d = new((60, 38, 28))
    for i, x in enumerate(range(0, W, 304)):
        for y in range(16, H - 60, 128):
            d.rectangle([x + 18, y, x + 290, y + 112], fill=(36, 23, 20), outline=LINE, width=5)
            xx = x + 26
            while xx < x + 240:
                k = r.random()
                if k < 0.5:
                    n = r.randint(3, 4)
                    for row in range(3):
                        for q in range(n - row):
                            cx, cy = xx + 15 + q * 29 + row * 14, y + 96 - row * 25
                            c = r.choice([(226, 208, 166), (206, 182, 136), (238, 226, 194)])
                            d.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], fill=c, outline=LINE, width=3)
                            d.ellipse([cx - 5, cy - 5, cx + 5, cy + 5], fill=(120, 60, 44))
                    xx += n * 29 + 12
                elif k < 0.85:
                    w = r.randint(70, 96)
                    yy = y + 110
                    for q in range(r.randint(3, 5)):
                        h = r.randint(12, 18)
                        o = r.randint(-4, 4)
                        d.rectangle([xx + 4 + o, yy - h, xx + w + o, yy], fill=r.choice([(70, 92, 112), (92, 74, 60), (112, 52, 46), (202, 186, 150)]), outline=LINE, width=3)
                        yy -= h
                    xx += w + 12
                else:
                    d.ellipse([xx + 4, y + 50, xx + 54, y + 112], fill=(96, 122, 118), outline=LINE, width=4)
                    d.rectangle([xx + 18, y + 38, xx + 40, y + 56], fill=(150, 60, 46), outline=LINE, width=3)
                    xx += 66
        d.rectangle([x - 12, 0, x + 18, H], fill=(96, 62, 42), outline=LINE, width=5)
    d.rectangle([0, H - 60, W, H], fill=(96, 62, 42), outline=LINE, width=5)
    save(im, "wall_shelves")


def fence():
    im, d = new((255, 255, 255))
    r = random.Random(8)
    w = (136, 100, 66)
    for i in range(15):
        x = 40 + i * 78
        a = r.uniform(-26, 26)
        d.polygon([(x + a, 260 + r.randint(-30, 30)), (x + 26 + a / 2, 200 + r.randint(-20, 20)), (x + 54, 270), (x + 50, 720), (x, 720)], fill=shade(w, r.uniform(.8, 1.15)), outline=LINE, width=6)
    for y in (400, 580):
        d.rectangle([10, y, W - 10, y + 34], fill=shade(w, 0.75), outline=LINE, width=6)
    save(im, "obj_stakes")


def roofs():
    """Rows of town roofs, one behind the other."""
    r = random.Random(11)
    im, d = new((250, 250, 250))
    for row, (y, s, k) in enumerate([(330, 0.6, 1.35), (430, 0.8, 1.15), (560, 1.05, 1.0)]):
        x = -120
        while x < W:
            w = r.randint(230, 380) * s
            h = r.randint(80, 110) * s
            hh = r.choice([0, 0, 90]) * s
            c = shade((70, 88, 112), k)
            d.rectangle([x + 20 * s, y - hh, x + w - 20 * s, H], fill=shade((206, 190, 164), 0.9 * k if k < 1.2 else 1.05), outline=LINE, width=4)
            for q in range(3):
                wx = x + w * (0.2 + 0.25 * q)
                d.rectangle([wx, y - hh + 30 * s, wx + 40 * s, y - hh + 80 * s], fill=(236, 206, 130), outline=LINE, width=3)
            d.polygon([(x - 26 * s, y - hh), (x + 30 * s, y - hh - h), (x + w - 30 * s, y - hh - h), (x + w + 26 * s, y - hh), (x + w - 10, y - hh + 14 * s), (x + 10, y - hh + 14 * s)], fill=c, outline=LINE, width=5)
            d.line([(x + 20 * s, y - hh - h), (x + w - 20 * s, y - hh - h)], fill=shade(c, 0.7), width=int(14 * s))
            x += w * r.uniform(0.86, 1.0)
    save(im, "far_roofs")


if __name__ == "__main__":
    floor("ground_stone", (168, 170, 178), 9, 11)
    floor("ground_tiles", (92, 84, 96), 8, 12, brick=False, jitter=0.05)
    floor("ground_wood", (150, 104, 68), 5, 26, brick=False, jitter=0.14, lw=5)
    floor("ground_cave", (78, 82, 100), 8, 9, jitter=0.2, seed=5, lw=5)
    planks_wall(); stone_wall(); stone_wall("wall_city", (168, 166, 160), 240); palace_wall(); shelves2(); rock_wall(); water()
    blobs("ground_marsh", (96, 84, 62), (90, 124, 118), 26, 4)
    blobs("ground_snow", (226, 236, 248), (206, 222, 242), 30, 8, 1.2, (190, 208, 232))
    pillar("obj_pillar_red", (176, 46, 38), (150, 150, 156)); broken(); doll(); boat(); teststone(); board(); cart(); rail(); bed(); screen(); puppet(); roofs()
    table(); cell(); bridge(); goboard(); fence(); cage()
