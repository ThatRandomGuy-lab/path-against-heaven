"""New scene and building parts for project/art/scene, painted for 1920 px. scenes.py paint [names]
wide = a sky, a far range, a floor or a wall over the whole width; thing = one object or building on plain green."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import comfy
FILM = "masterpiece, best quality, highly detailed, chinese fantasy, immortal sect, donghua key visual, (no humans:1.3), detailed anime film background, donghua, painterly light and shadow, clean dark outlines, rich colours, ancient china, xianxia, "
NEG = ("worst quality, low quality, blurry, people, person, silhouette, face, animal, bird, torii, japanese, japan, shinto, european, western, modern, text, letters, chinese characters, "
       "watermark, signature, logo, frame, border, multiple views, comic, panels, photo, photorealistic, 3d render")
WIDE = {
 "sky_moonlit": "night sky only, huge pale full moon low on the left, silver lit clouds, deep blue, stars, (only sky and clouds:1.1)",
 "sky_aurora": "night sky only, flowing jade green and violet spiritual aurora ribbons, stars, thin clouds, empty sky from edge to edge, (only sky, no ground:1.1)",
 "far_isles": "floating immortal islands in the distance, waterfalls falling into a sea of clouds, tiny pagodas, pale blue haze, sky above, (distant view:1.1)",
 "far_bamboo": "dense green bamboo forest, tall stalks from top to bottom, shafts of light, soft haze in the depth, (straight eye level view:1.2)",
 "ground_courtyard": "empty wide courtyard floor of an immortal sect, worn stone slabs carved with cloud and crane reliefs, a round bagua relief in the middle, moss and fallen pink petals in the joints, soft tree shadows, seen at eye level, low horizon, (nothing but the floor in the lower half:1.1), plain pale sky above",
 "wall_scroll_hall": "inside a scholar's hall, straight flat front view of the back wall, dark lacquered wood columns, painted dougong brackets, latticed round moon window with bamboo outside in the middle, hanging ink landscape scrolls, red columns, carved golden panels, paper lanterns, wooden floor edge",
}
THING = {
 "obj_tea_house": ("(one single two storeyed chinese tea house:1.4), dark blue glazed roofs with golden ridges and high flying eaves, painted bracket sets, open upper balcony with carved red railing, warm paper windows, hanging lanterns, wooden steps, straight front view", (1216, 1024)),
 "obj_pagoda_jade": ("(one single tall seven storeyed chinese pagoda:1.4), jade green glazed tiles, high flying eaves, golden ridge beasts, golden finial, carved balustrades, white stone base with steps, small bells under the eaves, straight front view", (832, 1216)),
 "obj_moon_gate": ("(one single short white garden wall with a round open doorway in the middle and a grey tiled roof on top:1.4), carved stone ring around the round doorway, purple wisteria flowers hanging over the left end, carved cloud relief on the wall, stone threshold, straight front view", (1216, 1024)),
 "obj_pill_furnace": ("(one single big ornate ancient chinese bronze ding cauldron, an alchemy pill furnace on three beast legs:1.4), round belly with raised cloud relief, two big ring handles, small roofed lid with a red jewel, fire glowing through the arched openings, verdigris", (1024, 1024)),
 "obj_scroll_shelf": ("(one single tall carved rosewood chinese shelf with gold inlay full of rolled scrolls, jade slips and porcelain jars:1.4), carved top, straight front view", (1024, 1024)),
 "obj_incense_table": ("(one single long chinese altar table of dark lacquered wood:1.4), bronze incense burner in the middle, two dragon candlesticks, carved golden trim, plate of fruit, red cloth hanging in front, straight front view", (1216, 832)),
 "obj_ginkgo": ("(one single huge old ginkgo tree:1.4), golden leaves, thick trunk with roots, red ribbons tied to the branches", (1024, 1024)),
 "obj_bamboo": ("(one small cluster of green bamboo with rocks at its foot:1.4), many thin stalks, fresh leaves", (832, 1216)),
 "obj_spirit_spring": ("(one single small rock pool with a glowing turquoise spirit spring:1.4), mossy rocks, lotus leaves, faint light mist", (1216, 832)),
 "obj_formation_flag": ("(one single tall battle formation flag on a dark pole:1.4), long triangular deep blue cloth with golden trim and a golden bagua symbol, tassels, stone foot", (832, 1216)),
}
def jobs(names):
    out = []
    for i, (n, t) in enumerate(WIDE.items()):
        for k in range(8): out.append(dict(name=f"{n}-{k}", size=(1344, 768), final=(1920, 1096), d2=.36, seed=280000 + i * 10 + k, prefix=WIDEFILM, cfg=4.5, neg_all="1girl, 1boy, solo, character, dress, monster, (oversaturated, neon, high contrast, burnt colours, posterized:1.2), " + NEG, prompt=t + ", wide view", **(dict(init=f"{comfy.RAW}/guides/{n}.png", d1={"far_isles": .66, "ground_courtyard": .74, "ground_jade_terrace": .72, "wall_scroll_hall": .6, "wall_demon_hall": .62}.get(n, .5)) if os.path.exists(f"{comfy.RAW}/guides/{n}.png") else {})))
    for i, (n, (t, s)) in enumerate(THING.items()):
        for k in range(8): out.append(dict(name=f"{n}-{k}", size=s, d2=.34, seed=281000 + i * 10 + k, prefix=FILM + KEYS, neg_all=NEG + ({"obj_moon_gate": ", moon, full moon", "obj_pill_furnace": ", runes, symbols, spikes, clock, machine", "obj_scroll_shelf": ", vases only, light rays"}.get(n, "")) + ", landscape, scenery, sky, clouds, mountains, cropped, cut off, gradient background, cast shadow, floor, green light",
            prompt=t + ", full object in view, centered, wide empty margin around it, warm sunlight from the upper left, (flat plain " + ("magenta" if n in PINK else "bright green") + " background:1.5), simple background", **(dict(init=f"{comfy.RAW}/guides/{n}.png", d1=.68) if n in ("obj_moon_gate", "obj_pill_furnace", "obj_scroll_shelf") else {})))
    return [j for j in out if (j["name"][-1] in "01" and (not names or any(j["name"].startswith(x) for x in names))) or j["name"] in names]
THING.update({
 "obj_sect_palace": ("(one single grand immortal sect palace:1.4), three tiers of white jade steps, vermilion columns, rows of golden bracket sets, two stacked golden glazed roofs with high flying eaves and dragon ridge ends, straight front view", (1216, 1024)),
 "obj_sky_isle": ("(one single floating rock island:1.4) with a small golden roofed pavilion, old pine tree and a thin waterfall falling from its edge, hanging vines, wisps of cloud", (1024, 1216)),
 "obj_immortal_gate": ("(one single tall chinese paifang mountain gate:1.4), white jade pillars with coiled dragons, five blue glazed roofs with golden ridges, empty blank plaque, stone lions, straight front view", (1216, 1024)),
 "obj_demon_throne": ("(one single throne of a demonic sect lord:1.4), black iron and dark wood, carved golden dragons, blood red cushions, burning braziers on both sides, stone steps, straight front view", (1024, 1024)),
 "obj_array_disc": ("(one single round stone formation platform:1.4), carved bagua and star rings glowing pale blue, three low steps, four small obelisks, seen slightly from above", (1216, 832))})
# the genre words summon a hero into an empty sky, so the wide parts say them as scenery
WIDEFILM = "masterpiece, best quality, scenery, no humans, xianxia scenery, chinese mythology, donghua background art, anime film background, soft natural colours, gentle light, hazy atmospheric perspective, delicate painting, ancient china, "
KEYS = "xianxia, xuanhuan, donghua background art, chinese mythology, "   # the owner's keywords, in front of every scene part
WIDE.update({
 "far_kunlun": "the holy mountain Kunlun far away, terraces of white jade and blue crystal cliffs, golden roofed palaces on the peaks, waterfalls, sea of clouds at the foot, golden morning light, (distant view:1.1)",
 "far_netherworld": "the netherworld city of ghosts far away, black jagged mountains, dark towers with flying eaves and countless small red lanterns, green ghost mist, dark red sky, (distant view:1.1)",
 "ground_jade_terrace": "empty terrace floor of polished white jade slabs with inlaid golden cloud lines, thin mist drifting over it, eye level, low horizon, (nothing but the floor in the lower half:1.1), plain pale sky above",
 "wall_demon_hall": "inside the hall of a demonic sect, straight flat front view of the back wall, black stone columns with coiled golden dragons, dark red banners without writing, braziers with red fire, carved beast relief in the middle",
 "sky_heaven_gate": "heavenly sky only, towering golden and rose clouds in layers like steps, shafts of divine light, soft rainbow haze, (only sky and clouds, no ground:1.1)"})
THING.update({
 "obj_heaven_gate": ("(one single colossal Southern Heavenly Gate:1.4), white jade pillars with golden dragons, three stacked golden glazed roofs with ridge beasts and flying eaves, painted beams in blue and green, standing on a bank of clouds, straight front view", (1216, 1024)),
 "obj_naihe_bridge": ("(one single old arched stone bridge of the netherworld:1.4), weathered dark stone, carved ghost heads on the railing posts, small red lanterns, side view", (1344, 768)),
 "obj_spider_lilies": ("(one single patch of red spider lilies:1.4), many tall thin stems with curled scarlet petals, dark earth at the foot", (1216, 832)),
 "obj_jade_tree": ("(one single mythical jade tree of Kunlun:1.4), pale trunk like polished jade, turquoise crystal leaves, hanging pearls that glow softly, roots over white stones", (1024, 1024)),
 "obj_peach_immortal": ("(one single old immortal peach tree:1.4), twisted trunk, clouds of pink blossom, big glowing golden peaches", (1024, 1024)),
 "obj_jade_pool": ("(one single round pool of white jade with glowing blue water:1.4), carved railing, pink lotus flowers, light mist, seen slightly from above", (1216, 832)),
 "obj_dragon_pillar": ("(one single tall white jade pillar with a golden dragon coiled around it:1.4), cloud carving at the foot and top", (832, 1216)),
 "obj_spirit_stones": ("(one single heap of glowing spirit stones:1.4), blue green violet and golden crystals of many sizes, some in an open carved wooden chest", (1024, 1024)),
 "obj_flying_sword": ("(one single upright flying sword:1.4), slender silver blue blade with glowing runes, golden cloud shaped guard, long blue tassel, floating", (832, 1216)),
 "obj_jade_slips": ("(one single carved low wooden table with glowing jade slips and an open bamboo scroll:1.4), inkstone, brush stand, small incense burner, front view", (1216, 832)),
 "obj_spirit_ship": ("(one single flying spirit ship:1.4), curved wooden hull with golden dragon head prow, two pavilions with flying eaves on deck, wide ribbed sails, glowing runes along the hull, side view", (1216, 1024)),
 "obj_ghost_lanterns": ("(one single old iron post with five hanging paper ghost lanterns:1.4), pale green flames, torn paper talismans, stone foot", (832, 1216))})
PINK = ("obj_scroll_shelf", "obj_heaven_gate", "obj_jade_tree", "obj_jade_pool", "obj_ghost_lanterns", "obj_jade_slips", "obj_spirit_stones", "obj_sky_isle", "obj_bamboo", "obj_pagoda_jade", "obj_spirit_spring", "obj_moon_gate", "obj_ginkgo")   # things with green in them
# second wording, plain things only: the painter takes "ghost", "spirit", "spider" and "pool" at their word. Takes 2 and 3.
AGAIN = {
 "obj_ginkgo": "(one single huge old ginkgo tree:1.4), broad crown of bright golden yellow leaves, thick grey trunk, spreading roots, fallen yellow leaves at its foot",
 "obj_bamboo": "(tall green bamboo grove cluster:1.4), many thin green stalks side by side, fresh green leaves, grey garden rocks at the foot",
 "obj_spirit_spring": "(one small natural pond with clear turquoise water ringed by mossy grey rocks:1.4), pink lotus flowers and round lotus leaves on the water, seen slightly from above",
 "obj_incense_table": "(one single long chinese altar table of red lacquered wood with upturned ends:1.4), three legged bronze incense burner with burning incense sticks in the middle, blue porcelain vases, plate of peaches, golden cloud carving",
 "obj_immortal_gate": "(one single wide chinese paifang archway with four white stone columns and three open passages:1.4), blue glazed tiled roofs with golden ridges, carved cloud beams, stone drum bases, empty passages, straight front view",
 "obj_heaven_gate": "(one single wide chinese paifang palace archway with four white jade columns wrapped by golden dragons:1.4), three golden glazed tiled roofs with flying eaves, painted blue and green beams, open passages, stairs, straight front view",
 "obj_demon_throne": "(one single empty wide chinese imperial throne chair:1.4), nobody sitting, black lacquer and gold, carved dragon backrest, dark red silk cushion, three stone steps, bronze braziers with fire, straight front view",
 "obj_naihe_bridge": "(one single high arched chinese stone bridge seen from the side:1.4), full arch, dark weathered stone, carved railing posts, red paper lanterns on the posts",
 "obj_jade_pool": "(one single round lotus pond with a carved white marble railing:1.4), clear blue water, pink lotus flowers, green lotus leaves, seen slightly from above",
 "obj_peach_immortal": "(one single old peach blossom tree:1.4), gnarled twisted dark trunk, wide crown of pink blossom, a few ripe pink peaches between the flowers, roots",
 "obj_dragon_pillar": "(one single tall round red lacquered chinese palace column with a golden dragon relief winding around it:1.4), full column from top to bottom, white carved stone base, painted bracket top, straight front view",
 "obj_spirit_stones": "(one single heap of glowing cut crystals:1.4), blue, green, violet and golden gems of many sizes piled on dark rock",
 "obj_jade_slips": "(one single low carved rosewood chinese writing desk:1.4), rolled bamboo scrolls, green jade tablets, brush stand with hanging brushes, ink stone, small bronze incense burner, front view",
 "obj_spirit_ship": "(one single ornate chinese dragon boat with a two storeyed pavilion on its deck:1.4), carved wooden hull, golden dragon head at the bow, red ribbed junk sails, side view",
 "obj_ghost_lanterns": "(one single dark wooden post with a crossbeam and five hanging round paper lanterns:1.4), lanterns glowing pale green, tattered red ribbons, stone foot"}
PINK += ("obj_jade_pool", "obj_incense_table", "obj_immortal_gate")
for _k, _t in AGAIN.items(): THING[_k] = (_t, {"obj_ghost_lanterns": (832, 1216), "obj_dragon_pillar": (832, 1216), "obj_bamboo": (1024, 1024)}.get(_k, THING[_k][1]))
WIDE["far_netherworld"] = "black jagged mountains with a dark ancient chinese city of towers with flying eaves, countless small red lanterns, low green mist, dark red sky, (distant view:1.1)"
_jobs = jobs
def jobs(names):
    if names != ["again"]: return _jobs(names)
    J = _jobs([f"{n}-{k}" for n in list(AGAIN) + ["far_netherworld"] for k in (2, 3)])
    for j in J: j["neg_all"] += ", ghost, spirit creature, creature, mascot, chibi, cute, spider, insect, faucet, tap, bathtub, washbasin, cross, candelabra, cloth cover, bag"
    return J
if __name__ == "__main__": comfy.run(jobs(sys.argv[2:]))
