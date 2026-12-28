"""Second try for the flat halls and the jade terrace: the same layouts, but lit, shaded and roughened before painting. halls_rich.py guides | paint"""
import sys
import numpy as np
from PIL import Image, ImageFilter
import comfy, scenes
G = comfy.RAW + "/guides"
RICH = {
 "wall_scroll_hall": (.80, [(.5, .45, .30, 1.0), (.12, .2, .16, .7), (.88, .2, .16, .7)], (255, 214, 150),
  "interior of a grand scholar's hall of an immortal sect, front view of the back wall, big round moon window with carved lattice and misty bamboo garden outside, thick red lacquer columns wrapped with carved golden clouds, layered painted dougong brackets in blue and green, carved rosewood panels with gold inlay, hanging ink landscape scrolls, glowing silk palace lanterns with tassels, polished wooden floor with reflections, warm lamplight, deep shadows, rich texture, intricate"),
 "wall_demon_hall": (.80, [(.5, .5, .26, 1.0), (.2, .75, .15, .8), (.8, .75, .15, .8)], (255, 90, 50),
  "interior of the throne hall of a demonic sect, ancient chinese timber hall, front view of the back wall, straight wooden beams, layered dougong brackets painted dark red and gold, round carved bronze relief of a taotie beast mask, black lacquer columns with coiled golden dragons, torn dark red silk banners, bronze braziers with roaring red flames, chains, carved obsidian wall with glowing crimson runes, embers and smoke, dramatic firelight, deep shadows, rich texture, intricate"),
 "ground_jade_terrace": (.70, [(.5, .30, .5, 1.0)], (255, 240, 210),
  "(empty stone floor filling the lower half:1.3), wide terrace floor of polished white jade slabs in perspective, golden cloud scroll inlay in every slab, one big round golden lotus relief in the middle, soft reflections of the sky, drifting mist, fallen petals, carved white jade balustrade far away at the horizon, morning light, eye level, low horizon, rich texture, intricate")}
def guide(n):
    d1, lamps, col, _ = RICH[n]; im = Image.open(f"{G}/{n}.png").convert("RGB").resize((1344, 768), Image.LANCZOS); a = np.asarray(im).astype(np.float32); h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w].astype(np.float32); r = np.random.default_rng(7)
    if n == "ground_jade_terrace": a *= np.array((.62, .70, .68)) * (1.1 - .35 * (y / h))[..., None]
    if n == "wall_demon_hall":   # no cartoon face: one dark carved disc
        disc = ((x - w * .5) ** 2 + (y - h * .455) ** 2) < (h * .25) ** 2; a[disc] = np.array((112, 44, 34))
    light = np.full((h, w), .34, np.float32)
    for cx, cy, s, k in lamps: light += k * np.exp(-(((x - cx * w) / (s * w)) ** 2 + ((y - cy * h) / (s * w)) ** 2))
    rough = sum(np.asarray(Image.fromarray(r.integers(0, 256, (h // c + 1, w // c + 1), "uint8")).resize((w, h), Image.BICUBIC)).astype(np.float32) / 255 - .5 for c in (3, 12, 48))
    edge = np.asarray(im.convert("L").filter(ImageFilter.GaussianBlur(9))).astype(np.float32); relief = np.asarray(im.convert("L")).astype(np.float32) - edge
    a = (a * (1 + rough * .34)[..., None] + relief[..., None] * .5) * np.clip(light, 0, 1.25)[..., None]; a += np.array(col) * (np.clip(light - .7, 0, 1) * .22)[..., None]
    Image.fromarray(a.clip(0, 255).astype("uint8")).save(f"{G}/{n}_rich.png")
NEG = "(arch, vault, gothic, cathedral, roman column, european architecture:1.4), (ocean, sea, water, islands, building in the middle, aerial view:1.2), living monster, 1girl, 1boy, solo, character, (flat colour, flat shading, vector art, simple, minimalist, icon, clip art, plain wall, empty wall:1.3), " + scenes.NEG
if __name__ == "__main__":
    if sys.argv[1] == "guides": [guide(n) for n in RICH]
    else: comfy.run([dict(name=f"{n}-{k}", prompt=v[3], seed=282000 + i * 10 + k, size=(1344, 768), final=(1920, 1096), init=f"{G}/{n}_rich.png", d1=v[0], d2=.40, cfg=5.5, prefix=scenes.WIDEFILM + scenes.KEYS, neg_all=NEG, front=True) for i, (n, v) in enumerate(RICH.items()) for k in (4, 5) if n != "wall_scroll_hall"])
