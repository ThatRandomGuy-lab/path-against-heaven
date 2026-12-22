#!/usr/bin/env python3
"""Writes the people batches for the rented GPU (art/batches/gpu14*.json) and their masks. Run from the repo root.
Every picture starts from a painted kit head; only the white part of the mask is painted new, so all parts fit all heads
(DESIGN/22). Everybody here is an adult and fully clothed; youth faces are made separately."""
import json, sys, numpy as np
sys.path.insert(0, "tools/portrait_parts")
from kit_cut import G, poly, yy, xx, nd, Image
D = "art/raw/guides/"
M, F, OLD_M, OLD_F = D + "kit_m_plain.png", "art/raw/batch10a_people_kit/KIT-f-tied-1_0.jpg", "art/raw/batch12a_ageing_test/AGE-m-calm-old_0.jpg", "art/raw/batch12c_ageing_women/AGE-f-calm-old_0.jpg"
def masks():
    m, f = 434, 424
    P = {"m": dict(ax=m, face=[(434, 340), (290, 345), (268, 480), (272, 590), (316, 690), (388, 752), (434, 756)], keep=[(434, 428), (268, 428), (258, 600), (308, 700), (434, 790)], y=770),
         "f": dict(ax=f, face=[(424, 370), (292, 375), (263, 470), (268, 570), (313, 680), (378, 745), (424, 750)], keep=[(424, 428), (268, 428), (256, 580), (303, 690), (424, 785)], y=745)}
    for g, p in P.items():
        ax = p["ax"]; head = poly(G["male" if g == "m" else "female"]["head"], ax); far = np.abs(xx - ax)
        out = {"face": poly(p["face"], ax), "hair": ~(poly(p["keep"], ax) | (far < 118) & (yy > p["y"] - 10)),
               "robe": (yy > p["y"]) & ~head | (far > 215) & (yy > 640), "top": (yy < 330) | (far > 190) & (yy < 760)}
        if g == "m": out["beard"] = poly([(434, 642), (300, 652), (268, 700), (280, 1000), (434, 1210)], ax)
        for k, a in out.items():
            Image.fromarray((nd.gaussian_filter(a.astype(np.float32), 5) * 255).clip(0, 255).astype("uint8")).convert("RGB").save(D + "mask_%s_%s.png" % (g, k))
WHO = {"m": "1man, solo, adult man, mature male, %s years old, ", "f": "1woman, solo, adult woman, mature female, %s years old, "}
VIEW = "straight front view, symmetrical, facing viewer, looking at viewer, head and shoulders portrait, centered, closed mouth, "
END = "(flat plain bright green background:1.2), green screen, simple background, firm clean black outlines"
NEG = ", tilted head, from side, gradient background, green clothes, child, young, chibi, cleavage, bare shoulders, tattoo, hands, weapon, text"
SEX = {"m": ", 1girl, female, feminine, lipstick, long eyelashes", "f": ", 1boy, male, beard, moustache"}
def job(kind, g, name, init, mask, s, prompt, age, seed, n=4, neg=""):
    return {"id": "%s-%s-%s-%d" % (kind, g, name, round(s * 100)), "size": "portrait", "quantity": n, "seed": seed, "recipe": "manhua", "init_image": init,
            "mask": D + "mask_%s_%s.png" % (g, mask), "strength": s, "prompt": WHO[g] % age + VIEW + prompt + ", " + END, "mature": False, "neg_extra": (NEG.replace(", green clothes", "") if kind == "ROBE" else NEG) + SEX[g] + neg}
def write(name, jobs):
    json.dump({"batch": name, "buzz_cap": 0, "jobs": jobs}, open("art/batches/%s.json" % name, "w"), indent=1, ensure_ascii=False)
    print(name, len(jobs), "jobs,", sum(j["quantity"] for j in jobs), "pictures")
TIED = "(solid blue hair slicked back tightly into a small topknot bun:1.1), full forehead visible, ears visible, brown eyes, detailed eyes, "
FACES = [  # sex, id, age, start picture, face
 ("m", "proud", 30, M, "proud noble face, high cheekbones, straight nose, lifted chin, sharp black eyebrows, cold look"), ("m", "sly", 34, M, "sly fox-like face, narrow slanted eyes, thin eyebrows, thin crooked smile, pointed chin"),
 ("m", "noble", 32, M, "noble dignified face, wide calm eyes, straight long nose, full black eyebrows, kind serious mouth"), ("m", "plain", 32, M, "plain honest farmer face, broad nose, round cheeks, thick black eyebrows, friendly tired eyes"),
 ("m", "liu", 72, OLD_M, "thin wrinkled old drunkard, (red nose:1.2), half-closed sleepy eyes, bushy grey eyebrows, sly warm smile"), ("m", "fang", 60, OLD_M, "greedy old elder, hooked nose, narrow greedy eyes, thin grey eyebrows, false polite smile, hollow cheeks"),
 ("m", "qin", 75, OLD_M, "ancient patriarch, long white eyebrows, sunken cheeks, kind grandfatherly smile, cold hungry eyes"), ("m", "kurong", 45, M, "gaunt handsome face, hollow cheeks, dark circles under the eyes, grey pale skin, thin black eyebrows, empty stare"),
 ("m", "xuelang", 27, M, "wild cruel face, wide grin with closed lips, three claw scars over one cheek, thick angry eyebrows"), ("m", "zhou", 22, M, "arrogant rich young man, heavy jaw, small arrogant eyes, smug sneer, plucked eyebrows"),
 ("m", "xiao", 29, M, "perfect proud handsome face, sharp eyes, tense jaw, straight black eyebrows, cold serious mouth"), ("m", "mochen", 30, M, "tired sad handsome face, faint stubble, dark circles, soft black eyebrows, calm sad mouth"),
 ("m", "yan", 32, M, "gentle scholar face, warm soft eyes, light eyebrows, wry small smile"), ("m", "ye", 35, M, "assassin face, very narrow eyes, thin scar across the lips, thin eyebrows, faint cold smile"),
 ("m", "tuoba", 33, M, "broad tanned warrior face, (red war paint stripe across the nose:1.2), strong wide nose, thick eyebrows, confident smile"), ("m", "monk", 50, M, "calm wise face, long earlobes, deep-set eyes, soft smile lines"),
 ("m", "brute", 38, M, "brutal bandit face, broken nose, scar through one eyebrow, thick lips, angry eyes"), ("f", "sharp", 30, F, "sharp lean face, narrow eyes, straight black eyebrows, thin lips, strict look"),
 ("f", "rough", 34, F, "weathered hunter woman face, tanned skin, strong jaw, thick eyebrows, small scar on the cheek"), ("f", "sly", 32, F, "sly charming face, fox-like eyes, arched eyebrows, crooked half smile"),
 ("f", "noble", 33, F, "noble gentle lady face, large calm eyes, soft long eyebrows, small red lips, small red dot between the eyebrows"), ("f", "bai", 28, F, "cold elegant beautiful face, pale skin, soft grey eyebrows, pale lips, distant look"),
 ("f", "chiyao", 30, F, "playful dangerous face, very pale skin, dark red lips, red eyeshadow, thin arched eyebrows, mocking smile"), ("f", "shen", 42, F, "stern caring teacher face, intelligent eyes, fine lines at the eyes, straight eyebrows, firm mouth"),
 ("f", "suwan", 24, F, "open friendly face, light freckles, bright eyes, soft brown eyebrows, warm honest smile, natural lips"), ("f", "mei", 78, OLD_F, "very old grandmother, (deeply wrinkled sagging face:1.3), sunken cheeks, thin white eyebrows, crooked kind smile"),
 ("f", "hua", 31, F, "rich clever merchant woman face, beauty mark under the left eye, knowing half smile, full red lips, long eyebrows"), ("f", "lan", 27, F, "tanned sailor woman face, wide fearless smile, small scar on the chin, thick eyebrows"),
]
def g_(n): return D + "kit_%s.png" % n
HAIR = [  # sex, id, start picture, hair
 ("m", "low_tail", "m_plain", "long hair tied loosely low at the neck, tail over one shoulder, centre parting"), ("m", "side_braid", "m_loose", "long hair in one thick braid over the shoulder"), ("m", "war_braids", "m_loose", "many long thin warrior braids with bone beads, shaved temples"),
 ("m", "crown_knot", "m_plain", "neat high topknot held by a small golden crown and a long pin"), ("m", "wolf_tail", "m_high", "short spiky top and a long thin tail at the back"), ("m", "half_shaved", "m_half", "one side of the head shaved, long wild hair on the other side"),
 ("m", "official", "m_half", "neat topknot under a small black gauze scholar cap, long straight hair behind the shoulders"), ("m", "long_centre", "m_loose", "very long straight hair with centre parting, smooth and heavy"), ("m", "eye_cover", "m_loose", "long straight hair with long bangs falling over one eye"),
 ("m", "silver_crown", "m_half", "half-up hair with a simple silver hair crown on the topknot, long side locks"), ("m", "messy_knot", "m_plain", "messy loose topknot tied with straw rope, many wild loose strands around the head"), ("m", "thorn_crown", "m_loose", "very long straight hair with a dark crown of thorns"),
 ("m", "patriarch", "m_half", "very long flowing hair, high topknot with a jade crown, long locks in front of the shoulders"), ("m", "curly", "m_short", "short thick curly hair"), ("m", "buzz", "m_short", "very short cropped hair"), ("m", "headband", "m_short", "medium messy hair with a cloth headband"),
 ("m", "ribbon_low", "m_loose", "long wavy hair tied low with a ribbon, soft loose bangs"),
 ("f", "twin_loops", "f_plain", "two looped braids on both sides of the head, ancient chinese maiden hairstyle"), ("f", "long_braid", "f_braid", "one very long thick braid down the front of the shoulder with ribbon"), ("f", "crown_braid", "f_plain", "braid wound around the head like a crown"),
 ("f", "wild", "f_wavy", "wild long untamed hair with feathers"), ("f", "twin_tails", "f_high", "two high twin tails tied with ribbons"), ("f", "uneven", "f_long", "uneven short bob cut, longer on one side"), ("f", "hime", "f_long", "very long straight hair with straight cut bangs and cheek-length side locks"),
 ("f", "hime_pin", "f_long", "long straight hair half-up with a jade hairpin with a hanging tassel, soft bangs"), ("f", "severe_bun", "f_plain", "severe high bun with one plain white jade hairpin, no loose strands"), ("f", "granny_bun", "f_plain", "thin hair in a small low bun with a bone needle through it"),
 ("f", "ornate", "f_bunhalf", "long wavy hair pinned up with golden hair ornaments and hanging beads"), ("f", "bob_bandana", "f_wavy", "short windblown bob hair with a red bandana on the head"), ("f", "low_ribbon", "f_long", "long hair tied low with a wide white ribbon, soft side bangs"),
 ("f", "phoenix", "f_bunhalf", "elaborate palace hairstyle with a golden phoenix crown"), ("f", "short_pixie", "f_wavy", "very short practical hair for a warrior woman"),
]
ROBES = [  # who, id, clothes
 ("mf", "servant", "simple short work jacket of rough teal cloth with a plain rope belt"), ("mf", "inner", "fine layered teal silk robe with white inner collar and silver cloud embroidery"), ("mf", "elder", "heavy ceremonial teal elder robe with wide shoulders, dark over-coat, golden embroidery and jade clasp"),
 ("mf", "wanderer", "worn teal travelling robe with a grey hooded cloak on the shoulders"), ("mf", "hunter", "leather vest over a teal shirt with fur collar and a strap across the chest"), ("mf", "merchant", "rich teal brocade robe with golden coin pattern and fur trim"),
 ("mf", "armour", "dark steel lamellar armour over a teal robe, shoulder plates"), ("mf", "scholar", "clean white and teal scholar robe with a crossed wide collar"), ("mf", "guard", "town guard uniform, teal tunic with dark leather chest plate"), ("mf", "wedding", "red wedding robe with golden embroidery, high collar"),
 ("mf", "mourning", "plain white mourning robe with crossed collar"), ("mf", "cultist", "black and dark red hooded cult robe, hood down on the shoulders"), ("m", "liu", "loose shabby dark red-brown robe with patched collar, rope belt"), ("m", "fang", "dark navy elder robe with black wide lapels and a golden medallion chain"),
 ("m", "qin", "white patriarch robe with golden crane embroidery and high golden collar"), ("m", "kurong", "heavy black robe with blood-red lining, high collar and thorn pattern"), ("m", "xuelang", "dark crimson robe with a grey wolf fur collar and black leather straps"), ("m", "zhou", "blue and white sect robe worn with too many jade and gold ornaments"),
 ("m", "xiao", "perfect jade-green and white robe with golden dragon embroidery"), ("m", "mochen", "charcoal travelling cloak over a faded white robe, broken jade pendant"), ("m", "yan", "soft moss-green robe with herb embroidery"), ("m", "ye", "high-collared black assassin robe with silver clasps and dark scarf"),
 ("m", "tuoba", "fur-trimmed crimson and black clan coat with bone ornaments"), ("f", "bai", "white and pale-blue layered hanfu with silver cloud embroidery, high closed collar"), ("f", "chiyao", "black and crimson layered robe with red puppet threads, high closed collar"), ("f", "shen", "severe white and jade-green elder robe with golden star chart embroidery"),
 ("f", "suwan", "plain grey and white cross-collar servant dress with a cloth sash"), ("f", "mei", "old dark plum robe with a shawl, needles pinned to the collar"), ("f", "hua", "plum-purple silk robe with golden abacus pattern, high collar"), ("f", "lan", "indigo cross-collar sea-captain jacket with white wave pattern and rope belt"),
]
BEARDS = [("long", "very long straight beard reaching the chest and long moustache"), ("full", "thick full beard and moustache"), ("goatee", "thin pointed goatee and thin moustache"), ("moustache", "only a thin long drooping moustache, clean chin"), ("scruffy", "short scruffy messy beard"), ("braided", "long beard in two braids with small rings"), ("wispy", "thin wispy long old man's beard"), ("short", "short neat trimmed beard along the jaw")]
TOPS = [("m", "conical_hat", "wide conical bamboo hat"), ("m", "hood", "dark hood over the head"), ("m", "guard_helmet", "simple steel guard helmet with red tassel"), ("m", "gold_crown", "tall golden sect master crown with hanging beads"), ("m", "bandage", "white bandage around the forehead"), ("m", "fur_hat", "thick fur hunting hat"),
 ("f", "veil_hat", "wide bamboo hat with a thin white veil folded back"), ("f", "hood", "dark hood over the head"), ("f", "flower_pins", "silk flower hairpins and pearls in the hair"), ("f", "gold_crown", "golden crown with hanging beads"), ("f", "headscarf", "simple cloth headscarf of a village woman"), ("f", "lilies", "two large red spider lilies in the hair")]
BEASTS = ["huge iron-bristled boar with long tusks", "white spirit wolf with blue flame markings", "black wolf with golden lightning stripes", "giant grey ape with stone armour on its arms", "green horned serpent, coiled", "red-crowned giant crane", "black tiger with violet eyes", "nine-tailed white fox", "stone turtle with a mossy shell", "fire lion with a burning mane", "ice bear with crystal spikes", "three-eyed raven, wings open", "golden carp dragon", "giant centipede with a red shell", "moon rabbit with silver horns", "young azure dragon", "thunder hawk, wings open", "marsh toad with glowing warts", "ghost deer with antlers of light", "ancient tree spirit with a wooden face"]
if __name__ == "__main__":
    masks(); S = 140000
    write("gpu14a_faces", [job("FACE", g, k, i, "face", s, t + ", " + TIED + "plain white hanfu robe", a, S + 40 * n + round(s * 10), neg=(", beard, moustache" if g == "m" else ", heavy makeup")) for n, (g, k, a, i, t) in enumerate(FACES) for s in (.6, .74)])
    write("gpu14b_hair", [job("HAIR", g, k, g_(i), "hair", s, "calm face, brown eyes, (solid blue hair:1.3), %s, plain white hanfu robe" % t, 28, S + 2000 + 40 * n + round(s * 10), neg=", bald, black hair, brown hair, blonde hair, white hair, animal ears") for n, (g, k, i, t) in enumerate(HAIR) for s in (.8, .92)])
    write("gpu14c_robes", [job("ROBE", g, k, g_(g + "_robe"), "robe", s, "calm face, blue hair in a bun, (%s:1.15), fully clothed, detailed fabric folds" % t, 30, S + 4000 + 40 * n + round(s * 10) + (20 if g == "f" else 0)) for n, (gs, k, t) in enumerate(ROBES) for g in gs for s in (.85, .95)])
    write("gpu14d_beards", [job("BEARD", "m", k + b, i, "beard", .9, "(solid blue %s:1.35), blue facial hair, blue topknot, plain white hanfu robe" % t, 50, S + 7000 + 20 * n + o) for n, (k, t) in enumerate(BEARDS) for o, (b, i) in enumerate((("", M), ("_o", OLD_M)))])
    write("gpu14e_tops", [job("TOP", g, k, M if g == "m" else F, "top", .9, "(%s:1.25), solid blue hair, plain white hanfu robe" % t, 30, S + 8000 + 20 * n) for n, (g, k, t) in enumerate(TOPS)])
    write("gpu14f_beasts", [{"id": "BEAST-%02d" % n, "size": "square", "quantity": 4, "seed": S + 9000 + 10 * n, "recipe": "manhua", "mature": False, "prompt": "no humans, single creature, full body, side view, %s, spirit beast, powerful pose, game enemy art, " % t + END, "neg_extra": ", people, 1girl, 1boy, rider, saddle, scenery, cropped, multiple creatures, text, gore"} for n, t in enumerate(BEASTS)])
