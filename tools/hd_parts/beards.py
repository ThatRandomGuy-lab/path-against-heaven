"""Moustache, goatee and pointed beard, drawn at 1248x1824 in the line of the owner's sheet (the old ones were small and ragged).  beards.py -> cut/ref/beard_<name>.png"""
import numpy as np
from PIL import Image, ImageDraw
import comfy
W, H, AX, S = 1248, 1824, 648, 3; INK = (12, 17, 28, 255); OUT = comfy.RAW + "/cut/ref"
def curve(p, n=40):   # Bezier of any degree
    p = np.array(p, float); t = np.linspace(0, 1, n)[:, None]
    while len(p.shape) == 2 or len(p) > 1:
        if len(p.shape) == 2: p = np.repeat(p[:, None], n, 1)
        if len(p) == 1: break
        p = p[:-1] * (1 - t) + p[1:] * t
    return p[0]
class Pen:
    def __init__(s): s.im = Image.new("RGBA", (W * S, H * S)); s.d = ImageDraw.Draw(s.im)
    def body(s, q, col=(62, 92, 150, 255), w=5):
        q = [(a * S, b * S) for a, b in q]; s.d.polygon(q, fill=col); s.d.line(q + q[:2], fill=INK, width=w * S, joint="curve")
    def hair(s, p, w=2.4, col=(22, 33, 54, 255)):   # a strand, thin at both ends
        c = curve(p); n = len(c)
        for i in range(n - 1): r = w * np.sin(np.pi * (i + .5) / n) * S / 2 + .5; x, y = c[i] * S; u, v = c[i + 1] * S; s.d.line((x, y, u, v), fill=col, width=max(1, int(2 * r)))
    def save(s, n): s.im.resize((W, H), Image.LANCZOS).save(f"{OUT}/beard_{n}.png")
def lip(p):
    for k in (-1, 1):
        X = lambda *q: [(AX + k * a, b) for a, b in q]
        p.body(np.vstack([curve(X((7, 992), (48, 978), (100, 1004), (134, 1064))), curve(X((134, 1064), (92, 1030), (52, 1022), (7, 1012)))]).tolist(), w=4)
        for a in (0, 1, 2): p.hair(X((14 + a * 16, 995 + a * 2), (56 + a * 12, 996 + a * 6), (100 + a * 6, 1026 + a * 3)), 2.2)
        p.hair(X((26, 990), (62, 986), (92, 1006)), 2.6, (108, 150, 226, 255))
def chin(p, top, wide, low):
    m = (top + low) / 2
    for k in (-1, 1): pass
    r = lambda k: curve([(AX, top), (AX + k * wide * .5, top + 14), (AX + k * wide * 1.25, m), (AX + k * wide * .45, low - 30), (AX, low)])
    p.body(np.vstack([r(1), r(-1)[::-1]]).tolist(), w=5)
    for a in np.linspace(-.7, .7, 7): p.hair([(AX + a * wide * .5, top + 16), (AX + a * wide * 1.1, m), (AX + a * wide * .3, low - 14)], 2.8)
    p.hair([(AX - wide * .2, top + 26), (AX - wide * .45, m - 10), (AX - wide * .2, m + 26)], 3.4, (108, 150, 226, 255))
if __name__ == "__main__":
    p = Pen(); lip(p); p.save("moustache"); p = Pen(); lip(p); chin(p, 1112, 40, 1246); p.save("goatee"); p = Pen(); chin(p, 1112, 46, 1300); p.save("fang")
