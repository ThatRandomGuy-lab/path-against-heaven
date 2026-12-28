"""Guides made of our own finished pieces: the three weapon icons from the painted weapons, and the moon gate drawn by hand."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import comfy
R = comfy.RAW; G = R + "/guides"
def key(p):
    a = np.asarray(Image.open(p).convert("RGB")).astype(np.float32); bg = np.median(a[:20].reshape(-1, 3), 0); d = np.abs(a - bg).max(2); al = np.clip((d - 40) / 40, 0, 1); im = Image.fromarray(np.dstack([a, al * 255]).astype("uint8")); return im.crop(im.getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox())
def icon(n, src, turn, wide):
    N = 768; y, x = np.mgrid[0:N, 0:N].astype(np.float32); r = np.random.default_rng(2); fog = sum(np.asarray(Image.fromarray(r.integers(0, 256, (N // k + 1, N // k + 1), "uint8")).resize((N, N), Image.BICUBIC)).astype(np.float32) / 255 * w for k, w in ((190, .6), (70, .3), (24, .1)))
    lit = np.exp(-(((x - y) / 190) ** 2)); b = np.array((34, 40, 50)) * (.6 + fog)[..., None] + np.array((60, 130, 150)) * (lit * fog)[..., None]; im = Image.fromarray(b.clip(0, 255).astype("uint8"))
    m = key(f"{R}/{src}.png"); m = m.resize((wide, int(m.height * wide / m.width)), Image.LANCZOS)
    if n == "spear": m = m.crop((int(m.width * .5), 0, m.width, m.height))
    m = m.rotate(turn, expand=True, resample=Image.BICUBIC); at = ((N - m.width) // 2, (N - m.height) // 2); glow = Image.new("L", (N, N)); glow.paste(m.getchannel("A"), at); im.paste((120, 220, 235), (0, 0), glow.filter(ImageFilter.GaussianBlur(22)).point(lambda v: int(v * .7))); im.paste(m, at, m); im.save(f"{G}/form_{n}.png")
def gate():
    W, H = 1216, 1024; S = 2; im = Image.new("RGB", (W * S, H * S), (230, 60, 220)); d = ImageDraw.Draw(im); q = lambda *v: [int(k * S) for k in v]; r = np.random.default_rng(4)
    d.rectangle(q(90, 300, 1126, 900), fill=(232, 226, 212), outline=(40, 34, 34), width=6); d.rectangle(q(90, 840, 1126, 900), fill=(140, 140, 140), outline=(40, 34, 34), width=6)
    d.polygon(q(50, 306, 100, 226, 1116, 226, 1166, 306), fill=(84, 92, 104), outline=(30, 30, 36)); d.rectangle(q(96, 206, 1120, 230), fill=(110, 118, 130), outline=(30, 30, 36), width=5)
    for i in range(29): x = 70 + i * 38; d.line(q(100 + (x - 50) * .91, 230, x, 304), fill=(46, 50, 60), width=5); d.ellipse(q(x - 13, 292, x + 13, 318), fill=(120, 128, 140), outline=(30, 30, 36), width=4)
    c = (608, 580)
    for rad, col in ((292, (120, 112, 104)), (276, (190, 180, 164)), (252, (110, 62, 40)), (238, (230, 60, 220))): d.ellipse(q(c[0] - rad, c[1] - rad, c[0] + rad, c[1] + rad), fill=col, outline=(40, 34, 34), width=5)
    d.rectangle(q(500, 790, 716, 900), fill=(170, 164, 154), outline=(40, 34, 34), width=6)
    for k in range(260): x, y = r.normal(210, 90), 190 + abs(r.normal(0, 130)); z = r.uniform(9, 20); col = [(150, 120, 210), (184, 156, 232), (96, 150, 76)][r.integers(0, 3)]; d.ellipse(q(x - z, y - z, x + z, y + z), fill=col)
    a = np.asarray(im.resize((W, H), Image.LANCZOS)).astype(np.float32); y, x = np.mgrid[0:H, 0:W]; bg = (a[..., 0] > 190) & (a[..., 1] < 90); fog = np.asarray(Image.fromarray(r.integers(0, 256, (65, 77), "uint8")).resize((W, H), Image.BICUBIC)).astype(np.float32) / 255; k = np.where(bg, 1, 1.12 - .34 * x / W - .12 * y / H + (fog - .5) * .25); Image.fromarray((a * k[..., None]).clip(0, 255).astype("uint8")).save(f"{G}/obj_moon_gate.png")
icon("sword", "combo_sword_none-0", 45, 960); icon("saber", "combo_saber_none-0", 45, 900); icon("spear", "combo_spear_fire-0", 45, 1800); gate()
