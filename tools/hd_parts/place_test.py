"""A quick look at places without Godot: layers, size, flip, turn, light and tint as in place_view.gd (nothing moves).
  place_test.py out.jpg <cell width> <columns> [place ...]     PLACES=<file> reads another recipe file; new parts come from art/raw/hd1/cut/scene first"""
import json, os, sys, functools
import numpy as np
from PIL import Image, ImageDraw
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")); NEW = ROOT + "/art/raw/hd1/cut/scene/"; OLD = ROOT + "/project/art/scene/"
@functools.lru_cache(None)
def part(p):
    for d in (NEW, OLD):
        for e in ("png", "jpg"):
            if os.path.exists(f"{d}{p}.{e}"): return Image.open(f"{d}{p}.{e}").convert("RGBA")
    raise SystemExit("no part " + p)
def grade(im, g):
    if not g: return im
    a = np.asarray(im).astype(np.float32) / 255; c = a[..., :3]
    if g.get("turn"): h = np.asarray(Image.fromarray((c * 255).astype("uint8")).convert("HSV")).copy(); h[..., 0] = (h[..., 0].astype(int) + int(g["turn"] * 255)) % 256; c = np.asarray(Image.fromarray(h, "HSV").convert("RGB")).astype(np.float32) / 255
    y = (c @ np.array([.299, .587, .114], np.float32))[..., None]; c = (y + (c - y) * g.get("sat", 1)) * np.array(g.get("tint", [1, 1, 1]), np.float32) * g.get("light", 1); return Image.fromarray((np.dstack([c, a[..., 3:]]).clip(0, 1) * 255).astype("uint8"))
def draw(d, w):
    W, H = (1920, 1080) if d.get("wide") else (680, 994); k = w / W; o = np.zeros((round(H * k), w, 3), np.float32)
    def lay(l, size=None):
        im = part(l["p"]); s = l.get("s", 1); s = s if isinstance(s, list) else [s, s]; bw, bh = size or (im.width * s[0], im.height * s[1]); im = im.resize((max(1, round(bw * k)), max(1, round(bh * k))), Image.BILINEAR if not size else Image.BICUBIC)
        if l.get("flip"): im = im.transpose(Image.FLIP_LEFT_RIGHT)
        im = grade(im, l.get("grade")); x, y = round((l["at"][0] - bw / 2) * k), round((l["at"][1] - bh) * k)
        if l.get("rot"): r = im.rotate(-l["rot"], expand=True, resample=Image.BICUBIC); x -= (r.width - im.width) // 2; y -= (r.height - im.height) // 2; im = r
        q = np.asarray(im).astype(np.float32) / 255; x0, y0, x1, y1 = max(x, 0), max(y, 0), min(x + im.width, w), min(y + im.height, o.shape[0])
        if x1 <= x0 or y1 <= y0: return
        q = q[y0 - y:y1 - y, x0 - x:x1 - x]; al = q[..., 3:] * l.get("a", 1); z = o[y0:y1, x0:x1]; o[y0:y1, x0:x1] = np.minimum(z + q[..., :3] * al, 1) if l.get("add") else z * (1 - al) + q[..., :3] * al
    for l in d["layers"]:
        if l["p"].startswith("obj_") and not l.get("air"): im = part(l["p"]); s = l.get("s", 1); s = s if isinstance(s, list) else [s, s]; bw = im.width * s[0]; lay({"p": "fx_shadow", "a": .6, "at": [l["at"][0], l["at"][1] + min(max(bw * .055, 3), 30)]}, (bw * 1.12, min(max(bw * .17, 8), 90)))
        lay(l)
    return Image.fromarray((o * 255).astype("uint8"))
if __name__ == "__main__":
    D = json.load(open(os.environ.get("PLACES", ROOT + "/project/data/places.json"), encoding="utf8"))["places"]; out, w, cols = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); names = sys.argv[4:] or list(D); ims = [(n, draw(D[n], w)) for n in names]; ch = max(i.height for _, i in ims) + 14
    o = Image.new("RGB", (cols * (w + 4), -(-len(ims) // cols) * ch)); t = ImageDraw.Draw(o)
    for i, (n, im) in enumerate(ims): o.paste(im, (i % cols * (w + 4), i // cols * ch + 12)); t.text((i % cols * (w + 4) + 2, i // cols * ch), n, fill="yellow")
    o.save(out, quality=90)
