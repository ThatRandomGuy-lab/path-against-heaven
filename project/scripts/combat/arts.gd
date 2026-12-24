class_name Arts
extends RefCounted
## Combat v2 data: element × form basic attacks, techniques (player + enemy), shot building.
## Every attack — including melee slashes — is a short-lived bullet, so one bullet engine handles all.
## Numbers are first-pass; the balance bot tunes them in M1.

enum Shape { ORB, CRESCENT, NEEDLE, SWORD, SPEAR, SABER, FIST, PALM, CLAW, SHARD, BOLT, LEAF, ROCK, DROP }

const FORMS := {
	# interval: seconds between basic shots; melee forms have short life and pierce everything
	"sword":  {"name": "Sword",  "interval": 0.42, "dmg": 14.0, "speed": 950.0,  "life": 0.55, "radius": 26.0, "count": 1, "spread": 0.0,  "pierce": 1,  "shape": Shape.CRESCENT, "knock": 60.0},
	"saber":  {"name": "Saber",  "interval": 0.60, "dmg": 22.0, "speed": 260.0,  "life": 0.16, "radius": 78.0, "count": 1, "spread": 0.0,  "pierce": -1, "shape": Shape.CRESCENT, "knock": 140.0, "offset": 60.0},
	"spear":  {"name": "Spear",  "interval": 0.55, "dmg": 17.0, "speed": 1700.0, "life": 0.26, "radius": 18.0, "count": 1, "spread": 0.0,  "pierce": -1, "shape": Shape.NEEDLE, "knock": 90.0},
	"fist":   {"name": "Fist",   "interval": 0.20, "dmg": 7.0,  "speed": 500.0,  "life": 0.13, "radius": 34.0, "count": 1, "spread": 0.0,  "pierce": 1,  "shape": Shape.ORB, "knock": 30.0, "offset": 40.0, "combo_knock": 3},
	"palm":   {"name": "Palm",   "interval": 0.60, "dmg": 9.0,  "speed": 700.0,  "life": 0.30, "radius": 24.0, "count": 5, "spread": 50.0, "pierce": 1,  "shape": Shape.ORB, "knock": 80.0},
	"finger": {"name": "Finger", "interval": 0.28, "dmg": 8.0,  "speed": 1700.0, "life": 0.50, "radius": 12.0, "count": 1, "spread": 0.0,  "pierce": 1,  "shape": Shape.NEEDLE, "knock": 10.0},
	"spell":  {"name": "Spell",  "interval": 0.50, "dmg": 12.0, "speed": 720.0,  "life": 0.90, "radius": 22.0, "count": 1, "spread": 0.0,  "pierce": 1,  "shape": Shape.ORB, "knock": 40.0},
}

const ELEMENTS := {
	"fire":      {"name": "Fire",      "col": Color(1.0, 0.45, 0.15), "burn": 5.0},
	"water":     {"name": "Water",     "col": Color(0.3, 0.6, 1.0),   "slow": 1.5},
	"metal":     {"name": "Metal",     "col": Color(0.9, 0.9, 0.75),  "crit": 0.15, "armor_break": 3.0},
	"wood":      {"name": "Wood",      "col": Color(0.4, 0.9, 0.35),  "poison": 3.0, "heal_on_hit": 1.0},
	"earth":     {"name": "Earth",     "col": Color(0.8, 0.6, 0.3),   "knock_mult": 1.8, "stun_build": 0.2},
	"lightning": {"name": "Lightning", "col": Color(0.75, 0.7, 1.0),  "chain": 2},
	"ice":       {"name": "Ice",       "col": Color(0.7, 0.95, 1.0),  "chill": 1},
	"wind":      {"name": "Wind",      "col": Color(0.7, 1.0, 0.85),  "speed_mult": 1.3, "knock_mult": 1.4},
	"blood":     {"name": "Blood",     "col": Color(0.85, 0.1, 0.2),  "lifesteal": 0.15, "hp_cost": 1.0},
	# M1b.2 mutated roots (DESIGN/13 §1.2)
	"poison":    {"name": "Poison",    "col": Color(0.45, 0.85, 0.2),  "poison": 4.0, "poison_stack": 1},
	"magma":     {"name": "Magma",     "col": Color(1.0, 0.35, 0.05),  "burn": 4.0, "armor_break": 2.0, "ground_burn": 1},
	"gravity":   {"name": "Gravity",   "col": Color(0.55, 0.45, 0.8),  "pull": 1, "slow": 1.0, "stun_build": 0.25},
	"illusion":  {"name": "Illusion",  "col": Color(0.9, 0.7, 1.0),   "confuse": 0.15, "decoy": 1},
	"dark":      {"name": "Dark",      "col": Color(0.35, 0.2, 0.45),  "lifesteal": 0.08, "blind": 2.0},
	"light":     {"name": "Light",     "col": Color(1.0, 0.95, 0.7),   "vs_impure": 0.3, "cleanse": 1},
	"space":     {"name": "Space",     "col": Color(0.5, 0.75, 1.0),   "pierce_def": 0.3, "space_blink": 1},
	"time":      {"name": "Time",      "col": Color(0.95, 0.85, 0.55), "time_slow": 1.5},
	"chaos":     {"name": "Chaos",     "col": Color(0.6, 0.6, 0.62),   "chaos": 1},
	# no spiritual-root element: a pure martial path (sword only, fist only...) fighting with raw qi
	"none":      {"name": "Pure Qi",   "col": Color(0.82, 0.9, 1.0)},
}

const SPELL_EXTRA := {"fire": {"explode": 80.0}, "earth": {"radius_mult": 1.4}, "water": {"pierce": 2}}

## Techniques. slot: skill (RMB/Q/E), divine (R, charge-based), mystic (F, Foundation+), move (Space), enemy.
const TECH := {
	# --- skills (RMB / Q / E) ---
	"fan":          {"name": "Sword Qi Fan",            "short": "Fan",     "slot": "skill",  "qi": 14, "ds": 0,  "cd": 3.5,  "range": 650.0, "cast": 0.2},
	"sword_rain":   {"name": "Falling Sword Rain",      "short": "Rain",    "slot": "skill",  "qi": 22, "ds": 0,  "cd": 6.0,  "range": 650.0, "cast": 0.3},
	"frost_ring":   {"name": "Frost Lotus Cone",        "short": "Frost",   "slot": "skill",  "qi": 20, "ds": 0,  "cd": 7.0,  "range": 320.0, "cast": 0.3},
	"spike":        {"name": "Divine Sense Spike",      "short": "Spike",   "slot": "skill",  "qi": 8,  "ds": 10, "cd": 8.0,  "range": 900.0, "cast": 0.2},
	"qi_barrier":   {"name": "Qi Barrier",              "short": "Barrier", "slot": "skill",  "qi": 28, "ds": 0,  "cd": 12.0, "range": 0.0,   "cast": 0.2},
	"heal":         {"name": "Restore Vitality",        "short": "Heal",    "slot": "skill",  "qi": 32, "ds": 0,  "cd": 15.0, "range": 0.0,   "cast": 0.3},
	"swords":       {"name": "Flying Swords",           "short": "Swords",  "slot": "skill",  "qi": 0,  "ds": 5,  "cd": 4.0,  "range": 900.0, "cast": 0.0},
	"sword_wall":   {"name": "Myriad Blade Screen",     "short": "Screen",  "slot": "skill",  "qi": 24, "ds": 0,  "cd": 7.0,  "range": 700.0, "cast": 0.3},
	"summon_beast": {"name": "Spirit Wolf Summoning",   "short": "Summon",  "slot": "skill",  "qi": 30, "ds": 0,  "cd": 18.0, "range": 900.0, "cast": 0.4},
	# DESIGN/44: the five first arts (their element is the root's own) and three more
	"flame_qi":     {"name": "Flame Qi", "zh": "火灵诀",            "short": "Flame",   "slot": "skill",  "qi": 11, "ds": 0,  "cd": 3.0,  "range": 520.0, "cast": 0.2},
	"flowing_qi":   {"name": "Flowing Water Qi", "zh": "流水诀",    "short": "Flow",    "slot": "skill",  "qi": 11, "ds": 0,  "cd": 3.0,  "range": 560.0, "cast": 0.2},
	"sharp_qi":     {"name": "Sharp Metal Qi", "zh": "锐金诀",      "short": "Sharp",   "slot": "skill",  "qi": 11, "ds": 0,  "cd": 3.0,  "range": 700.0, "cast": 0.15},
	"green_qi":     {"name": "Green Wood Qi", "zh": "青木诀",       "short": "Green",   "slot": "skill",  "qi": 11, "ds": 0,  "cd": 3.2,  "range": 640.0, "cast": 0.2},
	"heavy_qi":     {"name": "Heavy Earth Qi", "zh": "厚土诀",      "short": "Heavy",   "slot": "skill",  "qi": 12, "ds": 0,  "cd": 3.4,  "range": 480.0, "cast": 0.3},
	"mountain_drop": {"name": "Thousand-Pound Drop", "zh": "千斤坠", "short": "Drop",   "slot": "skill",  "qi": 18, "ds": 0,  "cd": 7.0,  "range": 420.0, "cast": 0.3},
	"returning_crane": {"name": "Returning Crane", "zh": "归鹤",    "short": "Crane",   "slot": "skill",  "qi": 16, "ds": 0,  "cd": 5.0,  "range": 600.0, "cast": 0.2},
	"still_mountain": {"name": "Still Mountain Stance", "zh": "不动如山", "short": "Still", "slot": "skill", "qi": 24, "ds": 0, "cd": 14.0, "range": 0.0,  "cast": 0.2},
	# --- divine arts (F): no cooldown, need a full charge ---
	"thunder":      {"name": "Nine Heavens Thunder",    "short": "Thunder", "slot": "divine", "qi": 0,  "ds": 0,  "cd": 0.0,  "range": 900.0, "cast": 0.5},
	"sword_storm":  {"name": "Ten Thousand Swords",     "short": "Storm",   "slot": "divine", "qi": 0,  "ds": 0,  "cd": 0.0,  "range": 700.0, "cast": 0.6},
	"spear_halo":   {"name": "Sunburst Spear Array",    "short": "Sunburst","slot": "divine", "qi": 0,  "ds": 0,  "cd": 0.0,  "range": 900.0, "cast": 0.3},
	# --- mystical abilities (G, Foundation Establishment+) ---
	"ink_domain":   {"name": "Ink Mountain Domain",     "short": "Domain",  "slot": "mystic", "qi": 30, "ds": 0,  "cd": 30.0, "range": 0.0,   "cast": 0.5},
	# --- movement arts (Space) ---
	"cloud_step":   {"name": "Cloud Step",              "short": "Step",    "slot": "move",   "qi": 0,  "ds": 0,  "cd": 0.0,  "range": 0.0,   "cast": 0.0},
	"blink":        {"name": "Shadow Blink",            "short": "Blink",   "slot": "move",   "qi": 6,  "ds": 0,  "cd": 0.0,  "range": 0.0,   "cast": 0.0},
	"crane_step":   {"name": "Crane Step", "zh": "鹤步",         "short": "Crane",   "slot": "move",   "qi": 0,  "ds": 0,  "cd": 0.0,  "range": 0.0,   "cast": 0.0},
	# --- enemy techniques ---
	"bite":        {"name": "Bite",        "slot": "enemy", "cd": 1.1, "range": 110.0, "cast": 0.25},
	"nip":         {"name": "Nip",         "slot": "enemy", "cd": 0.9, "range": 70.0,  "cast": 0.15},
	"pounce":      {"name": "Pounce",      "slot": "enemy", "cd": 4.5, "range": 420.0, "cast": 0.35},
	"howl":        {"name": "Moon Howl",   "slot": "enemy", "cd": 12.0, "range": 600.0, "cast": 0.5},
	"fan3":        {"name": "Flame Fan",   "slot": "enemy", "cd": 3.0, "range": 600.0, "cast": 0.35},
	"ring8":       {"name": "Tide Volley", "slot": "enemy", "cd": 3.5, "range": 700.0, "cast": 0.4},
	"mines":       {"name": "Tide Mines",  "slot": "enemy", "cd": 7.0, "range": 700.0, "cast": 0.5},
	"fan7":        {"name": "Blood Fan",   "slot": "enemy", "cd": 2.6, "range": 900.0, "cast": 0.4},
	"ring12":      {"name": "Blood Palm Volley", "slot": "enemy", "cd": 3.2, "range": 900.0, "cast": 0.4},
	"spiral":      {"name": "Blood Lotus Bloom", "slot": "enemy", "cd": 0.0, "range": 2000.0, "cast": 0.8, "boss_ultimate": true},
	"ring16":      {"name": "Crimson Lance", "slot": "enemy", "cd": 2.0, "range": 1100.0, "cast": 0.3},
	"slam":        {"name": "Corpse Palm", "slot": "enemy", "cd": 5.0, "range": 900.0, "cast": 0.3},
	"stomp":       {"name": "Earthshaker Stomp", "slot": "enemy", "cd": 6.0, "range": 330.0, "cast": 0.9},
	"sweep":       {"name": "Moon Claw Sweep",   "slot": "enemy", "cd": 3.5, "range": 300.0, "cast": 0.6},
	# M1a.1 beasts
	"charge":      {"name": "Iron Charge",       "slot": "enemy", "cd": 5.0, "range": 520.0, "cast": 0.7},
	"tusk":        {"name": "Tusk Sweep",        "slot": "enemy", "cd": 1.6, "range": 130.0, "cast": 0.3},
	"spit":        {"name": "Venom Spit",        "slot": "enemy", "cd": 2.8, "range": 460.0, "cast": 0.45},
	"lunge":       {"name": "Lunging Bite",      "slot": "enemy", "cd": 3.2, "range": 260.0, "cast": 0.3},
	"dive":        {"name": "Thunder Dive",      "slot": "enemy", "cd": 4.0, "range": 560.0, "cast": 0.65},
	"thunder_call": {"name": "Call Lightning",   "slot": "enemy", "cd": 5.5, "range": 620.0, "cast": 0.6},
	"boulder":     {"name": "Hurl Boulder",      "slot": "enemy", "cd": 3.2, "range": 620.0, "cast": 0.8},
	"ape_slam":    {"name": "Ground Slam",       "slot": "enemy", "cd": 5.5, "range": 260.0, "cast": 0.85},
	"swipe":       {"name": "Stone Swipe",       "slot": "enemy", "cd": 1.4, "range": 150.0, "cast": 0.3},
	"venom_rain":  {"name": "Venom Rain",        "slot": "enemy", "cd": 9.0, "range": 700.0, "cast": 0.9},
	"storm":       {"name": "Thunderstorm",      "slot": "enemy", "cd": 10.0, "range": 800.0, "cast": 1.0},
	"boulder_rain": {"name": "Rockfall",         "slot": "enemy", "cd": 9.0, "range": 700.0, "cast": 1.0},
	"howl_wave":   {"name": "Silver Howl",       "slot": "enemy", "cd": 4.5, "range": 1000.0, "cast": 0.5},
	"summon_cubs": {"name": "Call of the Pack",  "slot": "enemy", "cd": 14.0, "range": 1200.0, "cast": 0.8},
	"moon_spiral": {"name": "Moonfall",          "slot": "enemy", "cd": 0.0, "range": 2000.0, "cast": 0.8, "boss_ultimate": true},
}

## Every art a cultivator can learn, by the kind of slot (ArtBook knows who has learned what), and what it does.
const OLD := ["fan", "sword_wall", "swords", "sword_rain", "frost_ring", "spike", "qi_barrier", "heal", "summon_beast", "thunder", "spear_halo", "sword_storm", "ink_domain", "cloud_step", "blink"]
const LEARNED := {
	"skill": ["flame_qi", "flowing_qi", "sharp_qi", "green_qi", "heavy_qi", "fan", "mountain_drop", "qi_barrier", "heal", "sword_rain", "spike",
		"returning_crane", "still_mountain", "swords", "sword_wall", "frost_ring", "summon_beast"],
	"divine": ["thunder", "spear_halo", "sword_storm"],
	"mystic": ["ink_domain"],
	"move": ["cloud_step", "crane_step", "blink"],
}
const DESC := {
	"flame_qi": "Five tongues of flame leap at whoever is close. They burn on.",
	"flowing_qi": "Three broad waves roll through several enemies and slow them.",
	"sharp_qi": "Six needles of Qi, one after another, at a single enemy. They break armour.",
	"green_qi": "Six leaves seek the enemy by themselves, and each hit heals you a little.",
	"heavy_qi": "A rock of Qi, slow and heavy. It throws back and dazes.",
	"mountain_drop": "You leap at the enemy and come down like a mountain. Everybody around you is thrown back and dazed.",
	"returning_crane": "Three cranes of Qi fly past the enemy, turn, and strike again from behind.",
	"still_mountain": "For 5 breaths you stand like a mountain: a shield, and your wounds close.",
	"crane_step": "A long, light step. It carries you further, and nothing can touch you on the way.",
	"fan": "Seven waves of Qi fly out in a fan. Good against several enemies.",
	"sword_wall": "Seven blades form a wall and shoot forward through everything.",
	"swords": "Your flying swords strike the enemy. Costs divine sense, no Qi.",
	"sword_rain": "Ten blades fall from the sky around the target.",
	"frost_ring": "Nine shards of ice. They slow and chill.",
	"spike": "A needle of divine sense follows its target and stuns it.",
	"qi_barrier": "A shield of Qi that takes 90 damage for 6 breaths.",
	"heal": "Restores 70 health to the most wounded of your side.",
	"summon_beast": "A spirit wolf fights beside you.",
	"thunder": "Five bolts of heavenly thunder. They stun and leap on.",
	"spear_halo": "Sixteen golden spears gather behind you and fly at the target.",
	"sword_storm": "One giant sword, then a storm of blades.",
	"ink_domain": "Your domain spreads for 10 breaths: mountains of ink around you.",
	"cloud_step": "A quick step in any direction. Costs no Qi.",
	"blink": "You vanish and appear further away. Costs 6 Qi.",
}
## The slots of a set: [key in the set, kind, key on the keyboard, name].
const SLOTS := [["t0", "skill", "Right mouse", "Technique"], ["t1", "skill", "Q", "Technique"], ["t2", "skill", "E", "Technique"], ["t3", "skill", "R", "Technique"],
	["divine", "divine", "F", "Divine art"], ["mystic", "mystic", "G", "Mystical ability"], ["move", "move", "Space", "Movement art"]]

static func default_sets() -> Array:
	return [{"techs": ["fan", "sword_wall", "swords", ""], "divine": "thunder", "mystic": "ink_domain", "move": "cloud_step", "auto": {}},
		{"techs": ["frost_ring", "summon_beast", "heal", ""], "divine": "spear_halo", "mystic": "ink_domain", "move": "blink", "auto": {}},
		{"techs": ["sword_rain", "qi_barrier", "spike", ""], "divine": "sword_storm", "mystic": "ink_domain", "move": "cloud_step", "auto": {}}]

## The sets of a new life: one art, the rest is empty.
static func empty_sets(first: String) -> Array:
	return range(3).map(func(_i): return {"techs": [first, "", "", ""], "divine": "", "mystic": "", "move": "cloud_step", "auto": {}})

static func clear_slot(st: Dictionary, key: String) -> void:
	if key in ["t0", "t1", "t2", "t3"]:
		if int(key.substr(1)) < (st.techs as Array).size():
			st.techs[int(key.substr(1))] = ""
	else:
		st[key] = ""

## Sets out of a save: whatever is missing or unknown becomes the default again.
static func clean_sets(v: Variant) -> Array:
	var out := default_sets()
	if not v is Array:
		return out
	for i in mini(3, (v as Array).size()):
		if not v[i] is Dictionary:
			continue
		for s in SLOTS:
			if s[1] == "skill" and not v[i].get("techs") is Array:
				continue
			var id := in_slot(v[i], s[0])
			if s[0] == "t0":
				out[i].techs = ["", "", "", ""]
			if id in LEARNED[s[1]]:
				put_slot(out[i], s[0], id)
			elif id == "" and v[i].has("techs"):   # an empty slot stays empty
				clear_slot(out[i], s[0])
			if (v[i].get("auto", {}) as Dictionary).get(s[0], false):
				out[i].auto[s[0]] = true
	return out

static func in_slot(st: Dictionary, key: String) -> String:
	if key in ["t0", "t1", "t2", "t3"]:
		var ts: Array = st.get("techs", [])
		var i := int(key.substr(1))
		return String(ts[i]) if i < ts.size() else ""
	return String(st.get(key, ""))

## Put an art into a slot. If another slot of the set holds it already, the two change places.
static func put_slot(st: Dictionary, key: String, id: String) -> void:
	if not key in ["t0", "t1", "t2", "t3"]:
		st[key] = id
		return
	while (st.techs as Array).size() < 4:
		st.techs.append("")
	var i := int(key.substr(1))
	var j: int = (st.techs as Array).find(id)
	if j >= 0:
		st.techs[j] = st.techs[i]
	st.techs[i] = id

## Quick items (1-5). Prototype stock; the real inventory comes in M1.
const ITEMS := [
	{"id": "pill_vitality", "name": "Vitality Pill",       "short": "Vitality", "count": 3},
	{"id": "pill_qi",       "name": "Qi Restoring Pill",   "short": "Qi Pill",  "count": 3},
	{"id": "tal_edge",      "name": "Sharp Edge Talisman", "short": "Edge",     "count": 2},
	{"id": "tal_bind",      "name": "Binding Talisman",    "short": "Binding",  "count": 2},
	{"id": "tal_meteor",    "name": "Meteor Talisman",     "short": "Meteor",   "count": 2},
]

## Projectile art follows what is being cast: the form's weapon, or for pure spells the element.
const FORM_SHAPE := {"sword": Shape.SWORD, "saber": Shape.SABER, "spear": Shape.SPEAR, "fist": Shape.FIST,
	"palm": Shape.PALM, "finger": Shape.NEEDLE}
const SPELL_SHAPE := {"fire": Shape.ORB, "water": Shape.DROP, "lightning": Shape.BOLT, "ice": Shape.SHARD,
	"wind": Shape.CRESCENT, "earth": Shape.ROCK, "wood": Shape.LEAF, "metal": Shape.SHARD, "blood": Shape.DROP,
	"poison": Shape.DROP, "magma": Shape.ROCK, "gravity": Shape.ORB, "illusion": Shape.CRESCENT, "dark": Shape.ORB,
	"light": Shape.NEEDLE, "space": Shape.CRESCENT, "time": Shape.ORB, "chaos": Shape.ORB}
## trail: texture (flame / spark / mist / leaf), additive?, colour
const TRAILS := {
	"fire": ["flame", true, Color(1.0, 0.5, 0.12)], "lightning": ["spark", true, Color(0.8, 0.75, 1.0)],
	"metal": ["spark", true, Color(1.0, 0.92, 0.65)], "ice": ["mist", true, Color(0.7, 0.92, 1.0)],
	"wind": ["mist", true, Color(0.75, 1.0, 0.88)], "spirit": ["spark", true, Color(0.8, 0.6, 1.0)],
	"water": ["mist", false, Color(0.35, 0.6, 0.95)], "earth": ["mist", false, Color(0.5, 0.42, 0.3)],
	"blood": ["mist", false, Color(0.55, 0.04, 0.1)], "wood": ["leaf", false, Color(0.35, 0.65, 0.25)],
	"moon": ["mist", true, Color(0.55, 0.6, 1.0)],
	"poison": ["mist", false, Color(0.35, 0.7, 0.15)], "magma": ["flame", true, Color(1.0, 0.35, 0.05)],
	"gravity": ["mist", false, Color(0.4, 0.3, 0.6)], "illusion": ["mist", true, Color(0.9, 0.7, 1.0)],
	"dark": ["mist", false, Color(0.2, 0.1, 0.3)], "light": ["spark", true, Color(1.0, 0.95, 0.7)],
	"space": ["spark", true, Color(0.5, 0.75, 1.0)], "time": ["spark", true, Color(0.95, 0.85, 0.55)],
	"chaos": ["mist", true, Color(0.75, 0.75, 0.8)],
}

## Painted effect sprites (res://art/fx/gen): weapon per form, streak per element, projectile per spell element.
const FORM_SPRITE := {"sword": "fx_sword", "spear": "fx_spear", "saber": "fx_saber", "fist": "fx_fist", "palm": "fx_palm", "finger": "fx_finger"}
const ELEMENT_STREAK := {"fire": "streak_fire", "water": "streak_water", "lightning": "streak_lightning", "ice": "streak_ice",
	"wind": "streak_wind", "earth": "streak_earth", "wood": "streak_wood", "blood": "streak_blood", "metal": "streak_metal"}
const SPELL_SPRITE := {"fire": "spell_fire", "water": "spell_water", "lightning": "spell_lightning", "ice": "spell_ice",
	"wind": "spell_wind", "earth": "spell_earth", "wood": "spell_wood", "blood": "spell_blood", "metal": "spell_metal"}
static var _have := {}

static func have_sprite(name: String) -> bool:
	if not _have.has(name):
		_have[name] = ResourceLoader.exists("res://art/fx/gen/%s.png" % name)
	return _have[name]

## Meta for a painted projectile of this form × element ({} if not painted yet → procedural fallback).
## Every path has its own painted sprite "combo_<form>_<element>": form "spell" = element-only path
## (fire only...), element "none" = form-only path (sword only...). Layered weapon + streak is the fallback.
## drawn length = radius x this (≈190–240 px for weapons, ≈110–130 px for fists/palms/spells at base size)
const SPRITE_LEN := {"sword": 7.3, "spear": 13.0, "finger": 16.0, "saber": 3.0, "fist": 3.8, "palm": 4.2, "spell": 5.0}
static func sprite_meta(form: String, element: String) -> Dictionary:
	var combo := "combo_%s_%s" % [form, element]
	if have_sprite(combo):
		return {"sprite": combo, "len": SPRITE_LEN.get(form, 6.0)}
	if form == "spell" or not FORM_SPRITE.has(form):
		var sp: String = SPELL_SPRITE.get(element, "")
		return {"sprite": sp, "len": 4.0} if have_sprite(sp) else {}
	var fs: String = FORM_SPRITE[form]
	if not have_sprite(fs):
		return {}
	var m := {"sprite": fs, "len": 7.0 if form in ["sword", "spear", "finger"] else 4.0}
	var st: String = ELEMENT_STREAK.get(element, "")
	if have_sprite(st):
		m["aura"] = st
	return m

static func shape_for(form: String, element: String) -> int:
	if form == "spell" or not FORM_SHAPE.has(form):
		return SPELL_SHAPE.get(element, Shape.ORB)
	return FORM_SHAPE[form]

static var _talent_tech := {}
static func tech(id: String) -> Dictionary:
	if TECH.has(id):
		return TECH[id]
	if id.begins_with("tk_"):   # M1b.2 awakened talent skills (V / B / N)
		if not _talent_tech.has(id) and Talents.SKILLS.has(id):
			var d: Dictionary = (Talents.SKILLS[id] as Dictionary).duplicate()
			d["slot"] = "talent"
			d["short"] = String(d.name).split(" ")[-1]
			d["qi"] = 0
			d["ds"] = 0
			d["cast"] = 0.15 if d.kind != "passive" else 0.0
			_talent_tech[id] = d
		return _talent_tech.get(id, {})
	return {}

## Build the basic-attack shot spec from form + element + affixes (+ mastery gating).
static func basic_spec(form: String, element: String, art: Dictionary, power: float) -> Dictionary:
	var f: Dictionary = FORMS[form]
	var e: Dictionary = ELEMENTS[element]
	var s := {
		"form": form, "element": element, "interval": f.interval, "dmg": f.dmg * power, "speed": f.speed, "life": f.life,
		"radius": f.radius, "count": f.count, "spread": f.spread, "pierce": f.pierce, "shape": f.shape,
		"knock": f.knock, "offset": f.get("offset", 0.0), "col": e.col, "fx": {}, "combo_knock": f.get("combo_knock", 0),
	}
	# element on-hit behaviour
	for k in ["burn", "slow", "crit", "armor_break", "poison", "heal_on_hit", "stun_build", "chain", "chill", "lifesteal",
			"poison_stack", "ground_burn", "pull", "confuse", "decoy", "blind", "vs_impure", "cleanse", "pierce_def", "space_blink", "time_slow", "chaos"]:
		if e.has(k):
			s.fx[k] = e[k]
	s.knock *= e.get("knock_mult", 1.0)
	s.speed *= e.get("speed_mult", 1.0)
	s["hp_cost"] = e.get("hp_cost", 0.0)
	if form == "spell":
		var x: Dictionary = SPELL_EXTRA.get(element, {})
		if x.has("explode"): s.fx["explode"] = x.explode
		s.radius *= x.get("radius_mult", 1.0)
		if x.has("pierce"): s.pierce = x.pierce
	s["shape"] = shape_for(form, element)
	s["sprite_meta"] = sprite_meta(form, element)
	Affixes.apply(s, art.get("affixes", []), int(art.get("mastery", 5)))
	return s

## Manual (art instance) naming for loot.
static func manual_name(form: String, grade: String, element: String) -> String:
	var forms := {"sword": "Sword Canon", "saber": "Saber Codex", "spear": "Spear Scripture", "fist": "Fist Sutra",
		"palm": "Palm Manual", "finger": "Finger Art", "spell": "Spell Record"}
	return "%s %s (%s)" % [grade.capitalize(), forms.get(form, form), ELEMENTS[element].name]
