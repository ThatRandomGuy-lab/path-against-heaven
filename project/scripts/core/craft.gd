class_name Craft
extends RefCounted
## DESIGN/39 B, C, E (L5): alchemy, forging and talismans. Recipes, skill in nine grades, quality in five steps, pills with a
## halo, forged pieces with a name of their own, and what the craftsmen among the souls can teach.
## State: c.flags.craft = {xp: {craft: n}, known: {recipe: where from}, fine: {item: how many of yours have a halo}, tools: []}
##        life.world.forged = {"f1": {base, q, name, by, day, fights}} (they outlive you)

const CRAFTS := ["alchemy", "forging", "talisman"]
const NAME := {"alchemy": "Alchemy", "forging": "Forging", "talisman": "Talismans"}
const MAKER := {"alchemy": "Alchemist", "forging": "Artifact Smith", "talisman": "Talisman Master"}
const ATTR := {"alchemy": "qi_control", "forging": "body", "talisman": "soul"}
const LEVEL_XP := [0, 60, 180, 400, 800, 1500, 2600, 4200, 6500]
const QUALITY := ["Failed", "Poor", "Good", "Fine", "Excellent"]
const Q_STATS := [0.0, 0.8, 1.0, 1.25, 1.5]
const Q_PRICE := [0.0, 0.6, 1.0, 1.5, 2.6]
const HALO := 1.5                # a pill with a halo works half as strong again
const ABOVE := 2                 # recipes you may try above your grade

## Herbs, ores and the rest: name -> [worth, kind, what it is]
const MATS := {
	"Spirit Grass": [3, "herb", "It grows wherever a little Qi seeps out of the ground."],
	"Moondew Flower": [8, "herb", "It opens only at night, and closes when somebody speaks."],
	"Blood Ginseng": [9, "herb", "The root bleeds when you cut it."],
	"Ghost-Cap Mushroom": [12, "herb", "It glows in the fog of the marshes. Do not taste it."],
	"Frost Lotus": [14, "herb", "It flowers in the ice of the high peaks."],
	"Flame-Heart Fruit": [14, "herb", "It is so hot that you must carry it in wet leaves."],
	"Thunder Moss": [16, "herb", "It crackles between your fingers."],
	"Purple Lingzhi": [30, "herb", "A hundred years old, and hard as wood."],
	"Dragon-Beard Vine": [90, "herb", "One finger of it takes three hundred years to grow."],
	"Nine-Leaf Soul Flower": [420, "herb", "People say that it grows where somebody has reached Nascent Soul and died."],
	"Black Iron": [5, "ore", "Heavy, dull and honest."],
	"Red Copper": [7, "ore", "It carries fire Qi well."],
	"Frost Silver": [20, "ore", "It never grows warm."],
	"Star Iron": [70, "ore", "It fell from the sky, and still hums at night."],
	"Talisman Paper": [3, "paper", "Yellow paper, soaked in rice water and dried in the sun."],
	"Cinnabar": [4, "paper", "Red as blood, for the strokes that hold the Qi."],
	"King's Core": [110, "core", "The core of a beast king. It still pulses."],
}

## recipe: {craft, lv: grade 1..9, n: pieces, mats, days, from: {store: {place: price} | sect: contribution | realm: id | first: true | taught: false = nobody teaches it}}
const RECIPES := {
	# --- alchemy
	"pill_vitality": {"craft": "alchemy", "lv": 1, "n": 3, "mats": {"Spirit Grass": 3}, "days": 1, "from": {"first": true}},
	"pill_qi": {"craft": "alchemy", "lv": 1, "n": 3, "mats": {"Spirit Grass": 2, "Moondew Flower": 1}, "days": 1, "from": {"first": true}},
	"qi_gathering": {"craft": "alchemy", "lv": 2, "n": 2, "mats": {"Moondew Flower": 2, "Blood Ginseng": 1}, "days": 2, "from": {"store": {"qinghe_city": 60, "cloudmist_town": 60}}},
	"tempering_herbs": {"craft": "alchemy", "lv": 2, "n": 2, "mats": {"Blood Ginseng": 3, "Spirit Grass": 3}, "days": 2, "from": {"store": {"qinghe_city": 80}}},
	"healing_pill": {"craft": "alchemy", "lv": 3, "n": 2, "mats": {"Blood Ginseng": 2, "Moondew Flower": 1, "Frost Lotus": 1}, "days": 3, "from": {"store": {"qinghe_city": 160, "cloudmist_town": 160}}},
	"purification_pill": {"craft": "alchemy", "lv": 3, "n": 1, "mats": {"Frost Lotus": 2, "Moondew Flower": 2}, "days": 3, "from": {"store": {"puppet_village": 240}}},
	"incense": {"craft": "alchemy", "lv": 4, "n": 1, "mats": {"Ghost-Cap Mushroom": 2, "Moondew Flower": 2}, "days": 4, "from": {"store": {"cloudmist_town": 260}}},
	"layer_pill": {"craft": "alchemy", "lv": 4, "n": 1, "mats": {"Flame-Heart Fruit": 1, "Purple Lingzhi": 1}, "days": 4, "from": {"sect": 120, "taught": false}},
	"jade_face_pill": {"craft": "alchemy", "lv": 4, "n": 1, "mats": {"Frost Lotus": 2, "Purple Lingzhi": 1}, "days": 4, "from": {"store": {"qinghe_city": 300}}},
	"foundation_pill": {"craft": "alchemy", "lv": 5, "n": 1, "mats": {"Purple Lingzhi": 2, "Flame-Heart Fruit": 2, "Frost Lotus": 2}, "days": 7, "from": {"store": {"wanbao_city": 700, "cloudmist_town": 750}, "sect": 260}},
	"tempering_pill": {"craft": "alchemy", "lv": 5, "n": 1, "mats": {"Purple Lingzhi": 3, "Thunder Moss": 2, "Beast Bone": 6}, "days": 7, "from": {"store": {"wanbao_city": 900}}},
	"qi_thread_pill": {"craft": "alchemy", "lv": 5, "n": 1, "mats": {"Thunder Moss": 3, "Purple Lingzhi": 1, "Moondew Flower": 3}, "days": 6, "from": {"store": {"cloudmist_town": 620}}},
	"pure_heart_pill": {"craft": "alchemy", "lv": 6, "n": 1, "mats": {"Purple Lingzhi": 2, "Frost Lotus": 3, "Ghost-Cap Mushroom": 2}, "days": 8, "from": {"store": {"wanbao_city": 1100}}},
	"mending_pill": {"craft": "alchemy", "lv": 6, "n": 1, "mats": {"Dragon-Beard Vine": 2, "Purple Lingzhi": 4, "King's Core": 1}, "days": 12, "from": {"realm": "ancient_shrine"}},
	"core_pill": {"craft": "alchemy", "lv": 7, "n": 1, "mats": {"Dragon-Beard Vine": 3, "Purple Lingzhi": 5, "Thunder Moss": 5, "King's Core": 2}, "days": 30, "from": {"realm": "fallen_abode"}},
	"longevity_fruit": {"craft": "alchemy", "lv": 8, "n": 1, "mats": {"Dragon-Beard Vine": 4, "Blood Ginseng": 12, "Moondew Flower": 12}, "days": 30, "from": {"store": {"wanbao_city": 6000}}, "name": "Longevity Pill"},
	"soul_pill": {"craft": "alchemy", "lv": 9, "n": 1, "mats": {"Nine-Leaf Soul Flower": 1, "Dragon-Beard Vine": 6, "Frost Lotus": 12, "King's Core": 3}, "days": 90, "from": {"realm": "blood_altar"}},
	# --- forging
	"weapon_mortal": {"craft": "forging", "lv": 1, "n": 1, "mats": {"Black Iron": 5, "Coarse Beast Hide": 1}, "days": 3, "from": {"first": true}},
	"boots_mortal": {"craft": "forging", "lv": 1, "n": 1, "mats": {"Coarse Beast Hide": 5, "Black Iron": 1}, "days": 2, "from": {"first": true}},
	"belt_mortal": {"craft": "forging", "lv": 1, "n": 1, "mats": {"Coarse Beast Hide": 4, "Red Copper": 1}, "days": 2, "from": {"store": {"qinghe_city": 40}}},
	"robe_mortal": {"craft": "forging", "lv": 2, "n": 1, "mats": {"Spirit Wolf Pelt": 2, "Coarse Beast Hide": 4}, "days": 4, "from": {"store": {"qinghe_city": 70}}},
	"weapon_spirit": {"craft": "forging", "lv": 3, "n": 1, "mats": {"Black Iron": 6, "Red Copper": 4, "Iron Tusk": 4}, "days": 10, "from": {"store": {"qinghe_city": 260, "wanbao_city": 260}}},
	"robe_spirit": {"craft": "forging", "lv": 3, "n": 1, "mats": {"Spirit Wolf Pelt": 6, "Spirit Ape Hide": 3, "Frost Silver": 1}, "days": 10, "from": {"store": {"cloudmist_town": 260}}},
	"boots_spirit": {"craft": "forging", "lv": 3, "n": 1, "mats": {"Spirit Wolf Pelt": 4, "Thunder Feather": 3}, "days": 8, "from": {"store": {"cloudmist_town": 240}}},
	"belt_spirit": {"craft": "forging", "lv": 3, "n": 1, "mats": {"Spirit Ape Hide": 3, "Frost Silver": 2}, "days": 8, "from": {"store": {"wanbao_city": 240}}},
	"head_spirit": {"craft": "forging", "lv": 4, "n": 1, "mats": {"Frost Silver": 3, "Moondew Flower": 3}, "days": 8, "from": {"store": {"wanbao_city": 320}}},
	"acc_tiger": {"craft": "forging", "lv": 4, "n": 1, "mats": {"Red Copper": 4, "Frost Silver": 2, "Iron Tusk": 3}, "days": 8, "from": {"store": {"puppet_village": 320}}},
	"acc_jade": {"craft": "forging", "lv": 4, "n": 1, "mats": {"Frost Silver": 3, "Purple Lingzhi": 1}, "days": 8, "from": {"store": {"cloudmist_town": 330}}},
	"fly_wind": {"craft": "forging", "lv": 5, "n": 1, "mats": {"Star Iron": 2, "Thunder Feather": 6, "Frost Silver": 3}, "days": 20, "from": {"store": {"wanbao_city": 900}, "sect": 300}},
	"art_seal": {"craft": "forging", "lv": 5, "n": 1, "mats": {"Black Iron": 20, "Star Iron": 2}, "days": 20, "from": {"store": {"wanbao_city": 800}}},
	"art_bell": {"craft": "forging", "lv": 5, "n": 1, "mats": {"Red Copper": 12, "Frost Silver": 4, "Star Iron": 1}, "days": 20, "from": {"store": {"cloudmist_town": 800}}},
	"weapon_earth": {"craft": "forging", "lv": 6, "n": 1, "mats": {"Star Iron": 4, "Flame-Heart Fruit": 3, "King's Core": 1}, "days": 30, "from": {"store": {"wanbao_city": 1800}}},
	"robe_earth": {"craft": "forging", "lv": 6, "n": 1, "mats": {"Spirit Ape Hide": 10, "Star Iron": 2, "King's Core": 1}, "days": 30, "from": {"store": {"wanbao_city": 1700}}},
	"acc_jade_e": {"craft": "forging", "lv": 7, "n": 1, "mats": {"Star Iron": 2, "Dragon-Beard Vine": 1, "King's Core": 1}, "days": 30, "from": {"realm": "ancient_shrine"}},
	"fly_cloud": {"craft": "forging", "lv": 8, "n": 1, "mats": {"Star Iron": 9, "Thunder Feather": 16, "King's Core": 3}, "days": 60, "from": {"store": {"wanbao_city": 5200}}},
	# --- talismans
	"tal_edge": {"craft": "talisman", "lv": 1, "n": 2, "mats": {"Talisman Paper": 2, "Cinnabar": 2}, "days": 1, "from": {"first": true}},
	"tal_bind": {"craft": "talisman", "lv": 1, "n": 2, "mats": {"Talisman Paper": 2, "Cinnabar": 1, "Spirit Grass": 1}, "days": 1, "from": {"first": true}},
	"tal_meteor": {"craft": "talisman", "lv": 3, "n": 2, "mats": {"Talisman Paper": 2, "Cinnabar": 2, "Flame-Heart Fruit": 1}, "days": 2, "from": {"store": {"cloudmist_town": 180, "wanbao_city": 180}}},
	"veil_talisman": {"craft": "talisman", "lv": 4, "n": 1, "mats": {"Talisman Paper": 3, "Cinnabar": 3, "Ghost-Cap Mushroom": 2}, "days": 3, "from": {"store": {"puppet_village": 280}}},
	"escape_talisman": {"craft": "talisman", "lv": 5, "n": 1, "mats": {"Talisman Paper": 4, "Cinnabar": 6, "Thunder Feather": 3, "Thunder Moss": 2}, "days": 6, "from": {"store": {"wanbao_city": 750}}},
}
## Where you can work for a fee (spirit stones for each grade of the recipe); in your own sect it is free.
const HALLS := {"alchemy": {"qinghe_city": 4, "cloudmist_town": 4, "wanbao_city": 5, "puppet_village": 4}, "forging": {"qinghe_city": 4, "wanbao_city": 5, "cloudmist_town": 4},
	"talisman": {"qinghe_city": 1, "wanbao_city": 1, "cloudmist_town": 1, "willow_ferry": 1}}
const TOOLS := {"alchemy": ["Bronze Pill Furnace", 350], "forging": ["Anvil and Bellows", 320], "talisman": ["Talisman Desk", 90]}
const LESSON := {"stones": 60, "cp": 20}

# ---------------------------------------------------------------- state
static func data(c: Cultivator) -> Dictionary:
	if not c.flags.has("craft"):
		c.flags["craft"] = {"xp": {}, "known": {}, "fine": {}, "tools": []}
	return c.flags.craft

static func knows_craft(c: Cultivator, craft: String) -> bool:
	return (data(c).xp as Dictionary).has(craft)

static func level(c: Cultivator, craft: String) -> int:
	var x := float(data(c).xp.get(craft, 0.0))
	var lv := 1
	for i in LEVEL_XP.size():
		if x >= LEVEL_XP[i]:
			lv = i + 1
	return lv

static func grade_name(craft: String, lv: int) -> String:
	return "%s of the %s Grade" % [MAKER[craft], Cultivation.ordinal(lv)]

static func with_article(craft: String, lv: int) -> String:
	return ("an " if craft != "talisman" else "a ") + grade_name(craft, lv)

static func out_name(rid: String, form := "sword") -> String:
	var r: Dictionary = RECIPES[rid]
	if r.has("name"):
		return r.name
	if Gear.ITEMS.has(rid):
		return Gear.item_name(rid, form)
	return thing_name(rid)

## A pill or talisman by its id.
static func thing_name(id: String) -> String:
	for it in Arts.ITEMS:
		if it.id == id:
			return it.name
	return String((Cultivation.HUB_ITEMS.get(id, {}) as Dictionary).get("name", id))

static func is_gear(rid: String) -> bool:
	return Gear.ITEMS.has(rid)

static func known(c: Cultivator, craft := "") -> Array:
	var out := RECIPES.keys().filter(func(id): return data(c).known.has(id) and (craft == "" or RECIPES[id].craft == craft))
	out.sort_custom(func(a, b): return int(RECIPES[a].lv) < int(RECIPES[b].lv))
	return out

static func learn(l: Life, rid: String, from: String) -> void:
	var d := data(l.c)
	if not (d.xp as Dictionary).has(RECIPES[rid].craft):
		d.xp[RECIPES[rid].craft] = 0.0
	d.known[rid] = from
	l.c.add_log("Learned a recipe: %s (%s)." % [out_name(rid, l.c.form), from])

# ---------------------------------------------------------------- where, and the first lesson
## {ok, fee: per grade, where: words}
static func place(l: Life, craft: String) -> Dictionary:
	if l.c.sect != "" and l.c.location == Souls.SECTS.get(l.c.sect, ""):
		return {"ok": true, "fee": 0, "where": {"alchemy": "the Pill Hall of your sect", "forging": "the forge of your sect", "talisman": "the Talisman Room of your sect"}[craft]}
	if String(l.cave_here().get("kind", "")) == "own" and craft in data(l.c).tools:
		return {"ok": true, "fee": 0, "where": "your own %s" % String(TOOLS[craft][0])}
	if (HALLS[craft] as Dictionary).has(l.c.location) and not World.burned(l, l.c.location):
		return {"ok": true, "fee": int(HALLS[craft][l.c.location]), "where": {"alchemy": "a rented furnace room", "forging": "a rented forge", "talisman": "a rented desk"}[craft]}
	return {"ok": false, "fee": 0, "where": ""}

static func any_place(l: Life) -> bool:
	return CRAFTS.any(func(x): return bool(place(l, x).ok))

static func lesson_block(l: Life, craft: String) -> String:
	if knows_craft(l.c, craft):
		return "you know it"
	if not bool(place(l, craft).ok):
		return "not here"
	if l.c.sect != "" and l.c.location == Souls.SECTS.get(l.c.sect, ""):
		return "" if l.c.contribution >= int(LESSON.cp) else "%d contribution" % int(LESSON.cp)
	return "" if l.c.spirit_stones >= int(LESSON.stones) else "%d spirit stones" % int(LESSON.stones)

static func lesson(l: Life, craft: String) -> String:
	if lesson_block(l, craft) != "":
		return ""
	if l.c.sect != "" and l.c.location == Souls.SECTS.get(l.c.sect, ""):
		l.c.contribution -= int(LESSON.cp)
	else:
		l.c.spirit_stones -= int(LESSON.stones)
	for rid in RECIPES:
		if RECIPES[rid].craft == craft and (RECIPES[rid].from as Dictionary).get("first", false):
			learn(l, rid, "your first lesson")
	l.pass_time(3.0)
	l.c.add_log("Took the first lesson in %s." % String(NAME[craft]).to_lower(), true)
	return {"alchemy": "For three days you do nothing but feed the fire. \"Listen,\" the old alchemist says again and again, and strikes the furnace with his pipe. \"It tells you when it is hungry!\" On the third evening three small pills roll into your palm. They are crooked and grey, but they are yours.",
		"forging": "The smith lets you strike cold iron for three days, until you can no longer lift your arms. \"Now you know how it answers,\" she says at last, and puts a glowing piece on the anvil. Your first blade is as crooked as a dog's tail. She hangs it on the wall and nods.",
		"talisman": "One stroke, a thousand times. The brush must not stop, and your Qi must flow through the tip like water through a reed. On the third day a stroke suddenly begins to shine. You stare at it, and forget to breathe, and the paper catches fire. \"Good!\" your teacher shouts, and claps his hands."}[craft]

static func buy_tool(l: Life, craft: String) -> bool:
	if craft in data(l.c).tools or l.c.spirit_stones < int(TOOLS[craft][1]):
		return false
	l.c.spirit_stones -= int(TOOLS[craft][1])
	data(l.c).tools.append(craft)
	return true

# ---------------------------------------------------------------- recipes to buy
## What can be bought here: [[recipe, price, "stones" | "cp"]].
static func scrolls(l: Life) -> Array:
	var out := []
	var home: bool = l.c.sect != "" and l.c.location == Souls.SECTS.get(l.c.sect, "")
	for rid in RECIPES:
		if data(l.c).known.has(rid) or not knows_craft(l.c, RECIPES[rid].craft):
			continue
		var f: Dictionary = RECIPES[rid].from
		if home and f.has("sect"):
			out.append([rid, int(f.sect), "cp"])
		elif (f.get("store", {}) as Dictionary).has(l.c.location):
			out.append([rid, int(f.store[l.c.location]), "stones"])
	out.sort_custom(func(a, b): return int(RECIPES[a[0]].lv) < int(RECIPES[b[0]].lv))
	return out

static func buy_scroll(l: Life, rid: String) -> bool:
	for s in scrolls(l):
		if s[0] == rid:
			if s[2] == "cp":
				if l.c.contribution < int(s[1]):
					return false
				l.c.contribution -= int(s[1])
			else:
				if l.c.spirit_stones < int(s[1]):
					return false
				l.c.spirit_stones -= int(s[1])
			learn(l, rid, "bought at %s" % l.here().get("name", ""))
			return true
	return false

## A secret realm gives up its recipe (SecretRealm.clear).
static func from_realm(l: Life, id: String) -> Array:
	var out := []
	for rid in RECIPES:
		if String((RECIPES[rid].from as Dictionary).get("realm", "")) == id and not data(l.c).known.has(rid):
			learn(l, rid, "found in the %s" % WorldMap.loc(id).get("name", "secret realm"))
			out.append("Between the old things lies a jade slip with a recipe: %s." % out_name(rid, l.c.form))
	return out

# ---------------------------------------------------------------- making something
static func have(l: Life, m: String) -> int:
	return int(l.c.materials.get(m, 0))

static func missing(l: Life, rid: String) -> Array:
	var need: Dictionary = RECIPES[rid].mats
	return need.keys().filter(func(m): return have(l, m) < int(need[m]))

static func fee(l: Life, rid: String) -> int:
	return int(place(l, RECIPES[rid].craft).fee) * int(RECIPES[rid].lv)

static func blocked(l: Life, rid: String) -> String:
	var r: Dictionary = RECIPES[rid]
	if not data(l.c).known.has(rid):
		return "you do not know this recipe"
	if not bool(place(l, r.craft).ok):
		return "there is no place to work here"
	if int(r.lv) > level(l.c, r.craft) + ABOVE:
		return "too hard: you need to be %s" % with_article(r.craft, int(r.lv) - ABOVE)
	if not missing(l, rid).is_empty():
		return "materials are missing"
	if l.c.spirit_stones < fee(l, rid):
		return "%d spirit stones for the room" % fee(l, rid)
	return ""

## What hands without the game reach, 0..1.
static func hands(l: Life, rid: String) -> float:
	return clampf(0.5 + 0.07 * (level(l.c, RECIPES[rid].craft) - int(RECIPES[rid].lv)), 0.25, 0.7)

## 0..1 from the game's score (or -1: trust your hands), the skill, the attribute and a little luck.
static func judge(l: Life, rid: String, score: float, luck: float) -> float:
	var r: Dictionary = RECIPES[rid]
	var s := hands(l, rid) if score < 0.0 else clampf(score, 0.0, 1.0)
	var k := clampf(0.5 + (level(l.c, r.craft) - int(r.lv)) / 4.0, 0.0, 1.0)
	var a := clampf(0.5 + Attributes.d(l.c.attr(ATTR[r.craft])) / 60.0, 0.0, 1.0)
	return clampf(0.6 * s + 0.25 * k + 0.15 * a + luck, 0.0, 1.0)

static func quality(v: float) -> int:
	return 0 if v < 0.3 else 1 if v < 0.46 else 2 if v < 0.68 else 3 if v < 0.85 else 4

## Chances of each quality when you trust your hands: [failed, poor, good, fine, excellent].
static func odds(l: Life, rid: String) -> Array:
	var out := [0.0, 0.0, 0.0, 0.0, 0.0]
	for i in 41:
		out[quality(judge(l, rid, -1.0, lerpf(-0.12, 0.12, i / 40.0)))] += 1.0 / 41.0
	return out

## Do it. score: the game's 0..1, or -1. Returns {q, n, id, text, up, uid}.
static func make(l: Life, rid: String, score := -1.0) -> Dictionary:
	if blocked(l, rid) != "":
		return {}
	var r: Dictionary = RECIPES[rid]
	var d := data(l.c)
	l.c.spirit_stones -= fee(l, rid)
	for m in r.mats:
		l.c.materials[m] = have(l, m) - int(r.mats[m])
		if int(l.c.materials[m]) <= 0:
			l.c.materials.erase(m)
	var was := level(l.c, r.craft)
	var q := quality(judge(l, rid, score, l.rng.randf_range(-0.12, 0.12)))
	var n := int(r.n)
	if not is_gear(rid):
		n = [0, n - 1, n, n + 1, n + 1][q]
		if int(r.n) == 1 and q == 3 and int(r.lv) >= 5:   # of the great pills there is seldom a second one
			n = 2 if l.rng.randf() < 0.35 else 1
	else:
		n = 0 if q == 0 else 1
	var easy := 0.3 if int(r.lv) < was - 2 else 1.0
	d.xp[r.craft] = snappedf(float(d.xp.get(r.craft, 0.0)) + (10.0 + 6.0 * int(r.lv)) * [0.5, 0.8, 1.0, 1.25, 1.6][q] * easy * (1.0 + 0.004 * Attributes.d(l.c.attr("comprehension"))), 0.1)
	var out := {"q": q, "n": n, "id": rid, "uid": "", "up": level(l.c, r.craft) > was, "hurt": false}
	if n > 0 and is_gear(rid):
		if q == 2:
			l.c.gear[rid] = int(l.c.gear.get(rid, 0)) + 1
		else:
			out.uid = forge(l, rid, q)
			l.c.gear[out.uid] = 1
	elif n > 0:
		var bag: Dictionary = l.c.combat_items if Cultivation.QUICK_PRICES.has(rid) else l.c.items
		bag[rid] = int(bag.get(rid, 0)) + n
		if q == 4:
			d.fine[rid] = int(d.fine.get(rid, 0)) + n
	l.c.stats["crafted"] = int(l.c.stats.get("crafted", 0)) + 1
	if q == 0 and int(r.lv) > was and l.rng.randf() < 0.3:
		out.hurt = true
		l.c.injury_days = maxf(l.c.injury_days, 12.0)
	out["text"] = words(l, r.craft, out)
	if out.up:
		out.text += "\n\nSomething in your hands has understood. You are now %s." % with_article(r.craft, level(l.c, r.craft))
		l.c.add_log("Became %s." % with_article(r.craft, level(l.c, r.craft)), true)
	l.pass_time(float(r.days))
	if q == 4 and int(r.lv) >= 5:
		Deeds.add(l, "craft", "me", "", 4.0, 6.0 + 2.0 * int(r.lv))["whom"] = out_name(rid, l.c.form)
	return out

const WORDS := {
	"alchemy": [["A dull crack, and black smoke creeps out from under the lid. In the furnace lies a handful of ash. The herbs are gone.", "The fire drops for one breath too long. You smell it before you see it: everything is burned."],
		["The lid opens with a sour smell. The pills are cloudy, and one of them falls apart between your fingers.", "Grey spots cover the pills. They will work, but nobody would boast about them."],
		["A clean smell of herbs rises. Round and smooth, the pills lie on the bottom of the furnace.", "The lid trembles, and falls still. You reach in and take out the pills, warm as fresh bread."],
		["The lid rings like a bell! The pills shine as if somebody had polished them, and there is one more than you had hoped for.", "A sweet smell fills the whole room, and people in the street stop and turn their heads."],
		["Light breaks out of every gap of the furnace! When you lift the lid, a ring of pale gold floats around every pill. A pill halo! Your hands are shaking.", "The furnace hums, and the smoke gathers above it like a small cloud. On the bottom lie pills with a halo of light. You have read about it. You have never seen it."]],
	"forging": [["The iron screams, and a crack runs through it from end to end. You throw the pieces on the heap.", "One blow too many. It shatters, and a splinter flies past your ear."],
		["It holds, but it is dull, and heavy on one side. It will do for now.", "The edge is uneven and the shine is dead. A true smith would have melted it down again."],
		["You lift it out of the water. It is straight and honest work.", "The steam clears. It lies well in the hand, and it does what it should."],
		["It sings when you strike it with a fingernail. The Qi runs through it without a stop.", "Even the old smith at the next anvil lays down the hammer and comes over to look."],
		["At the last blow all the fires in the room bow towards the anvil. What lies there breathes. It turns its edge to you, like a dog that knows its master.", "It leaps out of the water by itself and hangs before you in the air, trembling. For a while nobody in the forge says a word."]],
	"talisman": [["The last stroke stops. For a moment the signs glow, and then the paper is only a black flake that sinks to the floor.", "The Qi finds no way out. With a small bang the paper tears itself apart."],
		["The strokes shine weakly, like a lamp without oil. It will hold for one time, perhaps.", "One line trembles. You put it on the pile and hope that nobody looks too closely."],
		["The strokes close, and the red glows once, deep and even.", "You lift the brush. The paper grows stiff and warm in your hand. It is done."],
		["The signs flow together as if they had always belonged there, and enough Qi is left for one more.", "The paper hums between your fingers like a bee that wants to fly."],
		["The brush runs by itself. When you wake from it, the signs stand a finger's width above the paper, burning, and slowly sink into it.", "Golden light runs through the red. An old man at the next desk stands up and bows to you without a word."]],
}

static func words(l: Life, craft: String, out: Dictionary) -> String:
	var t: Array = WORDS[craft][int(out.q)]
	var s := String(t[l.rng.randi() % t.size()])
	if out.hurt:
		s += " The heat throws you against the wall. It will take some days until you can work again."
	if int(out.n) > 0:
		var nm := Gear.item_name(out.uid, l.c.form) if String(out.uid) != "" else out_name(out.id, l.c.form)
		s += "\n\n%s: %s%s" % [QUALITY[int(out.q)], nm, " ×%d" % int(out.n) if int(out.n) > 1 else ""]
	return s

# ---------------------------------------------------------------- pills with a halo
## Takes one pill of this kind from those with a halo first. Returns how strong it works.
static func swallow(c: Cultivator, id: String) -> float:
	if not c.flags.has("craft"):
		return 1.0
	var f: Dictionary = data(c).fine
	if int(f.get(id, 0)) <= 0:
		return 1.0
	f[id] = int(f[id]) - 1
	if int(f[id]) <= 0:
		f.erase(id)
	return HALO

static func fine(c: Cultivator, id: String) -> int:
	if not c.flags.has("craft"):
		return 0
	var bag: Dictionary = c.combat_items if Cultivation.QUICK_PRICES.has(id) else c.items
	return mini(int(data(c).fine.get(id, 0)), int(bag.get(id, 0)))

# ---------------------------------------------------------------- forged pieces
static func forge(l: Life, rid: String, q: int) -> String:
	if not l.world.has("forged"):
		l.world["forged"] = {}
	var n := int(l.world.get("forged_n", 0)) + 1
	l.world["forged_n"] = n
	var uid := "f%d" % n
	l.world.forged[uid] = {"base": rid, "q": q, "name": "", "by": l.c.name, "day": l.c.day, "fights": 0, "form": l.c.form}
	sync(l)
	return uid

## Gear knows only what this life has forged.
static func sync(l: Life) -> void:
	Gear.forged = l.world.get("forged", {})

static func give_name(l: Life, uid: String, nm: String) -> void:
	var t := nm.strip_edges().left(28)
	if t != "" and (l.world.get("forged", {}) as Dictionary).has(uid):
		l.world.forged[uid].name = t
		l.c.add_log("Gave a name to a piece of your own work: %s." % t, true)

const FIRST := ["Frost", "Dawn", "Thunder", "Silent", "Ninefold", "Autumn", "Crimson", "Jade", "Cloud", "Star", "Lonely", "Dragon", "Moonlit", "Heaven", "River", "Ashen"]
const LAST := {"weapon": ["Song", "Verdict", "Edge", "Oath", "Whisper", "Fang"], "robe": ["Veil", "Mantle", "Shelter"], "ring": ["Eye", "Circle", "Seal"], "pendant": ["Heart", "Tear", "Promise"],
	"head": ["Crown", "Thought"], "belt": ["Coil", "Bond"], "boots": ["Step", "Wake"], "artifact": ["Voice", "Mountain", "Judgement"], "flying": ["Wing", "Road", "Swallow"]}
static func suggest(uid: String, r: RandomNumberGenerator) -> String:
	var a: Array = LAST.get(String(Gear.item(uid).get("slot", "weapon")), LAST.weapon)
	return "%s %s" % [FIRST[r.randi() % FIRST.size()], a[r.randi() % a.size()]]

## Forged pieces you wear remember your fights.
static func after_fight(l: Life) -> void:
	for s in l.c.equipped:
		var id := String(l.c.equipped[s])
		if (l.world.get("forged", {}) as Dictionary).has(id):
			l.world.forged[id].fights = int(l.world.forged[id].fights) + 1

static func story_of(l: Life, uid: String) -> String:
	var f: Dictionary = (l.world.get("forged", {}) as Dictionary).get(uid, {})
	if f.is_empty():
		return ""
	return "Made by %s, %s. %s" % ["you" if f.by == l.c.name else f.by, Life.date_text(float(f.day)).get_slice(", day", 0), "It has not seen a fight yet." if int(f.fights) == 0 else "It has seen %d fight%s." % [int(f.fights), "" if int(f.fights) == 1 else "s"]]

# ---------------------------------------------------------------- the craftsmen among the souls
static func craft_of(p: Dictionary) -> String:
	var h := absi(hash("craft|%s|%s" % [p.id, p.name])) % 100
	return "alchemy" if h < 14 else "forging" if h < 25 else "talisman" if h < 35 else ""

static func level_of(p: Dictionary, day: float) -> int:
	var share := clampf(Souls.age(p, day) / maxf(1.0, Souls.lifespan(p)), 0.0, 1.0)
	return clampi(int(p.realm) * 2 - 1 + floori(share * 3.0), 1, 9)

## What this person knows: some of the recipes of their grade and below.
static func recipes_of(p: Dictionary, day: float) -> Array:
	var cr := craft_of(p)
	if cr == "":
		return []
	var lv := level_of(p, day)
	return RECIPES.keys().filter(func(id):
		var f: Dictionary = RECIPES[id].from
		if RECIPES[id].craft != cr or int(RECIPES[id].lv) > lv or f.has("realm") or not f.get("taught", true):
			return false
		return f.has("first") or absi(hash("%s|%s" % [p.id, id])) % 10 < 6)

## The next recipe they could teach you ("" if none).
static func can_teach(l: Life, p: Dictionary) -> String:
	var cr := craft_of(p)
	if cr == "":
		return ""
	var mine := level(l.c, cr) if knows_craft(l.c, cr) else 0
	var out := recipes_of(p, l.c.day).filter(func(id): return not data(l.c).known.has(id) and int(RECIPES[id].lv) <= maxi(1, mine) + ABOVE)
	out.sort_custom(func(a, b): return int(RECIPES[a].lv) < int(RECIPES[b].lv))
	return "" if out.is_empty() else out[0]

static func teach_price(l: Life, p: Dictionary, rid: String) -> int:
	return 0 if Bonds.opinion(l, p) >= 60.0 else roundi(30.0 * pow(int(RECIPES[rid].lv), 1.6) / 10.0) * 10

static func ask(l: Life, p: Dictionary, rid: String) -> String:
	var n := teach_price(l, p, rid)
	if l.c.spirit_stones < n:
		return "You do not have that many spirit stones."
	l.c.spirit_stones -= n
	p.stones = int(p.stones) + n
	learn(l, rid, "taught by %s" % p.name)
	l.pass_time(2.0)
	Bonds.remember(l, p, "respect", "me", "You asked to be taught, and you listened.")
	return "%s looks at you for a long while. Then %s pushes the tea aside and begins to draw on the table with a wet finger. When the lamp burns low on the second night, you know how to make this: %s." % [p.name, "she" if p.g == "female" else "he", out_name(rid, l.c.form)]

static func steal_chance(l: Life, p: Dictionary, rid: String) -> float:
	return clampf(0.45 + Attributes.d(l.c.attr("divine_sense")) / 90.0 + 0.004 * Attributes.d(l.c.fortune) - 0.05 * int(RECIPES[rid].lv) - 0.12 * maxi(0, int(p.realm) - l.c.realm), 0.05, 0.9)

static func steal(l: Life, p: Dictionary, rid: String) -> String:
	People.shift(l, "cunning", 5.0)
	p["watch"] = l.c.day
	if l.rng.randf() < steal_chance(l, p, rid):
		learn(l, rid, "stolen from %s" % p.name)
		return "You wait until the lamp behind the paper window goes out. The slip lies where you thought it would. You read it twice by moonlight, put it back, and leave without a sound. Now you know it too: %s." % out_name(rid, l.c.form)
	Bonds.remember(l, p, "insult", "me", "You tried to steal a secret recipe.", 2.0)
	Deeds.add(l, "theft", "me", p.id, -13.0, 0.0)
	return "Your fingers have just closed around the slip when a lamp flares up behind you. %s stands in the door. \"So,\" says a cold voice. \"A thief.\" You leave through the window. By tomorrow the whole place will know." % p.name

# ---------------------------------------------------------------- what people need from you
## {id, pay, why} or {}.
static func need_of(l: Life, p: Dictionary) -> Dictionary:
	if float(p.inj) > 15.0 and int(p.stones) >= 54:
		return {"id": "healing_pill", "pay": 54, "why": "needs a pill for the wound"}
	if float(p.prog) >= 1.0 and Souls.is_great(p) and not p.get("pill", false):
		var id: String = {1: "foundation_pill", 2: "core_pill", 3: "soul_pill"}.get(int(p.realm), "")
		if id != "":
			var pay := roundi(int(Souls.PILL[int(p.realm)]) * 0.9)
			if int(p.stones) >= pay:
				return {"id": id, "pay": pay, "why": "needs a pill for the great step"}
	return {}

static func sell_to(l: Life, p: Dictionary) -> String:
	var w := need_of(l, p)
	if w.is_empty() or int(l.c.items.get(w.id, 0)) <= 0:
		return ""
	var k := swallow(l.c, w.id)
	l.c.items[w.id] = int(l.c.items[w.id]) - 1
	p.stones = int(p.stones) - int(w.pay)
	l.c.spirit_stones += int(w.pay)
	if w.id == "healing_pill":
		p.inj = 0.0
		p.goal = {"id": "train", "why": "", "to": "", "left": 1}
		Bonds.remember(l, p, "favour", "me", "You sold a healing pill when it was needed, for a fair price.", 0.8)
		return "The pill is gone before you have counted the stones. Colour comes back into the pale face. \"A fair price,\" says %s, and breathes in deeply for the first time in weeks. \"I will tell others.\"" % p.name
	p["pill"] = true
	p["luck"] = maxf(float(p.get("luck", 0.0)), 0.12 if k > 1.0 else 0.04)
	Bonds.remember(l, p, "favour", "me", "You sold the pill for the great step.", 1.6)
	return "%s takes the small box with both hands, opens it, and closes it again at once, as if the pill could fly away. \"Do you know how long I have saved for this?\" The voice breaks. \"If I live, I will not forget it.\"" % p.name
