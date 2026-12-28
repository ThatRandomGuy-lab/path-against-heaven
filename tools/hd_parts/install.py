"""Puts the approved cuts into the game: textures, parts.json, faces.json, the building grid. Adds and replaces, never deletes.
  install.py people | buildings | scene      then: cd project && godot --headless --import, install.py mipmaps, import again"""
import glob, json, os, shutil, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import comfy, ripen
from PIL import Image
C = os.path.join(comfy.RAW, "cut"); P = os.path.join(comfy.ROOT, "project"); KIT = {"f": "female", "m": "male"}; LIST = os.path.join(comfy.RAW, "installed.json")
NAMES = {"fallen_cloud": "Fallen cloud", "phoenix_tail": "Phoenix crown", "silk_fall": "Silk over the shoulder", "short_crop": "Short, with a headband", "ribbon_knot": "Ribbon knot", "parted_long": "Parted, with a circlet",
         "one_shoulder": "Over the shoulder", "swept_short": "Swept back", "dancer": "Dancer's silks", "physician": "Travelling physician", "warden": "Warden's armour", "swordsman": "Wandering sword", "general": "General's armour",
         "flame_crown": "Silver cloud crown", "heaven_crown": "Heavenly crown with beads", "gold_clasp": "Gold cuff and loose hair", "horn_crown": "Black iron crown", "red_braids": "Braids with red cord", "ink_pin": "High coil with one pin", "empress": "Phoenix empress",
         "flyer": "Flying immortal's silks", "nightblade": "Night blade", "jade": "Jade stream robe", "plume": "Peacock plume robe", "bloodlord": "Blood lord's brocade", "ravenlord": "Raven lord's high collar",
         "starsea": "Star sea robe", "goldbrocade": "Gold leaf brocade", "snowflame": "Snow and flame", "duskphoenix": "Dusk phoenix", "maplesword": "Maple sword maiden", "inkbamboo": "Ink bamboo"}
FIGHTS = {"f": {"fallen_cloud": "high_bun", "silk_fall": "long_loose", "short_crop": "long_loose", "phoenix_tail": "high_tail", "red_braids": "long_loose", "ink_pin": "long_loose", "empress": "long_loose"}, "m": {"ribbon_knot": "half_up", "parted_long": "long_loose", "one_shoulder": "long_loose", "swept_short": "short", "flame_crown": "half_up", "heaven_crown": "half_up", "gold_clasp": "half_up", "horn_crown": "half_up"}}
# the main colour of each robe, for the small figure in the fights
CLOTH = {("bloodlord", "f"): "8a3a3c", ("bloodlord", "m"): "8c403a", ("dancer", "f"): "ecdbe0", ("duskphoenix", "m"): "55343a", ("flyer", "f"): "a86a66", ("flyer", "m"): "a15f51", ("general", "m"): "7a6c64", ("goldbrocade", "m"): "5c4c3a", ("inkbamboo", "f"): "e6e9e6", ("jade", "f"): "c2d6d0", ("jade", "m"): "c8d6ce", ("maplesword", "f"): "ca3a3c", ("nightblade", "m"): "4a4a52", ("physician", "f"): "ddd6c8", ("physician", "m"): "d2d0c0", ("plume", "f"): "8d857c", ("ravenlord", "m"): "4c4448", ("snowflame", "m"): "e4d4b4", ("starsea", "m"): "485a84", ("swordsman", "m"): "6084a0", ("warden", "f"): "8f95a0"}
# the painted fighting outfit (art/rigs/<rig>/outfits) that goes with a robe; the others fight in the plain cut in their cloth colour
OUTFIT = {"bloodlord": "demon", "duskphoenix": "demon", "maplesword": "demon", "ravenlord": "noble", "goldbrocade": "noble", "nightblade": "noble", "general": "warrior", "warden": "warrior", "starsea": "warrior",
          "jade": "sect", "snowflame": "sect", "inkbamboo": "sect", "physician": "wander", "swordsman": "wander", "plume": "wander"}
def icons():
    for s in ("form", "skill", "talent"):
        for f in glob.glob(f"{C}/sets/{s}/{s}_*.png"): put(f, f"{P}/art/icons/{s}s/{os.path.basename(f)[len(s) + 1:]}")
def arts():   # swords, sabers, spears, fists, palms, fingers and spells of every element; only names that the game already has
    for f in glob.glob(f"{C}/sets/weapon/combo_*.png") + glob.glob(f"{C}/sets/hand/combo_*.png") + glob.glob(f"{C}/sets/spell/combo_*.png"):
        d = f"{P}/art/fx/gen/{os.path.basename(f).replace('-0.png', '.png')}"
        if os.path.exists(d): put(f, d)
done = json.load(open(LIST)) if os.path.exists(LIST) else []
def put(src, dst):
    os.makedirs(os.path.dirname(dst), exist_ok=True); shutil.copyfile(src, dst); r = os.path.relpath(dst, P).replace(os.sep, "/")
    if r not in done: done.append(r)
def people():
    f = P + "/data/parts.json"; raw = open(f, encoding="utf8", newline="").read(); d = json.loads(raw); parts = d["parts"]
    def part(slot, g, i, **k):
        q = next((x for x in parts if x["slot"] == slot and x["gender"] == KIT[g] and x["id"] == i), None)
        if q is None: q = dict(id=i, slot=slot, gender=KIT[g], name=NAMES[i], weight=2); parts.append(q)
        q["painted"] = True; q.update(k)
    for s in sorted(glob.glob(C + "/hair_*.png")):
        n = os.path.basename(s)[5:-4]; t = s
        if not n.endswith("_back"): t = f"{comfy.RAW}/cut/low_{n}.png"; ripen.hair(Image.open(s)).save(t)
        put(t, f"{P}/art/people/{KIT[n[0]]}/hair_{n[2:]}.png")
        if not n.endswith("_back"): part("hair", n[0], n[2:], fights=FIGHTS[n[0]][n[2:]])
    for s in sorted(glob.glob(C + "/robe_*.png")):
        i, g = os.path.basename(s)[5:-4].rsplit("_", 1); put(s, f"{P}/art/people/{g}/robe_{i}.png"); part("robe", g[0], i, cut=True, cloth=CLOTH[(i, g[0])], weight=.6, **({"fight": OUTFIT[i]} if i in OUTFIT else {}))
    ff = P + "/data/faces.json"; faces = json.load(open(ff, encoding="utf8")); new = json.load(open(C + "/faces.json")) if os.path.exists(C + "/faces.json") else {}
    for n, info in new.items():
        for s in glob.glob(f"{C}/f/{n}_*.png"):
            if s.endswith("_skin.png"):
                import skull
                t = f"{comfy.RAW}/cut/skin_{n}.png"; skull.trim(s, info["rects"]["skin"], KIT[n[0]], t)
                put(t, f"{P}/art/people/{KIT[n[0]]}/f/{n[2:]}_skin.png")
            elif os.path.basename(s)[len(n) + 1:-4] in info["rects"]: put(s, f"{P}/art/people/{KIT[n[0]]}/f/{n[2:]}_{os.path.basename(s)[len(n) + 1:-4]}.png")
        faces[KIT[n[0]]][n[2:]] = info
        if not n.endswith(("_mature", "_middle", "_old")): part("face", n[0], n[2:])
    x = {g: v.pop("_x") for g, v in faces.items()}; faces = {g: {**dict(sorted(v.items())), "_x": x[g]} for g, v in faces.items()}
    open(ff, "w", encoding="utf8", newline="").write(json.dumps(faces, separators=(",", ":"), ensure_ascii=False)); out = json.dumps(d, indent=1, ensure_ascii=False)
    open(f, "w", encoding="utf8", newline="").write((out + ("\n" if raw.endswith("\n") else "")).replace("\n", "\r\n" if "\r\n" in raw else "\n"))
def ref_hair():   # the hair of the owner's sheet, and its cap on the other hairstyles of the men (after people() and old_hair())
    import io, subprocess, ref_hair as rh
    f = P + "/data/parts.json"; raw = open(f, encoding="utf8", newline="").read(); d = json.loads(raw)
    if not any(q["id"] == "silver_fall" for q in d["parts"]):
        d["parts"].append(dict(id="silver_fall", slot="hair", gender="male", name="Loose under a gold clasp", weight=2, painted=True, fights="long_loose")); nl = "\r\n" if "\r\n" in raw else "\n"; open(f, "w", encoding="utf8", newline="").write(json.dumps(d, ensure_ascii=False, indent=1).replace("\n", nl))
    D = f"{P}/art/people/male"
    for n in rh.S:
        for t in ("", "_back"):
            if os.path.exists(f"{rh.OUT}/hair_{n}{t}.png"): put(f"{rh.OUT}/hair_{n}{t}.png", f"{D}/hair_{n}{t}.png")
    def one(n):
        s = f"{C}/hair_m_{n}.png"; b = open(s, "rb").read() if os.path.exists(s) else subprocess.run(["git", "show", f"HEAD:project/art/people/male/hair_{n}.png"], cwd=comfy.ROOT, capture_output=True).stdout
        front, back = rh.recap(n, Image.open(io.BytesIO(b))); front.save(f"{rh.OUT}/capped_{n}.png"); put(f"{rh.OUT}/capped_{n}.png", f"{D}/hair_{n}.png")
        if back: back.save(f"{rh.OUT}/capped_{n}_back.png"); put(f"{rh.OUT}/capped_{n}_back.png", f"{D}/hair_{n}_back.png")
    for n in rh.CAP: one(n)
    D = f"{P}/art/people/female"
    for n in [*rh.WOMEN, *rh.SIDE]:
        s = f"{C}/hair_f_{n}.png"; b = open(s, "rb").read() if os.path.exists(s) else subprocess.run(["git", "show", f"HEAD:project/art/people/female/hair_{n}.png"], cwd=comfy.ROOT, capture_output=True).stdout
        for t, im in zip(("", "_back"), (rh.rewoman if n in rh.WOMEN else rh.reside)(n, Image.open(io.BytesIO(b)))):
            if im: im.save(f"{rh.OUT}/f_{n}{t}.png"); put(f"{rh.OUT}/f_{n}{t}.png", f"{D}/hair_{n}{t}.png")
def beards():
    import ref_hair as rh
    for n in ("moustache", "goatee", "fang"): put(f"{rh.OUT}/beard_{n}.png", f"{P}/art/people/male/beard_{n}.png")
def collars():   # the neck of the sheet is thicker: the men's robes are drawn out a little around it
    import io, subprocess, numpy as np
    D = f"{P}/art/people/male"
    for q in glob.glob(D + "/robe_*.png"):
        n = os.path.basename(q)[5:-4]; s = f"{C}/robe_{n}_male.png"; b = open(s, "rb").read() if os.path.exists(s) else subprocess.run(["git", "show", f"HEAD:project/art/people/male/robe_{n}.png"], cwd=comfy.ROOT, capture_output=True).stdout
        im = Image.open(io.BytesIO(b)).convert("RGBa"); a = np.asarray(im).astype(np.float32); h, w = a.shape[:2]; k = w / 624; u = (np.arange(w) + .5) / k - 324; far = np.abs(u); src = np.interp(far, [0, 104, 250, 330], [0, 84, 250, 330]) * np.sign(u); x = ((src + 324) * k - .5).clip(0, w - 1.01); i = x.astype(int); f = (x - i)[None, :, None]
        Image.fromarray((a[:, i] * (1 - f) + a[:, i + 1] * f).clip(0, 255).astype("uint8"), "RGBa").convert("RGBA").save(q)
def old_hair():   # the hairstyles of the kit that were not painted again: from the last commit, so that running this twice changes nothing
    import io, subprocess
    for g in ("male", "female"):
        L = subprocess.run(["git", "ls-tree", "--name-only", "HEAD", f"project/art/people/{g}/"], cwd=comfy.ROOT, capture_output=True, text=True).stdout.split()
        for f in L:
            n = os.path.basename(f)
            if n.startswith("hair_") and n.endswith(".png") and not n.endswith("_back.png") and not os.path.exists(f"{C}/hair_{g[0]}_{n[5:]}"):
                ripen.hair(Image.open(io.BytesIO(subprocess.run(["git", "show", "HEAD:" + f], cwd=comfy.ROOT, capture_output=True).stdout))).save(f"{comfy.ROOT}/{f}")
def buildings():
    f = P + "/art/buildings/parts.json"; d = json.load(open(f))
    for s in glob.glob(C + "/buildings/*/parts.json"):
        n = os.path.basename(os.path.dirname(s)); d[n] = json.load(open(s))
        for i in d[n]: put(f"{os.path.dirname(s)}/{i}.png", f"{P}/art/buildings/{n}/{i}.png")
    json.dump(d, open(f, "w"), indent=1)
def scene():
    for s in glob.glob(C + "/scene/*.*"): put(s, f"{P}/art/scene/{os.path.basename(s)}")
def mipmaps():
    for r in done:
        i = f"{P}/{r}.import"; t = open(i, encoding="utf8", newline="").read(); open(i, "w", encoding="utf8", newline="").write(t.replace("mipmaps/generate=false", "mipmaps/generate=true"))
if __name__ == "__main__":
    for w in sys.argv[1:]: globals()[w]()
    json.dump(done, open(LIST, "w"), indent=0); print(len(done), "textures")
