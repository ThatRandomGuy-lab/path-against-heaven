"""Cuts the raw paintings of sets.py into game-ready parts:  set_cut.py <set | job name | name-take> ... | sheet <set> ...
Out: art/raw/hd1/cut/sets/<set>/ + info.json (measures and warnings); prop also writes props.json, ui also ui.json.
sets: weapon hand spell form skill talent item floor prop ui.   Paintings that are not there yet are skipped."""
import json, math, os, re, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import sets, shapes
R = sets.comfy.RAW; SRC = R; OUT = os.path.join(R, "cut", "sets"); SHEETS = os.path.join(R, "sheets")
LONG = {"sword": 768, "saber": 768, "spear": 1280}            # width of a weapon texture
GUARD = {"sword": .24, "saber": .22, "spear": .62}; GRIP = {"sword": .12, "saber": .13, "spear": .30}   # as in cutout_rig.gd
TALL = dict(stone_lion=230, stone_lantern=230, bronze_ding=230, sword_grave=260, war_drum=230, war_banner=360, bamboo_clump=520, dead_tree=480, ice_spikes=260, lotus_pond=170, bone_pile=190, broken_pagoda=380, jade_pillar=360, crystal_blue=190, crystal_red=190, spirit_tree=480, weapon_rack=220, formation_stone=280, stone_tablet=300, lava_rock=210, snow_pine=560, mushroom_giant=250, incense_altar=220, grave_mounds=190)
TREES = {"bamboo_clump", "dead_tree", "spirit_tree", "snow_pine", "war_banner"}
WIDE = dict(panel_frame=512, slot_frame=256, button_plate=480, divider=640, bar_frame=640, seal_red=256, map_paper=1024, title_cloud=512); NINE = {"panel_frame", "slot_frame", "button_plate", "bar_frame", "seal_red", "map_paper"}
pic = lambda a: Image.fromarray(np.clip(a, 0, 255).astype("uint8"))
def grow(m, n): return np.asarray(pic(m * 255).filter(ImageFilter.MaxFilter(2 * n + 1))) > 127 if n else m
def blur(f, s): return np.asarray(pic(f * 255).filter(ImageFilter.GaussianBlur(s))).astype(np.float32) / 255

def label(m):
    """Numbers the connected areas of a mask: runs per row, joined where they touch the row above."""
    H, W = m.shape; p = np.zeros((H, W + 2), np.int8); p[:, 1:-1] = m; d = np.diff(p, axis=1).ravel(); w = W + 1
    s, e = np.flatnonzero(d == 1), np.flatnonzero(d == -1); lo, hi = np.searchsorted(e, s - w, "right"), np.searchsorted(s, e - w, "left"); up = list(range(len(s)))
    def root(i):
        while up[i] != i: up[i] = up[up[i]]; i = up[i]
        return i
    for i in np.flatnonzero(hi > lo):
        for j in range(lo[i], hi[i]):
            a, b = root(i), root(j)
            if a != b: up[max(a, b)] = min(a, b)
    ids = np.unique([root(i) for i in range(len(s))], return_inverse=True)[1].ravel() + 1 if len(s) else np.zeros(0, int)
    out = np.zeros(m.shape, np.int32); out[m] = np.repeat(ids, e - s); return out, np.bincount(out.ravel(), minlength=1)

def backdrop(a):
    """The backdrop's kind and its colour at every place (it is never quite even), read from the picture's own border."""
    H, W, _ = a.shape; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); x, y = xx / W - .5, yy / H - .5
    rim = np.zeros((H, W), bool); rim[:8] = rim[-8:] = True; rim[:, :8] = rim[:, -8:] = True; med = np.median(a[rim], 0); ok = rim & (np.abs(a - med).max(2) < 34)
    A = lambda u, v: np.stack([np.ones_like(u), u, v, u * u, v * v, u * v], -1); k = np.linalg.lstsq(A(x[ok], y[ok]), a[ok], rcond=None)[0]; B = np.clip(A(x, y) @ k, med - 24, med + 24).astype(np.float32); r, g, b = med
    return ("green" if g - max(r, b) > 45 else "magenta" if min(r, b) - g > 45 else "grey"), B

def cut(a, shadow=False, reach=6, keep=.004, hole=60, airy=False):
    """Backdrop out: only what hangs together with the border, plus flat holes of the very same colour. RGBA floats 0-255 and warnings."""
    kind, B = backdrop(a); note = []; dist = np.sqrt(((a - B) ** 2).sum(2))
    key = {"green": lambda c: c[..., 1] - np.maximum(c[..., 0], c[..., 2]), "magenta": lambda c: np.minimum(c[..., 0], c[..., 2]) - c[..., 1]}.get(kind)
    if key: k = np.clip(key(a) / np.maximum(key(B), 1), 0, 1); sure = ((k > .74) & (dist < 75)) | ((k > .9) & (a.max(2) > B.max(2) * .95) & (dist < 130)); hue = np.clip(key(a) / np.maximum(a.max(2), 1) / (key(B) / B.max(2)), 0, 1)
    else: k = np.clip(1 - dist / 64, 0, 1); sure = dist < 20; hue = k
    lab, n = label(sure); rim = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])); good = np.zeros(len(n), bool); good[rim] = True
    c0 = np.maximum(n, 1); tone = np.bincount(lab.ravel(), dist.ravel(), len(n)) / c0; big = n > hole * a.shape[0] * a.shape[1] / 6e5
    if key or airy: good |= big & (tone < (30 if key else 11))
    else:   # grey stone on grey: a gap must be as flat as the backdrop itself
        g = a.mean(2) - B.mean(2); q = np.where(grow(~sure, 1), 0, lab).ravel(); c1 = np.maximum(np.bincount(q, minlength=len(n)), 1); m1 = np.bincount(q, g.ravel(), len(n)) / c1; rough = np.sqrt(np.maximum(np.bincount(q, g.ravel() ** 2, len(n)) / c1 - m1 ** 2, 0)); good |= big & (c1 > 20) & (np.abs(m1) < 2.5) & (rough < g[:12].std() * 1.3 + .4)
    if key:   # a brighter green is a gap if it is long and thin (between tassel strings), and a gem if it is round
        for i in np.flatnonzero(big & ~good & (tone < 75))[:200]:
            if i: ev = np.linalg.eigvalsh(np.cov(np.stack(np.nonzero(lab == i)))); good[i] = ev[1] > 14 * max(ev[0], .1)
    good[0] = False; off = good[lab]
    if shadow and key:   # a painted shadow is dark backdrop: a broad strip of the same hue, never the thin soft rim of an outline
        m = (hue > .45) & (a.max(2) > 62) & ~off; w = max(2, round(a.shape[1] / 640)); m = grow(~grow(~m, w), w + 3) & (hue > .4); l2, n2 = label(m); t = np.zeros(len(n2), bool); t[np.unique(l2[grow(off, 2) & m])] = True; t[0] = False; off |= t[l2]
    near = off.copy(); soft = (k > .12) | (hue > .4)
    for _ in range(reach): near |= grow(near, 1) & soft   # a glow or soft edge, only a few pixels deep
    band = grow(near, 1) & ~off; al = np.ones(k.shape, np.float32); al[band] = np.clip((1 - k[band]) * 1.12, 0, 1); al[off] = 0
    c = a.copy(); m = band & (al > .02); c[m] = (a[m] - (1 - al[m])[:, None] * B[m]) / al[m][:, None]; c = c.clip(0, 255); zone = grow(off, 4)   # take the backdrop out of the mixed colour
    if kind == "green": c[..., 1] = np.where(zone, np.minimum(c[..., 1], np.maximum(c[..., 0], c[..., 2])), c[..., 1])
    if kind == "magenta": over = np.where(zone, np.maximum(np.minimum(c[..., 0], c[..., 2]) - c[..., 1], 0), 0); c[..., 0] -= over; c[..., 2] -= over
    cut_off = [s for s, line in (("left", al[:, 1]), ("right", al[:, -2]), ("top", al[1]), ("bottom", al[-2])) if (line > .6).sum() > 5]
    if cut_off: note.append("cut off at the " + ", ".join(cut_off))
    lab, n = label(al > .35); n[0] = 0; small = n < n.max() * keep; small[0] = False
    al = np.where(grow((lab > 0) & ~small[lab], 3), al, 0)   # specks, stray letters and faint leftovers
    al[al < .04] = 0; return np.dstack([c, al * 255]), note
def trim(q, pad=0, level=20):
    ys, xs = np.nonzero(q[..., 3] > level); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1; q = q[y0:y1, x0:x1]; return np.pad(q, ((pad, pad), (pad, pad), (0, 0))) if pad else q
def size(q, w, h):
    """Resize with premultiplied colour, so no dark or green edge comes in."""
    p = q.copy(); p[..., :3] *= q[..., 3:] / 255; ch = [np.asarray(Image.fromarray(p[..., i].astype(np.float32)).resize((max(1, round(w)), max(1, round(h))), Image.LANCZOS)) for i in range(4)]; al = np.clip(ch[3], 0, 255)
    return pic(np.dstack([np.where(al > .5, c * 255 / np.maximum(al, .5), 0) for c in ch[:3]] + [al]))

def measure(al, form):
    """Handle row, thickness and guard of a weapon from its mask (tip to the right)."""
    H, W = al.shape; info = {"form": form, "grip": GRIP[form]}
    def across(x):   # the longest solid stretch of a column: handle and blade, not the tassel strings
        d = np.flatnonzero(np.diff(np.concatenate([[0], al[:, x].astype(np.int8), [0]]))); s, e = d[::2], d[1::2]
        if not len(s): return 0, H / 2
        i = int(np.argmax(e - s)); return e[i] - s[i], (e[i] + s[i]) / 2
    prof = np.array([across(x) for x in range(W)], np.float32); th, mid = np.median(np.stack([np.roll(prof[:, 0], i) for i in range(-2, 3)]), 0), prof[:, 1]
    hx = slice(int(W * (.26 if form == "spear" else .11)), int(W * (.52 if form == "spear" else .19))); thin = th[hx] <= np.percentile(th[hx], 60); row = float(np.median(mid[hx][thin])); t0 = float(np.median(th[hx][thin]))
    if form != "spear":   # where it widens after the handle, and where the blade begins
        z0, z1 = int(W * .15), int(W * .42); wide = np.flatnonzero(th[z0:z1] > t0 * 1.45)
        if len(wide): s = z0 + int(wide[0]); w = int(W * .075); p = s + int(np.argmax(th[s:s + w])); fall = np.flatnonzero(np.diff(th[p:p + w]) < -.5); e = p + (int(fall[-1]) + 1 if len(fall) else 0); info.update(guard_from=round(s / W, 3), guard=round(p / W, 3), blade_from=round(e / W, 3))
    else:                 # where the bare pole ends and the head or its tassel begins
        wide = np.flatnonzero(th[int(W * .55):] > t0 * 2.6); lean = [float(np.median(mid[int(W * f) - 6:int(W * f) + 6])) for f in (.3, .5)]; info["pole_lean_px"] = round(lean[1] - lean[0], 1)
        if len(wide): info["guard"] = round(.55 + float(wide[0]) / W, 3)
    return info, row, t0
def weapon(a, name):
    form = next((f for f in LONG if f"_{f}_" in name), "sword"); q, note = cut(a, shadow=True, keep=.03); q = trim(q); al = q[..., 3] > 128; H, W = al.shape; info, row, t0 = measure(al, form); g = info.get("guard")
    if form == "spear":   # stray thin strokes standing on the bare pole
        z = slice(int(W * .04), int(W * ((g or .7) - .03))); m = al[:, z]; keep = np.asarray(pic(m * 255).filter(ImageFilter.MinFilter(9)).filter(ImageFilter.MaxFilter(9))) > 127; yy = np.abs(np.arange(H) - row)[:, None]; bad = (yy > t0 / 2 + 1) & ~grow(keep, 1); q[:, z, 3] = np.where(bad, 0, q[:, z, 3])
    if g is None: note.append("no guard found")
    elif abs(g - GUARD[form]) > .04: note.append(f"guard at {g}, the rig cuts at {GUARD[form]}")
    if W < a.shape[1] * .8: note.append(f"short: only {W} of {a.shape[1]} px")
    half = int(math.ceil(max(row, H - row))) + 3; o = np.zeros((2 * half, W, 4), np.float32); y = int(round(half - row)); o[y:y + H] = q   # handle on the middle row
    k = LONG[form] / W; info["thickness"] = round(t0 * k, 1); return size(o, LONG[form], 2 * round(half * k)), info, note

DENSE = ("fist_gravity", "fist_chaos", "fist_space", "fist_time", "fist_wood", "fist_dark", "fist_poison", "fist_none", "fist_ice", "fist_blood", "fist_lightning", "fist_magma", "fist_earth", "palm_dark", "palm_gravity", "palm_lightning", "palm_chaos", "palm_magma", "palm_fire", "palm_earth", "palm_wind", "palm_ice")
def glow(a, name):
    """Black to see-through. Light keeps exactly its colour on black; bodies and small gaps inside them stay solid."""
    a = np.clip((a - 12) * 255 / 243, 0, 255); H, W, _ = a.shape; v = a.max(2) / 255; note = []; body = blur(v, 2.2) > .2; dense = any(k in name for k in DENSE)
    if dense: solid = ~grow(~grow(blur(v, 1.6) > .1, 9), 9); body = np.where(np.arange(W)[None] > W * .5, solid, body) if any(k in name for k in ("fist_chaos", "fist_space", "fist_time", "fist_wood")) else solid   # black fur, shells and armour: the drawn lines around them are closed
    lab, n = label(body); n[0] = 0; big = n > max(60, n.max() * .004); big[0] = False; body = big[lab]
    gap, m = label(~body); rim = np.unique(np.concatenate([gap[0], gap[-1], gap[:, 0], gap[:, -1]])); lit = np.bincount(gap.ravel(), v.ravel(), len(m)) / np.maximum(m, 1); fill = (m < H * W * (.03 if "fist_gravity" in name else .012 if dense else .0025)) | (lit > .07); fill[rim] = False; fill[0] = False; body |= fill[gap]
    core = blur(~grow(~body, 3), 1.6); al = np.maximum(v, core * np.clip(.9 + v, 0, 1)); al[al < .03] = 0; q = np.dstack([np.clip(a / np.maximum(al, 1e-3)[..., None], 0, 255), al * 255])
    sides = [s for s, line in (("left", al[:, :3]), ("right", al[:, -3:]), ("top", al[:3]), ("bottom", al[-3:])) if (line > .25).mean() > .02]
    if sides: note.append("runs off the " + ", ".join(sides)); f = lambda n: np.clip(np.arange(n) / (n * .06), 0, 1); fx, fy = np.ones(W), np.ones(H); fx = fx * (f(W) if "left" in sides else 1) * (f(W)[::-1] if "right" in sides else 1); fy = fy * (f(H) if "top" in sides else 1) * (f(H)[::-1] if "bottom" in sides else 1); q[..., 3] *= fy[:, None] * fx[None]
    main, n = label(blur(q[..., 3] / 255, 1) > .16); n[0] = 0; ys, xs = np.nonzero((n > n.max() * .01)[main]); q = q[max(0, ys.min() - 4):ys.max() + 5, max(0, xs.min() - 4):xs.max() + 5]   # far sparks do not count
    e = 6; ramp = lambda n: np.minimum(1, np.minimum(np.arange(n), np.arange(n)[::-1]) / e); q[..., 3] *= ramp(q.shape[0])[:, None] * ramp(q.shape[1])[None]
    h, w = q.shape[:2]; m = q[..., 3] * q[..., :3].max(2); at = float((m.sum(0) * np.arange(w)).sum() / m.sum() / w); info = {"weight_x": round(at, 2), "aspect": round(w / h, 2)}
    if at < .47: note.append(f"weight at {at:.2f}: may point left")
    if w < h * 1.1: note.append("not longer than high: no movement to the right")
    k = min(1, (960 if "finger" in name else 640) / w); return size(q, w * k, h * k), info, note

RING = {}
def ring(tint, N=1024):
    """A cast bronze ring with a jade inlay, thunder pattern and four cloud clasps, lit from the upper left. Drawn as a height map."""
    if tint in RING: return RING[tint]
    yy, xx = np.mgrid[0:N, 0:N].astype(np.float32); c = N / 2 - .5; r = np.hypot(xx - c, yy - c) / (N / 2); an = np.arctan2(yy - c, xx - c)
    hump = lambda a, b: np.sqrt(np.clip(1 - ((r - (a + b) / 2) / ((b - a) / 2)) ** 2, 0, 1)); h = 26 * hump(.925, .995) + 15 * hump(.845, .93) + 17 * hump(.795, .85); jade = ((r > .853) & (r < .922)).astype(np.float32)
    m = Image.new("L", (N, N)); d = ImageDraw.Draw(m); P = lambda t, q: (c + math.cos(t) * q * N / 2, c + math.sin(t) * q * N / 2); n = 40   # thunder pattern: square spirals round the inlay
    for i in range(n): t = 2 * math.pi * i / n; u = 2 * math.pi / n; d.line([P(t + u * x, y) for x, y in ((.06, .867), (.06, .909), (.8, .909), (.8, .879), (.34, .879), (.34, .895), (.58, .895))], fill=255, width=5, joint="curve")
    gild = np.asarray(m.filter(ImageFilter.GaussianBlur(.8))).astype(np.float32) / 255; h += gild * 7
    k = Image.new("L", (N, N)); d = ImageDraw.Draw(k)
    for i in range(4):   # ruyi cloud clasps
        t = i * math.pi / 2; u = lambda x, y, s: (lambda p: d.ellipse([p[0] - s, p[1] - s, p[0] + s, p[1] + s], fill=255))(P(t + x, y)); [u(x, y, s) for x, y, s in ((-.115, .905, 27), (.115, .905, 27), (0, .87, 40), (-.055, .925, 30), (.055, .925, 30), (0, .80, 20))]
    clasp = np.asarray(k.filter(ImageFilter.GaussianBlur(2))).astype(np.float32) / 255; dome = np.asarray(k.filter(ImageFilter.GaussianBlur(11))).astype(np.float32) / 255; h = h * (1 - clasp) + clasp * (16 + 30 * dome); jade *= (1 - clasp) * (1 - gild)
    for i in range(4): p = P(i * math.pi / 2, .885); q = np.hypot(xx - p[0], yy - p[1]) / 17; gem = q < 1; h = np.where(gem, 40 + 14 * np.sqrt(np.clip(1 - q * q, 0, 1)), h); jade = np.where(gem, 1, jade)
    gy, gx = np.gradient(h); z = 1 / np.sqrt(gx * gx + gy * gy + 1); L = np.clip((gx * .55 + gy * .62) * z * .95 + z * .56, 0, 1.3)
    bronze = np.array((196, 146, 74), np.float32) * (1 - .10 * np.sin(an * 5 + 1))[..., None]; stone = np.array({"skill": (58, 142, 124), "talent": (168, 52, 44), "form": (62, 84, 122)}.get(tint, (58, 142, 124)), np.float32); base = bronze * (1 - jade[..., None]) + stone * jade[..., None]
    rgb = base * (.30 + .95 * L)[..., None] + 255 * (np.clip(L - .86, 0, 1) ** 1.5 * 1.7)[..., None]; gap = np.minimum(np.abs(r - .927), np.abs(r - .8475)) * N / 2; rgb *= (1 - .55 * np.clip(1 - gap / 4, 0, 1) * (1 - clasp))[..., None]
    cover = np.maximum(np.clip((.997 - r) * N / 2, 0, 1) * np.clip((r - .797) * N / 2, 0, 1), clasp * (r < .997)); RING[tint] = rgb.clip(0, 255), cover, r; return RING[tint]
def icon(a, name):
    """Scene to round medallion: the crop leans towards the part with the most detail, then the ring goes on top."""
    H, W, _ = a.shape; g = a.mean(2); e = np.abs(np.gradient(blur(g / 255, 2))[0]) + np.abs(np.gradient(blur(g / 255, 2))[1]); e = e * (e > np.percentile(e, 80)); yy, xx = np.mgrid[0:H, 0:W]; s = int(min(H, W) * .9); lim = (W - s) // 2, (H - s) // 2
    cx = np.clip((e * xx).sum() / e.sum() - W / 2, -lim[0], lim[0]); cy = np.clip((e * yy).sum() / e.sum() - H / 2, -lim[1], lim[1]); x, y = int(lim[0] + cx), int(lim[1] + cy); N = 1024; rgb, cover, r = ring(name.split("_")[0]); n = int(N * .84); o = (N - n) // 2
    p = np.zeros((N, N, 3), np.float32); p[o:o + n, o:o + n] = np.asarray(pic(a[y:y + s, x:x + s]).resize((n, n), Image.LANCZOS)); p *= (1 - .55 * np.clip((r - .60) / .20, 0, 1) ** 2)[..., None]   # shade under the rim
    c = p * (1 - cover[..., None]) + rgb * cover[..., None]; al = np.maximum((r < .82), cover) * 255; im = size(np.dstack([c, al]), 256, 256); al = im.getchannel("A"); im = im.convert("RGB").filter(ImageFilter.UnsharpMask(1.2, 60, 2)); im.putalpha(al)
    small = np.asarray(im.convert("L").resize((64, 64), Image.LANCZOS)).astype(np.float32)[14:50, 14:50]; info = {"contrast_small": round(float(small.std()), 1), "crop": [x, y, s]}; return im, info, ["flat when small"] if small.std() < 26 else []

def item(a, name):
    q, note = cut(a); q = trim(q); h, w = q.shape[:2]; k = 232 / max(w, h); m = size(q, w * k, h * k); o = Image.new("RGBA", (256, 256)); o.paste(m, ((256 - m.width) // 2, (256 - m.height) // 2)); fill = float((np.asarray(o)[..., 3] > 128).mean())
    if fill < .12: note.append(f"thin: fills only {fill:.0%}")
    return o, {"fill": round(fill, 2)}, note

def wrap_blur(f, s):   # a blur that runs on over the borders of the tile
    fy, fx = np.fft.fftfreq(f.shape[0])[:, None], np.fft.rfftfreq(f.shape[1])[None]; return np.fft.irfft2(np.fft.rfft2(f) * np.exp(-2 * (math.pi * s) ** 2 * (fx ** 2 + fy ** 2)), f.shape).astype(np.float32)
def seam(a, o):
    """Joins right edge to left edge along the path where the two overlapping strips differ least."""
    N = a.shape[1]; L, Rr = a[:, :o], a[:, N - o:]; e = ((L - Rr) ** 2).sum(2); e = np.concatenate([e] * 3); c = e.copy()   # three rounds, so the path meets itself at top and bottom
    for y in range(1, len(c)): p = np.pad(c[y - 1], 1, constant_values=1e18); c[y] += np.minimum(np.minimum(p[:-2], p[1:-1]), p[2:])
    H = len(a); x = int(np.argmin(c[-1])); path = np.zeros(len(c), int)
    for y in range(len(c) - 1, -1, -1):
        path[y] = x
        if y: lo = max(0, x - 1); x = lo + int(np.argmin(c[y - 1][lo:x + 2]))
    path = path[H:2 * H].astype(np.float32); m = np.clip((np.arange(o)[None] - path[:, None]) / 6 + .5, 0, 1)[..., None]; out = a[:, :N - o].copy(); out[:, :o] = Rr * (1 - m) + L * m; return out
def even(a, s, k):   # even brightness and colour over the whole tile; mirrored, so a slope from side to side goes too
    H, W, _ = a.shape; return np.dstack([a[..., i] + k * (a[..., i].mean() - wrap_blur(np.pad(a[..., i], ((0, H), (0, W)), mode="symmetric"), s)[:H, :W]) for i in range(3)])
def joint(a, n=4):   # slabs: take off so much on both sides that the joint on the border is as wide as the others
    N = a.shape[1]; g = a.mean((0, 2)); g = g - np.median(g); s = N // n; ref = np.mean([g[i * s - 20:i * s + 20] for i in range(1, n)], 0)
    e, l, r = min((float(np.abs(np.concatenate([g[N - 20 - r:N - r], g[l:l + 20]]) - ref).sum()), l, r) for l in range(15) for r in range(15)); return a[:, l:N - r]
def match(a, w=90):   # slabs: the joint already lies on the border; only the tone on both sides has to meet
    N = a.shape[1]; d = a[:, :10].mean(1) - a[:, -10:].mean(1); d = np.stack([np.convolve(np.pad(d[:, i], 20, mode="wrap"), np.ones(41) / 41, "valid") for i in range(3)], 1); f = np.clip(1 - np.arange(N) / w, 0, 1)[None, :, None] ** 2; return a - d[:, None] / 2 * f + d[:, None] / 2 * f[:, ::-1]
def floor(a, name):
    key = name.replace("ground_tex_", ""); slabs = bool(shapes.FL.get(key, [0] * 6)[5]); T = lambda x: x.transpose(1, 0, 2)
    if slabs: n = int(shapes.FL[key][3] ** .5); a = even(a, 230, .45); a = T(joint(T(joint(a, n)), n)); a = T(match(T(match(a))))
    else: a = even(a, 70, .9); a = seam(a, 160); a = T(seam(T(a), 160))
    a = np.asarray(pic(a).resize((1024, 1024), Image.LANCZOS)).astype(np.float32); g = a.mean(2); step = lambda g: float(np.abs(g[:, 0] - g[:, -1]).mean() / max(.5, np.abs(np.diff(g, axis=1)).mean(0).max())); s = max(step(g), step(g.T)); low = wrap_blur(g, 90)
    info = {"slabs": slabs, "seam_vs_worst_inner_line": round(s, 2), "unevenness": round(float(low.std()), 1)}; return pic(a), info, ["seam may show"] if s > (1.3 if slabs else 1.1) else []

def prop(a, name):
    key = name.replace("prop_", ""); q, note = cut(a, reach=2, keep=.006, **(dict(airy=True, hole=16) if key in TREES or key in ('weapon_rack', 'war_drum', 'sword_grave') else {})); q = trim(q); h, w = q.shape[:2]; k = TALL.get(key, 260) / h; im = size(q, w * k, h * k); al = np.asarray(im)[..., 3] > 128; w, h = im.size
    foot = np.flatnonzero(al[int(h * .9):].any(0)); x0, x1 = (int(foot[0]), int(foot[-1])) if len(foot) else (0, w); flat = key == "lotus_pond"; r = 0 if flat else 36 if key in TREES else int(np.clip((x1 - x0) * .28, 34, 80))
    return im, {"size": [w, h], "anchor": [round((x0 + x1) / 2, 1), h], "radius": r, "solid": not flat, "decal": flat, "vary": key not in ("weapon_rack", "stone_tablet", "war_banner")}, note

def patch(im):
    """Nine-patch margins: how far in from each side the lines stop being all alike."""
    q = np.asarray(im).astype(np.float32); q = np.dstack([q[..., :3] * q[..., 3:] / 255, q[..., 3]])
    def side(v):   # v: lines x along x channels
        v = np.stack([np.asarray(pic(v[..., i]).filter(ImageFilter.GaussianBlur(1.5))).astype(np.float32) for i in range(4)], 2); n = len(v); mid = np.median(v[int(n * .35):int(n * .65)], 0); d = np.abs(v - mid).mean((1, 2)); lim = max(6, np.percentile(d[int(n * .35):int(n * .65)], 95) * 1.6); far = np.flatnonzero(d > lim); a, b = far[far < n * .4], far[far > n * .6]
        return int(a[-1]) + 2 if len(a) else 0, n - int(b[0]) + 1 if len(b) else 0
    l, r = side(q.transpose(1, 0, 2)); t, b = side(q); return {"left": l, "top": t, "right": r, "bottom": b}
def ui(a, name):
    key = name.replace("ui_", ""); q, note = cut(a); q = trim(q, 2); h, w = q.shape[:2]; k = WIDE.get(key, 512) / w; im = size(q, w * k, h * k); info = {"size": list(im.size)}; extra = {}
    if key in NINE:
        info["margins"] = m = patch(im); W, H = im.size
        if m["left"] + m["right"] > W * .8 or m["top"] + m["bottom"] > H * .9: note.append("no even middle to stretch")
    if key in ("bar_frame", "slot_frame"):   # a second copy with an open middle, to lie over a bar or an icon
        p = np.asarray(im).astype(np.float32).copy(); c = p[H // 2 - 3:H // 2 + 4, W // 2 - 8:W // 2 + 9, :3].reshape(-1, 3); med = np.median(c, 0); near = np.sqrt(((p[..., :3] - med) ** 2).sum(2)) < 46; lab, n = label(~grow(~near, 4)); i = int(np.bincount(lab[H // 2 - 3:H // 2 + 4, W // 2 - 8:W // 2 + 9].ravel()).argmax())
        if i: hole = grow(lab == i, 4) & near; hole = ~grow(~grow(hole, 2), 2); p[..., 3] *= 1 - blur(hole, .8); extra["_open"] = pic(p); ys, xs = np.nonzero(hole); info["opening"] = [int(xs.min()), int(ys.min()), int(xs.max() - xs.min() + 1), int(ys.max() - ys.min() + 1)]
    return im, info, note, extra

DO = dict(weapon=weapon, hand=glow, spell=glow, form=icon, skill=icon, talent=icon, item=item, floor=floor, prop=prop, ui=ui)
def jobs(): return {j["name"][:-2]: j["set"] for j in sets.jobs()}
def kind(name, J):
    if name in J: return J[name]
    f = re.match(r"(combo|wpn|tech|hand|motif)_([a-z]+)", name)   # hands and older try-outs that are in no list
    return None if not f else "weapon" if f[2] in LONG and f[1] != "tech" else "item" if f[1] == "wpn" else "spell" if f[2] == "spell" else "hand"
def run(names):
    J = jobs(); J.update({f"combo_{f}_{e}": "hand" for f in ("fist", "palm") for e in sets.EL}); todo = []; miss = {}
    for n in names:
        base, take = (n[:-len(n.split("-")[-1]) - 1], n.split("-")[-1]) if "-" in n else (n, "0"); todo += [(k, "0", True) for k, s in J.items() if s == n] if n in DO else [(base, take, False)]
    for n, take, group in todo:
        s = kind(n, J); p = os.path.join(SRC, f"{n}-{take}.png" if SRC == R else f"{n}.png")
        if s is None: print(f"{n}: not a name of any set"); continue
        if not os.path.exists(p): miss.setdefault(s, []).append(n); continue
        try: a = np.asarray(Image.open(p).convert("RGB")).astype(np.float32)
        except OSError: print(f"{n}-{take}: not readable yet, skipped"); continue   # a painter may be writing it
        im, info, note, *more = DO[s](a, n); d = os.path.join(OUT, s); os.makedirs(d, exist_ok=True); out = n if n in J else n + "-" + take
        if s == "floor": im.save(f"{d}/{out}.jpg", quality=93, subsampling=0)
        else: im.save(f"{d}/{out}.png", optimize=True)
        for k, m in (more[0] if more else {}).items(): m.save(f"{d}/{out}{k}.png", optimize=True)
        f = f"{d}/info.json"; I = json.load(open(f, encoding="utf-8")) if os.path.exists(f) else {}; I[out] = {"take": take, "out": list(im.size), **info, "warnings": note}; json.dump(I, open(f, "w", encoding="utf-8"), indent=1)
        if s in ("prop", "ui"): json.dump({k.split("_", 1)[1]: {x: y for x, y in v.items() if x not in ("take", "out", "warnings")} for k, v in I.items()}, open(f"{d}/{'props' if s == 'prop' else 'ui'}.json", "w"), indent=None if s == "prop" else 1)
        print(f"{n}-{take} -> {s} {im.size} {info}" + ("  !! " + "; ".join(note) if note else ""), flush=True)
    for s, m in miss.items(): print(f"{s}: {len(m)} not painted yet" + (": " + " ".join(m) if len(m) < 9 else ""))

def sheet(s):
    d = os.path.join(OUT, s); F = sorted(f for f in os.listdir(d) if f.endswith((".png", ".jpg"))) if os.path.isdir(d) else []; LIGHT, DARK = (226, 220, 204), (34, 36, 44); os.makedirs(SHEETS, exist_ok=True)
    if not F: return print(f"{s}: nothing cut yet")
    long = s in ("weapon", "hand", "spell"); cw, ch = (620, 210) if s == "weapon" else (420, 270) if long else (256, 256) if s in ("form", "skill", "talent", "item") else (768, 768) if s == "floor" else (380, 380); g = 0 if s == "floor" else 220 if s == "prop" else 180; per = 1 if long else {"floor": 2, "prop": 2, "ui": 1}.get(s, 2); W = 2 * cw + g if s != "floor" else cw; n = 4 if s == "floor" else 16 if s in ("prop", "ui") else 12 if long else 24
    for page in range(0, len(F), n):
        G = F[page:page + n]; o = Image.new("RGB", (W * per, (ch + 18) * math.ceil(len(G) / per)), (90, 92, 98)); t = ImageDraw.Draw(o)
        for i, f in enumerate(G):
            x, y = i % per * W, i // per * (ch + 18); m = Image.open(os.path.join(d, f)); t.text((x + 4, y + 3), f, fill=(255, 255, 255)); y += 18
            if s == "floor": m = m.resize((256, 256), Image.LANCZOS); [o.paste(m, (x + a * 256, y + b * 256)) for a in range(3) for b in range(3)]; continue
            m = m.convert("RGBA"); k = min((cw - 8) / m.width, (ch - 8) / m.height, 1.6); b = m.resize((max(1, int(m.width * k)), max(1, int(m.height * k))), Image.LANCZOS)
            for j, c in enumerate((LIGHT, DARK)): o.paste(c, (x + j * cw, y, x + (j + 1) * cw, y + ch)); o.paste(b, (x + j * cw + (cw - b.width) // 2, y + (ch - b.height) // 2), b)
            w = 210 if "spear" in f else 95 if s == "weapon" else 120 if long else 128 if s in ("form", "skill", "talent", "item") else m.width * .5; c = m.resize((max(1, int(w)), max(1, int(m.height * w / m.width))), Image.LANCZOS); w0 = x + 2 * cw
            for j, col in enumerate(((112, 140, 86), (60, 62, 72))): h = ch // 2; o.paste(col, (w0, y + j * h, w0 + g, y + (j + 1) * h)); z = c if c.height <= h and c.width <= g else c.resize([max(1, int(v * min(h / c.height, g / c.width))) for v in c.size], Image.LANCZOS); o.paste(z, (w0 + (g - z.width) // 2, y + j * h + (h - z.height) // 2), z)
        p = os.path.join(SHEETS, f"sets_{s}{'' if not page else '_' + str(page // n + 1)}.jpg"); o.save(p, quality=90); print(p, o.size, len(G))
if __name__ == "__main__":
    A = sys.argv[1:]
    if "--guides" in A: A.remove("--guides"); SRC = sets.G; OUT = os.path.join(OUT, "_guide_test"); SHEETS = OUT   # dry run on the drawn guides, kept apart from the real parts
    if not A: print(__doc__)
    elif A[0] == "sheet": [sheet(s) for s in A[1:]]
    else: run(A)
