class_name Cultivation
extends RefCounted
## M1a cultivation rules (DESIGN/10-m1a-cultivation-loop.md). Pure functions + tables; numbers are first-pass
## and tuned by the balance bot (tests/test_life_balance.gd).

const REALMS := ["Mortal", "Qi Condensation", "Foundation Establishment", "Core Formation", "Nascent Soul"]
const SHORT := ["Mortal", "QC", "FE", "CF", "NS"]
const LIFESPAN := [80, 120, 250, 500, 1000]          # classic xianxia (M1a decision)
const STAGES := ["Early", "Middle", "Late", "Peak"]
const QC_LAYERS := 15
const PURITY := ["Trash", "Low", "Mid", "High", "Heaven"]
const PURITY_F := [0.4, 0.7, 1.0, 1.5, 2.5]
const FIVE := ["metal", "wood", "water", "fire", "earth"]
const DAYS_PER_YEAR := 360.0
const BASE_GAIN := 1.0                               # base per day at factor 1.0

const ORIGINS := {
	"mortal": {"name": "Talentless Mortal", "start": "Qingxu Sect servant", "elements": [4, 5], "purity": 0,
		"blurb": "A servant with a trash root of mixed elements. Everyone has given up on you. The black seed has not.",
		"secret": "A reincarnation of someone important from the Jiuchong era; memories surface each realm.",
		"seed": true, "stones": 20, "harvest": 1.0},
	"genius": {"name": "Sect Genius", "start": "Xuanji Sect golden disciple", "elements": [1, 1], "purity": 4,
		"blurb": "A Heaven-grade single root and the sect's hope. Every elder watches you, and not all of them kindly.",
		"secret": "A vessel: Patriarch Qin Wuya means to take your body at Nascent Soul.",
		"seed": false, "stones": 120, "harvest": 1.0},
	"demonic": {"name": "Demonic Cultivator", "start": "Xuesha Sect inner disciple", "elements": [1, 1], "purity": 3,
		"blurb": "A corrupted Blood root. You grow strongest by taking from those you defeat (+40% battle insight).",
		"secret": "A puppet core: you died years ago; Sect Master Ku Rong revived you with a counterfeit soul.",
		"seed": false, "stones": 60, "harvest": 1.4, "fixed": ["blood"]},
}

## Hub items (used at the residence). Combat quick items keep their ids from Arts.ITEMS.
## cost = sect-store price; market = town-market price (0 = not sold there: sect-only)
const HUB_ITEMS := {
	"qi_gathering": {"name": "Qi Gathering Pill", "cost": 25, "market": 30, "desc": "Absorb at once: + cultivation base (grows with realm)."},
	"layer_pill": {"name": "Layer-Crossing Pill", "cost": 40, "market": 0, "desc": "+15% to your next minor breakthrough (sect recipe)."},
	"healing_pill": {"name": "Meridian Healing Pill", "cost": 50, "market": 60, "desc": "Cures an injury at once."},
	"foundation_pill": {"name": "Foundation Pill", "cost": 300, "market": 480, "desc": "Required to attempt Foundation Establishment (tribulation)."},
	# M1b.1: foundation quality and the heart demon
	"tempering_pill": {"name": "Foundation-Tempering Pill", "cost": 400, "market": 520, "desc": "Taken before your Foundation breakthrough: a sturdier foundation (+15 to its quality)."},
	"mending_pill": {"name": "Foundation-Mending Pill", "cost": 0, "market": 1500, "desc": "Raises your foundation one grade (up to Superior). Rare."},
	"incense": {"name": "Heart-Calming Incense", "cost": 120, "market": 140, "desc": "Lit before a major breakthrough: your heart demon is 15% weaker."},
	"pure_heart_pill": {"name": "Pure Heart Pill", "cost": 300, "market": 360, "desc": "+0.05 Dao heart, permanently (up to 1.2)."},
}
## M1b.1 foundation quality: five grades, set when you build your Foundation (Dao heart and state, accumulated base,
## pills, items and place). Effects in Foundation: power/HP, cultivation speed, breakthrough chances, lifespan.
const FOUNDATION := ["Cracked", "Flawed", "Standard", "Superior", "Perfect"]
const FOUNDATION_POWER := [0.8, 0.9, 1.0, 1.1, 1.2]
const FOUNDATION_SPEED := [0.8, 0.9, 1.0, 1.15, 1.3]
const FOUNDATION_BT := [-0.15, -0.07, 0.0, 0.07, 0.15]
const FOUNDATION_LIFE := [0.9, 0.95, 1.0, 1.05, 1.1]

static func foundation_grade(score: float) -> int:
	if score < -15.0: return 0
	if score < 0.0: return 1
	if score < 20.0: return 2
	if score < 40.0: return 3
	return 4

## Heart demon strength from the Dao heart: 0.8 → ×1.25, 1.0 → ×1.0, 1.2 → ×0.8.
static func heart_demon_factor(dao: float) -> float:
	if dao <= 1.0:
		return lerpf(1.25, 1.0, clampf((dao - 0.8) / 0.2, 0.0, 1.0))
	return lerpf(1.0, 0.8, clampf((dao - 1.0) / 0.2, 0.0, 1.0))
const QUICK_PRICES := {"pill_vitality": 15, "pill_qi": 15, "tal_edge": 20, "tal_bind": 20, "tal_meteor": 30}
const SECT_OF := {"genius": "Xuanji Sect", "demonic": "Xuesha Sect"}   # disciples with store access (the mortal is a servant)
const MATERIAL_PRICES := {"Spirit Wolf Pelt": 6, "Iron Tusk": 8, "Spirit Ape Hide": 10, "Venom Sac": 12, "Thunder Feather": 14}
const PASSIVE_RATE := 0.4
const ROAD_RATE := 0.2      # M1b: passive cultivation on the road and away from your caves (your call)
const PITY_STEP := 0.2      # minor breakthrough: chance added per failed attempt in a row (M1b.1: +20%)

# ---------------------------------------------------------------- roots
static func root_factor(root: Dictionary) -> float:
	var n: int = (root.get("elements", []) as Array).size()
	var mix := 0.6 if n >= 4 else (0.8 if n >= 2 else 1.0)
	return PURITY_F[clampi(int(root.get("purity", 2)), 0, 4)] * mix

static func root_name(root: Dictionary) -> String:
	var els: Array = root.get("elements", [])
	var names := els.map(func(e): return Arts.ELEMENTS[e].name if Arts.ELEMENTS.has(e) else String(e))
	return "%s %s root (%s)" % [PURITY[int(root.get("purity", 2))], "single" if els.size() == 1 else "%d-element" % els.size(), ", ".join(names)]

## Random root within an origin's limits.
static func roll_root(origin: String, rng: RandomNumberGenerator) -> Dictionary:
	var o: Dictionary = ORIGINS[origin]
	if o.has("fixed"):
		return {"elements": (o.fixed as Array).duplicate(), "purity": int(o.purity)}
	var lo: int = o.elements[0]
	var hi: int = o.elements[1]
	var n := rng.randi_range(lo, hi)
	var pool: Array = FIVE.duplicate()
	var els := []
	for i in n:
		var k := rng.randi_range(0, pool.size() - 1)
		els.append(pool[k])
		pool.remove_at(k)
	var pur := int(o.purity)
	if origin == "genius" and rng.randf() < 0.25:
		els = [["lightning", "ice", "wind"][rng.randi_range(0, 2)]]   # rare variant Heaven roots
	return {"elements": els, "purity": pur}

## The element the cultivator fights with (first element of the root).
static func combat_element(root: Dictionary) -> String:
	var els: Array = root.get("elements", ["fire"])
	return String(els[0]) if els.size() > 0 else "fire"

# ---------------------------------------------------------------- realms
static func lifespan(realm: int) -> float:
	return float(LIFESPAN[clampi(realm, 0, LIFESPAN.size() - 1)])

## Base needed to fill the current layer/stage bar.
static func base_needed(realm: int, layer: int) -> float:
	if realm <= 1:
		return 100.0 * pow(1.25, layer - 1)
	return 4000.0 * pow(2.2, realm - 2) * pow(1.6, layer)

static func realm_label(realm: int, layer: int) -> String:
	if realm <= 0:
		return "Mortal"
	if realm == 1:
		return "Qi Condensation %d" % layer
	return "%s %s" % [REALMS[realm], STAGES[clampi(layer, 0, 3)]]

static func is_peak(realm: int, layer: int) -> bool:
	return (realm == 1 and layer >= QC_LAYERS) or (realm >= 2 and layer >= 3)

## Combat stats for a realm/layer (FE Early = the combat prototype's tuned baseline).
static func combat_stats(realm: int, layer: int) -> Dictionary:
	if realm <= 1:
		var k := float(layer - 1) / float(QC_LAYERS - 1)
		return {"power": lerpf(0.55, 0.95, k), "hp": lerpf(200.0, 400.0, k), "tier": lerpf(1.0, 1.75, k), "realm_key": "qc"}
	var s := float(layer)
	var r := float(realm - 2)
	return {"power": 1.0 + 0.12 * s + 0.9 * r, "hp": 420.0 + 50.0 * s + 500.0 * r, "tier": 2.0 + 0.1 * s + r, "realm_key": "fe"}

## Minor breakthrough success chance (layer/stage within a realm).
static func minor_chance(c: Cultivator, density := 1.0) -> float:
	var ch := (0.75 - 0.03 * c.layer) if c.realm == 1 else (0.55 - 0.06 * c.layer)
	ch += 0.15 if c.flags.get("layer_pill", false) else 0.0
	ch += (c.dao_heart - 1.0) * 0.5 + (density - 1.0) * 0.05
	ch += 0.02 * c.fortune
	# M1a.2: each failed attempt teaches you (+15% per failure, reset on success); injury no longer lowers it
	ch += PITY_STEP * float(c.flags.get("bt_fails", 0))
	if c.realm >= 2 and c.foundation >= 0:
		ch += FOUNDATION_BT[c.foundation]   # M1b.1: foundation quality
	return clampf(ch, 0.05, 0.95)

## Base gained per day of seclusion.
static func gain_per_day(c: Cultivator, density := 1.0) -> float:
	var g := BASE_GAIN * c.art_rate * root_factor(c.root) * density * (1.0 + c.array_bonus) * c.dao_heart * c.seed_mult
	if c.injury_days > 0:
		g *= 0.5
	if c.declining():
		g *= 0.7
	if c.realm >= 2 and c.foundation >= 0:
		g *= FOUNDATION_SPEED[c.foundation]
	return g
