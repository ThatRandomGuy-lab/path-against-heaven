"""Builds a six-bay test house from each cut set: house_look.py <out.jpg> <set> ..."""
import json, os, sys
from PIL import Image
import comfy
def house(s, ks=("window", "plain", "door", "window2", "window", "plain2")):
    D = f"{comfy.RAW}/cut/buildings/{s}/"; m = json.load(open(D + "parts.json")); im = Image.new("RGBA", (2100, 1200)); B = m["bay_door"]["size"][0]
    def put(n, x):
        p = Image.open(D + n + ".png").convert("RGBA"); k = p.width / m[n]["size"][0]; ax, ay = m[n]["anchor"]; im.alpha_composite(p, (int(330 + x * k - ax * k), int(900 - ay * k)))
    put("end_l", 0); [put("bay_" + n, B * i) for i, n in enumerate(ks)]; put("end_r", B * len(ks)); put("roof_l", 0)
    [put("roof_m%d" % (i % 3 + 1), B * i) for i in range(1, len(ks) - 1)]; put("roof_r", B * (len(ks) - 1)); return im
if __name__ == "__main__":
    S = sys.argv[2:]; o = Image.new("RGB", (len(S) * 920, 520), (150, 175, 140))
    for i, s in enumerate(S): h = house(s).resize((900, 514), Image.LANCZOS); o.paste(h, (10 + i * 920, 0), h)
    o.save(sys.argv[1], quality=92)
