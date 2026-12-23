"""DESIGN/39: icons for herbs, ores, paper and the great pills, put together from the parts of the scene kit and from older
icons (cut, turned, recoloured). Nothing is painted new. Run: python3 tools/scene_kit/icons.py"""
import colorsys
import pathlib

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ART = pathlib.Path(__file__).resolve().parents[2] / "project" / "art"
N = 128


def part(name, box=None):
    im = Image.open(ART / name).convert("RGBA")
    if box:
        w, h = im.size
        im = im.crop((int(box[0] * w), int(box[1] * h), int(box[2] * w), int(box[3] * h)))
    return im.crop(im.getchannel("A").point(lambda a: 255 if a > 20 else 0).getbbox())


def hue(im, turn=None, sat=1.0, light=1.0, to=None):
    """Turn the colours, or paint everything in one hue (`to`), and keep the shading."""
    a = np.asarray(im.convert("RGBA")).astype(float) / 255
    rgb = a[..., :3]
    mx, mn = rgb.max(-1), rgb.min(-1)
    d = mx - mn
    s = np.where(mx > 0, d / np.maximum(mx, 1e-6), 0)
    h = np.zeros_like(mx)
    m = d > 1e-6
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    h = np.where(m & (mx == r), ((g - b) / np.maximum(d, 1e-6)) % 6, h)
    h = np.where(m & (mx == g) & (mx != r), (b - r) / np.maximum(d, 1e-6) + 2, h)
    h = np.where(m & (mx == b) & (mx != r) & (mx != g), (r - g) / np.maximum(d, 1e-6) + 4, h) / 6
    if to is not None:
        h = np.full_like(h, to)
        s = np.maximum(s, 0.45)
    elif turn:
        h = (h + turn) % 1
    s = np.clip(s * sat, 0, 1)
    v = np.clip(mx * light, 0, 1)
    i = np.floor(h * 6)
    f = h * 6 - i
    p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    i = i.astype(int) % 6
    out = np.stack([np.choose(i, c) for c in ([v, q, p, p, t, v], [t, v, v, q, p, p], [p, p, t, v, v, q])], -1)
    a[..., :3] = out
    return Image.fromarray((a * 255).astype("uint8"), "RGBA")


def icon(im, glow=None, size=112, turn=0):
    if turn:
        im = im.rotate(turn, expand=True, resample=Image.BICUBIC)
        im = im.crop(im.getbbox())
    k = size / max(im.size)
    im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
    out = Image.new("RGBA", (N, N))
    if glow:
        g = Image.new("RGBA", (N, N), glow + (0,))
        m = Image.new("L", (N, N))
        ImageDraw.Draw(m).ellipse((14, 14, N - 14, N - 14), fill=200)
        g.putalpha(m.filter(ImageFilter.GaussianBlur(14)))
        out.alpha_composite(g)
    out.alpha_composite(im, ((N - im.width) // 2, (N - im.height) // 2))
    return out


def mushroom(caps, col, stem=(226, 214, 190)):
    """A cap and a stem, cut out of flat shapes with a dark line, as in the older icons."""
    S = 4
    im = Image.new("RGBA", (N * S, N * S))
    d = ImageDraw.Draw(im)
    ink = (38, 26, 30, 255)
    for x, y, w, h, st in caps:
        d.polygon([(x - w * 0.14, y), (x + w * 0.12, y), (x + w * 0.1, y + st), (x - w * 0.18, y + st)], fill=stem + (255,), outline=ink, width=7)
        d.polygon([(x + w * 0.02, y), (x + w * 0.12, y), (x + w * 0.1, y + st), (x - w * 0.02, y + st)], fill=tuple(int(c * 0.78) for c in stem) + (255,))
        d.pieslice((x - w / 2, y - h, x + w / 2, y + h), 180, 360, fill=tuple(int(c * 0.72) for c in col) + (255,), outline=ink, width=8)
        d.pieslice((x - w * 0.44, y - h * 0.94, x + w * 0.28, y + h * 0.62), 185, 350, fill=col + (255,))
        d.ellipse((x - w * 0.26, y - h * 0.8, x - w * 0.06, y - h * 0.58), fill=tuple(min(255, c + 70) for c in col) + (255,))
        d.ellipse((x + w * 0.06, y - h * 0.66, x + w * 0.18, y - h * 0.5), fill=tuple(min(255, c + 50) for c in col) + (255,))
        d.line((x - w / 2, y, x + w / 2, y), fill=ink, width=8)
    return im.resize((N, N), Image.LANCZOS)


def paper():
    im = part("items/talisman.png")
    a = np.asarray(im).copy()
    red = (a[..., 0].astype(int) - a[..., 2] > 95) & (a[..., 1] < 150)
    grown = np.asarray(Image.fromarray((red * 255).astype("uint8")).filter(ImageFilter.MaxFilter(7))) > 0
    good = (a[..., 3] > 200) & ~grown
    a[grown & (a[..., 3] > 100), :3] = np.median(a[good][:, :3], 0)
    soft = Image.fromarray(a, "RGBA")
    out = Image.new("RGBA", (N, N))
    for k, (dx, dy) in enumerate([(8, -8), (4, -4), (0, 0)]):
        out.alpha_composite(soft.resize((96, 108)), (14 + dx, 12 + dy))
    return out


ROCK = (0.60, 0.0, 0.88, 0.9)
ICONS = {
    "herb_grass": lambda: icon(part("items/spirit_herb.png")),
    "herb_moondew": lambda: icon(hue(part("scene/obj_herb.png", (0.24, 0.0, 0.62, 0.62)), 0.08, 0.7, 1.1), (170, 190, 255)),
    "herb_ginseng": lambda: icon(hue(part("items/spirit_herb.png").transpose(Image.FLIP_TOP_BOTTOM), to=0.01, sat=1.5, light=0.95)),
    "herb_ghostcap": lambda: mushroom([(330, 300, 250, 170, 150), (180, 230, 260, 190, 230)], (120, 205, 190)),
    "herb_lotus": lambda: icon(hue(part("scene/obj_lotus.png"), to=0.55, sat=0.9)),
    "herb_flame": lambda: icon(hue(part("items/sun_flame_fruit.png"), -0.04, 1.15, 0.92), (255, 120, 40)),
    "herb_moss": lambda: icon(hue(part("scene/obj_herb.png", (0.0, 0.62, 1.0, 1.0)), 0.52, 1.0, 1.05), (180, 140, 255)),
    "herb_lingzhi": lambda: mushroom([(340, 280, 230, 130, 170), (190, 210, 290, 170, 250)], (138, 70, 160), (150, 96, 70)),
    "herb_vine": lambda: icon(hue(part("scene/obj_reeds.png"), to=0.13, sat=1.4, light=1.1), (255, 220, 120), turn=-28),
    "herb_soul": lambda: icon(hue(part("scene/obj_lotus.png"), to=0.78, sat=1.1), (200, 130, 255)),
    "ore_iron": lambda: icon(hue(part("scene/obj_rock.png", ROCK), sat=0.4, light=0.55)),
    "ore_copper": lambda: icon(hue(part("scene/obj_rock.png", ROCK), to=0.045, sat=1.5, light=0.95)),
    "ore_silver": lambda: icon(hue(part("scene/obj_rock.png", ROCK), to=0.57, sat=0.55, light=1.25), (190, 220, 255)),
    "ore_star": lambda: icon(hue(part("scene/obj_crystal.png"), 0.12, 0.85, 0.85), (150, 120, 255)),
    "paper_blank": paper,
    "paper_cinnabar": lambda: icon(hue(part("scene/obj_rock.png", (0.12, 0.0, 0.56, 0.9)), to=0.0, sat=1.9, light=0.85), size=96),
    "core_king": lambda: icon(hue(part("items/beast_core.png"), 0.45, 1.2), (255, 90, 60)),
    "core_pill": lambda: icon(hue(part("items/foundation_pill.png"), to=0.12, sat=1.3, light=1.1), (255, 210, 90)),
    "soul_pill": lambda: icon(hue(part("items/foundation_pill.png"), to=0.76, sat=1.1, light=1.1), (200, 140, 255)),
    "escape_talisman": lambda: icon(hue(part("items/talisman.png"), 0.55, 1.0), (150, 200, 255)),
    "veil_talisman": lambda: icon(hue(part("items/talisman.png"), 0.75, 0.8, 0.9)),
}

if __name__ == "__main__":
    out = {k: f() for k, f in ICONS.items()}
    for k, im in out.items():
        im.save(ART / "items" / f"{k}.png")
    s = Image.new("RGB", (7 * 140, 3 * 140), (214, 196, 160))
    for i, (k, im) in enumerate(out.items()):
        s.paste(im, ((i % 7) * 140 + 6, (i // 7) * 140 + 6), im)
    s.save(ART.parents[1] / "DESIGN" / "shots" / "craft_icons.jpg", quality=90)
    print(len(out), "icons")
