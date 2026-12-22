#!/usr/bin/env python3
"""DESIGN/33 §3: take every painted face apart, so that code can move it.
  python3 tools/portrait_parts/face_split.py [--sheet out.jpg]
Reads  art/people_faces/<gender>/face_<id>.png and face_<id>_iris.png (624x912, all heads in the same place)
Writes project/art/people/<gender>/f/<id>_skin.png   the face without brows, eyes and mouth
                                         _white.png  what is seen through the open lids (without the iris)
                                         _iris.png   the iris
                                         _lash.png   upper lid with lashes, and the lower lid line
                                         _brow.png   both brows
                                         _mouth.png  the closed mouth
       project/data/faces.json            {gender: {id: {rects, lids: [[top, bottom] x COLS per eye], lip, tone}}}
All parts are cut to their rectangle (in face pixels), which stands in faces.json."""
import glob, json, os, sys
import cv2
import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ART = os.path.join(ROOT, "project", "art", "people")
SRC = os.path.join(ROOT, "art", "people_faces")   # the whole painted faces: raw material, not in the game
COLS = 16
# boxes in the 624x912 frame: brows, eyes (left, right), mouth
BOX = {"female": {"brow": (196, 336, 446, 384), "eyes": ((196, 366, 300, 446), (342, 366, 446, 446)), "mouth": (266, 503, 374, 556)},
       "male": {"brow": (186, 322, 464, 372), "eyes": ((190, 366, 304, 440), (346, 366, 460, 440)), "mouth": (258, 503, 392, 556)}}


def sat(a):
    mx, mn = a[..., :3].max(-1), a[..., :3].min(-1)
    return (mx - mn) / np.maximum(mx, 1.0)


def lum(a):
    return a[..., :3] @ np.array([0.3, 0.59, 0.11])


def grow(m, r):
    return cv2.dilate(m.astype(np.uint8), cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))) > 0


def keep(m, seed):
    """the connected pieces of m that touch seed"""
    n, lab = cv2.connectedComponents(m.astype(np.uint8), connectivity=8)
    ids = set(np.unique(lab[seed & m])) - {0}
    return np.isin(lab, list(ids))


def opening(face, iris, box):
    """The eye between its lids. The white is not equally white in every face: the first limit that gives a whole eye wins."""
    best = None
    for lim in (0.105, 0.085, 0.13, 0.16, 0.07, 0.2):
        for close in (3, 5):
            try:
                o = _opening(face, iris, box, lim, close)
            except ValueError:
                continue
            h = (o[2] - o[1])[o[3] - box[0]:o[4] - box[0] + 1]
            width, height = o[4] - o[3], h.max()
            bad = abs(width - 66) / 12.0 + max(0.0, height - 36) / 4.0 + max(0.0, 20 - height) / 4.0 + np.abs(np.diff(h)).max() / 8.0
            if best is None or bad < best[0]:
                best = (bad, o, width, height)
    return best[1]


def _opening(face, iris, box, lim, close):
    x0, y0, x1, y1 = box
    f, i = face[y0:y1, x0:x1], iris[y0:y1, x0:x1]
    ir = i[..., 3] > 90
    white = (sat(f) < lim) & (lum(f) > 120) & (f[..., 3] > 200)
    m = keep(cv2.morphologyEx((white | ir).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((close, close), np.uint8)) > 0, grow(ir, 3))
    xs = np.where(m.any(0))[0]
    cx = np.where(ir.any(0))[0]
    mid = (cx.min() + cx.max()) / 2.0
    # columns that belong to the eye: joined to the iris, no gaps
    a, b = int(mid), int(mid)
    while a - 1 >= 0 and m[:, a - 1].any():
        a -= 1
    while b + 1 < m.shape[1] and m[:, b + 1].any():
        b += 1
    top, bot = np.zeros(m.shape[1]), np.zeros(m.shape[1])
    for x in range(a, b + 1):
        ys = np.where(m[:, x])[0]
        top[x], bot[x] = ys.min(), ys.max() + 1
    k = np.ones(5) / 5.0
    for arr in (top, bot):
        arr[a:b + 1] = np.convolve(np.pad(arr[a:b + 1], 2, mode="edge"), k, "valid")
    full = np.zeros_like(m)
    for x in range(a, b + 1):
        full[int(round(top[x])):int(round(bot[x])), x] = True
    return full, top + y0, bot + y0, a + x0, b + x0, mid + x0


def split(g, fid):
    face = cv2.cvtColor(cv2.imread(os.path.join(SRC, g, "face_%s.png" % fid), cv2.IMREAD_UNCHANGED), cv2.COLOR_BGRA2RGBA).astype(np.float32)
    iris = cv2.cvtColor(cv2.imread(os.path.join(SRC, g, "face_%s_iris.png" % fid), cv2.IMREAD_UNCHANGED), cv2.COLOR_BGRA2RGBA).astype(np.float32)
    H, W = face.shape[:2]
    box = BOX[g]
    out = {}
    erase = np.zeros((H, W), bool)
    info = {"rects": {}, "eyes": []}
    low = face[500:560, 262:382]   # around the mouth, only what is lit
    lit = lum(low) > 0.93 * np.percentile(lum(low), 80)
    skin_tone = np.median(low[lit][:, :3], axis=0)
    lash = np.zeros((H, W), bool)
    openm = np.zeros((H, W), bool)
    for e in box["eyes"]:
        m, top, bot, a, b, mid = opening(face, iris, e)
        x0, y0, x1, y1 = e
        openm[y0:y1, x0:x1] |= m
        reg = face[y0:y1, x0:x1]
        dark = (lum(reg) < 0.62 * lum(skin_tone[None, None])[0, 0]) & ~m
        near = grow(m, 3)
        l = keep(dark & (np.arange(y0, y1)[:, None] > (min(top[a - x0:b - x0 + 1]) - 14)), near)
        lash[y0:y1, x0:x1] |= l
        cols = np.linspace(a, b, COLS)
        info["eyes"].append({"x": [int(a), int(b)], "mid": round(float(mid), 1),
                             "top": [round(float(np.interp(c, np.arange(x0, x1), top)), 1) for c in cols],
                             "bot": [round(float(np.interp(c, np.arange(x0, x1), bot)), 1) for c in cols]})
    x0, y0, x1, y1 = box["brow"]
    reg = face[y0:y1, x0:x1]
    grey = (sat(reg) < 0.22) & (lum(reg) < 215)
    dark = lum(reg) < 0.5 * lum(skin_tone[None, None])[0, 0]
    bm = (grey | dark) & (reg[..., 3] > 200)
    bm &= ~grow(lash | openm, 3)[y0:y1, x0:x1]
    n, lab, st, _ = cv2.connectedComponentsWithStats(cv2.morphologyEx(bm.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)), connectivity=8)
    brow = np.zeros((H, W), bool)
    for side in (0, 1):
        half = (x1 - x0) // 2
        best = [i for i in range(1, n) if (st[i, 0] + st[i, 2] / 2 < half) == (side == 0) and st[i, 4] > 60]
        best.sort(key=lambda i: -st[i, 4])
        for i in best[:1]:
            big = lab == i
            thick = cv2.morphologyEx(big.astype(np.uint8), cv2.MORPH_OPEN, np.ones((4, 4), np.uint8)) > 0   # without the thin line to the ear
            brow[y0:y1, x0:x1] |= big & grow(thick, 4)
    x0, y0, x1, y1 = box["mouth"]
    reg = face[y0:y1, x0:x1]
    diff = np.abs(reg[..., :3] - skin_tone).sum(-1)
    mouth = np.zeros((H, W), bool)
    mm = diff > 34
    seed = np.zeros_like(mm); seed[int((y1 - y0) * 0.08):int((y1 - y0) * 0.8), int((x1 - x0) * 0.25):int((x1 - x0) * 0.75)] = True
    mouth[y0:y1, x0:x1] = keep(cv2.morphologyEx(mm.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)) > 0, seed)
    reds = (sat(reg) > 0.55) & (lum(reg) > 40) & mouth[y0:y1, x0:x1]
    info["lip"] = "%02x%02x%02x" % tuple(int(v) for v in np.median(reg[reds][:, :3], axis=0)) if reds.sum() > 150 else ""
    info["tone"] = "%02x%02x%02x" % tuple(int(v) for v in skin_tone)

    # how much this face smiles by nature: the corners of the mouth above its middle, in pixels
    dk = np.where(mouth, lum(face), 999.0)[y0:y1, x0:x1]
    cols = [x for x in range(dk.shape[1]) if dk[:, x].min() < 170]
    line = {x: float(np.argmax(dk[:, x] < 170)) for x in cols}   # the first dark line from above: where the lips meet
    if len(cols) > 20:
        a, b = cols[0], cols[-1]
        ends = [line[x] for x in cols if x - a < 7 or b - x < 7]
        mids = [line[x] for x in cols if abs(x - (a + b) / 2) < 12]
        info["smile"] = round(float(np.clip(np.median(mids) - np.median(ends), -7, 13)), 1) if mids and ends else 0.0
    else:
        info["smile"] = 0.0
    erase = grow(brow, 3) | grow(lash | openm, 2) | grow(mouth, 3)
    rgb = cv2.inpaint(np.clip(face[..., :3], 0, 255).astype(np.uint8), erase.astype(np.uint8), 5, cv2.INPAINT_TELEA)
    # the lids are plain skin, not a smear: blend towards the tone around the eye
    soft = cv2.GaussianBlur(rgb, (0, 0), 5)
    a = cv2.GaussianBlur(erase.astype(np.float32), (0, 0), 1.2)[..., None]
    rgb = (rgb * (1 - a) + soft * a)
    for e in box["eyes"]:   # a clean lid
        x0, y0, x1, y1 = e
        reg = face[y0:y1, x0:x1]
        ok = (lum(reg) > 0.9 * float(lum(skin_tone[None, None])[0, 0])) & (sat(reg) > 0.08) & (sat(reg) < 0.3) & ~(openm | lash)[y0:y1, x0:x1]
        lid = np.median(reg[ok][:, :3], axis=0) if ok.sum() > 50 else skin_tone
        m = np.zeros((H, W), np.float32); m[y0:y1, x0:x1] = grow(lash | openm, 2)[y0:y1, x0:x1]
        m = cv2.GaussianBlur(m, (0, 0), 1.5)[..., None]
        rgb = rgb * (1 - m) + lid * m
    m = cv2.GaussianBlur(grow(mouth, 3).astype(np.float32), (0, 0), 2.0)[..., None]
    rgb = rgb * (1 - m) + skin_tone * m
    skin = np.dstack([rgb, face[..., 3]])

    def part(name, mask, src, feather=1):
        al = cv2.GaussianBlur(grow(mask, 1).astype(np.float32), (0, 0), 0.7) if feather else mask.astype(np.float32)
        p = np.dstack([src[..., :3], np.minimum(src[..., 3], al * 255.0)])
        ys, xs = np.where(p[..., 3] > 2)
        if len(ys) == 0:
            return
        r = [max(0, xs.min() - 4), max(0, ys.min() - 4), min(W, xs.max() + 5), min(H, ys.max() + 5)]
        out[name] = p[r[1]:r[3], r[0]:r[2]]
        info["rects"][name] = [int(r[0]), int(r[1]), int(r[2] - r[0]), int(r[3] - r[1])]

    # white of the eye: also behind the iris, so that the iris can look aside
    wsrc = face.copy()
    irm = grow(iris[..., 3] > 40, 2) & openm
    wrgb = cv2.inpaint(np.clip(face[..., :3], 0, 255).astype(np.uint8), (irm | (grow(openm, 4) & ~openm)).astype(np.uint8), 3, cv2.INPAINT_TELEA)
    wsrc[..., :3] = wrgb
    white_rgb = np.array([246, 246, 250], np.float32)
    s = sat(wsrc)[..., None]
    wsrc[..., :3] = np.where(s > 0.12, white_rgb * (lum(wsrc)[..., None] / 246.0).clip(0.75, 1.0), wsrc[..., :3])
    wsrc[..., 3] = 255
    part("white", openm, wsrc)
    # the iris keeps its dark ring from the face picture
    ring = grow(iris[..., 3] > 90, 2) & openm
    isrc = face.copy(); isrc[..., 3] = 255
    ia = iris[..., 3:4] / 255.0
    isrc[..., :3] = isrc[..., :3] * (1 - ia) + iris[..., :3] * ia
    part("iris", ring, isrc)
    part("lash", lash, face)
    part("brow", brow, face)
    part("mouth", mouth, face)
    ys, xs = np.where(skin[..., 3] > 0)
    r = [xs.min(), ys.min(), xs.max() + 1, ys.max() + 1]
    out["skin"] = skin[r[1]:r[3], r[0]:r[2]]
    info["rects"]["skin"] = [int(r[0]), int(r[1]), int(r[2] - r[0]), int(r[3] - r[1])]
    return out, info, face, iris


def main():
    data = {}
    tiles = []
    for g in ("female", "male"):
        data[g] = {}
        os.makedirs(os.path.join(ART, g, "f"), exist_ok=True)
        for f in sorted(glob.glob(os.path.join(SRC, g, "face_*.png"))):
            fid = os.path.basename(f)[5:-4]
            if fid.endswith("_iris"):
                continue
            out, info, face, iris = split(g, fid)
            for n, p in out.items():
                cv2.imwrite(os.path.join(ART, g, "f", "%s_%s.png" % (fid, n)), cv2.cvtColor(np.clip(p, 0, 255).astype(np.uint8), cv2.COLOR_RGBA2BGRA))
            data[g][fid] = info
            if len(sys.argv) > 2:
                bg = np.full((912, 624, 3), 205, np.float32)
                def over(b, p, r):
                    al = p[..., 3:4] / 255.0
                    b[r[1]:r[1] + r[3], r[0]:r[0] + r[2]] = b[r[1]:r[1] + r[3], r[0]:r[0] + r[2]] * (1 - al) + p[..., :3] * al
                old = bg.copy(); over(old, face, [0, 0, 624, 912]); over(old, iris, [0, 0, 624, 912])
                s = bg.copy(); over(s, out["skin"], info["rects"]["skin"])
                n = s.copy()
                for k in ("white", "iris", "lash", "brow", "mouth"):
                    if k in out:
                        over(n, out[k], info["rects"][k])
                tiles.append(np.hstack([q[330:575, 180:470] for q in (old, s, n)]))
                d = np.abs(old - n)[330:575, 180:470].mean()
                bad = [round(max(e["bot"][i] - e["top"][i] for i in range(COLS)), 1) for e in info["eyes"]] + [e["x"][1] - e["x"][0] for e in info["eyes"]]
                print(g, fid, bad, "difference %.2f" % d, "lip", info["lip"], {k: info["rects"].get(k) for k in ("brow", "mouth")})
    json.dump(data, open(os.path.join(ROOT, "project", "data", "faces.json"), "w"), separators=(",", ":"))
    if len(sys.argv) > 2:
        while len(tiles) % 4:
            tiles.append(np.full_like(tiles[0], 205))
        rows = [np.hstack(tiles[i:i + 4]) for i in range(0, len(tiles), 4)]
        im = np.vstack(rows)
        cv2.imwrite(sys.argv[2], cv2.cvtColor(cv2.resize(im.astype(np.uint8), None, fx=0.62, fy=0.62, interpolation=cv2.INTER_AREA), cv2.COLOR_RGB2BGR))


main()
