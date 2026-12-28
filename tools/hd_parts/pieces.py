"""Loose pieces that are put together in code, where a whole painting came out wrong: a spirit fist from the warrior's own fist,
fallen leaves for the autumn floor, corner fittings for the window frames.
  pieces.py paint [names] | build leaves frame"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import comfy, sets
from gear import KEYS, NEG, GREEN, MAG, INK, on
G = sets.G; R = comfy.RAW
def fist_guide():
    m = Image.open(f"{R}/fig_fight_m_c1_warrior-0.png").convert("RGB").crop((150, 600, 560, 830)).transpose(Image.FLIP_LEFT_RIGHT).crop((228, 55, 380, 168)); a = np.asarray(m).astype(np.float32)
    keep = Image.fromarray(np.where(a[..., 1] - np.maximum(a[..., 0], a[..., 2]) > 40, 0, 255).astype("uint8")).filter(ImageFilter.MinFilter(3)); v = np.clip(a.mean(2) / 205, 0, 1)[..., None]; jade = Image.fromarray((v * np.array((226, 244, 240))).clip(0, 255).astype("uint8"))
    k = 720 / m.width; s = (720, round(m.height * k)); o = Image.new("RGB", (896, 896)); o.paste(jade.resize(s, Image.LANCZOS), (70, (896 - s[1]) // 2), keep.resize(s, Image.LANCZOS).filter(ImageFilter.GaussianBlur(3))); o.save(f"{G}/hand_fist2.png")
def palm_guide():
    """the open hand of an earlier take was only glowing outlines: turned round, they become dark lines on pale jade"""
    from motifs import filled
    m = Image.open(f"{R}/hand_palm-0.png").convert("RGB").resize((896, 896), Image.LANCZOS); v = np.asarray(m).astype(np.float32).max(2); v[:, :80] = 0; v[round(896 * .53):] = 0; v[:round(896 * .1)] = 0
    s = filled(v > 110); q = np.asarray(s) > 0; line = np.asarray(Image.fromarray(v.clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(2))).astype(np.float32) / 255; j = np.where(q[..., None], np.array((222, 240, 236)) * (1 - .8 * np.clip((line - .3) * 1.8, 0, 1))[..., None], 0)
    im = Image.fromarray(j.clip(0, 255).astype("uint8")); b = s.getbbox(); im = im.crop(b); k = 740 / im.width; im = im.resize((740, round(im.height * k)), Image.LANCZOS); o = Image.new("RGB", (896, 896)); o.paste(im, (60, (896 - im.height) // 2)); o.save(f"{G}/hand_palm2.png")
def corner_guide():
    im = Image.new("RGB", (1024, 1024), GREEN); d = ImageDraw.Draw(im); L = dict(outline=INK, width=7); gold = (206, 158, 74); red = (112, 26, 28)
    d.rectangle([90, 90, 1024, 250], fill=red, **L); d.rectangle([90, 90, 250, 1024], fill=red, **L); d.line([(120, 1024), (120, 120), (1024, 120)], fill=gold, width=14); d.line([(222, 1024), (222, 222), (1024, 222)], fill=gold, width=14)
    for x, y, r in ((170, 170, 118), (330, 150, 74), (150, 330, 74), (450, 160, 52), (160, 450, 52), (545, 170, 34), (170, 545, 34), (290, 290, 60)): d.ellipse([x - r, y - r, x + r, y + r], fill=gold, **L); d.arc([x - r * .55, y - r * .55, x + r * .55, y + r * .55], 30, 320, fill=INK, width=7)
    im.save(f"{G}/piece_corner.png")
def key(im, lo=26, hi=70):
    """cuts a piece from its even backdrop (the colour of the border)"""
    a = np.asarray(im.convert("RGB")).astype(np.float32); bg = np.median(np.concatenate([a[:8].reshape(-1, 3), a[-8:].reshape(-1, 3)]), 0); al = np.clip((np.abs(a - bg).max(2) - lo) / (hi - lo), 0, 1); return Image.fromarray(np.dstack([a, al * 255]).astype("uint8"))
def islands(im, least):
    """the separate pieces of a cut picture, one by one"""
    m = im.getchannel("A").point(lambda v: 255 if v > 90 else 0); out = []
    for y in range(0, m.height, 6):
        for x in range(0, m.width, 6):
            if m.getpixel((x, y)) != 255: continue
            ImageDraw.floodfill(m, (x, y), 100); w = m.point(lambda v: 255 if v == 100 else 0); b = w.getbbox(); n = w.histogram()[255]; m = m.point(lambda v: 0 if v == 100 else v)
            if n >= least: p = im.copy(); p.putalpha(Image.fromarray(np.minimum(np.asarray(im.getchannel("A")), np.asarray(w.filter(ImageFilter.MaxFilter(5)))))); out.append((n, p.crop((b[0] - 2, b[1] - 2, b[2] + 2, b[3] + 2))))
    return out
def leaf_floor(S=1024):
    """hundreds of painted leaves strewn over dark earth; whatever leaves at one edge comes in at the other, so the tile has no seam"""
    im = key(Image.open(f"{R}/piece_leaves-1.png")); a = np.asarray(im).copy(); a[..., 3] = np.where(a[..., :3].max(2) < 150, 0, a[..., 3]); L = [p for n, p in islands(Image.fromarray(a), 1500) if n < 14000 and .6 < p.width / p.height < 1.7 and n > .3 * p.width * p.height]; print(len(L), "separate leaves")   # the dark outlines part the pile
    s = Image.new("RGB", (1100, 700), (90, 90, 90)); [s.paste(p, (10 + (i % 8) * 135, 10 + (i // 8) * 170), p) for i, p in enumerate(L[:32])]; s.save(f"{R}/sheets/leaves.jpg")
    rnd = np.random.default_rng(12); g = rnd.normal(0, 1, (S, S)); f = np.fft.fftfreq(S)[:, None] ** 2 + np.fft.fftfreq(S)[None] ** 2; e = np.real(np.fft.ifft2(np.fft.fft2(g) / (f ** .55 + 4e-4))); e = (e - e.mean()) / e.std()
    o = Image.fromarray((np.array((74, 50, 38)) * (1 + .16 * e[..., None])).clip(0, 255).astype("uint8")).convert("RGBA"); tint = [(1, 1, 1), (.86, .72, .7), (.72, .5, .45), (1.02, 1.5, .8), (.98, 1.25, .7), (.6, .55, .5)]
    for i in range(760):
        deep = i / 760; p = L[rnd.integers(len(L))]; k = rnd.uniform(58, 104) / max(p.size); p = p.resize((round(p.width * k), max(8, round(p.height * k * rnd.uniform(.75, 1)))), Image.LANCZOS).rotate(rnd.uniform(0, 360), Image.BICUBIC, expand=True); a = np.asarray(p).astype(np.float32).copy()
        a[..., :3] *= np.array(tint[rnd.choice(6, p=(.3, .22, .16, .13, .12, .07))]) * (.5 + .5 * deep ** .8) * rnd.uniform(.88, 1.08); p = Image.fromarray(a.clip(0, 255).astype("uint8")); sh = Image.new("RGBA", p.size, (22, 10, 8, 0)); sh.putalpha(p.getchannel("A").point(lambda v: v * 110 // 255).filter(ImageFilter.GaussianBlur(3))); x, y = rnd.integers(0, S, 2)
        for dx in (0, -S):
            for dy in (0, -S):
                for q, s in ((sh, 5), (p, 0)):
                    c = Image.new("RGBA", o.size); c.paste(q, (int(x + dx + s), int(y + dy + s))) if x + dx + s + q.width > 0 and y + dy + s + q.height > 0 else None
                    if c.getbbox(): o.alpha_composite(c)
    o.convert("RGB").save(f"{R}/ground_tex_autumn-9.png")
def frame(S=1024):
    """lacquer rails with bevel, gold inlay and a key-fret line; the golden dragon clouds of an earlier painting sit on corners and top"""
    src = Image.open(f"{R}/rejected/whole/ui_panel_frame-0.png").convert("RGB"); w = src.width / 600; D = [p for n, p in islands(key(src.crop([round(v * w) for v in (95, 95, 505, 505)]), 60, 110), 9000)]; print(len(D), "dragon ornaments")
    yy, xx = np.mgrid[0:S, 0:S].astype(np.float32); d = np.minimum(np.minimum(xx, S - 1 - xx), np.minimum(yy, S - 1 - yy)); A, B = 70, 168; u = (d - A) / (B - A); side = np.where(np.minimum(yy, S - 1 - yy) < np.minimum(xx, S - 1 - xx), np.where(yy < S / 2, 1.12, .8), np.where(xx < S / 2, 1.02, .88))
    rail = (np.sin(np.clip(u, 0, 1) * np.pi) ** .7 * .75 + .4)[..., None] * side[..., None]; rnd = np.random.default_rng(3); grain = 1 + .05 * rnd.normal(0, 1, (S, S))[..., None]; col = np.array((132, 26, 28)) * rail * grain + 70 * (np.exp(-((u - .32) / .07) ** 2))[..., None] * side[..., None]
    for c, wd in ((.07, .05), (.93, .05), (.2, .015), (.8, .015)): g = np.clip(1.5 - np.abs(u - c) / wd, 0, 1)[..., None]; col = col * (1 - g) + np.array((222, 176, 92)) * side[..., None] * (1.1 - .5 * np.abs(u - c)[..., None] / wd) * g
    al = np.clip((d - A) * 1.0, 0, 1) * np.clip(B - d, 0, 1); o = Image.fromarray(np.dstack([col.clip(0, 255), al * 255]).astype("uint8")); fr = Image.new("L", (S, S)); q = ImageDraw.Draw(fr); m = (A + B) // 2
    for i in range(0, 17):   # key fret on all four rails
        c = 200 + i * 39
        for pts in ([(-15, 13), (-15, -13), (13, -13), (13, 7), (-3, 7), (-3, -3)],): [q.line([(c + a, m + b) if s == 0 else (c + a, S - m - b) if s == 1 else (m + b, c + a) if s == 2 else (S - m - b, c + a) for a, b in pts], fill=255, width=4, joint="curve") for s in range(4)]
    f3 = fr.filter(ImageFilter.GaussianBlur(.8)); dark = Image.new("RGBA", (S, S), (48, 6, 10, 0)); dark.putalpha(f3); gold = Image.new("RGBA", (S, S), (214, 164, 84, 0)); gold.putalpha(f3); o.alpha_composite(dark, (2, 3)); o.alpha_composite(gold)
    def put(p, size, x, y, turn, flip=False):
        k = size / p.width; p = p.resize((size, round(p.height * k)), Image.LANCZOS); p = p.transpose(Image.FLIP_LEFT_RIGHT) if flip else p; p = p.rotate(turn, Image.BICUBIC, expand=True); s = Image.new("RGBA", p.size, (20, 4, 6, 0)); s.putalpha(p.getchannel("A").point(lambda v: v * 170 // 255)); c = Image.new("RGBA", (S, S)); c.paste(s, (x - p.width // 2 + 4, y - p.height // 2 + 7)); o.alpha_composite(c.filter(ImageFilter.GaussianBlur(5))); c = Image.new("RGBA", (S, S)); c.paste(p, (x - p.width // 2, y - p.height // 2)); o.alpha_composite(c)
    e = 132; [put(D[0], 235, x, y, a, f) for x, y, a, f in ((e, e, 45, False), (S - e, e, -45, True), (e, S - e, 135, True), (S - e, S - e, -135, False))]; put(D[1 % len(D)], 250, S // 2, 112, 0)
    import os; os.makedirs(f"{R}/cut/made", exist_ok=True); o.save(f"{R}/cut/made/ui_panel_frame.png")
def jobs():
    fist = dict(prompt="(one single clenched fist seen from the side:1.4), knuckles pointing right, statue hand of a buddha carved from glowing white jade, engraved cloud lines on the back of the hand, ornate golden bracelet at the wrist, soft inner light, (pure black background:1.4)", size=(896, 896), d2=0, prefix=KEYS.replace("(no humans:1.3), ", ""), init=f"{G}/hand_fist2.png",
        neg_all=NEG.replace(", hand", "") + ", six fingers, extra fingers, open hand, claws, animal, cartoon, glove, boxing glove, purple, face, body, statue figure")
    out = [dict(fist, name=f"hand_fist-{6 + i}", seed=371000 + i, d1=d) for i, d in enumerate((.42, .55))]
    out += [dict(fist, name=f"hand_palm-{6 + i}", seed=371005 + i, d1=d, init=f"{G}/hand_palm2.png", prompt=fist["prompt"].replace("(one single clenched fist seen from the side:1.4), knuckles pointing right", "(one single open hand seen from the side:1.4), straight fingers together pointing right, palm strike"), neg_all=fist["neg_all"].replace("open hand, ", "clenched fist, ")) for i, d in enumerate((.5, .62))]
    out += [dict(name=f"piece_leaves-{i}", prompt="(sixteen separate fallen maple leaves laid out in rows with space between them:1.4), top view, red, orange, golden yellow, brown, each leaf different, curled edges, fine veins, painterly shading" + on("magenta"), size=(1024, 1024), d2=0, seed=371010 + i, prefix=sets.PAINT, neg_all=NEG + ", tree, branch, overlapping, border, green") for i in range(2)]
    out += [dict(name=f"piece_corner-{i}", prompt="(corner of a chinese lacquer frame:1.4), dark red lacquer rails with inlaid gold lines, one big gilded bronze corner fitting carved with a coiled dragon and auspicious clouds, imperial palace furniture, deep relief, polished metal" + on("green"), size=(1024, 1024), seed=371020 + i, d1=(.62, .74)[i], d2=.3, prefix=sets.PAINT, neg_all=NEG + ", european, baroque, rose, flowers, picture, scenery, flat colours, line art", init=f"{G}/piece_corner.png") for i in range(2)]
    return out
if __name__ == "__main__":
    if sys.argv[1] == "build": leaf_floor() if "leaves" in sys.argv else None; frame() if "frame" in sys.argv else None; sys.exit()
    fist_guide(); palm_guide(); corner_guide()
    if sys.argv[1] == "paint": comfy.run([{**j, "front": True} for j in jobs() if not sys.argv[2:] or j["name"].rsplit("-", 1)[0] in sys.argv[2:]])
