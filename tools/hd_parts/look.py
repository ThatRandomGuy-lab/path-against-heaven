"""Puts cut layers on the approved heads, in game colours: look.py out.jpg <hair or -> <robe or -> <colour> <cloth> [face] ... (six per person)"""
import os, sys, numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import comfy
def hsv(a): return np.moveaxis(np.asarray(Image.fromarray(a.clip(0, 255).astype("uint8")).convert("HSV")).astype(np.float32) / 255, 2, 0)   # as in cut.py, without loading scipy
C = os.path.join(comfy.RAW, "cut"); P = comfy.ROOT + "/project/art/people/%s/%s.png"; S = (1248, 1824)
def tint(im, col, mode):
    a = np.asarray(im.convert("RGBA")).astype(np.float32); c = np.array([int(col[i:i + 2], 16) for i in (0, 2, 4)]) / 255
    if mode == "mul": a[..., :3] *= c
    else:
        st = lambda e0, e1, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - e0) / (e1 - e0), 0, 1)); h, s, v = hsv(a[..., :3])
        k = (st(.5, .53, h) * (1 - st(.74, .77, h)) * st(.06, .14, s))[..., None]; a[..., :3] = a[..., :3] * (1 - k) + np.clip(c * (.25 + 1.15 * v[..., None]), 0, 1) * 255 * k
    return Image.fromarray(a.clip(0, 255).astype("uint8"))
def person(g, hair, robe, col="3a2c26", cloth="ffffff", face="calm", bg=(196, 204, 190)):
    k = {"f": "female", "m": "male"}[g]; out = Image.new("RGBA", S, bg + (255,))
    def put(new, old, c, mode):
        f = new if os.path.exists(new) else old
        if os.path.exists(f): out.alpha_composite(tint(Image.open(f).convert("RGBA").resize(S, Image.LANCZOS), c, mode))
    put(f"{C}/hair_{g}_{hair}_back.png", P % (k, f"hair_{hair}_back"), col, "hair"); put(f"{C}/face_{g}_{face}.png", f"{comfy.ROOT}/art/people_faces/{k}/face_{face}.png", "ffffff", "mul")
    put(f"{C}/robe_{robe}_{k}.png", P % (k, f"robe_{robe}"), cloth, "mul"); put(f"{C}/hair_{g}_{hair}.png", P % (k, f"hair_{hair}"), col, "hair"); return out.convert("RGB")
def sheet(path, people, size=(416, 608), cols=4):
    s = Image.new("RGB", (cols * size[0], -(-len(people) // cols) * size[1]))
    for i, q in enumerate(people): s.paste(person(*q).resize(size, Image.LANCZOS), (i % cols * size[0], i // cols * size[1]))
    s.save(path, quality=90)
