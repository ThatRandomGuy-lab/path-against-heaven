"""Ornate xianxia robes after the owner's reference photos (clothes only, never the people in them).
  regalia.py guides [names] | paint [names]       cut them with cut.py robe rm_<name>-<take>"""
import os, sys, math, random
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import comfy, people as pp
from people import Pen, G, S, INK, GOLD, SILVER, WHITE, RED, JADE, WHO, NOT, NEG, VIEW, BACK, takes, BARE, AX
BLACK, NIGHT, CRIMSON, TEAL, AQUA, IVORY, STEEL, PURPLE = (34, 32, 40), (30, 48, 92), (142, 24, 34), (28, 120, 126), (150, 214, 210), (240, 236, 228), (120, 128, 146), (84, 50, 96)
def base(g, col, inner=WHITE, high=False):
    p = Pen(g, BARE[g], "none").head(); a = p.ax; t = 1000 if g == "f" else 985
    # the whole of the old robe goes: neck, white under-robe with a crossed collar, then the outer robe
    skin = pp.DARKER[g]; k = 96 if g == "f" else 107; p.shape([(a - k, 830), (a + k, 830), (a + k + 4, 900), (a, 1040), (a - k - 4, 900)], skin, 4)
    p.shape([(a - 104, 836), (a - 200, 900), (a - 360, 950), (a - 480, 1050), (a - 540, 1300), (a + 540, 1300), (a + 480, 1050), (a + 360, 950), (a + 200, 900), (a + 104, 836), (a + 66, 910), (a, t), (a - 66, 910)], col)
    p.shape([(a + 98, 832), (a + 150, 870), (a + 60, 980), (a, 1056), (a - 30, 1030), (a - 4, 980)], inner, 4); p.shape([(a - 98, 832), (a - 150, 870), (a - 60, 980), (a, 1056), (a + 30, 1030), (a + 4, 976)], inner, 4)
    if high: p.shape([(a - 108, 826), (a - 60, 872), (a, 894), (a + 60, 872), (a + 108, 826), (a + 124, 900), (a, 968), (a - 124, 900)], inner, 4)
    return p
def lapel(p, c, trim=GOLD, w=62, foot=1290):
    a = p.ax
    for s in (1, -1):
        p.shape([(a + s * 112, 838), (a + s * (112 + w), 872), (a + s * 60, 1064), (a - s * 96, foot), (a - s * (96 + w), foot), (a + s * 6, 1040)], c)
        for o in (12, w - 10): p.strands([[(a + s * (112 + o), 846 + o * .5), (a + s * (4 + o * .8), 1046), (a - s * (150 - o), foot)]], trim, 6)
        for t in range(9): x, y = a + s * (112 + w / 2 - t * 27), 872 + t * 47; p.dot(x, y, 8, trim)
def mantle(p, c, trim=GOLD, inner=250):
    """an outer robe that hangs open from both shoulders, with a wide border"""
    a = p.ax
    p.both([(a - 128, 846), (a - 220, 880), (a - 370, 936), (a - 500, 1040), (a - 540, 1300), (a - inner + 20, 1300), (a - inner + 40, 1120), (a - 180, 980)], c)
    p.strands([[(a - 140, 868), (a - 190, 980), (a - inner + 26, 1120), (a - inner + 6, 1290)]], INK, 32, True); p.strands([[(a - 140, 868), (a - 190, 980), (a - inner + 26, 1120), (a - inner + 6, 1290)]], trim, 24, True); p.strands([[(a - 140, 868), (a - 190, 980), (a - inner + 26, 1120), (a - inner + 6, 1290)]], c, 8, True)
    p.strands([[(a - 330, 960), (a - 390, 1090), (a - 400, 1280)], [(a - 430, 1010), (a - 470, 1140), (a - 476, 1290)]], tuple(int(v * .6) for v in c), 7, True)
def beads(p, cols, drop=1180, w=150, r=9, n=26):
    a = p.ax
    for i in range(n + 1): t = i / n * 2 - 1; p.dot(a + t * w, 876 + (drop - 876) * (1 - t * t) ** .62, r, cols[i % len(cols)])
def fur(p, sides=(1,), c=(70, 68, 78)):
    a = p.ax; rnd = random.Random(4)
    for s in sides:
        p.shape([(a + s * x, y) for x, y in ((120, 850), (220, 850), (360, 900), (440, 990), (420, 1090), (330, 1120), (230, 1060), (150, 960))], c)
        for i in range(120):
            t, v = rnd.random(), rnd.random(); x, y = a + s * (150 + 260 * t), 880 + 150 * t + 90 * v; p.strands([[(x, y), (x + s * 14, y + 20), (x + s * 18, y + 44)]], rnd.choice(((30, 28, 36), (130, 128, 140), (196, 194, 204), (52, 50, 60))), 4)
def feathers(p, c=(20, 128, 146)):
    a = p.ax
    for s in (-1, 1):
        for row in range(3):
            for i in range(7 - row):
                x, y = a + s * (150 + i * 48 + row * 14), 880 + i * 22 + row * 34; d = ((c), (18, 60, 74), (60, 180, 186))[(i + row) % 3]
                p.shape([(x, y), (x + s * 26, y + 10), (x + s * 44, y + 62), (x + s * 30, y + 92), (x + s * 4, y + 50)], d, 3); p.strands([[(x + s * 4, y + 6), (x + s * 30, y + 84)]], INK, 2)
def pauldron(p, c=GOLD, sides=(-1, 1), gem=RED):
    a = p.ax
    for s in sides:
        for i in range(3): p.shape([(a + s * x, y + i * 40) for x, y in ((196 + i * 30, 890), (300 + i * 26, 900), (400 + i * 22, 956), (440 + i * 14, 1010), (330 + i * 20, 986), (240 + i * 20, 950))], tuple(int(v * (1 - .12 * i)) for v in c))
        p.dot(a + s * 300, 930, 18, gem)
def curls(p, c, spots):
    a = p.ax
    for x, y, k in spots:
        for s in (-1, 1): p.strands([[(a + s * (x + k * math.cos(t * .7) * (1 - t / 12)), y + k * math.sin(t * .7) * (1 - t / 12)) for t in range(10)], [(a + s * (x + k), y), (a + s * (x + k * 1.6), y - k), (a + s * (x + k * 2.3), y - k * .4)]], c, 5)
def tassel(p, x, y, c=RED, n=1):
    for s in (-1, 1): p.dot(p.ax + s * x, y, 13, GOLD); p.shape([(p.ax + s * x - 9, y + 12), (p.ax + s * x + 9, y + 12), (p.ax + s * x + 15, y + 130), (p.ax + s * x - 15, y + 130)], c, 3)
def flyer(g):    # beads, streamers and jewels of the flying immortals of the cave paintings
    p = base(g, TEAL); lapel(p, (38, 140, 146)); mantle(p, (120, 26, 36), GOLD, 270); a = p.ax; beads(p, (GOLD, (40, 160, 150), RED), 1230, 170); beads(p, ((40, 160, 150), GOLD), 1080, 140, 8); p.dot(a, 1090, 24, GOLD); tassel(p, 150, 1130, (40, 160, 170))
    p.strands([[(a - 190, 900), (a - 260, 1060), (a - 230, 1290)]], (226, 120, 60), 20, True); return p
def nightblade(g):    # black on black, silver openwork, chains
    p = base(g, BLACK, (54, 52, 62)); lapel(p, (44, 42, 52), SILVER, 74); mantle(p, (26, 25, 32), (150, 154, 168), 290); pauldron(p, SILVER, (-1,), (120, 170, 220)); beads(p, (SILVER,), 1250, 120, 5, 44); curls(p, SILVER, ((300, 1060, 26),)); return p
def jade(g):     # white silk that turns to jade, plant embroidery, a long string of dark jade
    p = base(g, IVORY, WHITE, True); mantle(p, AQUA, (94, 180, 176), 210); beads(p, ((20, 90, 84),), 1270, 128, 9, 34); curls(p, (60, 160, 160), ((280, 1010, 30), (350, 1150, 26))); p.strands([[(p.ax - 60, 1000), (p.ax - 80, 1160)], [(p.ax + 60, 1000), (p.ax + 80, 1160)]], (120, 200, 196), 5); return p
def plume(g):    # striped ink silk, peacock feathers on both shoulders, silver drops
    p = base(g, (88, 92, 104), BLACK); a = p.ax; p.strands([[(a - 420 + i * 44, 960), (a - 430 + i * 44, 1120), (a - 410 + i * 44, 1290)] for i in range(20)], (46, 48, 58), 11); lapel(p, (40, 42, 56), SILVER, 58); mantle(p, (58, 96, 112), (168, 84, 74), 300); feathers(p); tassel(p, 190, 1090, SILVER); p.dot(a - 300, 960, 24, SILVER); p.dot(a + 300, 960, 24, SILVER); return p
def bloodlord(g):    # black, blood red and gold; a wolf's fur over one shoulder
    p = base(g, CRIMSON, BLACK); lapel(p, BLACK, GOLD, 84); mantle(p, BLACK, GOLD, 236); curls(p, GOLD, ((300, 1040, 30), (380, 1170, 30), (300, 1240, 22))); pauldron(p, GOLD, (-1,)); fur(p, (1,)); a = p.ax; p.shape([(a - 60, 1180), (a, 1120), (a + 60, 1180), (a + 40, 1260), (a, 1290), (a - 40, 1260)], GOLD); p.dot(a, 1204, 22, RED); tassel(p, 160, 1060); return p
def ravenlord(g):    # the high winged collar of an old devil, red tassels
    p = base(g, (40, 42, 54), (120, 30, 36)); lapel(p, (104, 26, 34), GOLD, 70); mantle(p, BLACK, (110, 112, 124), 250); a = p.ax
    p.both([(a - 116, 850), (a - 170, 770), (a - 300, 800), (a - 440, 900), (a - 380, 960), (a - 240, 930), (a - 170, 960)], (30, 29, 37)); p.strands([[(a - 170, 784), (a - 296, 816), (a - 424, 904)]], GOLD, 9, True); p.dot(a - 210, 950, 22, GOLD); p.dot(a + 210, 950, 22, GOLD); tassel(p, 210, 980); curls(p, (150, 154, 168), ((350, 1090, 30),)); return p
def starsea(g):  # the night sky as a robe, gold stars on the shoulders
    p = base(g, NIGHT); lapel(p, (110, 48, 42), GOLD, 56); mantle(p, (34, 66, 116), GOLD, 250); a = p.ax; rnd = random.Random(9)
    for i in range(46): p.dot(a + rnd.choice((-1, 1)) * rnd.randint(250, 500), rnd.randint(990, 1200), rnd.choice((4, 5, 8)), rnd.choice((GOLD, (170, 200, 240), (180, 90, 150))))
    for s in (-1, 1): p.ornament([(a + s * x, y) for x, y in ((230, 900), (330, 890), (430, 940), (510, 1010), (400, 990), (310, 960))], GOLD)
    return p
def goldbrocade(g):   # a round collar, dark lozenge brocade, splashes of gold leaf
    p = base(g, (44, 46, 62), WHITE, True); a = p.ax; p.shape([(a - 118, 872), (a, 960), (a + 118, 872), (a + 156, 900), (a + 60, 1004), (a, 1016), (a - 60, 1004), (a - 156, 900)], (30, 30, 40)); rnd = random.Random(2)
    p.strands([[(a - 560 + i * 74, 1000), (a - 340 + i * 74, 1290)] for i in range(12)] + [[(a - 340 + i * 74, 1000), (a - 560 + i * 74, 1290)] for i in range(12)], (74, 84, 118), 4)
    for i in range(80): p.dot(a + rnd.gauss(0, 210), rnd.gauss(1120, 70), rnd.choice((4, 6, 9)), GOLD)
    p.strands([[(a + 60, 1004), (a + 210, 1040), (a + 260, 1290)]], GOLD, 7); return p
def snowflame(g):     # white with flame red, gold borders, a white cloak
    p = base(g, IVORY, (176, 28, 36), True); lapel(p, IVORY, GOLD, 60); mantle(p, (246, 246, 250), (180, 30, 40), 230); curls(p, GOLD, ((300, 1040, 26),)); pauldron(p, (226, 216, 200), (1, -1)); a = p.ax; beads(p, (WHITE, GOLD), 1120, 140, 6, 30); return p
def duskphoenix(g):   # plain black silk, golden phoenix feathers from the shoulders to the heart
    p = base(g, BLACK, (60, 58, 68)); lapel(p, (30, 29, 36), GOLD, 56); a = p.ax
    for s in (-1, 1):
        for i in range(8): p.strands([[(a + s * (170 + i * 8), 940 + i * 8), (a + s * (230 + i * 24), 960 + i * 26), (a + s * (250 + i * 36), 1040 + i * 26)]], GOLD, 7)
    p.strands([[(a - 260, 1290), (a, 1262), (a + 260, 1290)]], RED, 40); return p
def maplesword(g):    # a sword maiden's red over smoke grey, gold vine lapel
    p = base(g, (178, 176, 188), WHITE); lapel(p, (170, 26, 38), GOLD, 78); mantle(p, (186, 30, 42), (246, 232, 226), 290); curls(p, GOLD, ((300, 1080, 24),)); return p
def inkbamboo(g):     # white, with bamboo painted in ink
    p = base(g, IVORY); lapel(p, BLACK, SILVER, 80); a = p.ax
    for s, o in ((-1, 0), (1, 30)):
        p.strands([[(a + s * 330, 1290), (a + s * 300, 1120), (a + s * (340 + o), 960)], [(a + s * 420, 1290), (a + s * 400, 1140), (a + s * (430 - o), 1030)]], (92, 88, 92), 8)
        for i in range(12): x, y = a + s * (300 + (i * 37) % 130), 980 + i * 22; p.shape([(x, y), (x + s * 34, y + 8), (x + s * 62, y + 34), (x + s * 26, y + 24)], (74, 72, 78), 2)
    return p
LOOK = {
 "flyer": "(Dunhuang flying immortal costume, teal and dark red layered silk robes, long necklaces of turquoise coral and gold beads, white crossed inner collar, golden pendant, silk streamers:1.35)",
 "nightblade": "(black layered martial robe with black brocade, ornate silver openwork shoulder guard, silver embroidered crossed collar, thin silver chains, sheer black cloak:1.35)",
 "jade": "(white and jade green gradient silk robe, embroidered white standing collar, open jade outer robe with silver vine embroidery, long dark jade bead necklace:1.35)",
 "plume": "(ink grey striped silk robe, shoulders covered with teal and black peacock feathers, silver filigree pendants, embroidered crossed collar, sheer outer robe with patterned border:1.35)",
 "bloodlord": "(demonic sect lord costume, black and blood red brocade robe with dense gold embroidery, thick grey wolf fur over one shoulder, golden shoulder guard, gold chest ornament with a ruby, red tassels:1.35)",
 "ravenlord": "(demonic elder costume, black robe with a wide high winged stiff collar trimmed with gold, dark red patterned crossed lapels, silver cloud embroidery, long red tassels:1.35)",
 "starsea": "(deep blue robe painted like a starry nebula, golden star shaped shoulder ornaments, wide gold brocade borders, white crossed inner collar:1.35)",
 "goldbrocade": "(round collar tang dynasty robe, midnight blue black lozenge brocade with splashes of gold leaf, white inner collar:1.35)",
 "snowflame": "(white silk robe with flame red panels and gold borders, red high inner collar, white cloak, gold embroidery, strings of pearls:1.35)",
 "duskphoenix": "(black silk hanfu with large golden phoenix feather embroidery on the shoulders and chest, black patterned crossed collar, crimson sash:1.35)",
 "maplesword": "(sword maiden hanfu, smoke grey silk with wide crimson crossed lapels with gold vine embroidery, sheer crimson outer robe with white edges:1.35)",
 "inkbamboo": "(white silk hanfu with bamboo painted in black ink, wide black crossed collar with silver plum blossom embroidery:1.35)"}
WHOSE = {"m": ("flyer", "nightblade", "jade", "plume", "bloodlord", "ravenlord", "starsea", "goldbrocade", "snowflame", "duskphoenix"), "f": ("maplesword", "inkbamboo", "jade", "bloodlord", "flyer", "plume")}
ALL = [f"r{g}_{n}" for g in "fm" for n in WHOSE[g]]
def jobs(names):
    out = [dict(name=f"robe_{x}-{k}", init=f"{G}/{x}.png", d1=d, d2=.36, seed=290000 + i * 10 + k,
        prompt=WHO[x[1]] + VIEW + "solid blue hair in a top bun, " + LOOK[x[3:]] + ", xianxia fantasy costume, xuanhuan, donghua character design, luxurious ornate layered clothing, intricate embroidery, detailed fabric texture, silk sheen, soft fabric shading, " + BACK,
        neg=NEG.replace("collarbone, ", "") + "kimono, transparent, see-through, military uniform, modern clothes, bare shoulders, cleavage, " + NOT[x[1]]) for i, x in enumerate(ALL) for k, d in takes(.6, .7)]
    return [j for j in out if (j["name"][-1] in "01" and (not names or any(j["name"].startswith("robe_" + n) for n in names))) or j["name"] in names]
if __name__ == "__main__":
    names = sys.argv[2:]
    if sys.argv[1] == "guides":
        L = [x for x in ALL if not names or x in names]; s = Image.new("RGB", (6 * 330, -(-len(L) // 6) * 482))
        for i, x in enumerate(L): globals()[x[3:]](x[1]).save(x); s.paste(Image.open(f"{G}/{x}.png").resize((330, 482)), (i % 6 * 330, i // 6 * 482))
        s.save(f"{G}/_regalia.jpg", quality=88)
    if sys.argv[1] == "paint": comfy.run(jobs(names))
