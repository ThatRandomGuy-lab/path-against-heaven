"""Weapons, technique effects, battle floors, item icons and beasts:  gear.py guides | paint [names]
Things stand on flat green (magenta when they are green), techniques on black so that light becomes see-through."""
import os, sys, math
from PIL import Image, ImageDraw
import comfy
G = os.path.join(comfy.RAW, "guides"); GREEN, MAG, INK = (60, 200, 60), (230, 60, 220), (24, 22, 28)
KEYS = "masterpiece, best quality, highly detailed, xianxia, xuanhuan, donghua, chinese mythology, (no humans:1.3), clean dark outlines, crisp cel shading, rich colours, "
NEG = "worst quality, low quality, blurry, people, person, hand, japanese, katana, european, western, medieval knight, modern, gun, text, letters, watermark, signature, logo, frame, border, multiple views, photo, 3d render"
on = lambda c: f", (simple flat plain {c} background:1.4), full object in view, centered, no shadow"
LONG, SQ = (1536, 512), (1024, 1024)
JOBS = {   # name: (prompt, size, guide denoise or None)
 "wpn_sword_azure": ("(one single ornate chinese jian straight sword lying horizontally:1.4), long slim double edged pale steel blade with faint blue runes, golden cloud guard, blue jade in the hilt, dark wrapped grip, golden pommel with long blue silk tassel" + on("green"), LONG, .62),
 "wpn_saber_blood": ("(one single ornate chinese dao saber lying horizontally:1.4), broad curved dark steel blade with crimson edge, golden beast head guard, black wrapped grip, ring pommel with red tassel" + on("green"), LONG, .62),
 "wpn_spear_dragon": ("(one single ornate chinese spear lying horizontally:1.4), long black lacquered pole with golden dragon bands, leaf shaped silver spearhead, red horsehair tassel under the head" + on("green"), LONG, .6),
 "wpn_fan_phoenix": ("(one single open chinese folding war fan:1.4), red silk with a painted golden phoenix, golden ribs with blade tips, jade pendant with red tassel" + on("green"), SQ, None),
 "tech_palm_fire": ("(one giant open palm made of roaring golden and red flames:1.4), spirit palm technique, flying to the right, trailing fire, glowing embers, (pure black background:1.5)", (1344, 768), None),
 "tech_sword_wave": ("(one huge crescent sword qi slash:1.4), glowing cyan and white energy arc, ink brush edges, wind streaks, (pure black background:1.5)", (1344, 768), None),
 "tech_dragon_lightning": ("(one long chinese dragon made of violet lightning:1.4), flying to the right, crackling arcs, glowing eyes, technique effect, (pure black background:1.5)", (1344, 768), None),
 "tech_ice_lotus": ("(one blooming lotus made of glowing blue ice crystal:1.4), frost mist, floating ice shards, technique effect, seen slightly from above, (pure black background:1.5)", SQ, None),
 "floor_sect_arena": ("(seamless ground texture seen straight from above:1.4), large worn pale stone slabs of a sect duel arena, thin moss in the joints, faint carved cloud lines, flat even light, fills the whole picture", SQ, None),
 "floor_blood_earth": ("(seamless ground texture seen straight from above:1.4), dark cracked battlefield earth with dull red veins, ash and small stones, flat even light, fills the whole picture", SQ, None),
 "beast_nine_tail": ("(one single nine tailed fox spirit beast:1.4), full body, standing, side view facing right, white fur, tails with pale blue flame tips, red marks, fierce" + on("green"), (1216, 832), None),
}
def guides():
    W, H = 1536, 512; y = 256
    def new(): im = Image.new("RGB", (W, H), GREEN); return im, ImageDraw.Draw(im)
    im, d = new(); d.polygon([(440, y - 22), (1400, y - 17), (1470, y), (1400, y + 17), (440, y + 22)], fill=(214, 226, 236), outline=INK, width=4); d.line([(440, y), (1450, y)], fill=(150, 176, 200), width=3)
    d.polygon([(392, y - 58), (450, y - 30), (450, y + 30), (392, y + 58), (408, y)], fill=(214, 168, 70), outline=INK, width=4); d.rectangle([210, y - 17, 398, y + 17], fill=(38, 46, 74), outline=INK, width=4); d.ellipse([170, y - 27, 222, y + 27], fill=(214, 168, 70), outline=INK, width=4); d.polygon([(172, y), (90, y + 40), (70, y + 190), (130, y + 190), (150, y + 60)], fill=(50, 100, 190), outline=INK, width=4); im.save(f"{G}/wpn_sword_azure.png")
    im, d = new(); top = [(430 + i * 20, y - 20 - 70 * math.sin(i / 50 * 1.5) * (i / 50)) for i in range(51)]; bot = [(430 + i * 20, y + 26 - 60 * (i / 50) ** 2 + 34 * math.sin(i / 50 * 3.14)) for i in range(51)]
    d.polygon(top + [(1462, y - 74)] + bot[::-1], fill=(74, 72, 84), outline=INK, width=4); d.line(bot, fill=(196, 34, 44), width=12); d.ellipse([388, y - 52, 444, y + 56], fill=(214, 168, 70), outline=INK, width=4); d.rectangle([210, y - 18, 394, y + 18], fill=(34, 30, 36), outline=INK, width=4); d.ellipse([140, y - 38, 216, y + 38], outline=(214, 168, 70), width=13); d.polygon([(160, y + 34), (120, y + 200), (190, y + 200), (184, y + 34)], fill=(190, 34, 40), outline=INK, width=4); im.save(f"{G}/wpn_saber_blood.png")
    im, d = new(); d.rectangle([40, y - 9, 1250, y + 9], fill=(40, 34, 40), outline=INK, width=3); [d.rectangle([x, y - 13, x + 46, y + 13], fill=(214, 168, 70), outline=INK, width=3) for x in (40, 420, 800, 1130)]
    d.polygon([(1180, y - 12), (1240, y - 12), (1200, y + 120), (1130, y + 130)], fill=(196, 36, 40), outline=INK, width=4); d.polygon([(1250, y - 14), (1310, y - 42), (1490, y), (1310, y + 42), (1250, y + 14)], fill=(220, 228, 236), outline=INK, width=4); im.save(f"{G}/wpn_spear_dragon.png")
def paint(names):
    out = []
    for i, (n, (p, size, d1)) in enumerate(JOBS.items()):
        if names and not any(n.startswith(x) for x in names): continue
        j = dict(name=n + "-0", prompt=p, size=size, seed=310000 + i * 10, prefix=KEYS, neg_all=NEG, front=True)
        if size == LONG: j["final"] = (2016, 672)
        if d1: j.update(init=f"{G}/{n}.png", d1=d1)
        out.append(j)
    comfy.run(out)
if __name__ == "__main__": guides() if sys.argv[1] == "guides" else paint(sys.argv[2:])
