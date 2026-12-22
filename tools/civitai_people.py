#!/usr/bin/env python3
"""Writes the two approved Civitai batches: 13a empty event places (cap 120 Buzz) and 13b parts of the 12 sect
people (cap 200 Buzz). Texts come from gpu_places.py. Run from the repo root."""
import json, sys
sys.path.insert(0, "tools")
import gpu_places as P
KEEP = "auction devour garden_ape graft herb_guardian open_beast realm_shrine realm_abode road_cultivator sacrifice sect_summons soul_lamp tavern_gossip tide_ferry".split()  # no person in them, or only far away / used as a banner
def scene(i, r):
    x = r[2] if len(r) > 2 else ""
    return {"id": "SC-" + r[0], "size": "portrait", "quantity": 1, "seed": 130000 + 20 * i, "recipe": "manhua", "prompt": P.SCENE % r[1], "mature": False, "neg_extra": P.NOB + x}
D = "art/raw/guides/"
G = {"m": "1man, solo, adult man, mature male, %s years old, ", "f": "1woman, solo, adult woman, mature female, %s years old, "}
VIEW = "straight front view, symmetrical, facing viewer, looking at viewer, upper body portrait, head and shoulders, centered, closed mouth, brown eyes, detailed eyes, "
END = ", fully clothed, (flat plain bright green background:1.2), green screen, simple background, firm clean black outlines"
NEG = ", tilted head, from side, gradient background, green clothes, child, young girl, young boy, chibi, cleavage, bare shoulders, tattoo, hands, weapon, animal ears"
SEX = {"m": ", 1girl, female, lipstick, long eyelashes", "f": ", 1boy, male, beard, moustache"}
def job(k, g, age, init, s, t, seed, neg=""):
    return {"id": k, "size": "portrait", "quantity": 1, "seed": seed, "recipe": "manhua", "init_image": D + ("%s.png" if init.startswith("pp_") else "kit_%s.png") % init, "strength": s,
            "prompt": G[g] % age + VIEW + t + END, "mature": False, "neg_extra": NEG + SEX[g] + neg}
B = "(solid blue hair:1.3), "
PEOPLE = [
 ("PP-liu", "m", 60, "m_plain", .72, B + "(messy loose topknot tied with straw rope, wild loose strands:1.2), (long shaggy solid blue beard and moustache:1.2), loose shabby brown robe with patched collar"),
 ("PP-suwan", "f", 24, "f_braid", .7, B + "(one simple side braid over the shoulder tied with a white string:1.2), soft side bangs, plain grey and white cross-collar servant dress"),
 ("PP-zhou", "m", 22, "m_high", .7, B + "(neat high topknot held by a tall golden hair crown with a red gem:1.3), blue and white sect robe with golden trim and jade ornaments"),
 ("PP-fang", "m", 55, "m_plain", .7, B + "(neat topknot under a small black official cap:1.2), (thin pointed solid blue goatee and thin moustache:1.2), dark navy elder robe with wide black lapels and golden medallion"),
 ("PP-shen", "f", 40, "f_plain", .7, B + "(severe smooth high bun with a white jade hairpin:1.2), white and jade elder robe with golden star chart embroidery, high closed collar"),
 ("PP-bai", "f", 28, "f_bunhalf", .7, B + "(very long straight hair, half-up with a white jade hairpin with a hanging tassel:1.2), white and pale-blue layered hanfu with silver cloud embroidery, high closed collar"),
 ("PP-xiao", "m", 29, "m_half", .7, B + "(half-up hair with an ornate silver hair crown, long smooth hair behind the shoulders:1.2), white robe with golden dragon embroidery, high collar"),
 ("PP-qin", "m", 60, "m_half", .72, B + "(high topknot with a golden crane crown, very long flowing hair:1.2), (very long straight solid blue beard and long moustache:1.25), white patriarch robe with golden crane embroidery"),
 ("PP-mei", "f", 60, "f_plain", .7, B + "(thin hair in a small low bun with a long bone needle:1.2), old dark plum robe with a knitted shawl, needles pinned to the collar"),
 ("PP-chiyao", "f", 30, "f_bunhalf", .72, B + "(long wavy hair with two big red spider lily flowers on the side:1.3), black and crimson layered robe with red threads, high closed collar"),
 ("PP-xuelang", "m", 27, "m_loose", .72, B + "(wild spiky mane of long hair, one side of the head shaved:1.25), dark crimson robe with a big grey wolf fur collar and black leather straps"),
 ("PP-kurong", "m", 45, "m_loose", .72, B + "(very long straight hair, black crown of thorns on the head:1.3), heavy black robe with blood-red lining and high collar"),
]
R = "calm face, solid blue hair in a small topknot bun, "
ROBES = [("RB-%s-%s" % (n, g), g, 32, g + "_robe", s, R + t) for g in "mf" for n, s, t in (
 ("inner", .72, "(fine layered teal silk robe, wide white inner collar, silver cloud embroidery:1.25)"),
 ("elder", .76, "(heavy ceremonial teal elder robe with a dark wide over-coat, golden embroidery on the lapels, jade clasp:1.3)"),
 ("servant", .7, "(simple rough teal work jacket with crossed collar and plain rope belt, no ornaments:1.25)"))]
BEARDS = [("BD-" + n, "m", 45, "m_plain", .6, "calm face, solid blue hair in a small topknot bun, (%s:1.4), plain white hanfu robe" % t) for n, t in (
 ("goatee", "short pointed solid blue goatee, thin solid blue moustache"), ("full", "thick full solid blue beard and moustache"),
 ("long", "very long straight solid blue beard down to the chest, long moustache"), ("moustache", "thin long drooping solid blue moustache, clean shaven chin"))]
SECOND = [  # painted over the colour guides of tools/portrait_parts/people_guides.py
 ("BD-full-2", "m", 45, "pp_beard_full", .56, "calm face, solid blue hair in a small topknot bun, (thick full solid blue beard and moustache:1.35), plain white hanfu robe"),
 ("BD-long-2", "m", 50, "pp_beard_long", .56, "calm face, solid blue hair in a small topknot bun, (very long flowing solid blue beard down to the chest and long moustache:1.35), plain white hanfu robe"),
 ("PP-fang-2", "m", 50, "pp_fang", .6, B + "neat topknot under a small black official cap, (short pointed solid blue goatee and thin moustache:1.3), dark navy elder robe with wide black lapels, golden embroidery"),
 ("PP-qin-2", "m", 55, "pp_qin", .58, B + "topknot with a golden crown, long flowing hair, (white patriarch robe with a high golden collar and golden crane embroidery:1.25)"),
 ("PP-kurong-2", "m", 45, "pp_kurong", .6, B + "very long straight hair, (heavy black robe with a wide high blood-red collar, thorn pattern embroidery:1.3)"),
 ("PP-xuelang-2", "m", 30, "pp_xuelang", .62, B + "(wild untamed spiky long hair:1.25), (big thick grey wolf fur collar:1.3), dark crimson robe"),
 ("PP-chiyao-2", "f", 30, "pp_chiyao", .6, B + "long wavy hair, (two red spider lily flowers in the hair:1.3), (black and crimson layered robe, high closed black collar:1.2)"),
 ("PP-mei-2", "f", 60, "pp_mei", .56, B + "small low bun, (old plum-purple robe with a grey-brown woollen shawl over the shoulders, high closed collar:1.25)"),
 ("PP-xuelang-3", "m", 30, "pp_wild", .6, B + "(wild untamed spiky mane of thick hair standing out in all directions, messy bangs:1.35), plain white hanfu robe"),
 ("PP-xuelang-4", "m", 28, "pp_wild", .66, "calm face, solid blue hair, long messy spiky hair, wild hair, bangs, black eyebrows, plain white hanfu robe"),
 ("PP-xuelang-5", "m", 28, "pp_wild", .66, "calm face, solid blue hair, long messy spiky hair, wild hair, bangs, black eyebrows, plain white hanfu robe"),
]
FIX = [  # two places painted again
 ("SC-raid_road-2", "narrow dirt forest road at night, wooden torches stuck in the ground on both sides, tall dark pine trees, thick smoke", ", wheel, railway, train, gore"),
 ("SC-village_boars-2", "wide muddy vegetable field with rows of cabbage, broken wooden fence, thatched farm houses far behind, grey foggy morning", ", shed, indoors, boar"),
]
def write(name, cap, jobs):
    json.dump({"batch": name, "buzz_cap": cap, "jobs": jobs}, open("art/batches/%s.json" % name, "w"), indent=1, ensure_ascii=False); print(name, len(jobs))
write("batch13a_event_places", 120, [scene(i, r) for i, r in enumerate(P.EVENTS) if r[0] not in KEEP]
      + [dict(scene(60 + i, (r[0][3:],) + r[1:]), id=r[0]) for i, r in enumerate(FIX)])
write("batch13b_sect_people", 200, [job(k, g, a, i, s, t, 150000 + 10 * n, "" if g == "f" or "beard" in t or "goatee" in t or "moustache" in t else ", beard, moustache") for n, (k, g, a, i, s, t) in enumerate(PEOPLE + ROBES + BEARDS + SECOND)])
