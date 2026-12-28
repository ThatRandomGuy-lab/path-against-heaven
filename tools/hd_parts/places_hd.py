"""Places that are laid again with the new parts.  places_hd.py -> art/raw/hd1/places_new.json (look: PLACES=<that file> place_test.py ...);  places_hd.py install writes project/data/places.json"""
import copy, json, os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")); GAME = ROOT + "/project/data/places.json"; OUT = ROOT + "/art/raw/hd1/places_new.json"
raw = open(GAME, encoding="utf8", newline="").read(); D = json.loads(raw); P = D["places"]
def L(p, x, y, s, light=None, tint=None, sat=None, turn=None, **k):
    g = {a: b for a, b in (("turn", turn), ("sat", sat), ("tint", tint), ("light", light)) if b is not None}; return {"p": p, "at": [x, y], "s": s, **k, **({"grade": g} if g else {})}
def place(n, *parts, light=None):
    """numbers are layers of the old recipe"""
    old = copy.deepcopy(P[n]["layers"]); P[n]["layers"] = [q for p in parts for q in ([old[p]] if isinstance(p, int) else [old[i] for i in p] if isinstance(p, range) else [p])]
    if light: P[n]["light"] = light
R = range; NIGHT = [.62, .72, 1.08]
def build():
    place("hall_xuesha", L("wall_demon_hall", 340, 800, .8), 1, 2, 3, R(6, 11))
    place("ev_blood_tithe", L("wall_demon_hall", 340, 760, .74, .8), 1, 2, 3, R(6, 13))
    place("craft_alchemy", L("wall_scroll_hall", 340, 800, .8, .55, [.95, .85, .9]), 1, 2, L("obj_scroll_shelf", 105, 765, .4, .7), L("obj_scroll_shelf", 590, 765, .4, .7, flip=True), 5, L("obj_pill_furnace", 340, 890, .43), 7, 8, 9, 10, 12, 13, 14)
    place("ev_exam_xuesha", L("sky_netherworld", 340, 780, .8), 4, 6, 7, L("obj_spider_lilies", 90, 860, .26), L("obj_spider_lilies", 600, 880, .3, flip=True), R(8, 15))
    place("ev_tide_ferry", L("sky_netherworld", 200, 700, .7, .8), 7, 8, 9, 10, L("obj_spider_lilies", 560, 930, .3), 11, 12, 14, 15)
    place("ev_realm_altar", L("sky_netherworld", 400, 760, .76, .8), 3, 4, 5, 6, 7, L("obj_spider_lilies", 110, 900, .3), L("obj_spider_lilies", 590, 910, .27, flip=True), 11, 12, 13)
    place("op_terrace", L("sky_moonlit", 960, 1096, 1.0), 4, 5, 6, L("ground_jade_terrace", 960, 1660, 1.0, .75, [.8, .85, 1.1], .7), R(8, 17), 20, 21)
    place("op_peak", L("sky_moonlit", 960, 1096, 1.0), L("far_isles", 960, 640, 1.0, .75, [.6, .7, 1.1], move="drift", amount=.3), 5, R(8, 20))
    place("title", L("sky_heaven_gate", 960, 1010, 1.0), L("far_kunlun", 960, 1080, 1.0, tint=[1.0, .93, .88]), L("fx_sunburst", 960, 950, 1.3, tint=[1.0, .88, .6], a=.35, add=True), L("fx_glow", 1130, 700, 2.2, tint=[1.0, .8, .5], a=.35, add=True), 7, 8, L("obj_pagoda_jade", 1560, 905, .3, .95, [1.0, .92, .85], air=True), L("fx_mist", 960, 1330, 2.3, tint=[1.0, .93, .88], a=.75), 12, 13)
    place("patriarch_garden", 0, L("far_bamboo", 340, 800, .8, sat=.8), L("ground_courtyard", 340, 1090, .62), L("obj_moon_gate", 340, 760, .72), L("obj_jade_tree", 600, 850, .42), L("obj_pagoda_jade", 75, 800, .38), L("obj_bamboo", 250, 770, .42), 9, 13)
    place("ev_outer_exam", 0, 1, 2, 3, 4, L("ground_courtyard", 340, 1110, .68, tint=[1.05, .98, .86]), R(7, 11), L("obj_formation_flag", 200, 850, .3), L("obj_formation_flag", 480, 850, .3, flip=True), 13, 14)
    place("ev_elder_test", L("sky_heaven_gate", 340, 760, .72), L("far_kunlun", 420, 790, .55), 4, L("ground_courtyard", 340, 1090, .62, tint=[1.05, .96, .84]), L("obj_heaven_gate", 135, 800, .42), 8, 9, 10, 11, 12)
    place("ev_realm_shrine", 0, L("far_bamboo", 340, 800, .8, tint=[1.0, .98, .8]), R(2, 9), 11, 12)
    place("sc_four_cups", L("sky_moonlit", 340, 800, .8), 4, 5, L("ground_jade_terrace", 340, 1190, .52, .65, [.8, .85, 1.1], .7), 7, 8, 9, 10, 11)
    place("frost_ground", L("sky_aurora", 340, 780, .78), 1, R(3, 10), light=[.86, .95, 1.0])
    place("sc_first_form", L("sky_aurora", 380, 780, .8, .9), R(4, 14))
    place("ev_realm_abode", L("sky_aurora", 340, 780, .78), L("far_isles", 340, 470, .62, .8, [.75, .85, 1.1]), 5, 4, 6, L("obj_moon_gate", 340, 790, .66, .75, [.7, .85, 1.1]), 8, 9, 10, 11, 12, 13)
    place("sc_mended_sky", L("sky_heaven_gate", 340, 780, .76), L("far_isles", 340, 560, .55), 3, 4, 5, L("obj_jade_tree", 480, 860, .62), 8)
    place("ev_exam_xuanji", 0, 1, 2, 3, 4, 5, 6, L("obj_pill_furnace", 340, 830, .3), 7, L("obj_formation_flag", 130, 850, .36), L("obj_formation_flag", 555, 850, .36, flip=True), 8, 9, 10)
    place("sc_star_room", 0, 1, 2, 3, 4, L("obj_array_disc", 340, 960, [.5, .34], tint=[1.0, .88, .66]), 5, 8, 9)
    place("sc_tianhen_road", 0, 1, 2, 3, 4, L("obj_sky_isle", 120, 400, .3, .55, [.8, .68, 1.0], .6, air=True), L("obj_sky_isle", 575, 520, .36, .5, [.8, .68, 1.0], .6, air=True, flip=True), 7, 8, R(10, 19))
    place("creation", 0, 1, L("far_isles", 960, 420, .8, sat=.8), *range(2, len(P["creation"]["layers"])))
    place("jade_hall", *[L("ground_jade_terrace", 340, 1190, .52, .95) if l["p"].startswith("ground_") else i for i, l in enumerate(P["jade_hall"]["layers"])])
    place("sc_statue_qingxu", *[L("ground_courtyard", 340, 1110, .66, .8, [1.0, .92, .84]) if l["p"].startswith("ground_") else i for i, l in enumerate(P["sc_statue_qingxu"]["layers"])], L("obj_pagoda_jade", 90, 800, .42, .85), L("obj_pagoda_jade", 590, 800, .42, .85, flip=True))
    place("craft_talisman", L("wall_scroll_hall", 340, 800, .8, .6, [.9, .85, .95]), *R(1, len(P["craft_talisman"]["layers"])))
    place("law_hall", *range(len(P["law_hall"]["layers"])), L("obj_incense_table", 340, 850, .5, .75, [.8, .85, 1.1]))
    place("ev_black_seed", *R(0, 12), L("obj_ghost_lanterns", 130, 880, .36, .8), L("obj_ghost_lanterns", 560, 880, .36, .8, flip=True), 12, 13, 14)
    place("ev_river_wall", 0, 1, 2, L("obj_spirit_ship", 270, 660, .5), R(5, 12))
    place("spring_path", *R(0, 5), L("obj_peach_immortal", 545, 850, .56), 6, 7, 8, 9)
if __name__ == "__main__":
    build(); f = GAME if sys.argv[1:] == ["install"] else OUT
    s, dec, was = raw, json.JSONDecoder(), json.loads(raw)["places"]; nl = "\r\n" if "\r\n" in raw else "\n"; line = lambda x: json.dumps(x, ensure_ascii=False)
    for n in P:   # only the changed places are written anew, in the file's own form: one line for each part
        if P[n] == was[n]: continue
        a = s.index(f'"{n}": {{', s.index('"places"')) + len(n) + 4; b = dec.raw_decode(s, a)[1]; head = {k: v for k, v in P[n].items() if k != "layers"}; s = s[:a] + line(head)[:-1] + ', "layers": [' + nl + ("," + nl).join("  " + line(l) for l in P[n]["layers"]) + "]}" + s[b:]
    assert json.loads(s) == D; open(f, "w", encoding="utf8", newline="").write(s); print(f)
    used = {}
    for n in P:
        for l in P[n]["layers"]: used.setdefault(l["p"], set()).add(n)
    have = {x[:-4] for d in ("/project/art/scene", "/art/raw/hd1/cut/scene") for x in os.listdir(ROOT + d) if x[-4:] in (".png", ".jpg")}; towns = open(ROOT + "/tools/places/town_dusk.py", encoding="utf8").read()
    print("unused:", sorted(p for p in have if p not in used and p != "fx_shadow" and f'"{p}"' not in towns), "| only once:", sorted(p for p in have if p.split("_")[0] in ("sky", "far", "ground", "wall") and len(used.get(p, ())) < 2))
    print(*dict.fromkeys(n for n in P if any(os.path.exists(f"{ROOT}/art/raw/hd1/cut/scene/{l['p']}.{e}") for l in P[n]["layers"] for e in ("png", "jpg"))))
