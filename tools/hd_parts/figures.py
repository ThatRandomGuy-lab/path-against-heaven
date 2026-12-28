"""Beasts and fighter outfits: painted as one whole figure over the rig at rest, then split again along the rig's own limbs.
  figures.py guides | paint|test [names] | cut <name>-<take> ..."""
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
import comfy, sets, shapes
from gear import KEYS, NEG, GREEN, MAG
R = comfy.RAW; G = os.path.join(R, "guides"); KEEP = ("head", "hair_back")   # a fighter's own face and hair stay
LOOK = {"wolf_hd": "black spirit wolf with glowing blue rune marks and a blue flame tail", "fox": "white nine tailed fox spirit beast, (nine long fluffy white fox tails spread wide behind it:1.4), blue flame tail tips, red marks, pale blue flame tips, long pointed ears", "tiger": "white tiger spirit beast, black stripes, heavy shoulders, golden forehead mark, long striped tail", "hound": "black hell hound, glowing red cracks in the hide, ember mane, three burning tails, spiked collar",
 "qilin": "golden qilin, teal dragon scales, antlers, flowing cloud mane, hooves, lion tail", "boar_hd": "black iron hide boar with bronze armour like plates, big tusks, molten orange hooves", "ox": "dark bronze demon ox with great curved golden horns, stone plates on the back, nose ring, hooves", "ape_hd": "brown spirit ape with stone covered arms glowing green", "bear": "huge dark demon bear standing on two legs, bone skull mask, bone shoulder armour, red glowing claws",
 "hawk_hd": "thunder hawk with white and blue feathers and small lightning arcs", "crane": "white immortal crane with black wing tips, red crown, slender neck", "phoenix": "red and golden fire phoenix with golden crest and long burning tail feathers"}
def blur(a, r): return np.asarray(Image.fromarray((a * 255).clip(0, 255).astype("uint8")).filter(ImageFilter.GaussianBlur(r))).astype(np.float32) / 255
WIPE = {"qilin-0": (.47, .14, .655, .292)}   # a second tail painted by mistake: left, top, right, bottom of the picture
def attached(fg):
    """1 where the paint hangs together with the body, 0 for loose clouds and sparks"""
    m = Image.fromarray(np.where(fg > .3, 255, 0).astype("uint8")); s = m.resize((m.width // 2, m.height // 2), Image.NEAREST); a = np.asarray(s); best = None
    for y in range(a.shape[0] // 3, a.shape[0] * 3 // 4, 25):
        for x in range(a.shape[1] // 4, a.shape[1] * 3 // 4, 25):
            if a[y, x] == 255 and (best is None or not best[y, x]):
                w = s.copy(); ImageDraw.floodfill(w, (x, y), 128); r = np.asarray(w) == 128
                if best is None or r.sum() > best.sum(): best = r
                if best.sum() > .5 * (a > 0).sum(): break
        if best is not None and best.sum() > .5 * (a > 0).sum(): break
    return np.asarray(Image.fromarray((best * 255).astype("uint8")).filter(ImageFilter.MaxFilter(7)).resize(m.size, Image.BILINEAR)).astype(np.float32) / 255
def spread(own, may, steps):
    """grows each limb's number outwards over the painted pixels no limb owns yet"""
    own = own.copy()
    for _ in range(steps):
        free = (own < 0) & may; old = own.copy()
        for ax, d in ((0, 1), (0, -1), (1, 1), (1, -1)): nb = np.roll(old, d, ax); own = np.where(free & (own < 0) & (nb >= 0), nb, own)
        if (own == old).all(): break
    return own
def skin(px):
    """the lit skin colour among these pixels: warm ones, without outlines, cloth and white glints"""
    px = np.asarray(px, np.float32)[:, :3]; v = px.max(1); warm = (px[:, 0] > px[:, 2] + 18) & (v > 120) & (px.min(1) < 235); q = px[warm] if warm.sum() > 50 else px; v = q.sum(1); return np.median(q[v >= np.percentile(v, 45)], 0)
def names(): return list(LOOK) + [f"fight_{g}_{f}" for g in ("m_c1", "f_adult") for f in sets.FIGHT]
def rig_of(n): return sets.BEAST[n][0] if n in sets.BEAST else n[6:].rsplit("_", 1)[0]
def bg_of(n): return MAG if n in ("ape_hd", "qilin") or n.endswith("_sect") else GREEN
FAR = {"m_c1": (36, 26), "f_adult": (46, 24)}   # the far arm swings forward for the painting (degrees at the shoulder and the elbow), or the body hides it
def posed(rig, ps):
    """limb -> (angle, pivot at rest, pivot in the pose) for the far arm"""
    if rig not in FAR: return {}
    def turn(v, a): a = np.radians(a); return np.array([v[0] * np.cos(a) - v[1] * np.sin(a), v[0] * np.sin(a) + v[1] * np.cos(a)])
    p = [np.array(ps[k]["pivot"], float) for k in ("arm_up_back", "arm_lo_back", "hand_back")]; a, b = FAR[rig]; q1 = p[0] + turn(p[1] - p[0], a); q2 = q1 + turn(p[2] - p[1], a + b); return {"arm_up_back": (a, p[0], p[0]), "arm_lo_back": (a + b, p[1], q1), "hand_back": (a + b, p[2], q2)}
def limbs(n):
    """[(limb, picture in the new colours, x, y, z)] on the page of the rig, from the back to the front"""
    rig = rig_of(n); base = f"{sets.ART}/rigs/{rig}"; ps = json.load(open(base + "/rig.json"))["parts"]; Z = {}; out = []
    def z(k): return ps[k].get("z", 0)
    T = posed(rig, ps)
    for k, p in ps.items():
        if not os.path.exists(f"{base}/{k}.png"): continue
        m = Image.open(f"{base}/{k}.png").convert("RGBA"); x, y = p["origin"]
        if not (n.startswith("fight") and (k in KEEP or k.startswith("hand"))): m = sets.recolour(m, n, k)
        if k == "tail" and n in ("fox", "phoenix", "qilin", "hound"):
            pv = (p["pivot"][0] - x, p["pivot"][1] - y); m, (gx, gy) = shapes.plumes(pv) if n == "fox" else shapes.tails(m, pv, {"phoenix": (-22, -8, 8, 22), "qilin": (-12, 12), "hound": (-24, 0, 24)}[n]); x -= gx; y -= gy
        if k in T:
            q = np.asarray(m).astype(np.float32).copy(); q[..., :3] *= .74 if not k.startswith("hand") else .9
            if k == "arm_lo_back": yy = np.arange(q.shape[0])[:, None]; band = (yy > q.shape[0] * .5) & ((yy // 13) % 2 == 0); q[..., :3] = np.where(band[..., None], q[..., :3] * .6 + 70, q[..., :3])
            m = Image.fromarray(q.clip(0, 255).astype("uint8"))
            a, r, q = T[k]; c = Image.new("RGBA", (900, 900)); c.paste(m, (round(450 + x - r[0]), round(450 + y - r[1]))); c = c.rotate(-a, Image.BICUBIC, center=(450, 450)); b = c.getbbox(); m = c.crop(b); x, y = b[0] - 450 + q[0], b[1] - 450 + q[1]
        out.append((k, m, x, y, z(k)))
    return sorted(out, key=lambda q: q[4])
def page(n):
    L = limbs(n); x0, y0 = min(q[2] for q in L), min(q[3] for q in L); x1, y1 = max(q[2] + q[1].width for q in L), max(q[3] + q[1].height for q in L); w, h = x1 - x0, y1 - y0
    W, H = min(((832, 1216), (896, 1152), (1024, 1024), (1152, 896), (1216, 832)), key=lambda s: abs(s[0] / s[1] - (w + 90) / (h + 90))); k = min((W - 80) / w, (H - 80) / h); return L, W, H, k, (W - w * k) / 2 - x0 * k, (H - h * k) / 2 - y0 * k
def guide(n):
    L, W, H, k, ox, oy = page(n); im = Image.new("RGB", (W, H), bg_of(n))
    for _, m, x, y, _ in L: s = m.resize((max(1, round(m.width * k)), max(1, round(m.height * k))), Image.LANCZOS); im.paste(s, (round(x * k + ox), round(y * k + oy)), s)
    im.save(f"{G}/fig_{n}.png"); return W, H
def jobs(which):
    out = []
    for i, n in enumerate(names()):
        if which and n not in which: continue
        fight = n.startswith("fight"); col = "magenta" if bg_of(n) == MAG else "green"; man = "man" if "_m_" in n else "woman"
        p = (f"1{'boy' if man == 'man' else 'girl'}, solo, (one adult {man}, xianxia martial fighter:1.2), full body, standing, side view facing left, (both arms visible, far arm held forward with a fist, far forearm wrapped in cloth bandages, near forearm with an ornate bracer:1.2), dark blue ponytail, {sets.FIGHT[n.rsplit('_', 1)[1]]}" if fight else f"(one single {LOOK[n]}:1.35), full body, side view facing left, fierce, detailed fur and texture") + f", (simple flat plain {col} background:1.4), no shadow"
        out.append(dict(name=f"fig_{n}-0", prompt=p, size=Image.open(f"{G}/fig_{n}.png").size, d2=.3, seed=360000 + i * 5, prefix=KEYS.replace("(no humans:1.3), ", "") if fight else KEYS, neg_all=(NEG.replace("people, person, hand, ", "") + ", laced boots, combat boots, trousers pockets, child, weapon, bare skin, cleavage, extra arms, one arm, missing arm, samurai, kabuto, japanese armor, beast face, mask") if fight else NEG + ", rider, wound, gore, bone joint, mechanical, robot, extra legs, two heads, second animal, face on tail, hand fan, folding fan, peacock, feathers with eyes, jewelry", init=f"{G}/fig_{n}.png", d1=.5 if fight or n.endswith("_hd") or n == "fox" else .6))
    return out
def cut(tag):
    """Each limb takes the paint where it was seen; where another limb hid it, its own recoloured picture stays."""
    n = tag.rsplit("-", 1)[0]; L, W, H, k, ox, oy = page(n); im = Image.open(f"{R}/fig_{tag}.png").convert("RGB"); S = im.width / W; K = 2 * k if False else S * k; a = np.asarray(im).astype(np.float32); bg = np.median(np.concatenate([a[:12].reshape(-1, 3), a[-12:].reshape(-1, 3)]), 0); far = np.abs(a - bg).max(2); fg = np.clip((far - 30) / 50, 0, 1)
    ps = json.load(open(f"{sets.ART}/rigs/{rig_of(n)}/rig.json"))["parts"]; T = posed(rig_of(n), ps); HH, WW = far.shape; own = np.full((HH, WW), -1); P = []
    for i, (name, m, x, y, _) in enumerate(L):
        s = m.resize((max(1, round(m.width * K)), max(1, round(m.height * K))), Image.LANCZOS); X, Y = round((x * k + ox) * S), round((y * k + oy) * S); full = Image.new("RGBA", (WW, HH)); full.paste(s, (X, Y)); f = np.asarray(full).astype(np.float32); P.append((name, f)); own[f[..., 3] > 128] = i
    if tag in WIPE: b = WIPE[tag]; fg = fg.copy(); fg[int(b[1] * fg.shape[0]):int(b[3] * fg.shape[0]), int(b[0] * fg.shape[1]):int(b[2] * fg.shape[1])] = 0
    if not n.startswith("fight"): fg = fg * attached(fg)
    grown = spread(own, fg > .3, round(26 * K)); os.makedirs(f"{R}/cut/rigs/{n}", exist_ok=True); info = {}
    seen = {}
    for i, (name, f) in enumerate(P):
        if n.startswith("fight") and name in KEEP: continue
        see = blur(np.asarray(Image.fromarray(((grown == i) * 255).astype("uint8")).filter(ImageFilter.MaxFilter(7))) / 255, 1.2); rgb = f[..., :3] * (1 - see[..., None]) + a * see[..., None]; hid = blur(((own >= 0) & (own != i)).astype(np.float32), 1.2); al = np.maximum(f[..., 3] / 255 * (1 - see) * hid, see * fg); spill = (grown == i) & (fg < .95)
        if bg[1] > 120: rgb[..., 1] = np.where(spill, np.minimum(rgb[..., 1], np.maximum(rgb[..., 0], rgb[..., 2])), rgb[..., 1])
        if name == "arm_up_back" and n.startswith("fight"): seen["arm"] = True
        if name.startswith("hand") and n.startswith("fight"):   # the skin colour of the game
            was = f[..., :3][f[..., 3] > 200]; now = a[(grown == i) & (fg > .95)]; rgb = rgb * (1 + (skin(was) / skin(now) - 1) * see[..., None]) if len(was) and len(now) else rgb
        if name in T:   # back to how the arm hangs in the rig
            an, r, q = T[name]; g = lambda v: ((v[0] * k + ox) * S, (v[1] * k + oy) * S); pg = Image.fromarray(np.dstack([rgb, al * 255]).clip(0, 255).astype("uint8")); c = g(q); w = g(r); pg = pg.rotate(an, Image.BICUBIC, center=c, translate=(w[0] - c[0], w[1] - c[1])); pg = np.asarray(pg).astype(np.float32); rgb, al = pg[..., :3], pg[..., 3] / 255
        if n == "crane": rgb[..., 1] = np.minimum(rgb[..., 1], (rgb[..., 0] + rgb[..., 2]) / 2 + 6); lo = rgb[..., :2].min(2); rgb[..., 2] = np.where((rgb[..., 0] - rgb[..., 1] < 25) & (rgb[..., 2] < lo), lo, rgb[..., 2])   # a white throat, not the green of the backdrop
        b = np.argwhere(al > .02); (y0, x0), (y1, x1) = b.min(0), b.max(0) + 1; Image.fromarray(np.dstack([rgb, al * 255])[y0:y1, x0:x1].clip(0, 255).astype("uint8")).save(f"{R}/cut/rigs/{n}/{name}.png"); info[name] = {"origin": [(x0 / S - ox) / k, (y0 / S - oy) / k], "px": K}
    if "arm" in seen:
        p = f"{R}/cut/rigs/{n}/arm_up_back.png"; far_arm = Image.open(p); near = Image.open(f"{R}/cut/rigs/{n}/arm_up_front.png"); fo, no = info["arm_up_back"]["origin"], info["arm_up_front"]["origin"]; pf, pn = ps["arm_up_back"]["pivot"], ps["arm_up_front"]["pivot"]
        at = (round(((no[0] - pn[0]) - (fo[0] - pf[0])) * K), round(((no[1] - pn[1]) - (fo[1] - pf[1])) * K)); w = Image.new("RGBA", far_arm.size); w.paste(near, at); q = np.asarray(w).astype(np.float32); q[..., :3] *= .74; z = np.asarray(far_arm).astype(np.float32)
        top = np.clip((z.shape[0] * .52 - np.arange(z.shape[0])) / (z.shape[0] * .12), 0, 1)[:, None, None] * (q[..., 3:] > 128); z = z * (1 - top) + q * top; Image.fromarray(z.clip(0, 255).astype("uint8")).save(p)
    json.dump({"rig": rig_of(n), "parts": info}, open(f"{R}/cut/rigs/{n}/cut.json", "w")); print(tag, len(info), "limbs", flush=True)
if __name__ == "__main__":
    c, a = sys.argv[1], sys.argv[2:]
    if c == "guides": [guide(n) for n in (a or names())]
    if c in ("paint", "test"): comfy.run([{**j, "front": c == "test"} for j in jobs(a)])
    if c == "cut": [cut(t) for t in a]
    comfy.done()
