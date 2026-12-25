class_name WorldMap
extends RefCounted
## M1b: the eastern Liufang map (starter five regions): regions, locations, roads, qi density, services.
## Positions are normalized (0..1) on the painted map, so the art can change without touching the data.

const REGIONS := {
	# M1b.2c: the Qinghe label moved down-left so it does not collide with the Qinghe Outskirts marker at (0.24, 0.88)
	"qinghe": {"name": "Qinghe Kingdom", "zh": "清河国", "band": "Qi Condensation, Layers 1–8", "stance": "Protected", "label": Vector2(0.13, 0.965)},
	"baishou": {"name": "Baishou Forest", "zh": "百兽林", "band": "Qi Condensation – Core Formation", "stance": "No mortals", "label": Vector2(0.2, 0.12)},
	"yunmu": {"name": "Yunmu Mountains", "zh": "云幕山", "band": "Qi Condensation, Layer 8 – Foundation Establishment", "stance": "Tribute", "label": Vector2(0.63, 0.075)},
	"xuezhao": {"name": "Xuezhao Marsh", "zh": "血沼", "band": "Foundation Establishment – Core Formation", "stance": "Enslaved", "label": Vector2(0.83, 0.955)},
	"wanbao": {"name": "Wanbao City", "zh": "万宝城", "band": "All realms", "stance": "Indifferent", "label": Vector2(0.46, 0.5)},
}

## Regions still in the mist (later content): shown on the map edge, not reachable.
const MIST := [
	["Tiexue Plains", Vector2(0.09, 0.6)], ["Piaodao Sea", Vector2(0.9, 0.56)], ["Haigu Desert", Vector2(0.4, 0.03)],
	["Xuanfeng Peaks", Vector2(0.88, 0.035)], ["Liufang Gate", Vector2(0.56, 0.985)],
]

## kind: sect | town | city | village | camp | ground | spot | realm (secret realm 秘境)
## services: market (id in MARKETS), sect (sect name), ground (CombatWorld ground), rooms (rent), tavern, inn (rest),
##           pleasure, board. (M1b.2c: the start caves come from Cultivation.STARTS / WorldMap.start_location.)
const LOCATIONS := {
	# --- Qinghe Kingdom (Qingxu servant start)
	"qingxu_sect": {"name": "Qingxu Sect", "region": "qinghe", "kind": "sect", "pos": Vector2(0.21, 0.71), "qi": 0.9,
		"services": {"sect": "Qingxu Sect"},
		"desc": "An old and righteous sect that was once great and is now poor. Its herb gardens cover the whole hill."},
	"qinghe_city": {"name": "Qinghe City", "region": "qinghe", "kind": "town", "pos": Vector2(0.33, 0.77), "qi": 0.6,
		"services": {"market": "qinghe", "inn": true, "tavern": true},
		"desc": "The rich river capital of a mortal kingdom. Cultivators are rare here, and even merchants bow to them."},
	"willow_ferry": {"name": "Willow Ferry", "region": "qinghe", "kind": "village", "pos": Vector2(0.42, 0.66), "qi": 0.7,
		"services": {"market": "willow", "inn": true, "tavern": true},
		"desc": "A fishing village where the ferry crosses towards Wanbao City."},
	"iron_tusk_hills": {"name": "Iron-Tusk Hills", "region": "qinghe", "kind": "ground", "pos": Vector2(0.12, 0.84), "qi": 0.9,
		"services": {"ground": "hills"},
		"desc": "Dry ochre hills where iron-hide boars dig for roots."},
	# M1b.2c: the Wanderer's rented hut (an own cave, qi 1.0, so it never expires and shattering works)
	"qinghe_outskirts": {"name": "Qinghe Outskirts", "region": "qinghe", "kind": "camp", "pos": Vector2(0.24, 0.88), "qi": 1.0,
		"services": {},
		"desc": "A rented hut on the edge of Qinghe's rice fields. The city is two days away, and at night the wolves of the forest can be heard."},
	# --- Baishou Forest
	"forest_edge": {"name": "Baishou Forest Edge", "region": "baishou", "kind": "ground", "pos": Vector2(0.3, 0.47), "qi": 1.0,
		"services": {"ground": "baishou"},
		"desc": "The outer woods of the forest of a hundred beasts. Spirit wolves hunt here in packs."},
	"hunters_camp": {"name": "Hunters' Camp", "region": "baishou", "kind": "camp", "pos": Vector2(0.2, 0.37), "qi": 0.8,
		"services": {"market": "camp", "inn": true, "tavern": true},
		"desc": "Hunters gather here around a great fire, mortals and cultivators, and trade pelts, tusks and beast cores."},
	"spirit_spring": {"name": "Spirit Spring", "region": "baishou", "kind": "spot", "pos": Vector2(0.11, 0.27), "qi": 1.1,
		"services": {},
		"desc": "A hidden spring in the forest. In most years it is only cold water. In some years spirit Qi flows out of it."},
	"deep_forest": {"name": "Deep Forest", "region": "baishou", "kind": "ground", "pos": Vector2(0.27, 0.2), "qi": 1.4,
		"services": {}, "closed": "Spirit beasts of Foundation Establishment and Core Formation rule here. Beyond your realm (later content).",
		"desc": "The trees here are older than the sects. Whoever enters without a Foundation does not return."},
	# --- Yunmu Mountains (Xuanji outer disciple start)
	"xuanji_sect": {"name": "Xuanji Sect", "region": "yunmu", "kind": "sect", "pos": Vector2(0.7, 0.22), "qi": 1.0,
		"services": {"sect": "Xuanji Sect"},
		"desc": "The strongest sect of the region. Its jade halls stand on peaks above the clouds, and only the most gifted may climb up to them."},
	"beast_garden": {"name": "Xuanji Beast Garden", "region": "yunmu", "kind": "ground", "pos": Vector2(0.77, 0.3), "qi": 1.0,
		"services": {"ground": "beast_garden"}, "members": "Xuanji Sect",
		"desc": "A walled valley in which the sect keeps young beasts. Its disciples train here."},
	"cloudmist_town": {"name": "Cloudmist Town", "region": "yunmu", "kind": "town", "pos": Vector2(0.62, 0.36), "qi": 0.7,
		"services": {"market": "cloudmist", "inn": true, "tavern": true},
		"desc": "A tribute town at the foot of the sect mountains. Its market answers to Xuanji."},
	"rockfall_ravine": {"name": "Rockfall Ravine", "region": "yunmu", "kind": "ground", "pos": Vector2(0.55, 0.22), "qi": 1.0,
		"services": {"ground": "ravine"},
		"desc": "A narrow gorge of falling stone where spirit apes hurl boulders at intruders."},
	"thundercloud_cliffs": {"name": "Thundercloud Cliffs", "region": "yunmu", "kind": "ground", "pos": Vector2(0.84, 0.13), "qi": 1.2,
		"services": {"ground": "cliffs"},
		"desc": "Sheer peaks above the clouds. Thunder hawks nest where the lightning falls."},
	"hermits_peak": {"name": "Hermit's Peak", "region": "yunmu", "kind": "spot", "pos": Vector2(0.88, 0.32), "qi": 1.2,
		"services": {},
		"desc": "A lonely peak with an old pine and a Go board of stone. People say that an immortal lives here."},
	# --- Xuezhao Marsh (Xuesha disciple start)
	"xuesha_sect": {"name": "Xuesha Sect", "region": "xuezhao", "kind": "sect", "pos": Vector2(0.79, 0.79), "qi": 1.0,
		"services": {"sect": "Xuesha Sect"},
		"desc": "The demonic sect of the blood marsh. Its halls are of red stone, and puppets that never sleep guard every door."},
	"blood_pens": {"name": "Xuesha Blood Pens", "region": "xuezhao", "kind": "ground", "pos": Vector2(0.88, 0.72), "qi": 1.0,
		"services": {"ground": "blood_pens"}, "members": "Xuesha Sect",
		"desc": "Deep pits in which the sect breeds beasts for its blood arts."},
	"puppet_village": {"name": "Puppet Village", "region": "xuezhao", "kind": "town", "pos": Vector2(0.67, 0.7), "qi": 0.7,
		"services": {"market": "puppet", "tavern": true, "inn": true},
		"desc": "A black market in the marsh. The villagers behind the stalls have empty eyes, for most of them are puppets."},
	"mistvenom_marsh": {"name": "Mistvenom Marsh", "region": "xuezhao", "kind": "ground", "pos": Vector2(0.61, 0.85), "qi": 1.0,
		"services": {"ground": "marsh"},
		"desc": "The poisoned edge of the blood marsh. Venom serpents wait under the lotus leaves."},
	# --- M1b.2c 2.2: secret realms 秘境 (SecretRealm; names in DESIGN/16)
	"ancient_shrine": {"name": "Ancient Shrine Secret Realm", "region": "qinghe", "kind": "realm", "pos": Vector2(0.1, 0.645), "qi": 1.0,
		"services": {"realm": "ancient_shrine"},
		"desc": "Old steps full of moss lead up to a shrine that belongs to no village. Nobody knows who built it, or for whom. Once a year its inner hall opens."},
	"fallen_abode": {"name": "Fallen Immortal's Cave Abode", "region": "yunmu", "kind": "realm", "pos": Vector2(0.6, 0.12), "qi": 1.3,
		"services": {"realm": "fallen_abode"},
		"desc": "A rockslide has half buried the entrance of an ancient cave abode. The seal on its door still glows."},
	"blood_altar": {"name": "Blood Altar Secret Realm", "region": "xuezhao", "kind": "realm", "pos": Vector2(0.905, 0.625), "qi": 1.1,
		"services": {"realm": "blood_altar"},
		"desc": "Red mist lies over a sunken altar. Its guardians are of Foundation Establishment, and few who enter at Qi Condensation come out alive."},
	# --- Wanbao City
	"wanbao_city": {"name": "Wanbao City", "region": "wanbao", "kind": "city", "pos": Vector2(0.52, 0.56), "qi": 0.6,
		"services": {"market": "wanbao", "rooms": true, "tavern": true, "inn": true, "pleasure": true, "bounty": true},
		"desc": "The free city of ten thousand treasures. It has no lord and no law. Everything can be bought here, also a life."},
}

const ROADS := [
	["qingxu_sect", "qinghe_city", 2], ["qinghe_city", "willow_ferry", 2], ["qingxu_sect", "iron_tusk_hills", 3],
	["qinghe_city", "iron_tusk_hills", 3], ["qingxu_sect", "forest_edge", 6], ["willow_ferry", "forest_edge", 5],
	["forest_edge", "hunters_camp", 2], ["hunters_camp", "spirit_spring", 3], ["forest_edge", "deep_forest", 4],
	["qinghe_outskirts", "qinghe_city", 2], ["qinghe_outskirts", "willow_ferry", 4],
	["willow_ferry", "wanbao_city", 10], ["wanbao_city", "cloudmist_town", 21], ["hunters_camp", "rockfall_ravine", 26],
	["cloudmist_town", "xuanji_sect", 3], ["cloudmist_town", "rockfall_ravine", 3], ["xuanji_sect", "rockfall_ravine", 2],
	["xuanji_sect", "beast_garden", 1], ["xuanji_sect", "thundercloud_cliffs", 4], ["thundercloud_cliffs", "hermits_peak", 3],
	["cloudmist_town", "hermits_peak", 5],
	["wanbao_city", "puppet_village", 18], ["puppet_village", "xuesha_sect", 3], ["puppet_village", "mistvenom_marsh", 3],
	["xuesha_sect", "mistvenom_marsh", 4], ["xuesha_sect", "blood_pens", 1],
	["ancient_shrine", "qingxu_sect", 3], ["ancient_shrine", "iron_tusk_hills", 2],
	["fallen_abode", "rockfall_ravine", 1], ["fallen_abode", "xuanji_sect", 3],
	["blood_altar", "xuesha_sect", 3], ["blood_altar", "blood_pens", 2],
]

## Town markets: what they stock and how they price (buy = what you pay, sell = what they pay for materials).
## M1b.2b (your note 4): the element of each place (seclusion where it matches your root is faster).
const PLACE_ELEMENTS := {"qingxu_sect": ["fire"], "qinghe_city": ["earth"], "willow_ferry": ["water"], "iron_tusk_hills": ["earth"],
	"forest_edge": ["wood"], "hunters_camp": ["wood"], "spirit_spring": ["water", "wood"], "deep_forest": ["wood"],
	"xuanji_sect": ["metal"], "beast_garden": ["wood"], "cloudmist_town": ["water"], "rockfall_ravine": ["earth"],
	"thundercloud_cliffs": ["lightning", "metal"], "hermits_peak": ["wind", "wood"], "xuesha_sect": ["blood"], "blood_pens": ["blood"],
	"puppet_village": ["dark"], "mistvenom_marsh": ["poison", "water"], "wanbao_city": ["metal"],
	"ancient_shrine": ["fire", "earth"], "fallen_abode": ["metal", "earth"], "blood_altar": ["blood"]}
static func place_elements(id: String) -> Array:
	return PLACE_ELEMENTS.get(id, [])

const MARKETS := {
	"qinghe": {"name": "Qinghe City Market", "buy": 1.0, "sell": 1.0, "stock": ["qi_gathering", "healing_pill", "foundation_pill", "pill_vitality", "pill_qi", "tal_edge", "tal_bind", "tempering_herbs", "jade_face_pill"],
		"gear": ["weapon_mortal", "robe_mortal", "head_mortal", "belt_mortal", "boots_mortal", "pendant_mortal", "ring_mortal"]},
	"camp": {"name": "Hunters' Camp Market", "buy": 1.15, "sell": 1.15, "stock": ["healing_pill", "pill_vitality", "tal_edge"],
		"gear": ["robe_mortal", "boots_mortal", "belt_mortal"]},
	"cloudmist": {"name": "Cloudmist Market", "buy": 1.0, "sell": 1.0, "stock": ["qi_gathering", "healing_pill", "foundation_pill", "pill_vitality", "pill_qi", "tal_edge", "tal_bind", "tal_meteor", "incense", "enlightenment_tea", "soul_jade", "tempering_herbs", "purification_pill"],
		"gear": ["weapon_mortal", "robe_mortal", "weapon_spirit", "robe_spirit", "acc_jade", "fly_wind", "head_spirit", "belt_spirit", "boots_spirit", "ring_charm", "art_bell", "art_needles"]},
	"puppet": {"name": "Puppet Village Black Market", "buy": 0.95, "sell": 0.9, "stock": ["qi_gathering", "healing_pill", "foundation_pill", "pill_vitality", "pill_qi", "tal_bind", "tal_meteor", "tempering_herbs", "poison_seal_pill", "purification_pill", "veil_talisman",
			"blood_sutra", "graft_canon", "lamp_scroll", "soul_lamp", "marrow_pill"],
		"gear": ["weapon_mortal", "robe_mortal", "robe_spirit", "acc_tiger", "art_banner", "art_seal", "boots_spirit"]},
	"wanbao": {"name": "Wanbao Grand Market", "buy": 0.95, "sell": 1.25, "stock": ["qi_gathering", "healing_pill", "foundation_pill", "pill_vitality", "pill_qi", "tal_edge", "tal_bind", "tal_meteor", "tempering_pill", "mending_pill", "incense", "pure_heart_pill", "enlightenment_tea", "soul_jade", "jade_face_pill", "qi_thread_pill", "longevity_fruit", "purification_pill", "sun_flame_fruit", "frost_spirit_jade", "poison_seal_pill", "veil_talisman"],
		"gear": ["weapon_mortal", "robe_mortal", "weapon_spirit", "robe_spirit", "acc_jade", "acc_tiger", "acc_wind", "fly_wind", "fly_cloud",
			"head_spirit", "belt_spirit", "boots_spirit", "ring_charm", "ring_fortune", "art_bell", "art_mirror", "art_seal", "art_needles", "head_earth", "art_gourd"]},
	# L1.8: a village shop (dear, small, pays less) and the pills on the village doctor's shelf
	"willow": {"name": "Willow Ferry Shop", "buy": 1.15, "sell": 0.9, "stock": ["qi_gathering", "pill_vitality", "tal_edge", "tempering_herbs"],
		"gear": ["weapon_mortal", "robe_mortal", "boots_mortal"]},
	"willow_clinic": {"name": "Willow Ferry Clinic", "buy": 1.0, "sell": 0.8, "stock": ["healing_pill", "pill_vitality"], "gear": []},
	"peddler": {"name": "Travelling Peddler", "buy": 1.3, "sell": 0.8, "stock": ["qi_gathering", "healing_pill", "pill_vitality", "pill_qi", "tal_edge"],
		"gear": ["weapon_mortal"]},
}

const ROOM_QI := 1.2          # Wanbao Quiet Rooms
const ROOM_RENT := 40         # spirit stones per month
const START_CAVE_QI := 1.0    # every start's own cave (your call: the pace was balanced on it)
const OPEN_AIR_RISK := 3.0    # seclusion outside a cave: interruptions ×3

## Where a life began (M1b.3: a home, or an old save's start).
static func start_location(start: String) -> String:
	return String(Cultivation.start_data(start).get("location", "qingxu_sect"))

## M1b.3: Qinghe Outskirts is on the map only for the cultivator who holds the hut there.
static func shown(c: Cultivator, id: String) -> bool:
	return id != "qinghe_outskirts" or c.caves.has(id) or c.location == id

static func loc(id: String) -> Dictionary:
	return LOCATIONS.get(id, {})

## L3.2 (DESIGN/29): every place has a picture of its own, made by tools/places/pictures.py.
static func picture(id: String) -> String:
	return "res://art/backdrops/%s.jpg" % id

static func neighbors(id: String) -> Array:
	var out := []
	for r in ROADS:
		if r[0] == id:
			out.append([r[1], int(r[2])])
		elif r[1] == id:
			out.append([r[0], int(r[2])])
	return out

## Shortest route by days (Dijkstra). Returns {path: [ids from `from` to `to`], days} or {} if unreachable.
static func route(from: String, to: String) -> Dictionary:
	if from == to:
		return {"path": [from], "days": 0}
	var dist := {from: 0}
	var prev := {}
	var open := [from]
	var done := {}
	while not open.is_empty():
		var best := ""
		for n in open:
			if best == "" or int(dist[n]) < int(dist[best]):
				best = n
		open.erase(best)
		if best == to:
			break
		done[best] = true
		for e in neighbors(best):
			var nb: String = e[0]
			# closed places can be looked at but not passed through or entered
			if done.has(nb) or (LOCATIONS[nb].has("closed") and nb != to):
				continue
			var d := int(dist[best]) + int(e[1])
			if not dist.has(nb) or d < int(dist[nb]):
				dist[nb] = d
				prev[nb] = best
				if not open.has(nb):
					open.append(nb)
	if not dist.has(to):
		return {}
	var path := [to]
	while path[0] != from:
		path.push_front(prev[path[0]])
	return {"path": path, "days": int(dist[to])}

static func region_name(id: String) -> String:
	return String(REGIONS.get(String(LOCATIONS.get(id, {}).get("region", "")), {}).get("name", "?"))

## "Place, Region", or the name once when they are the same (Wanbao City).
static func place_text(id: String) -> String:
	var name := String(LOCATIONS.get(id, {}).get("name", ""))
	var region := region_name(id)
	return name if name == region else "%s, %s" % [name, region]

## The hunting ground at a location ("" if none).
static func ground_at(id: String) -> String:
	return String(LOCATIONS.get(id, {}).get("services", {}).get("ground", ""))
