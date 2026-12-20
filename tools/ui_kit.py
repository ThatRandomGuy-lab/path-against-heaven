#!/usr/bin/env python3
"""M1b.1b: compose the painted UI kit from generated textures (art/raw/batch4a_ui_kit) into project/art/ui/.

  python3 tools/ui_kit.py

panel_parchment.png  9-slice (margin 64): rice paper inside a dark lacquered-wood frame with a gold line and
                     gold cloud ornaments at the corners
button_{normal,hover,pressed,disabled}.png  9-slice (margin 14): lacquered wood with a gold edge
seal.png             a cinnabar seal (procedural, rough edges) for realm / grade badges
ring.png             the gold-and-black portrait ring (cut from a generated round frame)
ornament.png, divider.png  gold cloud ornament and dragon-cloud divider (cut from white)
title_bg.jpg, create_bg.jpg  painted menu backgrounds; portrait_hero.png (cut later from the portrait batch)
"""
import os, random, sys
from PIL import Image, ImageDraw, ImageFilter, ImageChops, ImageEnhance, ImageOps

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RAW = os.path.join(ROOT, "art", "raw", "batch4a_ui_kit")
OUT = os.path.join(ROOT, "project", "art", "ui")
sys.path.insert(0, os.path.dirname(__file__))
from rig_slice import remove_bg
from prop_cut import keep_main
os.makedirs(OUT, exist_ok=True)
random.seed(5)


def raw(name):
    return Image.open(os.path.join(RAW, name)).convert("RGBA")


def cut(name, tol=22):
    im = remove_bg(raw(name), tol)
    im = keep_main(im)
    return im.crop(im.getchannel("A").getbbox())


def rounded_mask(size, r):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), r, fill=255)
    return m


def tile(tex, size):
    out = Image.new("RGBA", size)
    for y in range(0, size[1], tex.height):
        for x in range(0, size[0], tex.width):
            out.paste(tex, (x, y))
    return out


paper = raw("UI-paper_0.jpg").resize((512, 512), Image.LANCZOS)
wood = raw("UI-wood_0.jpg").resize((512, 512), Image.LANCZOS)
gold = (214, 170, 92, 255)
dark = (34, 20, 14, 255)

# ---- parchment panel (512 px, 9-slice margin 64)
S, B = 512, 26
panel = Image.new("RGBA", (S, S), (0, 0, 0, 0))
woodframe = ImageEnhance.Brightness(wood).enhance(0.72)
panel.paste(woodframe, (0, 0))
inner = ImageEnhance.Brightness(paper).enhance(1.04)
panel.paste(inner.crop((0, 0, S - 2 * B, S - 2 * B)), (B, B))
d = ImageDraw.Draw(panel)
d.rectangle((0, 0, S - 1, S - 1), outline=dark, width=3)
d.rectangle((B - 4, B - 4, S - B + 3, S - B + 3), outline=gold, width=2)
d.rectangle((B, B, S - B - 1, S - B - 1), outline=(90, 60, 35, 255), width=1)
# soft inner shadow on the paper
sh = Image.new("L", (S, S), 0)
ImageDraw.Draw(sh).rectangle((B, B, S - B, S - B), outline=150, width=10)
sh = sh.filter(ImageFilter.GaussianBlur(8))
shade = Image.new("RGBA", (S, S), (60, 40, 20, 0))
shade.putalpha(ImageChops.multiply(sh, Image.new("L", (S, S), 90)))
panel.alpha_composite(shade)
orn = cut("UI-corner_0.jpg", 18)
orn.thumbnail((58, 58), Image.LANCZOS)
for (x, y, fx, fy) in [(2, 2, False, False), (S - orn.width - 2, 2, True, False), (2, S - orn.height - 2, False, True), (S - orn.width - 2, S - orn.height - 2, True, True)]:
    o = orn
    if fx:
        o = ImageOps.mirror(o)
    if fy:
        o = ImageOps.flip(o)
    panel.alpha_composite(o, (x, y))
panel.save(os.path.join(OUT, "panel_parchment.png"))

# ---- buttons (lacquered wood, gold edge), 9-slice margin 14
W, H, R = 240, 64, 12
base = wood.resize((W, H), Image.LANCZOS)
def button(bright, tint, edge, alpha=255, desat=False):
    im = ImageEnhance.Brightness(base).enhance(bright)
    if desat:
        im = ImageEnhance.Color(im).enhance(0.15)
    if tint:
        im = Image.blend(im, Image.new("RGBA", (W, H), tint), 0.35)
    # a soft top highlight
    hl = Image.new("RGBA", (W, H), (255, 240, 210, 0))
    ImageDraw.Draw(hl).rectangle((0, 0, W, H // 2), fill=(255, 240, 210, 26))
    im.alpha_composite(hl)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out.paste(im, (0, 0), rounded_mask((W, H), R))
    dd = ImageDraw.Draw(out)
    dd.rounded_rectangle((0, 0, W - 1, H - 1), R, outline=dark, width=2)
    dd.rounded_rectangle((3, 3, W - 4, H - 4), R - 3, outline=edge, width=2)
    if alpha < 255:
        a = out.getchannel("A").point(lambda v: v * alpha // 255)
        out.putalpha(a)
    return out
button(0.85, None, gold).save(os.path.join(OUT, "button_normal.png"))
button(1.15, (120, 70, 30, 255), (240, 205, 130, 255)).save(os.path.join(OUT, "button_hover.png"))
button(0.95, (150, 25, 15, 255), (250, 215, 140, 255)).save(os.path.join(OUT, "button_pressed.png"))
button(0.55, None, (150, 140, 120, 255), 240, True).save(os.path.join(OUT, "button_disabled.png"))

# ---- cinnabar seal (procedural)
N = 160
seal = Image.new("RGBA", (N, N), (0, 0, 0, 0))
sd = ImageDraw.Draw(seal)
sd.rounded_rectangle((6, 6, N - 7, N - 7), 14, fill=(168, 26, 18, 255))
noise = Image.effect_noise((N, N), 70).filter(ImageFilter.GaussianBlur(1.2))
erode = noise.point(lambda v: 255 if v > 92 else 0)
a = ImageChops.multiply(seal.getchannel("A"), erode)
edge_mask = Image.new("L", (N, N), 0)
ImageDraw.Draw(edge_mask).rounded_rectangle((16, 16, N - 17, N - 17), 8, fill=255)
a = ImageChops.lighter(ImageChops.multiply(a, Image.new("L", (N, N), 255)), ImageChops.multiply(edge_mask, seal.getchannel("A")))
seal.putalpha(a)
sd = ImageDraw.Draw(seal)
sd.rounded_rectangle((14, 14, N - 15, N - 15), 8, outline=(240, 200, 180, 120), width=2)
seal.save(os.path.join(OUT, "seal.png"))

# ---- portrait ring: keep the annulus of the generated round frame
ring = raw("UI-ring_0.jpg")
ring = remove_bg(ring, 18)
bb = ring.getchannel("A").getbbox()
ring = ring.crop(bb)
rw, rh = ring.size
rad = min(rw, rh) / 2.0
m = Image.new("L", ring.size, 0)
md = ImageDraw.Draw(m)
md.ellipse((0, 0, rw - 1, rh - 1), fill=255)
inner_r = rad * 0.8
md.ellipse((rw / 2 - inner_r, rh / 2 - inner_r, rw / 2 + inner_r, rh / 2 + inner_r), fill=0)
ring.putalpha(ImageChops.multiply(ring.getchannel("A"), m))
ring = ring.resize((256, 256), Image.LANCZOS)
ring.save(os.path.join(OUT, "ring.png"))

# ---- ornaments
orn_big = cut("UI-corner_0.jpg", 18)
orn_big.thumbnail((180, 180), Image.LANCZOS)
orn_big.save(os.path.join(OUT, "ornament.png"))
div = cut("UI-divider_1.jpg", 18)
div.thumbnail((420, 140), Image.LANCZOS)
div.save(os.path.join(OUT, "divider.png"))

# ---- backgrounds
for src, dst in [("KEY-title_1.jpg", "title_bg.jpg"), ("KEY-create_0.jpg", "create_bg.jpg")]:
    im = Image.open(os.path.join(RAW, src)).convert("RGB")
    im = im.resize((1920, int(1920 * im.height / im.width)), Image.LANCZOS)
    im.save(os.path.join(OUT, dst), quality=90)

# ---- paper and ink textures for other uses
paper.convert("RGB").save(os.path.join(OUT, "paper.jpg"), quality=90)
raw("UI-ink_1.jpg").convert("RGB").resize((512, 512)).save(os.path.join(OUT, "ink.jpg"), quality=90)
print("ui kit ->", os.path.relpath(OUT, ROOT), sorted(os.listdir(OUT)))

# ---- M1b.2: slider grabber (a gold-rimmed lacquer seal) for the seclusion slider and every HSlider
def grabber(size=40, hi=False):
    S = size * 4
    g = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(g)
    d.ellipse((4, 4, S - 4, S - 4), fill=(212, 170, 80, 255))                      # gold rim
    d.ellipse((S * 0.14, S * 0.14, S * 0.86, S * 0.86), fill=(150, 30, 20, 255) if not hi else (190, 50, 30, 255))
    d.ellipse((S * 0.3, S * 0.3, S * 0.7, S * 0.7), outline=(240, 205, 120, 255), width=int(S * 0.05))
    d.ellipse((S * 0.28, S * 0.2, S * 0.5, S * 0.36), fill=(255, 235, 200, 110))   # highlight
    return g.resize((size, size), Image.LANCZOS)
grabber().save(os.path.join(OUT, "slider_grabber.png"))
grabber(hi=True).save(os.path.join(OUT, "slider_grabber_hi.png"))
print("slider grabbers saved")
