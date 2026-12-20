#!/usr/bin/env python3
"""M1b.2a: painted projectile paths for the nine mutated-root elements (same style as make_fxC_batch.py).

  python3 tools/fx/make_fxM_batch.py <batch_name> <buzz_cap> [--only el,el]

combo_<form>_<element> for the 6 weapon/body forms + combo_spell_<element>, for poison, magma, gravity, illusion,
dark, light, space, time, chaos (63 sprites).
"""
import json, os, sys
sys.path.insert(0, os.path.dirname(__file__))
from make_fxC_batch import FORMS, TAIL, NEG, ROOT

GLOW = {
    "poison": "glowing toxic acid green, a few dripping green venom drops and a faint sickly green haze along it, a thin faint green trail behind it",
    "magma": "glowing molten orange-red like lava, black cooling crust cracks with bright magma showing through, a few glowing embers, a thin faint smoky trail behind it",
    "gravity": "wrapped in a dark violet distortion, a faint warped ring of bent light around it, tiny dust motes pulled inward, a thin faint purple trail behind it",
    "illusion": "shimmering soft lilac and pearl, two faint translucent mirror-image copies drifting beside it, a thin faint iridescent mist trail behind it",
    "dark": "wreathed in thin black smoke with a dim violet edge, glowing deep purple-black, a thin faint shadowy trail behind it",
    "light": "radiant with pure white-gold holy light, small rays of light shining from it, a thin faint golden-white trail behind it",
    "space": "edged with a thin rift of starry deep blue void, a few tiny stars inside the rift, a thin faint blue-white trail behind it",
    "time": "glowing pale gold, a faint translucent clock-face ring of golden runes around it, a thin faint amber trail of afterimages behind it",
    "chaos": "swirling with mixed grey and iridescent five-colour qi, red green blue gold and white wisps tangled together, a thin faint grey trail behind it",
}
SPELL = {
    "poison": "poison magic, a single orb of swirling toxic green venom, bubbling, a short dripping green tail behind it to the left",
    "magma": "magma magic, a single molten lava rock projectile, black crust cracked with glowing orange magma, embers streaming behind it to the left",
    "gravity": "gravity magic, a single small dark violet sphere warping the light around it, a ring of bent light, tiny dust pulled into it",
    "illusion": "illusion magic, a single shimmering lilac crescent of mist with two faint mirror copies, iridescent sparkles",
    "dark": "dark magic, a single orb of black shadow with a deep violet rim, thin black smoke tail behind it to the left",
    "light": "light magic, a single spear of pure white-gold holy light, small rays shining from it",
    "space": "space magic, a single crescent-shaped rift of starry deep blue void cutting through the air, tiny stars inside",
    "time": "time magic, a single golden orb inside a ring of glowing clock runes, faint amber afterimages behind it",
    "chaos": "chaos magic, a single grey orb of swirling five-colour primordial qi, red green blue gold and white wisps tangled inside",
}


def jobs(only=None):
    seed = 91300
    out = []
    for e, gp in GLOW.items():
        if only and e not in only:
            continue
        for f, fp in FORMS.items():
            g = gp
            if f in ("sword", "saber"):
                g = "the blade " + gp + ", the hilt and guard clearly visible and not glowing"
            elif f == "spear":
                g = "the spearhead " + gp + ", the shaft and tassel clearly visible and not glowing"
            out.append((f"FXM-combo_{f}_{e}", f"{fp}, {g}, the shape clearly readable."))
        out.append((f"FXM-combo_spell_{e}", SPELL[e] + "."))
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
    only = set(sys.argv[sys.argv.index("--only") + 1].split(",")) if "--only" in sys.argv else None
    js = jobs(only)
    json.dump({"batch": name, "buzz_cap": cap, "jobs": js}, open(os.path.join(ROOT, "art", "batches", name + ".json"), "w"), indent=1)
    print(len(js), "jobs ->", name)
