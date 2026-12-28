"""Spells finished by hand out of cut parts: snake and crane turned to the right, the crane in a teal wind, a wheel of eight golden swords, bodies that the black backdrop had eaten filled again."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import comfy
C = comfy.RAW + "/cut/sets"; L = lambda n, d="spell": Image.open(f"{C}/{d}/{n}.png").convert("RGBA"); sv = lambda im, n, d="spell": im.crop(im.getbbox()).save(f"{C}/{d}/{n}.png")
def fill(im, col, r=9, lim=60):   # what lies inside the outline gets a dark body of its own
    a = im.getchannel("A"); m = a.point(lambda v: 255 if v > lim else 0).filter(ImageFilter.MaxFilter(2 * r + 1)).filter(ImageFilter.MinFilter(2 * r + 1)); w = Image.new("L", (m.width + 2, m.height + 2)); w.paste(m, (1, 1)); ImageDraw.floodfill(w, (0, 0), 128); m = w.crop((1, 1, m.width + 1, m.height + 1)).point(lambda v: 0 if v == 128 else 235).filter(ImageFilter.GaussianBlur(1.2))
    o = Image.new("RGBA", im.size, col + (0,)); o.putalpha(m); o.alpha_composite(im); return o
def arc(d, x, y, rx, ry, a0, a1, w, col):
    t = np.radians(np.linspace(a0, a1, 500)); p = np.stack([x + rx * np.cos(t), y + ry * np.sin(t)], 1)
    for i in range(499): r = w * np.sin(np.pi * (i + .5) / 499); d.ellipse([p[i, 0] - r, p[i, 1] - r, p[i, 0] + r, p[i, 1] + r], fill=col)
def wind():
    b = Image.open(comfy.RAW + "/combo_spell_wind-10.png"); im = L("combo_spell_wind").transpose(0) if L("combo_spell_wind").width else 0; im.thumbnail((470, 470)); a = np.asarray(im).astype(np.float32); lum = a[..., :3].mean(2, keepdims=True) / 255; red = (a[..., :1] > a[..., 1:2] + 50); a[..., :3] = np.where(red, a[..., :3], lum * np.array((214, 255, 246)) + (1 - lum) * np.array((10, 70, 84))); im = Image.fromarray(a.clip(0, 255).astype("uint8"))
    S = 2; back, front = (Image.new("RGBA", (680 * S, 470 * S)) for _ in range(2)); db, df = ImageDraw.Draw(back), ImageDraw.Draw(front); q = lambda d, *v, col: arc(d, *[u * S for u in v[:4]], v[4], v[5], v[6] * S, col)
    for k, (dy, w) in enumerate(((-70, 9), (0, 13), (64, 8))):
        for d, a0, a1 in ((db, 175, 365), (df, 5, 150)): q(d, 390, 235 + dy, 250 - 34 * abs(k - 1), 66, a0, a1, w + 5, col=(8, 92, 100, 255)); q(d, 390, 235 + dy, 250 - 34 * abs(k - 1), 66, a0, a1, w, col=(92, 236, 214, 255)); q(d, 390, 233 + dy, 250 - 34 * abs(k - 1), 66, a0 + 12, a1 - 12, w * .35, col=(236, 255, 250, 255))
        q(db, 150, 260 + dy * 1.3, 150, 40, 185, 350, w * .8, col=(92, 236, 214, 230))
    back = back.resize((680, 470), 1); back.alpha_composite(im, (390 - im.width // 2, 235 - im.height // 2)); back.alpha_composite(front.resize((680, 470), 1)); sv(back, "combo_spell_wind")
def metal():
    import glob
    s = L("combo_sword_metal", "weapon"); s = s.resize((250, round(s.height * 250 / s.width)), 1); o = Image.new("RGBA", (640, 640))
    for k in range(8):
        t = Image.new("RGBA", (640, 640)); t.alpha_composite(s, (360, 320 - s.height // 2)); o.alpha_composite(t.rotate(-45 * k + 10, Image.BICUBIC))
    d = ImageDraw.Draw(o)
    for r, w, c in ((74, 16, (70, 40, 6)), (71, 10, (250, 200, 70)), (68, 3, (255, 244, 190))): d.ellipse([320 - r, 320 - r, 320 + r, 320 + r], outline=c + (255,), width=w)
    g = o.getchannel("A").filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(7)).point(lambda v: int(v * .55)); u = Image.new("RGBA", o.size, (255, 196, 60, 0)); u.putalpha(g); u.alpha_composite(o); sv(u, "combo_spell_metal")
def light():
    im = fill(L("combo_spell_light"), (0, 0, 0), 5, 20); a = np.asarray(im).astype(np.float32); z = (a[..., :3].max(2, keepdims=True) / 255) ** .8; lo, mid, hi = (np.array(c, np.float32) for c in ((176, 92, 8), (255, 190, 48), (255, 252, 226))); c = np.where(z < .5, lo + (mid - lo) * z * 2, mid + (hi - mid) * (z * 2 - 1)); a[..., :3] = c; im = Image.fromarray(a.clip(0, 255).astype("uint8"))
    o = Image.new("RGBA", (im.width + 60, im.height + 60)); o.paste(im, (30, 30)); g = o.getchannel("A").filter(ImageFilter.MaxFilter(11)).filter(ImageFilter.GaussianBlur(9)).point(lambda v: int(v * .6)); u = Image.new("RGBA", o.size, (255, 226, 120, 0)); u.putalpha(g); u.alpha_composite(o); sv(u, "combo_spell_light")
if __name__ == "__main__":   # after set_cut.py combo_spell_poison-12 combo_spell_wind-10 combo_spell_light-12 combo_spell_lightning-1 combo_spell_gravity-0 combo_spell_water-1 combo_finger_poison-0
    sv(fill(L("combo_spell_poison").transpose(0), (10, 44, 34), 7, 14), "combo_spell_poison"); wind(); metal(); light(); sv(fill(L("combo_spell_lightning").transpose(0), (34, 16, 60), 9, 10), "combo_spell_lightning"); sv(fill(L("combo_spell_gravity"), (28, 14, 52), 3), "combo_spell_gravity")
    sv(L("combo_spell_water").transpose(0), "combo_spell_water")
    a = np.asarray(L("combo_finger_poison", "hand")).copy(); h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; a[(x < w * .12) & (y < h * .25)] = 0; Image.fromarray(a).save(f"{C}/hand/combo_finger_poison.png")
