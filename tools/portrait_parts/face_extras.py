#!/usr/bin/env python3
"""DESIGN/33 §3: the parts of a face that no painted face has: open mouths, tears, sweat, frown lines, blood, blush, shadow.
  python3 tools/portrait_parts/face_extras.py [--sheet out.jpg]
Drawn four times too large and scaled down, in the line style of the kit. Writes project/art/people/<gender>/x/<name>.png and
adds "x": {name: rect} to project/data/faces.json. `mouth_*_lip` holds only the lips, for faces that wear lip colour."""
import json, math, os, sys
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART = os.path.join(ROOT, "project", "art", "people")
W, H, S = 624, 912, 4
INK = (52, 24, 26, 255)
DEEP = (112, 34, 42, 255)
TONGUE = (214, 112, 116, 255)
TEETH = (250, 248, 246, 255)
LIP = (214, 130, 122, 255)
SHADE = (196, 128, 112, 150)
G = {"female": {"mx": 320, "my": 524, "w": 1.0, "eyes": ((244, 408), (397, 408)), "cheek": ((236, 458), (404, 458)), "brow": (320, 366), "temple": (414, 436), "top": 330},
     "male": {"mx": 325, "my": 524, "w": 1.14, "eyes": ((249, 404), (400, 404)), "cheek": ((238, 456), (412, 456)), "brow": (325, 352), "temple": (424, 432), "top": 316}}


def bez(p, n=170):
    out = []
    for i in range(n + 1):
        t = i / n
        q = list(p)
        while len(q) > 1:
            q = [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t) for a, b in zip(q, q[1:])]
        out.append(q[0])
    return out


class Pen:
    def __init__(self):
        self.im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def poly(self, pts, col):
        self.d.polygon([(x * S, y * S) for x, y in pts], fill=col)

    def line(self, pts, col, a, b=None):
        """a stroke that is a wide in its middle and b wide at its ends"""
        b = a if b is None else b
        n = len(pts) - 1
        for i, (x, y) in enumerate(pts):
            t = i / max(n, 1)
            r = (b + (a - b) * math.sin(math.pi * t)) * S / 2.0
            self.d.ellipse([x * S - r, y * S - r, x * S + r, y * S + r], fill=col)

    def clip(self, pts, draw):
        """draw(pen) only inside pts"""
        q = Pen(); draw(q)
        m = Image.new("L", self.im.size, 0)
        ImageDraw.Draw(m).polygon([(x * S, y * S) for x, y in pts], fill=255)
        self.im.paste(Image.alpha_composite(self.im, q.im), (0, 0), m)
        self.d = ImageDraw.Draw(self.im)

    def out(self, blur=0):
        im = self.im.filter(ImageFilter.GaussianBlur(blur * S)) if blur else self.im
        return im.resize((W, H), Image.LANCZOS)


def dense(a, b, n=120):
    return [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n + 1)]


def mouth(g, kind):
    p, lip = Pen(), Pen()
    x, y, w = g["mx"], g["my"], g["w"]
    if kind == "laugh":
        a, b = (x - 35 * w, y - 7), (x + 35 * w, y - 7)
        top = bez([a, (x - 14 * w, y + 3), (x + 14 * w, y + 3), b])
        low = bez([b, (x + 24 * w, y + 32), (x - 24 * w, y + 32), a])
        teeth = 8
    elif kind == "shout":
        a, b = (x - 28 * w, y + 2), (x + 28 * w, y + 2)
        top = bez([a, (x - 22 * w, y - 17), (x + 22 * w, y - 17), b])
        low = bez([b, (x + 30 * w, y + 34), (x - 30 * w, y + 34), a])
        teeth = 7
    elif kind == "gasp":
        a, b = (x - 12 * w, y + 3), (x + 12 * w, y + 3)
        top = bez([a, (x - 11 * w, y - 12), (x + 11 * w, y - 12), b])
        low = bez([b, (x + 13 * w, y + 24), (x - 13 * w, y + 24), a])
        teeth = 0
    elif kind == "sob":
        a, b = (x - 27 * w, y + 9), (x + 27 * w, y + 9)
        top = bez([a, (x - 24 * w, y - 13), (x - 6 * w, y + 2), (x + 6 * w, y - 8), (x + 24 * w, y - 6), b])
        low = bez([b, (x + 16 * w, y + 21), (x, y + 13), (x - 16 * w, y + 21), a])
        teeth = 4
    else:   # grit
        a, b = (x - 31 * w, y + 5), (x + 31 * w, y + 5)
        top = bez([a, (x - 26 * w, y - 10), (x + 26 * w, y - 10), b])
        low = bez([b, (x + 27 * w, y + 16), (x - 27 * w, y + 16), a])
        teeth = 99
    shape = top + low
    mid_low = min(range(len(low)), key=lambda i: -low[i][1])
    # lips: a soft band around the opening
    lip.line([(q[0], q[1] - 1.5) for q in top], (255, 255, 255, 255), 5.0, 1.6)
    lip.line([(q[0], q[1] + 1.8) for q in low], (255, 255, 255, 255), 6.5, 1.6)
    p.line([(q[0], q[1] - 1.0) for q in top], (222, 150, 138, 255), 4.0, 1.6)
    p.line([(q[0], q[1] + 1.4) for q in low], (222, 150, 138, 255), 5.0, 1.6)
    p.poly(shape, DEEP)

    def inside(q):
        if teeth == 99:
            q.poly(shape, TEETH)
            for i in range(-3, 4):
                tx = x + i * 8.6 * w
                q.line(dense((tx, y - 8), (tx + i * 0.12, y + 14)), (196, 172, 172, 255), 0.9)
            q.line([(t[0], (t[1] + 1.0)) for t in dense((a[0], y + 3.6), (b[0], y + 3.6))], (120, 80, 84, 255), 1.3)
            return
        if kind != "gasp":
            ty = low[mid_low][1]
            q.poly(bez([(x - 24 * w, ty + 2), (x - 16 * w, ty - 13), (x + 16 * w, ty - 13), (x + 24 * w, ty + 2)]), TONGUE)
        if teeth:
            q.poly([(t[0], t[1] - 2) for t in top] + [(t[0], t[1] + teeth) for t in reversed(top)], TEETH)
            q.line([(t[0], t[1] + teeth) for t in top], (150, 110, 114, 255), 0.9)
        if kind == "shout":
            q.poly([(t[0], t[1] + 2) for t in low] + [(t[0], t[1] - 5) for t in reversed(low)], TEETH)
            q.line([(t[0], t[1] - 5) for t in low], (150, 110, 114, 255), 0.9)
    p.clip(shape, inside)
    p.line(top, INK, 3.0, 2.0)
    p.line(low, INK, 2.2, 1.6)
    for q, s in ((a, -1), (b, 1)):   # the corners of the mouth
        k = -1 if kind in ("laugh",) else 1
        p.line(bez([q, (q[0] + s * 3, q[1] + k * 2), (q[0] + s * 4.5, q[1] + k * 5)]), INK, 1.8, 1.0)
    p.line(bez([(x - 9 * w, low[mid_low][1] + 8), (x, low[mid_low][1] + 11), (x + 9 * w, low[mid_low][1] + 8)]), SHADE, 2.6, 0.8)
    return p.out(), lip.out(0.4)


def extras(g):
    out = {}
    (lx, ly), (rx, ry) = g["eyes"]
    # tears that run down: from under the middle of both eyes over the cheek
    p = Pen()
    for ex, s in ((lx - 4, -1), (rx + 4, 1)):
        y0 = ly + 12
        left = bez([(ex - 3.6, y0), (ex - 4.4 + s * 1, y0 + 34), (ex - 2.6 + s * 5, y0 + 66), (ex - 4.6 + s * 9, y0 + 104)])
        right = bez([(ex + 3.6, y0), (ex + 3.8 + s * 1, y0 + 34), (ex + 3.6 + s * 5, y0 + 66), (ex + 4 + s * 9, y0 + 104)])
        end = left[-1], right[-1]
        drop = bez([end[1], (end[1][0] + 2, end[1][1] + 13), (end[0][0] - 2, end[0][1] + 13), end[0]])
        shape = left + list(reversed(right)) + []
        p.poly(left + drop[::-1] + right[::-1], (188, 222, 244, 205))
        p.line(left, (120, 160, 196, 230), 1.4, 0.8); p.line(right, (120, 160, 196, 230), 1.4, 0.8); p.line(drop, (120, 160, 196, 230), 1.6)
        p.line([(q[0] + 2.4, q[1]) for q in left[20:]], (255, 255, 255, 235), 1.8, 0.8)
    out["tears"] = p.out()
    # tears that stand in the eyes
    p = Pen()
    for ex, s in ((lx, -1), (rx, 1)):
        base = bez([(ex - 26, ly + 5), (ex - 10, ly + 15), (ex + 10, ly + 15), (ex + 26, ly + 5)])
        p.poly(base + [(q[0], q[1] - 5.5) for q in reversed(base)], (206, 232, 250, 190))
        p.line([(q[0], q[1] - 4.6) for q in base[18:-18]], (255, 255, 255, 240), 2.0, 0.6)
        cx = ex + s * 24
        p.poly(bez([(cx, ly + 3), (cx + 6, ly + 14), (cx - 6, ly + 14), (cx, ly + 3)]), (206, 232, 250, 235))
        p.line(bez([(cx, ly + 3), (cx + 6, ly + 14), (cx - 6, ly + 14), (cx, ly + 3)]), (120, 160, 196, 220), 1.0)
    out["well"] = p.out()
    # one drop of cold sweat
    p = Pen()
    tx, ty = g["temple"]
    for dx, dy, k in ((0, 0, 1.0), (-176 if g["mx"] == 320 else -186, -128, 0.7)):
        sh = bez([(tx + dx, ty + dy - 16 * k), (tx + dx + 11 * k, ty + dy + 8 * k), (tx + dx - 11 * k, ty + dy + 8 * k), (tx + dx, ty + dy - 16 * k)])
        p.poly(sh, (198, 228, 246, 225)); p.line(sh, (104, 142, 178, 240), 1.6)
        p.line(bez([(tx + dx - 3 * k, ty + dy + 1), (tx + dx - 3 * k, ty + dy + 4)]), (255, 255, 255, 255), 2.0)
    out["sweat"] = p.out()
    # lines of anger between the brows
    p = Pen()
    bx, by = g["brow"]
    for s in (-1, 1):
        p.line(bez([(bx + s * 9, by - 15), (bx + s * 5, by - 4), (bx + s * 8, by + 9)]), (128, 70, 62, 225), 2.2, 0.8)
        p.line(bez([(bx + s * 17, by - 10), (bx + s * 13, by - 3), (bx + s * 15, by + 4)]), (128, 70, 62, 150), 1.6, 0.6)
    p.line(bez([(bx - 12, by + 27), (bx, by + 24), (bx + 12, by + 27)]), (128, 70, 62, 130), 1.6, 0.6)
    out["frown"] = p.out()
    # lines of worry over the brows
    p = Pen()
    for i, k in enumerate((1.0, 0.7)):
        yy = by - 34 - i * 13
        p.line(bez([(bx - 30 * k, yy + 3), (bx - 10, yy - 4), (bx + 10, yy - 4), (bx + 30 * k, yy + 3)]), (150, 92, 80, 150), 1.8, 0.6)
    out["worry"] = p.out()
    # blood from the corner of the mouth
    p = Pen()
    x, y, w = g["mx"], g["my"], g["w"]
    a = bez([(x + 27 * w, y - 1), (x + 31 * w, y + 12), (x + 29 * w, y + 26), (x + 32 * w, y + 41)])
    p.line(a, (150, 18, 26, 255), 5.0, 3.0); p.line([(q[0] - 0.8, q[1]) for q in a[26:-26]], (224, 84, 84, 230), 1.4, 0.6)
    ex, ey = a[-1]
    p.d.ellipse([(ex - 3.4) * S, (ey - 3) * S, (ex + 3.4) * S, (ey + 5.4) * S], fill=(150, 18, 26, 255))
    out["blood"] = p.out()
    # blush
    p = Pen()
    for (cx, cy) in g["cheek"]:
        p.d.ellipse([(cx - 34) * S, (cy - 15) * S, (cx + 34) * S, (cy + 15) * S], fill=(238, 110, 104, 120))
    im = Image.new("RGBA", (W, H), (238, 110, 104, 0)); im.putalpha(p.out().getchannel("A").filter(ImageFilter.GaussianBlur(7)))
    q = Pen()
    for (cx, cy) in g["cheek"]:
        for i in range(-2, 3):
            q.line(dense((cx + i * 10 + 4, cy - 7), (cx + i * 10 - 4, cy + 7)), (212, 92, 90, 150), 1.7, 0.8)
    out["blush"] = Image.alpha_composite(im, q.out())
    # the shadow that falls over the eyes of somebody terrible
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    for yy in range(g["top"] - 150, 470):
        t = min(1.0, max(0.0, (470 - yy) / 90.0))
        al = int(150 * t * t * (3 - 2 * t))
        for xx in range(150, 500):
            px[xx, yy] = (38, 30, 58, al)
    out["gloom"] = im
    return out


def main():
    path = os.path.join(ROOT, "project", "data", "faces.json")
    data = json.load(open(path))
    sheet = []
    for gn, g in G.items():
        os.makedirs(os.path.join(ART, gn, "x"), exist_ok=True)
        parts = extras(g)
        for k in ("laugh", "shout", "gasp", "sob", "grit"):
            parts["mouth_" + k], parts["mouth_%s_lip" % k] = mouth(g, k)
        if True:   # the gloom only lies on the face: cut it with the shape of a head
            head = Image.open(os.path.join(ROOT, "art", "people_faces", gn, "face_calm.png")).convert("RGBA").getchannel("A")
            im = parts["gloom"]
            im.putalpha(Image.composite(im.getchannel("A"), Image.new("L", im.size, 0), head))
        rects = {}
        for n, im in parts.items():
            b = im.getbbox()
            im.crop(b).save(os.path.join(ART, gn, "x", n + ".png"))
            rects[n] = [b[0], b[1], b[2] - b[0], b[3] - b[1]]
        data[gn]["_x"] = rects
        if len(sys.argv) > 2:
            f = "gentle" if gn == "female" else "calm"
            for n, im in parts.items():
                if n.endswith("_lip"):
                    continue
                b = Image.new("RGBA", (W, H), (205, 205, 205, 255))
                r = data[gn][f]["rects"]
                for k in ("skin", "white", "iris", "lash", "brow") + (() if n.startswith("mouth") else ("mouth",)):
                    b.alpha_composite(Image.open(os.path.join(ART, gn, "f", "%s_%s.png" % (f, k))), tuple(r[k][:2]))
                b.alpha_composite(im)
                sheet.append(b.crop((170, 290, 480, 600)).convert("RGB"))
    json.dump(data, open(path, "w"), separators=(",", ":"))
    if sheet:
        c = 7
        s = Image.new("RGB", (310 * c, 310 * ((len(sheet) + c - 1) // c)))
        for i, im in enumerate(sheet):
            s.paste(im, (310 * (i % c), 310 * (i // c)))
        s.save(sys.argv[2], quality=90)


main()
