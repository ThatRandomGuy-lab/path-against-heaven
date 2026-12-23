#!/usr/bin/env python3
"""Finds cut edges in the scenes (DESIGN/33): a side of a part that is solid (alpha above 40) along more than 25 % of its
length is a cut, unless it lies outside the frame, or is hidden, or the thing really ends straight there (STRAIGHT).
  python3 tools/scene_kit/edges.py            # lists scene, part, side, how much of it shows"""
import json, os, sys
import numpy as np
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART = os.path.join(ROOT, "project", "art", "scene")
# straight by nature: boards, posts, furniture, houses seen from the front. Everything else that ends straight is a cut.
STRAIGHT = {"obj_window": "ltrb", "obj_screen": "lrb", "obj_board": "b", "obj_bed": "lrb", "obj_desk": "lrb", "obj_table_low": "b", "obj_cage": "ltrb", "obj_cell_window": "ltrb",
            "obj_goboard": "lrb", "obj_banner": "ltrb", "obj_lamp_floor": "ltrb", "obj_house": "b", "obj_hut": "b", "obj_stall": "b", "obj_gate": "b", "obj_puppet": "", "obj_rug": "lr", "obj_rail": "lr", "obj_tablets": "lr", "obj_hall": "b", "obj_anvil": "t"}
_im = {}


def alpha(p):
    if p not in _im:
        f = os.path.join(ART, p)
        _im[p] = np.asarray(Image.open(f + ".png").convert("RGBA"))[..., 3] if os.path.exists(f + ".png") else np.full(Image.open(f + ".jpg").size[::-1], 255)
    return _im[p]


def rect(l):
    h, w = alpha(l["p"]).shape
    s = l.get("s", 1.0)
    sx, sy = s if isinstance(s, list) else (s, s)
    x, y = l["at"]
    return x - w * sx / 2, y - h * sy, x + w * sx / 2, y, sx, sy


def on_screen(l, frame):
    """The alpha of a layer as it lies in the frame, at a quarter of the size."""
    W, H = frame[0] // 4, frame[1] // 4
    a = alpha(l["p"])
    x0, y0, x1, y1, sx, sy = rect(l)
    im = Image.fromarray(a[:, ::-1].astype(np.uint8) if l.get("flip") else a.astype(np.uint8))
    im = im.resize((max(1, round((x1 - x0) / 4)), max(1, round((y1 - y0) / 4))), Image.BILINEAR)
    out = Image.new("L", (W, H), 0)
    out.paste(im, (round(x0 / 4), round(y0 / 4)))
    return np.asarray(out).astype(np.float32) / 255 * (0.0 if l.get("add") else l.get("a", 1.0))


def check(places):
    bad = []
    for n, d in places.items():
        if "layers" not in d:
            continue
        frame = (1920, 1080) if d.get("wide") else (680, 994)
        ls = d["layers"]
        for i, l in enumerate(ls):
            if l["p"].startswith("fx_") and l["p"] not in ("fx_blaze", "fx_flame", "fx_smoke", "fx_fall", "fx_moon", "fx_lightning", "fx_crack") or l.get("rot"):
                continue
            a = alpha(l["p"])
            x0, y0, x1, y1, sx, sy = rect(l)
            sides = {"l": (a[:, 0], x0, 0), "r": (a[:, -1], x1, 0), "t": (a[0], y0, 1), "b": (a[-1], y1, 1)}
            for s, (row, pos, ax) in sides.items():
                t = {"l": "r", "r": "l"}.get(s, s) if l.get("flip") else s
                if l.get("flip") and s in "lr":                     # what was left is right now
                    pos = x1 if s == "l" else x0
                if (row > 40).mean() <= 0.25 or s in STRAIGHT.get(l["p"], "") or (s == "b" and not l.get("air") and l["p"].startswith("obj_")):
                    continue
                if pos <= 3 or pos >= frame[ax] - 3:
                    continue
                me = on_screen(l, frame)
                last = me.shape[1 - ax] - 1
                c = min(last, max(0, round(pos / 4) + (1 if t in "lt" else -2)))
                e = min(last, max(0, round(pos / 4) + (-2 if t in "lt" else 2)))   # just outside: what stands there in front hides the cut
                line = me[:, c] if ax == 0 else me[c]
                over = np.zeros_like(line)
                for m in ls[i + 1:]:
                    o = on_screen(m, frame)
                    for k in (c, e):
                        over = np.maximum(over, o[:, k] if ax == 0 else o[k])
                shows = (line * (1 - over) > 0.2).sum() * 4
                if shows > 24:
                    bad.append((n, i, l["p"], {"l": "left", "r": "right", "t": "top", "b": "bottom"}[t], round(pos), int(shows)))
    return bad


if __name__ == "__main__":
    b = check(json.load(open(os.path.join(ROOT, "project", "data", "places.json")))["places"])
    for r in b:
        print("%-20s layer %2d %-18s %-6s at %4d: %4d px" % r)
    print(len(b), "cut edges")
    sys.exit(1 if b else 0)
