#!/usr/bin/env python3
"""Build the Civitai batch spec for the full painted projectile set (option C, "glowing" style).

  python3 tools/fx/make_fxC_batch.py <batch_name> <buzz_cap> [--skip id ...]

One sprite per path: combo_<form>_<element> for 6 forms x 9 elements, combo_<form>_none (form-only,
pure qi) and combo_spell_<element> (element-only spell, incl. pure qi). Style rule from the M0e review:
the WEAPON glows with its element (small wisps, faint trail), never buried in a huge flame mass.
"""
import json, os, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))

FORMS = {
    "sword": "flying swords, a single detailed flying chinese jian sword, straight double-edged blade, ornate bronze crossguard, wrapped grip, round pommel with a short red tassel",
    "saber": "flying sabers, a single detailed flying chinese dao saber, broad curved single-edged blade, round bronze guard, wrapped grip, ring pommel with a short red tassel",
    "spear": "flying spear, a single detailed flying chinese spear, long wooden shaft, leaf-shaped steel spearhead, red horsehair tassel below the head",
    "fist": "martial arts qi, a single translucent glowing fist made of qi energy punching forward",
    "palm": "martial arts qi, a single large translucent open palm print made of qi energy pushing forward",
    "finger": "martial arts qi, a single thin needle-like piercing ray of finger qi, a bright narrow beam with a sharp tip",
}
GLOW = {
    "fire": "glowing red-hot orange from within, a few small flame wisps licking along its edge, a thin faint orange glow trail behind it",
    "water": "glowing clear ocean blue, a thin ribbon of water spiralling along it with a few droplets, a thin faint blue trail behind it",
    "metal": "glowing bright golden-white with a sharp metallic gleam, tiny golden sparks along its edge, a thin faint gold trail behind it",
    "wood": "glowing soft spring green, a few small green leaves swirling along it, a thin faint green trail behind it",
    "earth": "glowing warm amber, small rock fragments and dust orbiting it, a thin faint ochre trail behind it",
    "lightning": "crackling with small violet-white lightning arcs along it, glowing violet edge, a thin faint electric trail behind it",
    "ice": "glowing pale icy cyan, small frost crystals forming along its edge, a thin faint cold mist trail behind it",
    "wind": "glowing pale jade, thin swirling wind streaks curling around it, a thin faint airy trail behind it",
    "blood": "glowing deep crimson with a dark blood-red aura, a few blood droplets trailing, a thin faint red trail behind it",
    "none": "shining with a thin pale blue-white qi glow, a thin faint white light trail behind it",
}
SPELL = {
    "fire": "fire magic, a single compact fireball projectile, a bright orange-yellow sphere of fire with a hot white core, a short flame tail streaming behind it to the left",
    "water": "water magic, a single water orb projectile, a swirling sphere of clear blue water with a short splashing tail behind it to the left",
    "metal": "metal magic, a single golden metal spike projectile, a sharp golden-white blade of condensed metal qi with tiny sparks",
    "wood": "wood magic, a single spinning cluster of sharp glowing green spirit leaves flying together as one projectile, a short green trail",
    "earth": "earth magic, a single flying jagged boulder projectile wrapped in amber light, dust trailing behind it to the left",
    "lightning": "lightning magic, a single short spear-shaped bolt of violet-white lightning, small crackling arcs around it",
    "ice": "ice magic, a single long sharp icicle shard projectile of pale cyan crystal, a short frost mist tail",
    "wind": "wind magic, a single crescent-shaped wind blade, a curved translucent pale jade arc of cutting wind",
    "blood": "blood magic, a single dark crimson orb of swirling blood, a short dripping blood tail behind it to the left",
    "none": "qi magic, a single orb of pure spirit qi, a glowing pale blue-white sphere with a short light tail behind it to the left",
}
TAIL = (" Game skill effect sprite: the object alone, centered, on a plain pure black background, horizontal, "
        "pointing to the right, no people.")
NEG = (", huge flames, engulfed in fire, explosion, multiple objects, crossed weapons, campfire, ground, hand, "
       "holding, arm, wrist")


def jobs():
    seed = 86200
    out = []
    for f, fp in FORMS.items():
        for e, gp in GLOW.items():
            obj = fp
            if f in ("sword", "saber"):
                gp = "the blade " + gp + ", the hilt and guard clearly visible and not glowing"
            elif f == "spear":
                gp = "the spearhead " + gp + ", the shaft and tassel clearly visible and not glowing"
            out.append((f"FXC-combo_{f}_{e}", f"{obj}, {gp}, the shape clearly readable."))
    for e, sp in SPELL.items():
        out.append((f"FXC-combo_spell_{e}", sp + "."))
    res = []
    for jid, p in out:
        seed += 1
        body_art = "_fist_" in jid or "_palm_" in jid
        neg = NEG.replace(", hand, holding, arm, wrist", ", arm, wrist, person, body, sleeve") if body_art else NEG
        res.append({"id": jid, "size": "anima_m", "recipe": "anima_fx", "quantity": 1, "seed": seed,
                    "prompt": p + TAIL, "mature": False, "neg_extra": neg})
    return res


if __name__ == "__main__":
    name, cap = sys.argv[1], float(sys.argv[2])
    skip = set(sys.argv[sys.argv.index("--skip") + 1:]) if "--skip" in sys.argv else set()
    js = [j for j in jobs() if j["id"] not in skip]
    json.dump({"batch": name, "buzz_cap": cap, "jobs": js}, open(os.path.join(ROOT, "art", "batches", name + ".json"), "w"), indent=1)
    print(len(js), "jobs ->", name)
