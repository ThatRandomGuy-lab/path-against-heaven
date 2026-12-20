#!/usr/bin/env python3
"""Cut painted animation frames (paint-over output on white) into clean RGBA frames on a FIXED canvas.

  python3 tools/frame_cut.py <raw_batch_dir> <out_dir> [--set hero_sword]

- Background: gradient-following flood fill from the border, then a near-white pass from the transparent
  area (catches soft glow/paper tone), then a floor-shadow pass near the feet.
- Edges: white un-mixed out of semi-transparent pixels (no light halo on the dark battlefield or the pale
  ground), 1 px erosion, specks dropped.
- Canvas and foot anchor are kept, so frames never jitter against each other or the rig.
Writes <out_dir>/<clip>_<NN>.png, frames.json and art/prop_previews/frames_<set>.jpg.
"""
import glob, json, os, re, sys
from collections import deque
from PIL import Image, ImageFilter, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
sys.path.insert(0, os.path.dirname(__file__))
from prop_cut import keep_main
from icon_cut import wand

ANCHOR = (360, 1186)
SCALE = 0.78
FPS = 12.0
LOOPS = {"idle": 2.6, "run": 0.62}


def white_pass(im, lo=236, floor_y=None):
    px = im.load()
    w, h = im.size
    seen = bytearray(w * h)
    q = deque((x, y) for y in range(h) for x in range(w) if px[x, y][3] < 40)
    for x, y in q:
        seen[y * w + x] = 1
    while q:
        x, y = q.popleft()
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                seen[ny * w + nx] = 1
                r, g, b, a = px[nx, ny]
                sat = max(r, g, b) - min(r, g, b)
                light = min(r, g, b) > lo and sat < 26
                # soft grey floor shadow under the boots
                shadow = floor_y is not None and ny > floor_y and min(r, g, b) > 150 and sat < 18
                if a >= 40 and (light or shadow):
                    px[nx, ny] = (r, g, b, 0)
                    q.append((nx, ny))
    return im


def white_pockets(im, lo=243, min_area=90):
    """Enclosed background pockets (between legs, under an arm): pure-white blobs anywhere -> transparent."""
    px = im.load()
    w, h = im.size
    seen = bytearray(w * h)
    for y0 in range(h):
        for x0 in range(w):
            i0 = y0 * w + x0
            if seen[i0]:
                continue
            r, g, b, a = px[x0, y0]
            if a < 40 or min(r, g, b) <= lo or max(r, g, b) - min(r, g, b) > 14:
                seen[i0] = 1
                continue
            comp = []
            q = deque([(x0, y0)])
            seen[i0] = 1
            while q:
                x, y = q.popleft()
                comp.append((x, y))
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= nx < w and 0 <= ny < h and not seen[ny * w + nx]:
                        c = px[nx, ny]
                        if c[3] >= 40 and min(c[:3]) > lo - 12 and max(c[:3]) - min(c[:3]) <= 18:
                            seen[ny * w + nx] = 1
                            q.append((nx, ny))
            # a background pocket is bordered by dark cloth (trousers, boots, belt); a skin or cloth
            # highlight is bordered by light pixels -> keep those
            cs = set(comp)
            lum, n = 0.0, 0
            for x, y in comp[::3]:
                for nx, ny in ((x + 2, y), (x - 2, y), (x, y + 2), (x, y - 2)):
                    if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in cs:
                        c = px[nx, ny]
                        if c[3] > 128:
                            lum += 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]
                            n += 1
            dark_border = n > 0 and lum / n < 150
            if len(comp) >= min_area and dark_border:
                for x, y in comp:
                    r, g, b, a = px[x, y]
                    px[x, y] = (r, g, b, 0)
    return im


def unmix_white(im):
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if 0 < a < 250:
                f = a / 255.0
                px[x, y] = tuple(max(0, min(255, int((c - 255 * (1 - f)) / f))) for c in (r, g, b)) + (a,)
    return im


def cut(path):
    im = Image.open(path).convert("RGBA")
    im = wand(im, 70, 9)
    im = white_pass(im, 236, floor_y=ANCHOR[1] - 70)
    im = white_pockets(im)
    a = im.getchannel("A").filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.7))
    im.putalpha(a)
    im = keep_main(im, 0.02)
    return unmix_white(im)


def main():
    raw, out = sys.argv[1], sys.argv[2]
    set_name = sys.argv[sys.argv.index("--set") + 1] if "--set" in sys.argv else os.path.basename(out.rstrip("/"))
    os.makedirs(out, exist_ok=True)
    clips = {}
    files = sorted(glob.glob(os.path.join(raw, "*_0.jpg")))
    for f in files:
        m = re.match(r"[A-Z]+-(.+)_(\d\d)_0\.jpg", os.path.basename(f))
        if not m:
            continue
        clip, idx = m.group(1), int(m.group(2))
        im = cut(f)
        im.save(os.path.join(out, "%s_%02d.png" % (clip, idx)))
        clips.setdefault(clip, []).append(idx)
        print("cut", clip, idx)
    meta = {"fps": FPS, "scale": SCALE, "anchor": list(ANCHOR), "clips": {}}
    for c, ids in clips.items():
        n = max(ids) + 1
        meta["clips"][c] = {"n": n, "loop": LOOPS.get(c, 0.0)}
    json.dump(meta, open(os.path.join(out, "frames.json"), "w"), indent=1)
    # review sheet: every frame on the pale ground and on dark, one row per clip
    tw, th = 120, 175
    cols = max(v["n"] for v in meta["clips"].values())
    rows = len(meta["clips"])
    sheet = Image.new("RGB", (cols * tw * 2 + 110, rows * th), (255, 255, 255))
    d = ImageDraw.Draw(sheet)
    for r, (c, v) in enumerate(sorted(meta["clips"].items())):
        d.text((4, r * th + 80), c, fill=(0, 0, 0))
        for i in range(v["n"]):
            fr = Image.open(os.path.join(out, "%s_%02d.png" % (c, i))).resize((tw, th))
            for j, col in enumerate(((222, 214, 192), (52, 52, 58))):
                tile = Image.new("RGB", (tw, th), col)
                tile.paste(fr, (0, 0), fr)
                sheet.paste(tile, (110 + (i * 2 + j) * tw, r * th))
    sheet.save(os.path.join(ROOT, "art", "prop_previews", "frames_%s.jpg" % set_name), quality=88)


if __name__ == "__main__":
    main()
