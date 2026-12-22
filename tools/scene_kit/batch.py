#!/usr/bin/env python3
"""Writes art/batches/<batch>.json for raw images of the scene kit (DESIGN/33): one object, floor, wall or sky each.
  python3 tools/scene_kit/batch.py <batch> <cap> <first seed> < lines
A line: id | kind (obj, green, floor, wall, sky, far, fx) | size | how many | what it is"""
import json, os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OBJ = "(no humans:1.3), game asset, still life, (one single %s:1.5), ancient china, xianxia, (white background:1.4), simple background, full object in view, centered, straight front view, clean black outlines, flat cel shading with soft gradients, soft light from the upper left"
KIND = {
 "obj": OBJ,
 "green": OBJ.replace("(white background:1.4), simple background", "(flat plain bright green background:1.4), green screen, simple background"),
 "floor": "(no humans:1.3), scenery, background art for a game, (empty %s:1.5), wide open flat ground from the horizon to the viewer, nothing standing on it, high horizon, (plain white sky:1.4), nothing in the distance, ancient china, clean black outlines, flat cel shading with soft gradients, soft even light",
 "wall": "(no humans:1.3), background art for a game, (%s:1.5), flat straight front view, orthographic, symmetrical, no perspective, the wall fills the whole picture, empty, ancient china, xianxia, clean black outlines, flat cel shading with soft gradients",
 "sky": "(no humans:1.3), (only sky:1.5), (%s:1.4), no ground, no horizon, anime background painting, soft gradients, clean shapes",
 "far": "(no humans:1.3), scenery, background art for a game, (%s:1.5), far away, in one row from the left edge to the right edge, (plain white sky:1.4), simple background, ancient china, xianxia, clean outlines, flat cel shading, soft colors",
 "fx": "(no humans:1.3), game effect, (%s:1.5), (solid pure black background:1.5), simple background, nothing else, glowing, clean cel shaded shapes",
}
NEG = ", people, person, 1girl, 1boy, crowd, face, animal, torii, japanese, shrine gate, text, letters, sign text, watermark, signature, frame, border, modern, car, multiple views, comic, panels, european, castle, church, cathedral, genie lamp"
NEG_OBJ = ", scenery, landscape, sky, clouds, mountains, room, floor, ground shadow, cropped, cut off, several objects"
def main():
    name, cap, seed = sys.argv[1], float(sys.argv[2]), int(sys.argv[3])
    jobs = []
    for i, ln in enumerate([l for l in sys.stdin.read().splitlines() if l.strip() and not l.startswith("//")]):
        jid, kind, size, n, what = [x.strip() for x in ln.split("|")][:5]
        neg = NEG + (NEG_OBJ if kind in ("obj", "green", "fx") else "")
        jobs.append({"id": jid, "size": size, "quantity": int(n), "seed": seed + i * 10, "recipe": "manhua",
                     "prompt": KIND[kind] % what, "mature": False, "neg_extra": neg})
    json.dump({"batch": name, "buzz_cap": cap, "jobs": jobs}, open(os.path.join(ROOT, "art", "batches", name + ".json"), "w"), indent=1, ensure_ascii=False)
    print(len(jobs), "jobs")
main()
