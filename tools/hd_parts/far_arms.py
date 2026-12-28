"""The six fighter bodies of the game use one picture for both arms. This makes the far arm its own: in the shade of the body,
the forearm wrapped in cloth, and the far hand of the newly painted fighters. Writes art/raw/hd1/cut/far/<rig>/; nothing in the game."""
import json, os
import numpy as np
from PIL import Image, ImageFilter
import comfy, sets
from figures import skin
R = comfy.RAW
def shade(im, k): a = np.asarray(im.convert("RGBA")).astype(np.float32).copy(); a[..., :3] *= k; return a
def wrap(a):
    """slanting cloth strips over the lower forearm, drawn from the light and dark of the arm itself"""
    h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; on = np.clip((y / h - .44) / .03, 0, 1) * np.clip((.93 - y / h) / .03, 0, 1); p = ((y + x * .35) / (h * .085)) % 1
    v = a[..., :3].mean(2); base = np.asarray(Image.fromarray(v.clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(7))).astype(np.float32); lum = np.clip(base / max(1, np.percentile(base[a[..., 3] > 200], 90)), .45, 1)
    cloth = np.array((176, 166, 148)) * (lum * (.72 + .28 * np.sin(p * np.pi)))[..., None]; cloth = np.where((p < .09)[..., None], cloth * .45, cloth); edge = np.asarray(Image.fromarray(a[..., 3].clip(0, 255).astype("uint8")).filter(ImageFilter.MinFilter(5))) > 200
    k = (on * np.where(edge, 1, 0))[..., None]; a[..., :3] = a[..., :3] * (1 - k) + cloth * k; return a
for rig in ("m_c1", "m_c1_village", "f_adult", "f_adult_village", "f_youth", "f_youth_village"):
    src, out = f"{sets.ART}/rigs/{rig}", f"{R}/cut/far/{rig}"; os.makedirs(out, exist_ok=True); new = "fight_m_c1_wander" if rig.startswith("m_") else "fight_f_adult_noble"
    Image.fromarray(shade(Image.open(f"{src}/arm_up_back.png"), .76).clip(0, 255).astype("uint8")).save(f"{out}/arm_up_back.png")
    Image.fromarray(wrap(shade(Image.open(f"{src}/arm_lo_back.png"), .76)).clip(0, 255).astype("uint8")).save(f"{out}/arm_lo_back.png")
    old = Image.open(f"{src}/hand_back.png").convert("RGBA"); h = Image.open(f"{R}/cut/rigs/fight_{'m_c1' if rig[0] == 'm' else 'f_adult'}_noble/hand_back.png").convert("RGBA"); h = h.crop(h.getchannel("A").point(lambda v: 255 if v > 100 else 0).getbbox()); b = old.getchannel("A").point(lambda v: 255 if v > 100 else 0).getbbox(); h = h.resize((b[2] - b[0], b[3] - b[1]), Image.LANCZOS)
    front = np.asarray(Image.open(f"{src}/hand_front.png").convert("RGBA")).astype(np.float32); o = np.asarray(old).astype(np.float32); q = np.asarray(h).astype(np.float32).copy(); q[..., :3] = (q[..., :3] * (skin(front[front[..., 3] > 200]) / skin(q[q[..., 3] > 200])) * np.array((1.02, .99, .98))).clip(0, 255); c = Image.new("RGBA", old.size); c.paste(Image.fromarray(q.astype("uint8")), b[:2]); c.save(f"{out}/hand_back.png")
print("ok")
