"""Puts the repainted beasts, the far arms and the five fighting outfits of each gender into art/rigs.  Fights draw a rig at 0.15-0.55 of its size, so the parts
are brought to the rig's own pixels: the skeleton and its code stay as they are.   rigs.py  then: godot --headless --import, install.py mipmaps, import again"""
import json, os
import numpy as np
from PIL import Image
import comfy, install
R = comfy.RAW; D = install.P + "/art/rigs"
BEASTS = {"wolf": "wolf_hd", "boar": "boar_hd", "ape": "ape_hd", "hawk": "hawk_hd"}; OUTFITS = ("sect", "noble", "demon", "warrior", "wander")
def fitted(src, parts, base):
    """(picture, part entry) of every repainted part, in rig pixels at whole coordinates"""
    cut = json.load(open(src + "/cut.json"))["parts"]
    for n, c in cut.items():
        im = Image.open(f"{src}/{n}.png").convert("RGBa"); x, y = c["origin"]; ox, oy = int(x // 1), int(y // 1); w, h = int(im.width / c["px"] + x - ox) + 2, int(im.height / c["px"] + y - oy) + 2; k = c["px"]
        yield n, im.transform((w, h), Image.AFFINE, (k, 0, -(x - ox) * k, 0, k, -(y - oy) * k), Image.BICUBIC) if k < 1.05 else shrink(im, k, x - ox, y - oy, w, h), dict(base[n], origin=[ox, oy], size=[w, h])
def shrink(im, k, dx, dy, w, h):
    big = Image.new("RGBa", (round(w * k), round(h * k))); big.paste(im, (round(dx * k), round(dy * k))); return big.resize((w, h), Image.LANCZOS)
def save(im, dst):
    os.makedirs(os.path.dirname(dst), exist_ok=True); im.convert("RGBA").save(dst); r = os.path.relpath(dst, install.P).replace(os.sep, "/")
    if r not in install.done: install.done.append(r)
def silver(im):
    """dark, colourless fur becomes silver; the blue runes and flames, the eyes and the ink outlines stay"""
    a = np.asarray(im.convert("RGBA")).astype(np.float32); rgb = a[..., :3]; hi, lo = rgb.max(2), rgb.min(2); fur = np.clip((75 - (hi - lo)) / 30, 0, 1) * np.clip((150 - hi) / 40, 0, 1); v = np.clip((hi - 14) / 62, 0, 1) ** .8
    new = np.array((44, 48, 60), np.float32) + v[..., None] * np.array((168, 172, 176), np.float32); a[..., :3] = rgb * (1 - fur[..., None]) + new * fur[..., None]; return Image.fromarray(a.clip(0, 255).astype("uint8"))
def dump(d, f): os.makedirs(os.path.dirname(f), exist_ok=True); open(f, "w", encoding="utf8", newline="\n").write(json.dumps(d, indent=1, ensure_ascii=False) + "\n")
if __name__ == "__main__":
    for b, s in BEASTS.items():
        f = f"{D}/{b}/rig.json"; d = json.load(open(f, encoding="utf8"))
        for n, im, p in fitted(f"{R}/cut/rigs/{s}", None, d["parts"]): save(im, f"{D}/{b}/{n}.png"); d["parts"][n] = p
        dump(d, f)
    d = json.load(open(f"{D}/wolf/rig.json", encoding="utf8")); dump(dict(d, name="wolf_king"), f"{D}/wolf_king/rig.json")   # the Silvermane: the same wolf in silver fur
    for n in d["parts"]: save(silver(Image.open(f"{D}/wolf/{n}.png")), f"{D}/wolf_king/{n}.png")
    for rig in ("m_c1", "f_adult"):
        base = json.load(open(f"{D}/{rig}/rig.json", encoding="utf8"))["parts"]
        for o in OUTFITS:
            out = {}
            for n, im, p in fitted(f"{R}/cut/rigs/fight_{rig}_{o}", None, base): save(im, f"{D}/{rig}/outfits/{o}/{n}.png"); out[n] = p
            dump(out, f"{D}/{rig}/outfits/{o}/parts.json")
    for rig in os.listdir(R + "/cut/far"):
        for f in os.listdir(f"{R}/cut/far/{rig}"):
            a, b = Image.open(f"{R}/cut/far/{rig}/{f}"), Image.open(f"{D}/{rig}/{f}"); assert a.size == b.size, (rig, f, a.size, b.size); save(a, f"{D}/{rig}/{f}")
    json.dump(install.done, open(install.LIST, "w"), indent=0); print(len(install.done), "textures")
