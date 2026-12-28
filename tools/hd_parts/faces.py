"""Takes the bald heads of people.py apart for the living face, at 1248x1824.  faces.py <face>-<take> ...   (f_sharp-1 ...)
The finding of lids, brows and mouth is that of tools/portrait_parts/face_split.py, on a copy of half the size; the pieces
themselves are taken from the large painting. Writes art/raw/hd1/cut/face_<g>_<id>.png, cut/f/<g>_<id>_<part>.png and cut/faces.json."""
import json, os, sys, types, numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
# the few functions of OpenCV that face_split.py needs, with scipy
cv = types.ModuleType("cv2"); cv.MORPH_ELLIPSE, cv.MORPH_CLOSE, cv.MORPH_OPEN, cv.INPAINT_TELEA = 2, 3, 2, 1
cv.getStructuringElement = lambda k, s: (np.hypot(*np.mgrid[-(s[0] // 2):s[0] // 2 + 1, -(s[1] // 2):s[1] // 2 + 1]) <= s[0] // 2 + .3).astype(np.uint8)
cv.dilate = lambda m, k: nd.binary_dilation(m > 0, k > 0).astype(np.uint8)
cv.morphologyEx = lambda m, op, k: (nd.binary_opening(m > 0, k > 0) if op == 2 else nd.binary_erosion(nd.binary_dilation(m > 0, k > 0), k > 0, border_value=1)).astype(np.uint8)
cv.connectedComponents = lambda m, connectivity=8: (lambda r: (r[1] + 1, r[0]))(nd.label(m, np.ones((3, 3))))
def stats(m, connectivity=8):
    lab, c = nd.label(m, np.ones((3, 3))); st = [[0, 0, 0, 0, 0]]
    for i, (a, b) in enumerate(nd.find_objects(lab), 1): st.append([b.start, a.start, b.stop - b.start, a.stop - a.start, int((lab[a, b] == i).sum())])
    return c + 1, lab, np.array(st), None
cv.connectedComponentsWithStats = stats
def blur(a, size, s): return nd.gaussian_filter(a, (s, s) + (0,) * (a.ndim - 2))
cv.GaussianBlur = blur
def inpaint(a, hole, r, how):
    hole = hole > 0; i = nd.distance_transform_edt(hole, return_distances=False, return_indices=True); f = a.astype(np.float32)[i[0], i[1]]; w = blur(f, 0, 3)
    return np.where(hole[..., None], w, a).clip(0, 255).astype(np.uint8)
cv.inpaint = inpaint; cv.IMREAD_UNCHANGED, cv.COLOR_BGRA2RGBA = 0, 0
SMALL = {}
cv.imread = lambda path, *a: SMALL[os.path.basename(path)]; cv.cvtColor = lambda a, c: a
sys.modules["cv2"] = cv
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "portrait_parts"))
import comfy
_f = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "portrait_parts", "face_split.py"); _s = open(_f, encoding="utf8").read().rstrip()
assert _s.endswith("\nmain()"); fs = types.ModuleType("face_split"); fs.__file__ = _f; exec(compile(_s[:-len("main()")], _f, "exec"), fs.__dict__)   # its functions only: its main() rewrites the kit
from cut import Pic, OUT, RAW, W, H, xx, yy, AX, near, inner, soft, pieces, bleed, hsv, disk
CHIN = {"f": 1190, "m": 1209}; NECK = {"f": 143, "m": 158}
def lower(a):   # the crown is lowered a little, so that no scalp shows above the hair; nothing below the hairline moves
    r = np.arange(H, dtype=np.float32); to = np.where(r < 570, r + 36 * np.clip((570 - r) / 372, 0, 1.2) ** 1.4, r); back = np.interp(r, to, r); i = np.clip(back.astype(int), 0, H - 2); q = (back - i)[:, None, None]; return a[i] * (1 - q) + a[i + 1] * q
def true(name):
    """a head of true_heads.py: it has its own outline and neck already"""
    a = np.asarray(Image.open(f"{RAW}/face_{name}.png")).astype(np.float32); al = a[..., 3] / 255; core = al > .97; rgb = np.where(core[..., None], a[..., :3], bleed(a[..., :3], core))
    if name[0] == "m": rgb, al = lower(rgb), lower(al[..., None])[..., 0]
    return name.rsplit("-", 1)[0], name[0], rgb, al
def master(name):
    if name.endswith("-10"): return true(name)
    g, n = name[0], name.rsplit("-", 1)[0]; ax = AX[g]; p = Pic(f"{RAW}/face_{name}.png"); a = p.a
    jaw = np.interp(np.arange(H), [0, 1000, CHIN[g] - 60, CHIN[g] + 14, H], [400, 400, 150, 0, 0])[:, None]; neckw = NECK[g]
    cloth = (yy > 1230) & (p.s < .16); gd = np.asarray(Image.open(f"{RAW}/guides/mature_{n[2:]}.png" if name.endswith("-9") and name[0] == "m" else f"{RAW}/guides/face_{n}.png").convert("RGB").resize((W, H))).astype(np.float32); drawn = near(gd[..., 1] - gd[..., [0, 2]].max(2) < 60, 7)   # nothing outside the drawn head: no earrings
    body = p.solid & drawn & ~cloth & ((yy < 1215) | (np.abs(xx - ax) < neckw + 12)) & (yy < 1300); body = pieces(nd.binary_opening(body, disk(3)), 40000); body = nd.binary_fill_holes(body)
    row = body[1236:1262].mean(0) > .6; cols = np.where(row)[0]; l, r = (cols.min(), cols.max()) if len(cols) > 100 else (ax - neckw, ax + neckw)   # the neck as painted runs on under every collar
    shade = np.median(a[1240:1262, ax - 40:ax + 40].reshape(-1, 3), 0); lit = np.median(a[600:640, ax - 60:ax + 60].reshape(-1, 3), 0)
    even = np.array({"f": (205, 143, 122), "m": (188, 138, 112)}[g], np.float32); like = np.clip(1.6 - np.abs(a - shade).max(2) / 38, 0, 1) * (yy > 1000); like = nd.gaussian_filter(like, 1)[..., None]; a = a + like * (even - shade); shade = even   # one neck for all: heads and robes are mixed
    out = a.copy(); low = yy > 1262; curve = np.clip((yy - (1480 - ((xx - ax) / 150.) ** 2 * 110)) / 3 + .5, 0, 1)[..., None]; col = shade * (1 - curve) + lit * curve
    blend = np.clip((yy - 1236) / 26., 0, 1)[..., None]; out = out * (1 - blend) + col * blend; neck = (yy > 1236) & (yy < 1640) & (xx >= l) & (xx <= r)
    line = neck & (yy < 1400) & ((xx < l + 6) | (xx > r - 6)); out[line] = (38, 22, 24); m = (body & (yy <= 1262)) | neck
    core = inner(m, 1.5); out = np.where(core[..., None], out, bleed(out, core)); al = soft(m)
    if g == "m":   # the crown is lowered a little, so that no scalp shows above the hair; nothing below the hairline moves
        r = np.arange(H, dtype=np.float32); to = np.where(r < 570, r + 36 * np.clip((570 - r) / 372, 0, 1.2) ** 1.4, r); back = np.interp(r, to, r); i = np.clip(back.astype(int), 0, H - 2); q = (back - i)[:, None]
        out = out[i] * (1 - q[..., None]) + out[i + 1] * q[..., None]; al = al[i] * (1 - q) + al[i + 1] * q
    return n, g, out, al
def iris_of(a, g):
    """where the coloured discs are, and the same in grey"""
    h, s, v = hsv(a); ax = AX[g]; eye = (yy > 730) & (yy < 850) & (np.abs(xx - ax) > 84) & (np.abs(xx - ax) < 196)
    warm = eye & (h > .04) & (h < .15) & (s > .42) & (v > .12); m = np.zeros((H, W), bool)
    for sg in (-1, 1):
        side = (xx - ax) * sg > 0; k = nd.binary_closing(warm & side, disk(5)); k = nd.binary_opening(k, disk(5)); lab, c = nd.label(k)
        if not c: raise ValueError("no iris on side %d" % sg)
        size = nd.sum(k, lab, range(1, c + 1)); far = [abs(abs(q[1] - ax) - 137) for q in nd.center_of_mass(k, lab, range(1, c + 1))]; b = lab == 1 + np.argmax(size / (1 + np.array(far) / 18) ** 2); cy, cx = nd.center_of_mass(b); r = min(max((np.where(b.any(0))[0].max() - np.where(b.any(0))[0].min()) / 2 + 1, 22), 36)
        disc = np.hypot(xx - cx, yy - cy) <= r; m |= disc & side & (b | near(b, 9)) & ~((s < .12) & (v > .8) & ~near(b, 4))
    return m, np.repeat(np.clip(a.max(2, keepdims=True) * 1.05, 0, 255), 3, 2)
def half(rgba):
    p = rgba.astype(np.float32).copy(); p[..., :3] *= p[..., 3:] / 255; q = p.reshape(H // 2, 2, W // 2, 2, 4).mean((1, 3)); q[..., :3] /= np.maximum(q[..., 3:], 1) / 255; return q.clip(0, 255)
def up(a): return np.dstack([np.asarray(Image.fromarray(a[..., i].astype(np.float32)).resize((a.shape[1] * 2, a.shape[0] * 2), Image.BICUBIC)) for i in range(a.shape[2])]).clip(0, 255)
def run(name):
    n, g, rgb, al = master(name); k = {"f": "female", "m": "male"}[g]; fid = n[2:]; im, grey = iris_of(rgb, g)
    whole = np.dstack([rgb, al * 255]); ir = np.dstack([grey, soft(im) * 255]); SMALL[f"face_{fid}.png"], SMALL[f"face_{fid}_iris.png"] = half(whole), half(ir)
    parts, info, _, _ = fs.split(k, fid); os.makedirs(OUT + "/f", exist_ok=True)
    save = lambda path, a: Image.fromarray(a.clip(0, 255).round().astype("uint8")).save(path, optimize=True); save(f"{OUT}/face_{n}.png", whole)
    for q, small in parts.items():
        x, y, w, h = info["rects"][q]; big = whole[y * 2:(y + h) * 2, x * 2:(x + w) * 2]; b = up(small)
        if q == "skin":   # large painting, but where brows, eyes and mouth were wiped: the smooth skin
            d = np.abs(small[..., :3] - SMALL[f"face_{fid}.png"][y:y + h, x:x + w, :3]).max(2); f = up(nd.gaussian_filter(nd.grey_dilation(np.clip((d - 3) / 6, 0, 1), size=5), 1.2)[..., None] * 255)[..., :1] / 255
            grain = nd.gaussian_filter(b[..., :3], (1.5, 1.5, 0)); b = np.dstack([big[..., :3] * (1 - f) + grain * f, big[..., 3]])
        elif q == "iris":
            t = soft(im)[y * 2:(y + h) * 2, x * 2:(x + w) * 2, None]; b[..., :3] = big[..., :3] * (1 - t) + grey[y * 2:(y + h) * 2, x * 2:(x + w) * 2] * t
        elif q != "white": b[..., :3] = big[..., :3]
        save(f"{OUT}/f/{n}_{q}.png", b)
    tmp = f"{OUT}/f/{n}.{os.getpid()}.tmp"
    with open(tmp, "w") as fh: json.dump(info, fh)
    os.replace(tmp, f"{OUT}/f/{n}.json"); print(name, info["lip"], info["tone"], info["smile"], [e["x"] for e in info["eyes"]], flush=True)
if __name__ == "__main__":
    for x in sys.argv[1:]:
        try: run(x)
        except Exception as e: print(x, "FAILED", type(e).__name__, e)
    import glob   # each face keeps its own file, so that several can be cut at once
    tmp = f"{OUT}/faces.{os.getpid()}.json"; fh = open(tmp, "w"); json.dump({os.path.basename(q)[:-5]: json.load(open(q)) for q in sorted(glob.glob(OUT + "/f/*.json"))}, fh); fh.close(); os.replace(tmp, OUT + "/faces.json")
    import comfy; comfy.done()
