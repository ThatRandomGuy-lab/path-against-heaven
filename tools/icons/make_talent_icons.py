#!/usr/bin/env python3
"""M1b.2a: Anima icons for physiques, bones, eyes (TL-<id>) and awakened skills (TS-<skill id>).
  python3 tools/icons/make_talent_icons.py <batch> <cap> [--only TL|TS]
Symbolic objects only (no people), same style as the M1b.1b skill icons."""
import json, os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
TL = {
    "war_body": "an ancient bronze war drum wrapped in swirling orange battle qi, two crossed spears behind it",
    "vajra": "a golden vajra thunderbolt emblem, diamond-hard, glowing with golden light",
    "medicine_king": "a glowing green spirit herb with jade leaves growing from a small bronze medicine cauldron",
    "thunder_body": "a violet thunder seal sigil crackling with lightning arcs",
    "tyrant": "a fierce crimson tiger head emblem made of red qi, cracked stone around it, raw power",
    "immortal": "a pale celestial lotus of light floating on clouds, soft white-blue immortal glow",
    "nine_yang": "a blazing golden-orange sun with nine flame rays",
    "nine_yin": "a pale silver-blue crescent moon with nine icy rays and frost",
    "sword_body": "a single upright glowing white sword surrounded by many thin lines of sword qi",
    "fiend_body": "a dark crimson horned demonic sigil wreathed in black flame",
    "ethereal": "a translucent violet spirit butterfly made of soul light",
    "emperor": "a golden imperial crown emblem with a coiled dragon, radiating majestic golden light",
    "chaos_body": "a grey swirling chaos vortex with five colours tangled inside it",
    "dao_embryo": "a glowing jade embryo of light inside a taiji yin-yang circle",
    "severed_yin": "a frozen blue vein pattern cracking with ice, a dark cold aura",
    "calamity_poison": "a dark green poison flower dripping venom inside a toxic purple haze",
    "heaven_envied": "a golden heavenly eye in storm clouds glaring down with white lightning",
    "burning_blood": "a single drop of burning blood wreathed in orange fire",
    "nine_yin_sovereign": "a radiant silver crescent moon above an ice lotus, sovereign frost aura",
    "poison_sovereign": "a jade-green crown wreathed in coiling poison mist",
    "heaven_defying": "a cracked heavenly seal with golden light breaking through the cracks",
    "golden_crow_blood": "a golden three-legged crow made of fire inside a blazing sun",
    "jade_marrow": "a glowing jade-white bone resting in clear spirit water",
    "kirin": "a golden qilin horn emblem among auspicious clouds",
    "dragon_bone": "a golden dragon spine bone glowing with a dragon-scale pattern",
    "sword_bone": "a white bone shaped like a sword blade glowing with sword intent",
    "dao_bone": "a pale bone carved with glowing golden dao runes",
    "rebel_bone": "a black bone cracked with red light, pointing defiantly up at a stormy sky",
    "fiend_bone": "a dark purple-black bone with glowing red demonic runes and black smoke",
    "phoenix_bone": "a fiery bone wrapped in phoenix feathers of flame",
    "immortal_bone": "a luminous crystal bone glowing with soft white immortal light among clouds",
    "supreme_bone": "a radiant golden bone with one glowing supreme rune, majestic golden rays",
    "spirit_eye": "a glowing jade-green eye seeing swirling flows of qi",
    "hawk_eye": "a sharp golden hawk eye with keen focus lines",
    "truth_eye": "a clear white eye with a glowing white pupil dispelling purple mist",
    "heaven_eye": "a vertical golden third eye glowing inside a divine sigil",
    "sun_moon": "two eyes side by side, one golden like the sun, one silver like the moon",
    "fiend_eye": "a crimson demonic slit-pupil eye surrounded by black smoke",
    "double_pupil": "an eye with two pupils in one iris, glowing violet-white",
    "annihilation_eye": "a black and blood-red cracked eye radiating destructive dark red energy",
}
TS = {
    "tk_frenzy": "an orange battle aura of rage around two crossed glowing blades",
    "tk_vajra": "a golden bell-shaped barrier of diamond light",
    "tk_herb_heart": "green healing qi rising from a glowing spirit herb",
    "tk_thunder_step": "a trail of violet lightning bolts like footprints across the ground",
    "tk_roar": "a red shockwave ring with the shape of a roaring tiger's head in the qi",
    "tk_immortal_light": "a column of soft white healing light descending",
    "tk_blazing_sun": "a ring of fire circling around a blazing sun",
    "tk_frost_moon": "a ring of ice shards bursting outward under a crescent moon",
    "tk_sword_intent": "a sword glowing with a bright white aura of sword intent",
    "tk_fiend_form": "a crimson demonic aura with horns of dark smoke",
    "tk_soul_storm": "a storm of glowing violet soul needles",
    "tk_emperor_domain": "a golden imperial domain circle with dragon runes glowing on the ground",
    "tk_chaos_qi": "an explosion of five-coloured chaotic qi",
    "tk_dao_resonance": "a glowing taiji symbol with rippling rings of light",
    "tk_yin_surge": "a pale blue frost wave bursting outward from a circle",
    "tk_miasma": "a cloud of toxic green miasma",
    "tk_rebuke": "a golden beam of heavenly light striking down from the clouds",
    "tk_blood_blaze": "flames of burning blood rising upward",
    "tk_jade_purity": "a jade-green protective shield bubble",
    "tk_kirin_blessing": "golden auspicious clouds shining around a qilin horn",
    "tk_dragon_claw": "a golden dragon claw slash, three glowing claw marks",
    "tk_bone_sword": "a white bone sword wave crescent",
    "tk_dao_seal": "a golden seal stamp pressing down with glowing runes",
    "tk_defy_heaven": "a red pillar of qi piercing upward through dark storm clouds",
    "tk_fiend_grip": "a dark crimson claw of shadow draining red essence",
    "tk_rebirth_flame": "a phoenix of fire rising from flames",
    "tk_immortal_aura": "a soft white-blue aura ring with floating motes of light",
    "tk_supreme": "a giant golden rune palm print of light",
    "tk_qi_sight": "a glowing green eye with glowing weak-point marks",
    "tk_hawk_lock": "a golden targeting reticle of light",
    "tk_dispel_gaze": "white light shattering a purple barrier",
    "tk_heaven_gaze": "a golden beam shooting from a vertical third eye",
    "tk_sun_moon": "a cone of light that is half fire and half frost",
    "tk_terror_gaze": "a crimson eye casting a dark aura of fear",
    "tk_pupil_light": "a violet-white beam from an eye with two pupils",
    "tk_annihilation": "a dark red explosion of annihilating energy",
}
if __name__ == "__main__":
    name, cap = sys.argv[1], float(sys.argv[2])
    only = sys.argv[sys.argv.index("--only") + 1] if "--only" in sys.argv else ""
    jobs = []
    seed = 93000
    for pre, tbl, kind in [("TL", TL, "game icon, symbolic emblem"), ("TS", TS, "game skill icon")]:
        if only and only != pre:
            continue
        for k, p in tbl.items():
            seed += 1
            jobs.append({"id": f"{pre}-{k}", "size": "sq768", "recipe": "anima_fx", "quantity": 1, "seed": seed,
                         "prompt": f"{kind}, {p}, centered, dark background, glowing", "mature": False,
                         "neg_extra": ", person, people, face, body, hands, text, letters"})
    json.dump({"batch": name, "buzz_cap": cap, "jobs": jobs}, open(os.path.join(ROOT, "art", "batches", name + ".json"), "w"), indent=1)
    print(len(jobs), "jobs ->", name)
