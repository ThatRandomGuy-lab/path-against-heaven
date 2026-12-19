#!/usr/bin/env python3
"""Add every raw sprite of a batch to tools/fx/fx_gen.json with default cut settings.
Existing entries (with hand-tuned crop/flip) are kept unless --force.
  python3 tools/fx/add_batch.py <batch> [--force] [--flip name ...]"""
import glob, json, os, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SPEC = os.path.join(ROOT, "tools", "fx", "fx_gen.json")
WIDTH = {"sword": 320, "saber": 300, "spear": 340, "finger": 280, "fist": 220, "palm": 220, "spell": 200}

batch = sys.argv[1]
force = "--force" in sys.argv
flips = set(sys.argv[sys.argv.index("--flip") + 1:]) if "--flip" in sys.argv else set()
spec = json.load(open(SPEC))
n = 0
for f in sorted(glob.glob(os.path.join(ROOT, "art", "raw", batch, "*_0.jpg"))):
    name = os.path.basename(f).split("-", 1)[1][:-6]          # FXC-combo_sword_fire_0.jpg -> combo_sword_fire
    if name in spec["sprites"] and not force:
        continue
    form = name.split("_")[1]
    e = {"source": os.path.relpath(f, ROOT), "lo": 16, "hi": 70, "width": WIDTH.get(form, 256)}
    if name in flips:
        e["flip"] = True
    spec["sprites"][name] = e
    n += 1
json.dump(spec, open(SPEC, "w"), indent=1)
print("added", n, "sprites from", batch)
