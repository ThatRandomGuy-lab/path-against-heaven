"""New hairstyles, clothes and faces for the people kit, twice as large as the old ones. Run from the repo root with a
Python that has numpy, scipy and Pillow:  people.py guides | paint [names] | cut [names] | sheet
Guides are drawn in 832x1216 over the approved heads (art/people_faces), so every part fits every face."""
import os, sys, numpy as np
from math import sin as math_sin
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import comfy
R = comfy.ROOT; RAW = comfy.RAW; G = os.path.join(comfy.RAW, "guides"); W, H = 832, 1216
GREEN = (60, 214, 64); C, DK, INK, LT = (52, 98, 186), (32, 60, 120), (16, 18, 30), (104, 152, 232)
GOLD, SILVER, WHITE, RED, JADE = (214, 170, 74), (208, 214, 226), (238, 238, 240), (190, 42, 46), (96, 190, 150)
AX = {"f": 424, "m": 434}; KIT = {"f": "female", "m": "male"}
S = 2   # guides are drawn at twice the size and made smaller: smooth lines

def curve(p, closed=True, n=10):
    """a soft line through the points (Catmull-Rom)"""
    p = [np.array(q, float) for q in p]; m = len(p); out = []
    for i in range(m if closed else m - 1):
        a, b, c, d = (p[(i + k) % m] if closed else p[min(max(i + k, 0), m - 1)] for k in (-1, 0, 1, 2))
        for t in np.linspace(0, 1, n, endpoint=False):
            out.append(tuple(S * .5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return out if closed else out + [tuple(p[-1] * S)]

class Pen:
    def __init__(s, g, hair="", robe="scholar", face="calm"):
        s.g, s.ax = g, AX[g]; s.im = Image.new("RGB", (W * S, H * S), GREEN); s.hair, s.robe, s.face = hair, robe, face
        s.d = ImageDraw.Draw(s.im); s.orn = Image.new("L", (W, H), 0)
    def put(s, path):
        if os.path.exists(path): q = Image.open(path).convert("RGBA").resize((W * S, H * S), Image.LANCZOS); s.im.paste(q, (0, 0), q)
    def head(s):
        k = KIT[s.g]; A = f"{R}/project/art/people/{k}/"
        if s.hair: s.put(A + f"hair_{s.hair}_back.png")
        s.put(f"{R}/art/people_faces/{k}/face_{s.face}.png"); s.put(A + f"robe_{s.robe}.png")
        if s.hair: s.put(A + f"hair_{s.hair}.png")
        s.d = ImageDraw.Draw(s.im); return s
    def shape(s, p, c=C, w=5):
        q = curve(p); s.d.polygon(q, fill=c); s.d.line(q + [q[0]], fill=INK, width=w * S, joint="curve"); return s
    def both(s, p, c=C, w=5): s.shape(p, c, w); return s.shape([(2 * s.ax - x, y) for x, y in p], c, w)
    def strands(s, ls, c=DK, w=4, mirror=False):
        for l in ls:
            for q in ([l, [(2 * s.ax - x, y) for x, y in l]] if mirror else [l]): s.d.line(curve(q, False), fill=c, width=w * S, joint="curve")
        return s
    def ornament(s, p, c, w=4):
        s.shape(p, c, w); ImageDraw.Draw(s.orn).polygon([(x / S, y / S) for x, y in curve(p)], fill=255); return s
    def bar(s, a, b, c, t=8):
        for col, k in ((INK, t + 7), (c, t)): s.d.line([(a[0] * S, a[1] * S), (b[0] * S, b[1] * S)], fill=col, width=k * S)
        ImageDraw.Draw(s.orn).line([a, b], fill=255, width=t + 9); return s
    def dot(s, x, y, r, c): return s.ornament([(x - r, y), (x, y - r), (x + r, y), (x, y + r)], c, 3)
    def save(s, name):
        s.im.resize((W, H), Image.LANCZOS).save(f"{G}/{name}.png"); s.orn.save(f"{G}/{name}_orn.png")

CAP = {"f": [(0, 134), (-96, 146), (-170, 200), (-214, 290), (-230, 400), (-226, 520), (-206, 590), (-190, 500), (-178, 420), (-140, 352), (-70, 312), (0, 300)],
       "m": [(0, 150), (-100, 160), (-178, 214), (-222, 300), (-238, 410), (-234, 520), (-214, 580), (-200, 490), (-186, 410), (-150, 346), (-76, 312), (0, 304)]}
def cap(p):
    q = CAP[p.g]; p.shape([(p.ax + x, y) for x, y in q] + [(p.ax - x, y) for x, y in q[::-1][1:-1]])
    return p.strands([[(p.ax - 30, 160), (p.ax - 60, 230), (p.ax - 90, 310)], [(p.ax - 80, 170), (p.ax - 150, 260), (p.ax - 190, 400)]], mirror=True)
def curtain(p, y=1040, w=290, top=230):
    """long hair behind the head; drawn before the head"""
    a = p.ax; p.shape([(a, top - 60), (a - 190, top + 20), (a - 236, 480), (a - w + 14, 780), (a - w, y - 40), (a - w + 60, y), (a - 120, y - 20), (a, y - 30), (a + 120, y - 20), (a + w - 60, y), (a + w, y - 40), (a + w - 14, 780), (a + 236, 480), (a + 190, top + 20)], DK)
    return p

# ---------------------------------------------------------------- hair
def f_fallen_cloud():   # 堕马髻: a heavy loop of hair that hangs to one side, gold comb, one long lock
    p = Pen("f").head(); cap(p); a = p.ax
    p.shape([(a - 10, 150), (a + 70, 70), (a + 180, 60), (a + 262, 130), (a + 290, 240), (a + 262, 340), (a + 214, 330), (a + 190, 250), (a + 120, 190), (a + 40, 176)])
    p.strands([[(a + 20, 140), (a + 120, 90), (a + 220, 150), (a + 250, 280)], [(a + 60, 160), (a + 150, 140), (a + 214, 220), (a + 232, 310)]])
    p.shape([(a - 206, 400), (a - 226, 560), (a - 236, 760), (a - 226, 940), (a - 200, 1060), (a - 186, 920), (a - 176, 740), (a - 184, 560), (a - 180, 440)]); p.strands([[(a - 204, 480), (a - 212, 700), (a - 204, 960)]])
    p.ornament([(a + 28, 186), (a + 60, 128), (a + 116, 104), (a + 164, 120), (a + 150, 146), (a + 100, 150), (a + 62, 190)], GOLD); p.dot(a + 76, 140, 10, RED); p.dot(a + 118, 124, 10, RED)
    p.bar((a + 180, 176), (a + 316, 120), GOLD, 7); p.dot(a + 318, 118, 14, JADE); p.save("f_fallen_cloud")
def f_phoenix_tail():   # a high tail behind a small phoenix crown, two long locks in front
    p = Pen("f"); a = p.ax; p.shape([(a + 10, 40), (a + 150, 40), (a + 260, 150), (a + 310, 380), (a + 318, 640), (a + 292, 900), (a + 240, 1060), (a + 226, 860), (a + 236, 600), (a + 200, 340), (a + 120, 190)]).strands([[(a + 120, 80), (a + 240, 260), (a + 276, 560), (a + 262, 900)], [(a + 90, 110), (a + 210, 330), (a + 250, 620)]])
    p.head(); cap(p); p.shape([(a - 44, 150), (a - 60, 90), (a - 20, 40), (a + 40, 36), (a + 74, 90), (a + 46, 150)])
    p.both([(a - 196, 380), (a - 214, 540), (a - 222, 720), (a - 208, 900), (a - 190, 740), (a - 184, 560), (a - 172, 430)]).strands([[(a - 196, 470), (a - 204, 640), (a - 204, 800)]], mirror=True)
    p.ornament([(a - 76, 176), (a - 96, 126), (a - 58, 138), (a - 44, 96), (a - 18, 124), (a, 70), (a + 18, 124), (a + 44, 96), (a + 58, 138), (a + 96, 126), (a + 76, 176), (a, 190)], GOLD); p.dot(a, 140, 13, RED); p.save("f_phoenix_tail")
def f_silk_fall():   # parted at the side, all of it over one shoulder, silver leaves
    p = Pen("f"); curtain(p, 940, 262); p.head(); a = p.ax; cap(p)
    p.shape([(a - 70, 146), (a - 170, 210), (a - 214, 320), (a - 222, 480), (a - 206, 600), (a - 190, 470), (a - 150, 370), (a - 90, 300), (a - 60, 230)])
    p.shape([(a - 70, 146), (a + 60, 136), (a + 170, 200), (a + 226, 330), (a + 244, 520), (a + 262, 740), (a + 256, 960), (a + 206, 1130), (a + 150, 1160), (a + 130, 1010), (a + 160, 820), (a + 180, 640), (a + 184, 480), (a + 140, 370), (a + 40, 290), (a - 50, 240)])
    p.strands([[(a - 30, 180), (a + 110, 250), (a + 200, 420), (a + 220, 700), (a + 200, 1000)], [(a - 20, 210), (a + 90, 290), (a + 190, 480), (a + 194, 760), (a + 168, 1060)], [(a + 20, 160), (a + 180, 260), (a + 232, 560), (a + 236, 900)]])
    for x, y in ((a + 150, 236), (a + 186, 280), (a + 208, 334)): p.ornament([(x - 26, y + 6), (x, y - 22), (x + 26, y - 10), (x + 4, y + 18)], SILVER)
    p.save("f_silk_fall")
def f_short_crop():   # cut to the chin for the road, red headband
    p = Pen("f"); a = p.ax; p.shape([(a, 150), (a - 180, 220), (a - 240, 440), (a - 246, 640), (a - 214, 770), (a - 120, 760), (a, 700), (a + 120, 760), (a + 214, 770), (a + 246, 640), (a + 240, 440), (a + 180, 220)], DK); p.head(); cap(p)
    p.both([(a - 170, 250), (a - 226, 370), (a - 246, 540), (a - 244, 690), (a - 206, 780), (a - 168, 742), (a - 180, 620), (a - 186, 500), (a - 160, 390)]).strands([[(a - 200, 360), (a - 222, 540), (a - 210, 720)]], mirror=True)
    p.shape([(a - 20, 250), (a - 110, 290), (a - 160, 400), (a - 120, 440), (a - 80, 370), (a - 30, 340), (a + 10, 420), (a + 60, 350), (a + 120, 430), (a + 158, 400), (a + 110, 290), (a + 30, 250)])
    p.ornament([(a - 222, 330), (a - 150, 256), (a, 226), (a + 150, 256), (a + 222, 330), (a + 214, 368), (a + 140, 292), (a, 262), (a - 140, 292), (a - 214, 368)], RED); p.save("f_short_crop")
def m_ribbon_knot():   # a scholar's knot with two long white ribbons
    p = Pen("m"); a = p.ax; curtain(p, 880, 246); p.head(); cap(p); p.shape([(a - 60, 160), (a - 72, 92), (a - 34, 36), (a + 34, 36), (a + 72, 92), (a + 60, 160)]).strands([[(a - 30, 150), (a - 20, 50)], [(a + 30, 150), (a + 20, 50)]])
    p.both([(a - 188, 340), (a - 226, 480), (a - 232, 640), (a - 214, 800), (a - 198, 650), (a - 200, 500), (a - 172, 400)])
    for s in (-1, 1): p.ornament([(a + s * 56, 132), (a + s * 150, 110), (a + s * 236, 210), (a + s * 268, 400), (a + s * 286, 640), (a + s * 256, 650), (a + s * 236, 420), (a + s * 206, 240), (a + s * 136, 146), (a + s * 60, 158)], WHITE)
    p.ornament([(a - 70, 128), (a, 118), (a + 70, 128), (a + 70, 160), (a, 152), (a - 70, 160)], WHITE); p.save("m_ribbon_knot")
def m_parted_long():   # parted in the middle, long, a thin silver band
    p = Pen("m"); a = p.ax; curtain(p, 1090, 312); p.head(); cap(p)
    p.both([(a, 152), (a - 110, 170), (a - 196, 260), (a - 232, 400), (a - 246, 620), (a - 262, 860), (a - 236, 1060), (a - 190, 1010), (a - 186, 800), (a - 200, 600), (a - 184, 460), (a - 130, 400), (a - 60, 320), (a - 8, 230)])
    p.strands([[(a - 20, 180), (a - 130, 280), (a - 200, 450), (a - 222, 700), (a - 218, 960)], [(a - 14, 210), (a - 100, 320), (a - 170, 420)], [(a - 60, 170), (a - 190, 310), (a - 232, 560), (a - 242, 860)]], mirror=True)
    p.ornament([(a - 214, 306), (a - 120, 236), (a, 208), (a + 120, 236), (a + 214, 306), (a + 210, 324), (a + 118, 254), (a, 226), (a - 118, 254), (a - 210, 324)], SILVER); p.ornament([(a, 200), (a + 20, 226), (a, 256), (a - 20, 226)], JADE); p.save("m_parted_long")
def m_one_shoulder():   # tied low, over the left shoulder, dark cord
    p = Pen("m").head(); a = p.ax; cap(p)
    p.shape([(a + 20, 156), (a - 120, 170), (a - 214, 290), (a - 244, 450), (a - 236, 640), (a - 210, 700), (a - 206, 540), (a - 186, 430), (a - 110, 340), (a - 20, 250)])
    p.shape([(a + 20, 156), (a + 140, 180), (a + 222, 300), (a + 246, 460), (a + 238, 640), (a + 218, 760), (a + 196, 700), (a + 208, 540), (a + 186, 420), (a + 110, 330)])
    p.shape([(a + 200, 740), (a + 246, 760), (a + 268, 860), (a + 262, 1000), (a + 222, 1150), (a + 180, 1190), (a + 160, 1060), (a + 176, 900), (a + 176, 790)]).strands([[(a + 210, 780), (a + 232, 920), (a + 204, 1120)], [(a - 10, 190), (a - 130, 280), (a - 214, 470)], [(a + 50, 190), (a + 160, 290), (a + 222, 480), (a + 220, 640)]])
    p.ornament([(a + 176, 744), (a + 250, 744), (a + 254, 786), (a + 176, 790)], (60, 40, 44)); p.save("m_one_shoulder")
def m_swept_short():   # short and swept back, loose strands
    p = Pen("m").head(); a = p.ax
    p.shape([(a - 230, 540), (a - 246, 420), (a - 232, 300), (a - 180, 190), (a - 90, 120), (a + 20, 96), (a + 120, 112), (a + 210, 180), (a + 262, 160), (a + 246, 260), (a + 272, 300), (a + 248, 420), (a + 228, 540), (a + 200, 440), (a + 176, 370), (a + 90, 310), (a - 20, 296), (a - 120, 320), (a - 186, 390), (a - 206, 450)])
    p.shape([(a - 60, 250), (a - 120, 330), (a - 130, 430), (a - 96, 380), (a - 50, 330), (a - 10, 290)]).strands([[(a - 170, 350), (a - 120, 220), (a, 150), (a + 130, 160)], [(a - 90, 310), (a - 20, 220), (a + 110, 190), (a + 210, 230)], [(a + 10, 290), (a + 100, 240), (a + 220, 300)]]); p.save("m_swept_short")
def sweep(p):   # the front of a half-up style: hair combed back, two long locks before the ears
    a = p.ax; cap(p); return p.both([(a - 186, 330), (a - 226, 460), (a - 236, 640), (a - 226, 840), (a - 200, 960), (a - 190, 800), (a - 200, 620), (a - 196, 480), (a - 168, 390)]).strands([[(a - 200, 420), (a - 216, 620), (a - 206, 840)]], mirror=True)
def knot(p): a = p.ax; return p.shape([(a - 54, 160), (a - 66, 100), (a - 30, 56), (a + 30, 56), (a + 66, 100), (a + 54, 160)])
def crown(p, pts, c, gem, y=140):
    """a chinese guan: a narrow openwork cap that holds the topknot, with a long pin pushed through it"""
    a = p.ax; dark = tuple(int(v * .62) for v in c)
    for s in (-1, 1):
        for w, h in ((78, 62), (56, 30)): p.shape([(a + s * 20, 158), (a + s * w, 150), (a + s * (w + 16), h + 44), (a + s * (w - 6), h), (a + s * (w - 26), h + 30), (a + s * 16, h + 40)], c if w > 60 else dark, 4)
    p.shape([(a - 34, 160), (a - 44, 96), (a - 20, 58), (a, 14), (a + 20, 58), (a + 44, 96), (a + 34, 160)], c, 5)
    p.strands([[(a - 22, 140), (a - 26, 96), (a, 48)], [(a + 22, 140), (a + 26, 96), (a, 48)]], dark, 4)
    p.bar((a - 150, 134), (a + 150, 134), c, 9); p.dot(a - 154, 134, 13, gem); p.dot(a + 154, 134, 13, gem)
    p.ornament([(a - 74, 148), (a + 74, 148), (a + 82, 176), (a, 186), (a - 82, 176)], c); p.dot(a, 104, 14, gem)
def m_flame_crown():    # white-haired swordsman of the reference: silver openwork like flames
    p = Pen("m"); curtain(p, 1100, 300); p.head(); sweep(p); knot(p); crown(p, [(86, 176), (112, 120), (84, 132), (92, 62), (56, 104), (44, 26), (18, 80), (0, 6)], SILVER, (120, 170, 220)); p.save("m_flame_crown")
def m_heaven_crown():   # tall golden crown with kingfisher blue and strings of beads
    p = Pen("m"); curtain(p, 1060, 286); p.head(); sweep(p); knot(p); crown(p, [(100, 184), (134, 140), (120, 84), (92, 104), (84, 40), (52, 70), (36, 14), (0, 4)], GOLD, JADE); a = p.ax
    for s in (-1, 1):
        p.dot(a + s * 60, 110, 13, (40, 140, 160))
        for i in range(9): p.dot(a + s * (150 + i * 8), 190 + i * 30, 8, (GOLD, (40, 150, 150), RED)[i % 3])
    p.save("m_heaven_crown")
def m_gold_clasp():     # a demonic lord: loose dark waves, a golden clasp at the back of the head
    p = Pen("m"); curtain(p, 1120, 318); p.head(); a = p.ax; cap(p)
    p.shape([(a + 10, 148), (a - 120, 170), (a - 212, 280), (a - 246, 450), (a - 240, 640), (a - 262, 860), (a - 220, 1010), (a - 204, 820), (a - 190, 640), (a - 200, 500), (a - 150, 420), (a - 120, 470), (a - 104, 380), (a - 40, 280)])
    p.shape([(a + 10, 148), (a + 130, 172), (a + 216, 290), (a + 244, 460), (a + 236, 650), (a + 260, 880), (a + 226, 1030), (a + 200, 840), (a + 192, 620), (a + 198, 480), (a + 130, 370), (a + 60, 260)]); p.strands([[(a - 20, 190), (a - 140, 300), (a - 210, 520), (a - 214, 800)], [(a + 40, 190), (a + 160, 300), (a + 214, 520), (a + 216, 800)]])
    knot(p); p.shape([(a - 50, 74), (a - 84, 30), (a - 40, 10), (a, 34), (a + 46, 8), (a + 82, 34), (a + 50, 74)]); p.ornament([(a - 62, 150), (a - 54, 74), (a - 26, 88), (a, 64), (a + 26, 88), (a + 54, 74), (a + 62, 150), (a, 166)], GOLD); p.dot(a, 118, 17, RED)
    p.bar((a - 140, 112), (a - 60, 112), GOLD, 8); p.bar((a + 60, 112), (a + 140, 112), GOLD, 8); p.save("m_gold_clasp")
def m_horn_crown():     # an old devil's black iron crown, hair to the waist
    p = Pen("m"); curtain(p, 1130, 326); p.head(); sweep(p); knot(p); crown(p, [(96, 184), (150, 130), (170, 40), (120, 96), (76, 110), (60, 50), (26, 92), (0, 20)], (92, 94, 108), RED); p.save("m_horn_crown")
def f_red_braids():     # a sword maiden: bangs, a high knot, two thin braids with red cord, red flowers
    p = Pen("f"); curtain(p, 1000, 262); p.head(); a = p.ax; cap(p)
    p.shape([(a - 16, 236), (a - 110, 270), (a - 168, 390), (a - 130, 436), (a - 90, 400), (a - 50, 440), (a - 6, 408), (a + 40, 440), (a + 86, 400), (a + 128, 436), (a + 166, 390), (a + 110, 270), (a + 20, 236)]).strands([[(a - 20, 256), (a - 70, 330), (a - 90, 400)], [(a + 20, 256), (a + 70, 330), (a + 86, 400)]])
    p.shape([(a - 70, 150), (a - 84, 90), (a - 30, 48), (a + 30, 48), (a + 84, 90), (a + 70, 150)])
    for s in (-1, 1):
        for i in range(11): x, y = a + s * (206 + 5 * math_sin(i)), 440 + i * 56; p.shape([(x - 20, y), (x, y - 26), (x + 20, y), (x + 15, y + 30), (x, y + 42), (x - 15, y + 30)])
        for y in (560, 780, 1030): p.ornament([(a + s * 206 - 20, y), (a + s * 206 + 20, y), (a + s * 206 + 20, y + 16), (a + s * 206 - 20, y + 16)], RED, 3)
        for x, y in ((110, 150), (146, 180), (120, 196)): p.dot(a + s * x, y, 22, RED); p.dot(a + s * x, y, 7, GOLD)
    p.save("f_red_braids")
def f_ink_pin():        # a high coiled bun with one black pin, the rest long and straight
    p = Pen("f"); curtain(p, 1100, 282); p.head(); a = p.ax; sweep(p); p.shape([(a - 74, 160), (a - 104, 100), (a - 70, 44), (a, 22), (a + 70, 44), (a + 104, 100), (a + 74, 160)]).strands([[(a - 80, 120), (a - 20, 60), (a + 60, 80)], [(a - 60, 150), (a + 10, 100), (a + 84, 120)]]); p.bar((a - 150, 120), (a + 160, 66), (70, 62, 66), 9); p.dot(a + 164, 64, 15, JADE); p.save("f_ink_pin")
def f_empress():        # wide loops of hair with a golden phoenix and strings of pearls
    p = Pen("f"); curtain(p, 1060, 272); p.head(); a = p.ax; cap(p); p.both([(a - 40, 156), (a - 90, 60), (a - 190, 40), (a - 266, 110), (a - 270, 220), (a - 222, 280), (a - 190, 200), (a - 130, 160)]).strands([[(a - 90, 110), (a - 190, 90), (a - 240, 200)]], mirror=True)
    crown(p, [(90, 190), (150, 150), (170, 90), (110, 112), (84, 50), (52, 94), (30, 24), (0, 10)], GOLD, RED)
    for s in (-1, 1):
        p.dot(a + s * 226, 176, 20, GOLD)
        for i in range(9): p.dot(a + s * 236, 210 + i * 26, 8, WHITE if i % 3 else RED)
    p.save("f_empress")
HAIR = {
 "m_flame_crown": "(long solid blue hair, half-up, small ornate silver filigree chinese guan hair crown with cloud shaped leaves around the topknot, long silver hairpin through it:1.3)",
 "m_heaven_crown": "(long solid blue hair, half-up, small ornate golden filigree chinese guan hair crown with turquoise inlay around the topknot, long golden hairpin through it, hanging strings of beads:1.3)",
 "m_gold_clasp": "(long loose wavy solid blue hair, some strands over the forehead, high topknot held by an ornate golden hair cuff with a ruby and a golden hairpin through it:1.3)",
 "m_horn_crown": "(very long straight solid blue hair, half-up, small black iron chinese guan hair crown with cloud shapes around the topknot, long black hairpin through it, red gem:1.3)",
 "f_red_braids": "(solid blue hair with bangs, high bun, two long thin braids tied with red cord, red flower hair ornaments:1.3)",
 "f_ink_pin": "(very long straight solid blue hair, half-up in a high coiled bun, a single dark wooden hairpin with a jade bead:1.3)",
 "f_empress": "(solid blue hair in wide elaborate looped buns, ornate golden phoenix crown, golden hairpins with strings of pearls:1.3)",
 "f_fallen_cloud": "(solid blue hair swept to one side in a big heavy looped side bun, plain curved golden hair comb with two round rubies, golden hairpin with jade bead, one long loose lock over the shoulder:1.25)",
 "f_phoenix_tail": "(solid blue hair in a very long high ponytail, small golden phoenix crown with a red gem, two long straight sidelocks:1.25)",
 "f_silk_fall": "(very long silky straight solid blue hair, side part, all hair falling over one shoulder, silver leaf hair ornaments:1.25)",
 "f_short_crop": "(short chin-length solid blue hair, bangs, red cloth headband:1.25)",
 "m_ribbon_knot": "(solid blue hair in a neat scholar topknot tied with two long flowing white ribbons, half-up long hair:1.25)",
 "m_parted_long": "(very long straight solid blue hair parted in the middle, thin silver circlet with a jade on the forehead:1.25)",
 "m_one_shoulder": "(long solid blue hair tied low with a dark cord, lying over one shoulder, loose strands:1.25)",
 "m_swept_short": "(short solid blue hair swept back, messy loose strands, clean hairline:1.25)"}
# ---------------------------------------------------------------- clothes (over a head whose hair ends above the collar)
BARE = {"f": "cloud_bun", "m": "topknot"}; PALE, SHADE, STEEL, LEATHER = (226, 220, 208), (190, 182, 170), (150, 160, 178), (120, 78, 48)
def body(g):
    p = Pen(g, BARE[g], "village").head(); a = p.ax; t = 1000 if g == "f" else 980
    p.shape([(a - 104, 860), (a - 200, 920), (a - 340, 964), (a - 470, 1060), (a - 520, 1300), (a + 520, 1300), (a + 470, 1060), (a + 340, 964), (a + 200, 920), (a + 104, 860), (a + 60, 930), (a, t), (a - 60, 930)], PALE); return p
def lapels(p, c, w=64, foot=1240):
    a = p.ax; p.shape([(a + 100, 850), (a + 100 + w, 880), (a + 60, 1040), (a - 90, foot), (a - 90 - w, foot), (a + 10, 1010)], c); return p.shape([(a - 100, 850), (a - 100 - w, 880), (a - 50, 1040), (a + 90, foot), (a + 90 + w, foot), (a - 6, 1000)], c)
def rf_dancer():
    p = body("f"); lapels(p, (206, 150, 160), 40); a = p.ax
    p.both([(a - 180, 920), (a - 330, 950), (a - 450, 1040), (a - 480, 1240), (a - 330, 1260), (a - 290, 1100), (a - 210, 1010)], (240, 226, 226)); p.strands([[(a - 300, 980), (a - 380, 1080), (a - 400, 1220)]], (200, 170, 176), mirror=True)
    p.shape([(a - 120, 900), (a, 990), (a + 120, 900), (a + 90, 980), (a, 1050), (a - 90, 980)], GOLD); p.dot(a, 1034, 18, RED); p.save("rf_dancer")
def rf_physician():
    p = body("f"); lapels(p, (112, 150, 128)); a = p.ax; p.shape([(a + 170, 900), (a + 214, 916), (a - 130, 1260), (a - 190, 1260)], LEATHER); p.shape([(a - 250, 1130), (a - 130, 1120), (a - 110, 1230), (a - 260, 1240)], LEATHER); p.save("rf_physician")
def plates(p, x0, n=3, c=STEEL):
    a = p.ax
    for i in range(n): p.both([(a - x0 - i * 44, 930 + i * 46), (a - x0 - 90 - i * 40, 950 + i * 50), (a - x0 - 140 - i * 26, 1010 + i * 60), (a - x0 - 60 - i * 34, 1030 + i * 58), (a - x0 + 10 - i * 40, 990 + i * 52)], c)
def rf_warden():
    p = body("f"); lapels(p, (70, 76, 104), 50); plates(p, 210); a = p.ax; p.shape([(a - 160, 1110), (a, 1080), (a + 160, 1110), (a + 170, 1260), (a - 170, 1260)], STEEL); p.strands([[(a - 150, 1160), (a, 1132), (a + 150, 1160)]], INK); p.save("rf_warden")
def rm_swordsman():
    p = body("m"); lapels(p, (58, 60, 80), 58); a = p.ax; cape = (104, 112, 138)
    p.shape([(a - 104, 856), (a - 190, 880), (a - 360, 940), (a - 520, 1060), (a - 520, 1290), (a - 250, 1290), (a - 200, 1150), (a - 130, 1040), (a - 70, 960)], cape); p.strands([[(a - 160, 920), (a - 300, 1060), (a - 340, 1250)], [(a - 130, 960), (a - 220, 1090), (a - 270, 1260)], [(a - 230, 920), (a - 400, 1050), (a - 440, 1240)]], (70, 76, 98), 6)
    p.dot(a - 104, 968, 24, SILVER); p.strands([[(a - 80, 972), (a + 40, 1010), (a + 190, 930)]], (70, 46, 34), 9); p.save("rm_swordsman")
def rm_physician():
    p = body("m"); lapels(p, (112, 150, 128)); a = p.ax; p.shape([(a + 170, 900), (a + 214, 916), (a - 130, 1260), (a - 190, 1260)], LEATHER); p.dot(a + 40, 1090, 20, JADE); p.save("rm_physician")
def rm_general():
    p = body("m"); lapels(p, (150, 44, 44), 40, 1120); plates(p, 220, 3, (112, 104, 96)); a = p.ax; p.shape([(a - 180, 1060), (a, 1030), (a + 180, 1060), (a + 200, 1280), (a - 200, 1280)], (112, 104, 96)); p.dot(a, 1090, 30, GOLD); p.strands([[(a - 180, 1130), (a, 1160), (a + 180, 1130)], [(a - 190, 1190), (a, 1214), (a + 190, 1190)]], INK); p.save("rm_general")
ROBE = {
 "rf_dancer": "(pale cream silk dancer's hanfu with layered opaque pale pink silk shawl, rose lapels, golden collar necklace with a ruby:1.3)",
 "rf_physician": "(pale linen travelling physician's hanfu, sage green crossed lapels, brown leather strap with a medicine bag:1.3)",
 "rf_warden": "(pale cloth warrior hanfu with steel blue lamellar shoulder armour and chest plate, dark indigo lapels:1.3)",
 "rm_swordsman": "(ancient chinese wuxia swordsman, pale cloth hanfu with dark crossed lapels, blue-grey cloth cloak draped over one shoulder and pinned with a round silver brooch, leather cord across the chest:1.3)",
 "rm_physician": "(pale linen travelling physician's hanfu, sage green crossed lapels, brown leather strap, jade pendant:1.3)",
 "rm_general": "(ancient chinese general, dark iron lamellar armour over pale cloth robe, layered shoulder plates, dark red collar, golden round chest boss:1.3)"}
# ---------------------------------------------------------------- faces: other brows and mouths on the same head, painted in one go
BROW = {   # half brows from the nose outwards: (distance from the axis, height), thickness inside; mouth: half width, corners up, fullness
 "f_sharp": ([(48, 494), (110, 462), (172, 446)], 15, (44, 0, 9)), "f_rough": ([(44, 486), (100, 468), (170, 474)], 22, (54, 2, 8)),
 "f_sly": ([(54, 478), (112, 450), (176, 458)], 11, (52, 12, 9)), "f_noble": ([(56, 474), (112, 456), (176, 466)], 12, (42, 4, 11)),
 "m_proud": ([(46, 480), (110, 446), (186, 440)], 22, (56, -4, 5)), "m_sly": ([(52, 474), (116, 446), (190, 462)], 16, (66, 13, 5)),
 "m_noble": ([(52, 466), (116, 452), (188, 462)], 18, (54, 3, 6))}
SKULL = {"f": [(0, 142), (-96, 158), (-166, 226), (-194, 330), (-192, 450), (-182, 560), (-152, 652), (-96, 735), (-46, 781), (0, 793)],
         "m": [(0, 136), (-104, 152), (-176, 222), (-206, 330), (-206, 450), (-196, 570), (-168, 662), (-106, 746), (-40, 799), (0, 806)]}
EAR = {"f": [(-182, 494), (-206, 484), (-226, 500), (-226, 540), (-210, 590), (-186, 616), (-170, 600)], "m": [(-196, 500), (-222, 494), (-240, 518), (-238, 566), (-220, 624), (-190, 656), (-172, 636)]}
SKIN, DARKER = {"f": (253, 226, 212), "m": (248, 227, 209)}, {"f": (206, 146, 126), "m": (188, 138, 112)}
def bare(n):
    """a clean bald head over a plain robe; brows, eyes, nose and mouth come from the approved face `n` (gender_id)"""
    g, fid = n[0], n[2:]; new = n in BROW; p = Pen(g); a = p.ax; k = {"f": 96, "m": 107}[g]
    p.shape([(a - k, 700), (a + k, 700), (a + k, 900), (a + 130, 1000), (a, 1080), (a - 130, 1000), (a - k, 900)], DARKER[g])
    p.shape([(a - 108, 858), (a - 200, 920), (a - 340, 964), (a - 470, 1060), (a - 520, 1300), (a + 520, 1300), (a + 470, 1060), (a + 340, 964), (a + 200, 920), (a + 108, 858), (a + 70, 930), (a, 1010), (a - 70, 930)], PALE); p.strands([[(a, 1010), (a - 60, 1120), (a - 130, 1250)]], INK)
    p.both([(a + x, y) for x, y in EAR[g]], SKIN[g]); p.strands([[(a - 212, 516), (a - 214, 548), (a - 200, 584)]], DARKER[g], 7, True)
    p.shape([(a + x, y) for x, y in SKULL[g]] + [(a - x, y) for x, y in SKULL[g][::-1][1:-1]], SKIN[g])
    f = Image.open(f"{R}/art/people_faces/{KIT[g]}/face_{'calm' if new else fid}.png").convert("RGBA").resize((W * S, H * S), Image.LANCZOS); fa = np.asarray(f).astype(np.float32)
    ref = np.median(fa[600 * S:640 * S, (a + 50) * S:(a + 90) * S].reshape(-1, 4), 0)[:3]; fa[..., :3] *= np.array(SKIN[g]) / ref   # one skin for all faces of the kit
    ey = fa[480 * S:600 * S]; gr = ey[..., 1] > np.maximum(ey[..., 0], ey[..., 2]) + 14; ey[gr, :3] = (150, 92, 50)   # old backdrop in the eyes
    m = Image.new("L", f.size, 0); md = ImageDraw.Draw(m); x = {"f": 152, "m": 172}[g]; old = fid.split("_")[-1] in ("mature", "middle", "old", "aged")
    md.polygon([((a + s) * S, y * S) for s, y in ((-118 if old else -x, 350 if old else 446), (118 if old else x, 350 if old else 446), (x, 470), (x, 570), (x - 24, 640), (90, 726), (50, 756), (-50, 756), (-90, 726), (-x + 24, 640), (-x, 570), (-x, 470))], fill=255)
    m = np.minimum(np.asarray(m.filter(ImageFilter.GaussianBlur(9 * S))).astype(np.float32), fa[..., 3]); p.im.paste(Image.fromarray(fa[..., :3].clip(0, 255).astype("uint8")), (0, 0), Image.fromarray(m.astype("uint8"))); p.d = ImageDraw.Draw(p.im)
    if new:
        pts, th, (mw, up, full) = BROW[n]; my = 706 if g == "f" else 700; y0, y1 = (446, 508) if g == "f" else (428, 494)
        for s in (-1, 1): p.d.polygon([((a + s * q) * S, y * S) for q, y in ((22, y0), (176, y0), (176, y1 - 14), (150, y1 - 6), (22, y1))], fill=SKIN[g])
        p.d.ellipse([(a - 92) * S, (my - 26) * S, (a + 92) * S, (my + 34) * S], fill=SKIN[g])
        for s in (-1, 1):
            q = [(a + s * u, y) for u, y in pts]; p.shape([(q[0][0], q[0][1] - th * .5), (q[1][0], q[1][1] - th * .5), q[2], (q[1][0], q[1][1] + th * .5), (q[0][0], q[0][1] + th * .5)], (30, 26, 30), 1)
        lip = (222, 118, 112) if g == "f" else (222, 160, 146); p.shape([(a - mw, my - up), (a - mw * .3, my - full * .8), (a, my - full * .4), (a + mw * .3, my - full * .8), (a + mw, my - up), (a + mw * .5, my + full * 1.3), (a, my + full * 1.9), (a - mw * .5, my + full * 1.3)], lip, 1)
        p.strands([[(a - mw - 4, my - up), (a - mw * .4, my + 2), (a, my + 1), (a + mw * .4, my + 2), (a + mw + 4, my - up)]], (70, 26, 30), 3)
    p.save("face_" + n)
AGES = {"": "", "_mature": "40 years old, faint lines beside the mouth, ", "_middle": "55 years old, wrinkles around eyes and mouth, ", "_old": "80 years old, old, deep wrinkles, grey eyebrows, "}
OLDFACES = [f"{g}_{i}" for g, l in (("f", ("calm", "gentle", "plain", "proud")), ("m", ("calm", "gentle", "rough", "sharp"))) for i in l]
FACE = {
 "f_sharp": "(sharp elegant face, straight slim eyebrows, narrow cool eyes, calm serious expression, thin rose lips:1.2)", "f_rough": "(weathered strong face of a woman who works outdoors, thick natural eyebrows, tanned freckled cheeks, no makeup:1.25)",
 "f_sly": "(sly foxy face, thin arched eyebrows, half-lidded eyes, knowing smirk, glossy lips:1.25)", "f_noble": "(noble aristocratic face, fine arched eyebrows, serene heavy-lidded eyes, small full red lips, light rouge:1.25)",
 "m_proud": "(proud haughty face, strong eyebrows slanting up, high cheekbones, cold eyes, corners of the mouth down:1.25)", "m_sly": "(sly cunning face, thin arched eyebrows, narrow eyes, crooked knowing smile:1.25)",
 "m_noble": "(noble refined scholar in his thirties, long lean adult face, high cheekbones, long straight nose, narrow calm eyes, even elegant eyebrows, dignified expression:1.35)"}
WHO = {"m": "1man, solo, adult man, mature male, 26 years old, smooth clear skin, handsome masculine face, strong jaw, thick neck, broad shoulders, straight thick black eyebrows, brown eyes, ",
       "f": "1woman, solo, adult woman, mature female, 27 years old, smooth clear skin, beautiful calm mature face, defined cheekbones, long lashes, black eyebrows, brown eyes, rose lips, "}
NOT = {"m": "1girl, female, feminine, makeup, lipstick, long eyelashes, ", "f": "1boy, male, facial hair, cleavage, "}
VIEW = "straight front view, symmetrical, looking at viewer, head and shoulders portrait, calm expression, closed mouth, "
BACK = "(flat plain bright green background:1.2), green screen, simple background, firm clean black outlines"
NEG = "tilted head, from side, gradient background, green clothes, tattoo, bald, animal ears, horns, black hair, gradient hair, two-tone hair, hands, collarbone, earrings, heart, "
SEED = 270000
def takes(a, b): return [(k, b if k % 2 else a) for k in range(8)]   # 0 and 1 are painted by default, more when named: robe_rf_dancer-2
def jobs(names):
    out = []
    for i, (n, t) in enumerate(sorted(HAIR.items(), key=lambda q: list(HAIR).index(q[0]) in range(7))):
        for k, d in takes(.55, .64):
            out.append(dict(name=f"hair_{n}-{k}", init=f"{G}/{n}.png", d1=d, seed=SEED + i * 10 + k, prompt=WHO[n[0]] + VIEW + "(vivid blue hair:1.3), " + t + ", detailed glossy hair strands, plain off-white hanfu with crossed dark collar, " + BACK, neg=NEG + "(european crown, king crown, princess tiara, spiked crown:1.4), (grey hair, silver hair, white hair, desaturated:1.4), (forehead mark, fire, flames, wrinkles, old:1.3), " + NOT[n[0]]))
    for i, (n, t) in enumerate(ROBE.items()):
        for k, d in takes(.56, .66):
            out.append(dict(name=f"robe_{n}-{k}", init=f"{G}/{n}.png", d1=d, seed=SEED + 500 + i * 10 + k, prompt=WHO[n[1]] + VIEW + "solid blue hair in a top bun, " + t + ", detailed cloth folds, soft fabric shading, fine embroidery, " + BACK, neg=NEG + "kimono, teal clothes, transparent, see-through, epaulettes, military uniform, coat, buttons, badge, " + NOT[n[1]]))
    faces = [(n, t, "") for n, t in FACE.items()] + [(n + e, "", e) for n in OLDFACES for e in AGES] + [(n + e, t, e) for n, t in FACE.items() for e in AGES if e]
    for i, (n, t, e) in enumerate(faces):
        for k, d in takes(*((.44, .5) if n in FACE else (.42, .34))):
            who = WHO[n[0]].replace("beautiful calm ", "").replace("handsome ", "").replace("smooth clear skin, ", "" if e else "smooth clear skin, ").replace("27 years old, ", AGES[e]).replace("26 years old, ", AGES[e])
            init = f"{G}/face_{n}.png" if e == "" or n[:len(n) - len(e)] in OLDFACES else f"{RAW}/face_{n[:-len(e)]}-pick.png"
            out.append(dict(name=f"face_{n}-{k}", init=init, d1=d + (.1 if init.startswith(RAW) else 0), d2=.3, seed=SEED + 800 + i * 10 + k, prompt=who + "(bald, smooth clean shaved head:1.4), " + ("" if e else ("(adult in the early thirties, lean cheeks, clean unlined face, simple soft shading:1.25), " if n == "m_noble" else "(adult in the late twenties, smooth full cheeks, clean unlined face, simple soft shading:1.25), ")) + (t + ", " if t else "") + VIEW + "detailed eyes with brown iris and highlights, soft shading on the skin, plain off-white robe, " + BACK,
                neg=NEG.replace("bald, ", "") + "(hair, blue hair, hairline, stubble:1.3), open mouth, teeth, (earrings, piercing, nose piercing, mole, jewelry:1.4), angry, frown, dark red lipstick, child, " + ("" if e else "(old man, old woman, middle-aged, wrinkles, gaunt cheeks, sunken cheeks, smile lines, forehead lines:1.4), ") + NOT[n[0]]))
    return [j for j in out if (j["name"][-1] in "01" and (not names or any(j["name"].startswith(x) for x in names))) or j["name"] in names]
if __name__ == "__main__":
    os.makedirs(G, exist_ok=True); what, names = sys.argv[1], sys.argv[2:]
    if what == "guides":
        L = [n for n in list(HAIR) + list(ROBE) + ["face_" + x for x in list(FACE) + [o + e for o in OLDFACES for e in AGES]] if not names or n in names]
        for n in L: bare(n[5:]) if n.startswith("face_") else globals()[n]()
        s = Image.new("RGB", (4 * 416, (len(L) + 3) // 4 * 608))
        for i, n in enumerate(L): s.paste(Image.open(f"{G}/{n}.png").resize((416, 608)), (i % 4 * 416, i // 4 * 608))
        s.save(f"{G}/_sheet.jpg", quality=88)
    if what == "paint": comfy.run(jobs(names))
