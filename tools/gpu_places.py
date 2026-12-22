#!/usr/bin/env python3
"""Writes the place and item batches for the rented GPU (art/batches/gpu13*.json). Run from the repo root.
Nobody is painted into a place: people come from the parts kit (DESIGN/22, 27)."""
import json
NOB = ", people, person, 1girl, 1boy, crowd, silhouette, statue of a person, face, animal, torii, japanese, text, letters, sign text, frame, border, modern, car, multiple views, comic, panels"
SCENE = "(no humans:1.3), scenery, background art for a game, ancient china, xianxia world, %s, empty foreground with open floor, detailed anime film background, clean black outlines, muted natural colors"
def batch(name, jobs):
    json.dump({"batch": name, "buzz_cap": 0, "jobs": jobs}, open("art/batches/%s.json" % name, "w"), indent=1, ensure_ascii=False)
    print(name, len(jobs), "jobs,", sum(j["quantity"] for j in jobs), "pictures")
def scenes(name, seed, size, rows, n=4, pre=""):
    batch(name, [{"id": pre + k, "size": size, "quantity": n, "seed": seed + 20 * i, "recipe": "manhua", "prompt": SCENE % t, "mature": False, "neg_extra": NOB + x} for i, (k, t, x) in enumerate((r + ("",))[:3] for r in rows)])

EVENTS = [
 ("ambush_bandits", "narrow mountain pass between steep dark cliffs at dusk, cold blue mist, broken cart wheel on the path"),
 ("ambush_toll", "mountain road blocked by a rough log barrier, grey gorge behind, pine trees, overcast sky"),
 ("auction", "grand auction hall stage with a jade pedestal, golden folding screen, rows of red lanterns, dark lacquered wood"),
 ("black_seed", "long stone stair to a ruined temple under a huge full moon, dark clouds, dead trees"),
 ("blood_tithe", "blood-red cult hall with a wide bronze cauldron, black pillars, red candles, red banners without writing", ", gore, corpse"),
 ("bone_digger", "old graveyard in a dark forest at night, freshly dug earth, crooked stone steles, green ghost lights", ", gore, corpse, skeleton"),
 ("bounty_hunters", "snowy mountain path between tall pine trees, footprints in the snow, pale blue morning light"),
 ("devour", "lonely rock ledge over a glowing red river of lava at night, embers in the air"),
 ("elder_test", "round stone platform on a mountain peak above a sea of clouds, golden light breaking through the sky"),
 ("exam_qingxu", "wide flagstone testing ground at a snowy mountain gate, blue ice crystals, tall white stone gate, bright cold sky"),
 ("exam_xuanji", "marble temple court with a great bronze tripod burning with golden flame, jade-green roofs, carved star chart on the floor"),
 ("exam_xuesha", "black fortress gate on a red rocky plain, red banners without writing, glowing cracks in the ground"),
 ("ferry_toll", "wooden river pier with a small covered ferry boat, willow trees, soft rain, calm water"),
 ("garden_ape", "hidden lotus pool below misty cliffs, waterfall, broken stone pillars, soft green light"),
 ("graft", "dark stone chamber with a long stone table, hanging red lamps, shelves with jars, glowing red window", ", gore, corpse, blood"),
 ("herb_guardian", "moonlit forest clearing with glowing blue spirit herbs, old mossy trees, light beams"),
 ("hermit_chess", "stone chess table with two stone stools on a mountain ledge beside a crooked pine tree, sea of clouds at sunset"),
 ("hu", "narrow night market lane with covered stalls, green lamps, boxes of strange ore, dark cloth awnings"),
 ("hunters_tale", "campfire in a pine forest clearing at night, log seats, leather tents, stars between the trees"),
 ("mission_escort", "forest road with a loaded merchant wagon standing at the side, tall straight trees, morning fog"),
 ("old_grave", "small wooden pavilion beside an old mossy tomb in the rain, puddles, grey sky"),
 ("open_beast", "dark forest path at night, huge claw marks on a tree trunk, blue moonlight"),
 ("open_thief", "plundered roadside camp at dusk, open chests, small burning fire, torn cloth", ", gore, corpse"),
 ("outer_exam", "round stone duel arena on a snowy mountain with stone steps and blue banners without writing"),
 ("pickpocket", "busy looking night street of an ancient chinese town without any people, many red lanterns, closed food stalls, wet cobblestones"),
 ("pleasure_house", "elegant tea parlour with red silk curtains, round moon window, low lacquered table with a tea set, paper lanterns"),
 ("puppet_offer", "puppet maker's workshop, wooden limbs and carved masks hanging from beams, workbench, red threads, dim lamp"),
 ("qingxu_ledger", "sect archive office with high wooden shelves full of scrolls, writing desk with account books, one candle"),
 ("raid_cages", "torch-lit prison yard with empty iron cages, wooden palisade, red lanterns, night"),
 ("raid_road", "night forest road lit by red torches stuck in the ground, wheel tracks, thick smoke"),
 ("raid_village", "village street at dusk, smoke rising behind tiled roofs, small fires, scattered baskets", ", gore, corpse"),
 ("realm_shrine", "overgrown ancient taoist shrine in a misty forest, mossy steps, faint golden light behind the doors"),
 ("realm_abode", "carved stone door of an immortal's cave abode half buried by rocks, faint glowing seal, mountain ravine"),
 ("realm_altar", "stair of red stone down to a black altar with glowing red runes, red mist over a dark marsh", ", gore, corpse"),
 ("red_silk", "tea house balcony at evening, red silk ribbon tied to the railing, lanterns, rooftops of a town below"),
 ("road_cultivator", "quiet roadside camp by a lake at violet dusk, small fire, bedroll, a sword leaning on a stone"),
 ("sacrifice", "underground stone altar with red candles on many steps, dark arches", ", gore, corpse, blood"),
 ("sect_summons", "great sect hall with tall wooden doors standing open, light falling on the polished floor, incense smoke"),
 ("soul_lamp", "dark ancestral hall with hundreds of small burning soul lamps on wooden shelves, blue and golden light"),
 ("tavern_gossip", "warm tavern room with wooden tables, wine jars, stairs to an upper floor, paper lanterns, no guests"),
 ("tide_ferry", "wide river at red sunset, low mountains, reeds, small empty boat at the bank"),
 ("village_boars", "muddy vegetable field behind a village, broken wooden fence, trampled plants, grey morning"),
]
STORY = [
 ("liu_gatehouse", "small gatehouse room at a mountain sect gate, wooden bench, wine gourds on a shelf, brazier, snow outside the window"),
 ("liu_gate_night", "mountain sect gate at night with stone steps and one hanging lantern, falling snow"),
 ("suwan_laundry", "sunny washing yard of a sect, white sheets on lines, wooden tubs, a well, mountains behind"),
 ("suwan_herbs", "terraced herb garden on a mountain slope, bamboo fences, baskets, morning sun"),
 ("zhou_courtyard", "rich private courtyard of a proud young master, carved doors, potted pines, polished stone floor, gold details"),
 ("fang_lawhall", "stern law hall with a raised judge's seat, black pillars, bronze scales, cold light from high windows"),
 ("fang_study", "elder's dark study with bamboo behind the window, desk with ledgers, incense burner, locked cabinet"),
 ("shen_study", "bright scholar's study full of jade slips and star charts, round window, green curtains, formation disc on a table"),
 ("shen_formation", "stone terrace with a glowing golden formation circle on the floor, jade pillars, evening sky"),
 ("bai_lake", "frozen lake with a small white pavilion, snow-covered pines, pale moon"),
 ("bai_swordhall", "quiet white training hall with sword racks, paper windows, winter light"),
 ("xiao_terrace", "golden sword terrace high over the clouds, stone railing with carved dragons, sunrise"),
 ("qin_cave", "patriarch's vast cave hall, golden crane reliefs, still pool, a single stone seat in a beam of light"),
 ("mei_sewing", "cosy sewing room of an old seamstress, spools of thread, cloth bolts, small dolls on shelves, oil lamp"),
 ("chiyao_theatre", "small puppet theatre with a dark red curtain, stage lamps, puppets hanging on strings"),
 ("xuelang_pit", "sunken fighting pit with red sand and iron rails, torches, black stone seats around it", ", gore, corpse, blood"),
 ("kurong_throne", "black throne room with a throne of thorny dead branches, red light through narrow windows, long steps", ", gore, corpse"),
 ("youth_room", "simple small sect dormitory room, narrow wooden bed, folded blanket, candle, tiny window with mountains"),
 ("outer_room", "tidy sect room with a meditation mat, sword stand, low table with tea, paper screen"),
 ("inner_courtyard", "peaceful private courtyard house of an inner disciple, plum tree, small pond, stone lantern"),
 ("cave_plain", "simple cultivation cave with a stone bed, meditation mat, small spring, soft lamp light"),
 ("cave_rich", "beautiful cultivation cave with glowing spirit crystals, jade bed, waterfall curtain, blue light"),
 ("tribulation", "bare mountain top under black storm clouds with violet lightning, cracked ground"),
 ("wedding_hall", "festive hall decorated with red silk and candles, two empty wooden chairs, flower petals on the floor"),
 ("grave_family", "small family grave on a green hill with incense and fruit, wide river valley, calm evening"),
 ("nursery", "warm family room of a cultivator home, wooden cradle, toys, sunlight through paper windows"),
]
ROOMS = [
 ("shop_general", "inside a general store, shelves with jars, ropes, baskets and cloth, long wooden counter"),
 ("shop_apothecary", "inside an apothecary, wall of small herb drawers, scales, dried herbs hanging, counter"),
 ("shop_weapons", "inside a weapon shop, racks with swords and spears, anvil in the corner, warm forge light"),
 ("shop_armour", "inside a tailor and armour shop, robes on wooden stands, bolts of silk, large mirror"),
 ("shop_talismans", "inside a talisman shop, yellow blank paper talismans on strings, ink stones, candles"),
 ("shop_books", "inside an old book shop, tall shelves with scrolls and bound books, ladder, dusty light"),
 ("shop_pills", "inside a pill pavilion, jade bottles on lacquered shelves, small pill furnace, elegant counter"),
 ("shop_beasts", "inside a spirit beast shop, empty wooden pens and cages, straw, feed sacks, skylight"),
 ("shop_antiques", "inside an antique and treasure shop, bronze mirrors, vases, locked glass cases, golden light"),
 ("black_market", "hidden cellar market, covered stalls, green lamps, curtains, crates"),
 ("pawnshop", "inside a pawnshop with a high counter and iron bars, scales, ledgers"),
 ("tavern", "inside a two-storey tavern, wooden tables, wine jars, lanterns, stairs"),
 ("teahouse", "inside a quiet tea house, low tables, bamboo blinds, river view"),
 ("inn_room", "simple clean inn room, bed with blue curtains, wash basin, window to a street at evening"),
 ("clinic", "inside a healer's clinic, treatment bed, herb jars, acupuncture chart without text, clean light"),
 ("auction", "inside a large auction house, raised stage, balconies with curtains, chandeliers of lanterns"),
 ("bounty_hall", "inside a bounty hall, large notice board with blank papers, weapon racks, long desk"),
 ("mission_hall", "inside a sect mission hall, wall of blank wooden tablets, high desk, blue banners without writing"),
 ("scripture_hall", "inside a sect scripture pavilion, round shelves with jade slips, floating soft lights, spiral stairs"),
 ("alchemy_room", "alchemy room with a great bronze pill furnace, fire channels in the floor, shelves with herbs"),
 ("forge", "artifact forge with a dragon-shaped furnace, anvils, hanging tools, glowing metal"),
 ("magistrate", "inside a magistrate's office, raised desk, drums, wooden railings, painted screen of the sea and sun"),
 ("dock_warehouse", "inside a river dock warehouse, crates, sacks, nets, open gate to the water"),
 ("home_poor", "inside a poor village house, clay stove, straw mats, one small table, light through cracks"),
 ("home_middle", "inside a comfortable town house, wooden furniture, painted screen, tea set, garden door"),
 ("home_rich", "inside a rich clan hall, carved chairs in two rows, ancestral altar, silk carpets"),
 ("bathhouse", "inside an empty hot spring bath house, steaming stone pool, bamboo screens, lanterns"),
 ("music_house", "inside an elegant music house, small stage with a guqin on a stand, silk curtains, evening light"),
 ("gambling", "inside a gambling den, round tables with dice and tiles, smoke, red lamps"),
 ("prison", "stone prison corridor with empty cells, iron bars, torches"),
 ("temple", "inside a small earth god temple, incense, offering table, faded wall paintings"),
 ("training_yard", "sect training yard with wooden practice dummies, weapon racks, stone floor, mountains behind"),
]
LAND = [
 ("qingxu_mountain", "blue-roofed sect halls climbing a snowy mountain, long stone stairs, pine trees, clouds below"),
 ("xuanji_mountain", "jade-green sect palaces on floating rocks linked by stone bridges, golden formation rings in the sky"),
 ("xuesha_mountain", "black and red cult fortress on a jagged red mountain, chains between towers, red moon"),
 ("wanbao_city", "huge rich trading city with golden roofs, canals, tall treasure tower, many flying ships"),
 ("cloudmist_town", "small town of wooden houses on stilts in thick white mist, rope bridges, bamboo forest"),
 ("puppet_village", "strange quiet village with hanging wooden charms, red threads between houses, grey light"),
 ("hunters_camp", "hunters' camp at a forest edge, leather tents, palisade, drying hides, smoke"),
 ("qinghe_city", "ancient river city with grey walls, drum tower, canals with bridges, morning mist"),
 ("willow_ferry", "small fishing village with willows and a wooden pier on a wide calm river"),
 ("wanyao_forest", "ancient dark forest with giant twisted trees, glowing mushrooms, mist"),
 ("snow_waste", "endless snow plain with blue ice spikes, northern lights"),
 ("desert", "golden desert with half-buried stone ruins, distant sandstorm"),
 ("steppe", "wide windy grass steppe with felt tents and banner poles without writing, far mountains"),
 ("coast", "rocky sea coast with a harbour town, junk ships, stormy green waves"),
 ("islands", "cluster of misty sea islands with a lighthouse pagoda, turquoise water"),
 ("volcano", "black volcanic land with rivers of lava, dead trees, ash in the air"),
 ("marsh", "poison marsh with green mist, dead trees, wooden walkway"),
 ("spirit_lake", "clear spirit lake with floating lotus, small islands with pavilions, soft light"),
 ("bamboo", "tall bamboo forest with a stone path and shafts of green light"),
 ("canyon", "deep red canyon with hanging bridges and cave dwellings in the walls"),
 ("ancient_battlefield", "ancient battlefield with giant broken swords stuck in the earth, grey sky, crows' feathers", ", gore, corpse, skeleton"),
 ("sword_tomb", "valley full of thousands of old swords stuck in the ground, cold mist"),
 ("cloud_sea", "sea of clouds with floating mountain peaks, waterfalls falling into the sky, cranes far away"),
 ("underworld_gate", "giant dark stone gate in a cavern, blue ghost fire, river of mist"),
 ("spirit_mine", "open spirit stone mine with glowing blue crystals, wooden scaffolds, carts"),
 ("farm_fields", "terraced rice fields around a small farming village, sunny morning"),
 ("crossroads", "mountain crossroads with a small roadside shrine and a stone milestone without writing"),
 ("rope_bridge", "long rope bridge over a deep misty gorge"),
 ("river_gorge", "river gorge with tall limestone cliffs, small fishing raft"),
 ("autumn_forest", "autumn maple forest with a stream and fallen leaves"),
]
TOWNS = [  # same view as Willow Ferry and Qinghe City, so the clickable houses fit on them
 ("cloudmist", "art/raw/guides/town_willow.png", "mountain town clearing in thick white mist, packed earth paths through short grass, bamboo forest and wooden walkways behind, a calm mountain lake"),
 ("puppet", "art/raw/guides/town_willow.png", "quiet village clearing with grey earth paths, crooked bare trees, red threads with wooden charms between poles, dull green river behind"),
 ("hunters", "art/raw/guides/town_willow.png", "hunters' camp clearing at a dark pine forest edge, packed earth, wooden palisade and watchtower far behind, fast mountain river"),
 ("steppe", "art/raw/guides/town_willow.png", "trading post on a wide golden grass steppe, dusty paths, distant felt tents, blue mountains, wide shallow river"),
 ("harbour", "art/raw/guides/town_willow.png", "harbour clearing with sandy paths, wooden pier, junk ships on a green sea behind, rocky islands"),
 ("wanbao", "art/raw/guides/town_qinghe.png", "rich trading city quarter, wide pale marble streets, canal with a white stone bridge, golden rooftops and a tall treasure pagoda far behind"),
 ("qinghe_gate", "art/raw/guides/town_qinghe.png", "river city quarter near the city gate, two flagstone streets, canal with stone banks, grey city wall with a large gate tower far behind"),
 ("qingxu_yard", "art/raw/guides/town_qinghe.png", "wide snowy flagstone terraces of a mountain sect, low stone railing, blue-roofed halls on the slopes far behind, pine trees, clouds"),
 ("xuanji_yard", "art/raw/guides/town_qinghe.png", "wide marble terraces of a sect on floating rocks, stone channel with clear water, jade-green palaces and golden rings in the sky far behind"),
 ("xuesha_yard", "art/raw/guides/town_qinghe.png", "wide black stone terraces of a cult fortress, channel with dark red water, black towers and red mountains far behind, dim red sky"),
]
HOUSES = {"village": "sweeping %s ceramic tile roof with upturned eaves and stone ridge, %s", "thatch": "thick %s thatched roof, %s"}
HLOOK = [("village", "rich", "dark blue glazed", "red lacquered wooden walls, golden carvings, red pillars"), ("village", "brick", "dark grey", "grey brick walls, carved stone door frame"),
 ("village", "jade", "jade-green glazed", "white marble walls, pale wooden pillars, gold trim"), ("village", "blood", "black", "black wooden walls, dark red pillars, iron fittings"),
 ("village", "snow", "blue", "white plaster walls, blue painted beams, a little snow on the ridge"), ("village", "poor", "broken old brown", "patched wooden plank walls, crooked shutters"),
 ("village", "shop", "grey-blue", "open shop front with a long wooden counter, cloth awning"), ("village", "tower", "grey", "two storeys, wooden balcony, lattice windows"),
 ("thatch", "bamboo", "straw", "bamboo walls, woven bamboo shutters"), ("thatch", "log", "dark reed", "heavy log walls, hides hanging beside the door"), ("thatch", "stilts", "grey straw", "wooden plank walls on a high stone base, short stairs"), ("thatch", "stone", "brown straw", "rough field stone walls, small windows")]
def houses():
    out = []
    for i, (g, k, roof, walls) in enumerate(HLOOK):
        for s in (55, 66):
            out.append({"id": "HOUSE-%s-%d" % (k, s), "size": "landscape", "quantity": 3, "seed": 134000 + 20 * i + s, "recipe": "manhua", "init_image": "art/raw/guides/house_%s.png" % g, "strength": s / 100, "mature": False,
             "prompt": "game asset, no humans, scenery, single building, exterior, straight front view, orthographic, symmetrical, flat elevation, ancient chinese house, %s, thick wooden posts, lattice paper windows glowing warm, double wooden door in the middle, stone foundation, crisp details, weathered wood grain, warm daylight from above, (flat plain bright green background:1.3), green screen, simple background, firm clean black outlines" % (HOUSES[g] % (roof, walls)),
             "neg_extra": ", people, 1girl, 1boy, perspective, from side, three-quarter view, vanishing point, trees, grass, plants, sky, clouds, ground shadow, modern, japanese torii, text, signboard, green roof, cropped"})
    return out
ITEMS = {
 "herb": ["blue spirit grass with glowing tips", "red ginseng root with small leaves", "golden lotus flower", "purple snake-shaped vine", "white frost flower", "black ghost mushroom", "cluster of jade bamboo shoots", "fiery red fruit on a branch", "silver moon orchid", "green dragon-scale cactus", "blood-red lily", "thousand-year lingzhi mushroom"],
 "ore": ["lump of blue spirit iron ore", "dark meteor iron chunk", "glowing red fire crystal", "clear ice crystal cluster", "golden sand in a small dish", "purple thunder stone", "green jade block", "black star-speckled stone", "white bone-like coral", "copper ore chunk"],
 "beast": ["large curved beast fang", "bundle of silver wolf fur", "glowing round beast core", "blue serpent scales", "eagle feather with golden edge", "small jar of beast blood with a sealed lid", "horned boar tusk", "piece of thick brown beast hide"],
 "pill": ["round golden pill on a small jade dish", "round red pill on a small jade dish", "round blue pill on a small jade dish", "round black pill on a small jade dish", "round green pill on a small jade dish", "white jade pill bottle with a red stopper", "small gourd pill bottle", "set of three pearl-like pills in an open box"],
 "tool": ["bronze pill furnace with three legs", "yellow paper talisman with a red swirl pattern", "blue paper talisman with a silver swirl pattern", "round bronze formation disc", "set of small formation flags", "jade slip with golden pattern", "old bound martial manual", "rolled scroll with a red ribbon", "wooden sect token with a tassel", "black iron token with a red tassel", "jade token with a white tassel", "storage ring with a blue stone", "embroidered storage pouch", "smith's hammer", "stone mortar and pestle", "brush and ink stone"],
 "gift": ["jade hairpin", "silver bracelet with a pearl", "painted folding fan", "embroidered handkerchief", "small carved wooden bird", "wine jar with a red cloth lid", "box of tea leaves", "bamboo flute", "sugar-coated hawthorn on a stick", "scented sachet with a tassel", "guqin on a stand", "bouquet of plum blossom twigs"],
 "food": ["steaming bowl of noodles", "plate of steamed buns", "roasted fish on a plate", "clay pot of soup", "basket of peaches", "rice in a wooden bowl", "roasted spirit beast leg on a plate", "plate of moon cakes"],
 "weapon": ["straight jian sword with a blue tassel", "broad curved dao sabre", "long spear with a red tassel", "pair of iron fans", "wooden bow with golden tips", "black iron staff", "pair of short daggers", "spirit whip with a jade handle", "war hammer with a stone head", "chain sickle", "glowing ice sword", "dark blood-red sabre"],
}
def items():
    out = []
    for k, rows in ITEMS.items():
        for i, t in enumerate(rows):
            out.append({"id": "IT-%s-%02d" % (k, i), "size": "square", "env": True, "quantity": 4, "seed": 135000 + 10 * len(out), "mature": False,
             "prompt": "game item icon, a single %s, centered, isolated on a plain white background, soft painterly shading, no text" % t, "neg_extra": ", multiple items, pattern, scenery, background scene, table, hand, person, text, frame, cropped, face, creature"})
    return out
GROUND = ["short green grass with small flowers", "packed brown dirt with small stones", "grey flagstone paving", "white marble tiles with thin gold lines", "black stone tiles with thin red cracks", "fresh snow with faint drifts", "blue ice with thin cracks", "golden desert sand ripples", "wet dark marsh mud with moss", "red clay earth", "volcanic ash with glowing cracks", "old wooden floor planks", "fallen autumn leaves on earth", "shallow clear water over pebbles", "mossy forest floor with roots", "polished jade floor tiles"]
if __name__ == "__main__":
    scenes("gpu13a_event_scenes", 130000, "portrait", EVENTS, 4, "SC-"); scenes("gpu13b_story_scenes", 131000, "portrait", STORY, 4, "ST-")
    scenes("gpu13c_rooms", 132000, "landscape", ROOMS, 4, "RM-"); scenes("gpu13d_lands", 133000, "landscape", LAND, 4, "LD-")
    batch("gpu13e_town_grounds", [{"id": "TOWN-%s-%d" % (k, int(s * 100)), "size": "landscape", "quantity": 4, "seed": 133700 + 20 * i + int(s * 100), "recipe": "manhua", "init_image": g, "strength": s, "mature": False,
      "prompt": "(no humans:1.3), scenery, background art for a game, elevated front view, empty open ground, no buildings in the foreground, %s, soft light, detailed anime film background, clean black outlines, muted natural colors" % t, "neg_extra": NOB + ", large building in foreground"} for i, (k, g, t) in enumerate(TOWNS) for s in (.58, .7)])
    batch("gpu13f_houses", houses()); batch("gpu13g_items", items())
    batch("gpu13h_grounds", [{"id": "GR-%02d" % i, "size": "square", "env": True, "quantity": 4, "seed": 136000 + 10 * i, "mature": False, "prompt": "seamless game ground texture, straight top-down view, %s, even lighting, no objects" % t, "neg_extra": ", horizon, perspective, objects, buildings, text, frame, footprints"} for i, t in enumerate(GROUND)])
