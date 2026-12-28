"""Fight floors, duelling rings and fight props.  arena.py guides | paint [names]
floor_* = the ground seen straight from above; ring_* = a carved stone ring over a drawn guide; prop_* = one thing on plain green."""
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import comfy
from PIL import Image, ImageDraw
G = os.path.join(comfy.RAW, "guides")
KEYS = "xianxia, xuanhuan, donghua background art, chinese mythology, "
FLAT = "masterpiece, best quality, highly detailed, scenery, no humans, (ground texture seen straight from above:1.4), (flat top-down view:1.3), even soft light, fills the whole picture edge to edge, hand painted game ground, donghua background art, "
NOF = "worst quality, low quality, blurry, people, 1girl, 1boy, face, animal, horizon, sky, perspective, tree trunk, building, wall, text, letters, watermark, signature, frame, border, photo, 3d render, vignette, high contrast, single big object, "
FLOOR = {   # over the drawn guides of arena_ground.py
 "meadow": "short soft grass, small clover leaves, tiny white and blue wild flowers, a few flat mossy stones, evenly spread",
 "autumn": "dry golden autumn grass, fallen red maple and yellow ginkgo leaves lying scattered, bare brown earth showing through",
 "ravine": "irregular grey rock slabs, fine cracks, gravel and dry grass tufts in the joints, evenly spread",
 "marsh": "dark wet marsh ground, moss, black mud, small still puddles with duckweed, evenly spread",
 "garden": "irregular pale jade grey flagstones, green moss in the joints, scattered small pink petals, evenly spread",
 "blood": "dark red brown cracked stone slabs, black joints, thin crimson veins, evenly spread",
 "cliffs": "blue grey slate slabs, thin white frost, fine cracks, evenly spread",
 "storm": "black scorched stone slabs, ash, thin faint violet light in a few joints, evenly spread",
 "desert": "pale wind rippled sand, patches of cracked dry clay, small pebbles, evenly spread",
}
RING = {
 "sect": "round duelling platform of a sect, pale grey stone, carved bagua ring, carved cloud scroll ring, thin golden inlay lines, yin yang relief in the middle, moss in the joints, worn by feet",
 "death": "round life and death duelling platform, weathered dark brown sandstone, carved beast ring, deep cracks, rusty red stains in the grooves, sand drifted over the rim",
 "storm": "round heavenly tribulation altar, black stone, silver inlaid star lines, carved thunder pattern ring, violet lightning glow in the grooves, scorched and cracked",
}
PROP = {
 "lion": ("(one single chinese guardian lion stone statue:1.4) on a carved square plinth, mossy, one crack, weathered grey stone", (832, 1216)),
 "sword_mound": ("(one single small mound of earth with many old rusty swords stuck in it:1.4), torn red ribbons tied to the hilts", (1024, 1024)),
 "scholar_rock": ("(one single tall chinese scholar rock, taihu stone:1.4), full of holes, pale grey, ferns and moss at its foot", (832, 1216)),
 "lingzhi": ("(one single cluster of giant lingzhi spirit mushrooms:1.4), glossy red caps with golden rims, on a mossy rotten stump, small glowing spores", (1024, 1024)),
 "bamboo_grove": ("(one single small clump of green bamboo:1.4), many thin stalks, dense leaves, small rocks at its foot", (832, 1216)),
 "dragon_pillar": ("(one single broken white stone column with a carved coiled dragon around it:1.4), broken top, square base, fallen pieces at its foot", (832, 1216)),
 "ribs": ("(one single half buried skeleton of a giant beast:1.4), huge curved bleached ribs rising out of the sand, long horned skull in front", (1216, 832)),
 "spider_lily": ("(one single dense patch of red spider lilies:1.4), dark leaves, a few black stones", (1024, 1024)),
 "struck_tree": ("(one single thick dead tree split by lightning:1.4), charred black trunk, glowing violet cracks, short broken branches", (832, 1216)),
 "seal_stone": ("(one single huge round boulder bound with heavy iron chains:1.4), yellow paper talismans hanging from the chains, moss", (1024, 1024)),
 "ice_spire": ("(one single cluster of tall blue ice spires:1.4) growing out of dark slate rock, frost, snow at its foot", (832, 1216)),
 "blood_crystal": ("(one single cluster of dark red blood crystals:1.4) growing out of black rock, faint inner glow", (1024, 1024)),
 "karst": ("(one single tall narrow karst rock pinnacle:1.4), layered grey stone, small twisted pine growing on top, hanging vines", (832, 1216)),
 "red_karst": ("(one single tall jagged pinnacle of dark red rock:1.4), black cracks, thorny roots around its foot", (832, 1216)),
 "sand_rock": ("(one single wind carved sandstone rock tower:1.4), ochre layers, overhanging top, drifted sand at its foot", (832, 1216)),
 "bronze_ding": ("(one single ancient chinese bronze ding cauldron on three legs:1.4), green patina, beast face relief, half sunk and tilted, ferns around it", (1024, 1024)),
 "mossy_rocks": ("(one single group of three rounded boulders:1.4), thick moss, ferns, small white flowers", (1216, 832)),
 "jade_crystal": ("(one single cluster of pale jade green spirit crystals:1.4) growing out of a mossy rock, soft inner light", (1024, 1024)),
}
def guide(n):
    S, col = 2688, {"sect": ((186, 184, 174), (112, 108, 98), (214, 178, 96)), "death": ((138, 104, 78), (72, 44, 34), (128, 44, 30)), "storm": ((62, 62, 78), (26, 24, 36), (170, 160, 230))}[n]
    base, dark, gold = col; bg = {"sect": (108, 122, 92), "death": (206, 176, 128), "storm": (44, 42, 54)}[n]
    im = Image.new("RGB", (S, S), bg); d = ImageDraw.Draw(im); c = S / 2; P = lambda r, a: (c + r * math.cos(a), c + r * math.sin(a)); T = math.tau
    def disc(r, f, o=None, w=10): d.ellipse([c - r, c - r, c + r, c + r], fill=f, outline=o, width=w)
    sh = lambda f, k: tuple(int(v * k) for v in f)
    disc(1300, sh(base, .8), dark, 14)
    for k in range(32): d.line([P(1180, T * k / 32), P(1300, T * k / 32)], fill=dark, width=10)      # rim stones
    disc(1180, base, dark, 16); disc(1150, None, gold, 10)
    for k in range(24):                                                                             # ring of clouds, beasts' teeth or thunder squares
        a = T * k / 24; r = 1055
        if n == "sect":
            for q, R in ((-.05, 46), (.0, 62), (.055, 46)): x, y = P(r + (18 if q == 0 else 0), a + q); d.arc([x - R, y - R, x + R, y + R], 0, 330, fill=dark, width=12)
        elif n == "death": d.polygon([P(1130, a - .09), P(970, a), P(1130, a + .09)], fill=sh(base, .72), outline=dark, width=10)
        else:
            for R in (70, 44, 20): d.polygon([P(r + R, a - R / r), P(r + R, a + R / r), P(r - R, a + R / r), P(r - R, a - R / r)], outline=gold if R == 44 else dark, width=9)
    disc(950, sh(base, .93), dark, 14); disc(925, None, gold, 8)
    for k in range(16): d.line([P(640, T * (k + .5) / 16), P(925, T * (k + .5) / 16)], fill=dark, width=8)
    for k, bits in enumerate((7, 3, 5, 1, 0, 6, 2, 4)):                                              # the eight trigrams
        a = T * k / 8
        for j in range(3):
            r = 715 + j * 62; h = .19 * 760 / r
            for a0, a1 in (((a - h, a + h),) if bits >> j & 1 else ((a - h, a - .03), (a + .03, a + h))): d.polygon([P(r, a0 + (a1 - a0) * t / 8) for t in range(9)] + [P(r + 34, a1 - (a1 - a0) * t / 8) for t in range(9)], fill=dark)
    disc(620, base, dark, 14); disc(596, None, gold, 8)
    for k in range(12): a = T * k / 12; d.polygon([P(400, a - .2), P(500, a - .13), P(585, a), P(500, a + .13), P(400, a + .2)], fill=sh(base, .88), outline=dark, width=9)
    disc(400, sh(base, 1.06), dark, 14)
    if n == "sect":
        d.pieslice([c - 370, c - 370, c + 370, c + 370], 90, 270, fill=sh(base, .5)); 
        for s, f, g in ((-1, sh(base, .5), sh(base, 1.08)), (1, sh(base, 1.08), sh(base, .5))): d.ellipse([c - 185, c + s * 185 - 185, c + 185, c + s * 185 + 185], fill=f); d.ellipse([c - 48, c + s * 185 - 48, c + 48, c + s * 185 + 48], fill=g)
        d.ellipse([c - 380, c - 380, c + 380, c + 380], outline=gold, width=12)
    else:
        for k in range(8): a = T * k / 8; d.polygon([P(370, a), P(130, a + T / 16), P(60, a), P(130, a - T / 16)], fill=sh(base, .7), outline=gold, width=9)
    im.resize((1344, 1344), Image.LANCZOS).save(f"{G}/ring_{n}.png")
def jobs(names):
    o = []
    for i, (n, t) in enumerate(FLOOR.items()):
        for k in range(2): o.append(dict(name=f"floor_{n}-{k}", size=(1024, 1024), final=(1536, 1536), d2=.36, cfg=5, seed=310000 + i * 10 + k, prefix=FLAT, neg_all=NOF + ("" if n == "autumn" else "creature, circle, concentric rings, spiral, hole, pond, glowing center, lightning, "), prompt=t, **({} if n == "autumn" else dict(init=f"{G}/floor_{n}.png", d1=(.5, .6)[k]))))
    for i, (n, t) in enumerate(RING.items()):
        for k in range(2): o.append(dict(name=f"ring_{n}-{k}", size=(1024, 1024), final=(1536, 1536), init=f"{G}/ring_{n}.png", d1=(.5, .62)[k], d2=.34, cfg=5.5, seed=311000 + i * 10 + k, prefix=FLAT + KEYS, neg_all=NOF.replace("single big object, ", ""), prompt="(" + t + ":1.1)"))
    for i, (n, (t, s)) in enumerate(PROP.items()):
        for k in range(2): o.append(dict(name=f"prop_{n}-{k}", size=s, d2=.34, seed=312000 + i * 10 + k, prefix="masterpiece, best quality, highly detailed, no humans, " + KEYS, neg_all=NOF.replace("tree trunk, ", "").replace("single big object, ", "") + "multiple views, chinese characters, japanese, torii, shimenawa",
            prompt=t + ", full object in view, centered, wide empty margin around it, clean dark outlines, painterly shading, warm sunlight from the upper left, seen slightly from above, (flat plain " + ("magenta" if n in PINK else "bright green") + " background:1.5), simple background"))
    return [j for j in o if (j["name"] in names if names else j["name"].endswith("-0"))]   # the first take of everything, or the takes named
PINK = {"lingzhi", "bamboo_grove", "scholar_rock", "seal_stone", "karst", "bronze_ding", "mossy_rocks", "jade_crystal", "lion", "dragon_pillar"}   # what is green or mossy stands on magenta
if __name__ == "__main__":
    os.makedirs(G, exist_ok=True)
    if sys.argv[1] == "guides": [guide(n) for n in RING]
    else: comfy.run(jobs(sys.argv[2:]))
