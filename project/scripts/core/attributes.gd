class_name Attributes
extends RefCounted
## M1b.2a: the nine attributes (DESIGN/13-m1b2-identity-world.md §3). Base values live on the cultivator (c.attrs);
## talents and gear add to them. Effects are counted per point above or below the birth average of 15.

const LIST := ["comprehension", "body", "divine_sense", "dao_heart", "fortune", "charm", "soul", "qi_control", "vitality"]
const NAME := {"comprehension": "Comprehension", "body": "Body", "divine_sense": "Divine Sense", "dao_heart": "Dao Heart",
	"fortune": "Fortune", "charm": "Charm", "soul": "Soul", "qi_control": "Qi Control", "vitality": "Vitality"}
const CN := {"comprehension": "悟性", "body": "体魄", "divine_sense": "神识", "dao_heart": "道心", "fortune": "气运",
	"charm": "魅力", "soul": "魂力", "qi_control": "控气", "vitality": "生机"}
const DESC := {
	"comprehension": "Art mastery speed, insight events, breakthrough chance, riddles.",
	"body": "Max HP, physical-form damage, damage taken, injury recovery, graft success.",
	"divine_sense": "Faint in QC: spot ambushes, sense treasure, inspect others. From Foundation: flying swords, artifacts, soul attacks.",
	"dao_heart": "Cultivation speed, breakthroughs, heart demon, foundation quality, impurity resistance.",
	"fortune": "Loot, fortunate events, the foundation's fate roll, a little crit. Hidden: only a word shows.",
	"charm": "Prices, NPC favour, event options.",
	"soul": "Soul attack and defence, damage against your heart demon, illusion resistance.",
	"qi_control": "Technique qi cost, qi regeneration, crit, spell and finger damage, cooldowns.",
	"vitality": "Lifespan, HP regeneration, injury recovery, graft success.",
}
const AVG := 15.0
const GRADES := [[0, "Poor"], [10, "Ordinary"], [20, "Good"], [35, "Excellent"], [50, "Outstanding"], [70, "Peerless"], [90, "Heaven-defying"]]
const FORTUNE_WORDS := [[0, "Ill-starred"], [8, "Unlucky"], [13, "Ordinary"], [20, "Lucky"], [30, "Blessed"], [45, "Heaven-favoured"]]
## Training and pills cannot push past the realm's soft cap (events and talents can).
const SOFT_CAP := [35.0, 35.0, 60.0, 85.0, 110.0]
## Origin starting bonuses (DESIGN §3.2).
const ORIGIN_BONUS := {
	"mortal": {"body": 3, "soul": 4},
	"genius": {"comprehension": 8, "qi_control": 4},
	"demonic": {"soul": 4, "body": 3, "dao_heart": -3},
}

static func grade(v: float) -> String:
	var g := "Poor"
	for e in GRADES:
		if v >= float(e[0]):
			g = e[1]
	return g

static func fortune_word(v: float) -> String:
	var g := "Ill-starred"
	for e in FORTUNE_WORDS:
		if v >= float(e[0]):
			g = e[1]
	return g

## Birth roll: 8–22 each (average 15), plus the origin's bonuses.
static func roll(origin: String, rng: RandomNumberGenerator) -> Dictionary:
	var a := {}
	for k in LIST:
		a[k] = float(rng.randi_range(8, 22))
	var ob: Dictionary = ORIGIN_BONUS.get(origin, {})
	for k in ob:
		a[k] = float(a[k]) + float(ob[k])
	return a

static func soft_cap(realm: int) -> float:
	return SOFT_CAP[clampi(realm, 0, 4)]

## Dao heart factor (replaces the old 0.8–1.2 value): 0 → ×0.8, 15 → ×1.0, 48 → ×1.2, clamped 0.8–1.4.
static func dao_factor(dh: float) -> float:
	if dh < AVG:
		return clampf(1.0 - (AVG - dh) * (0.2 / AVG), 0.8, 1.0)
	return clampf(1.0 + (dh - AVG) * 0.006, 1.0, 1.4)

## Every attribute at the average (tests and bots that need exact numbers).
static func neutral() -> Dictionary:
	var a := {}
	for k in LIST:
		a[k] = AVG
	return a

## Per-point deltas used by the formulas (value − 15).
static func d(v: float) -> float:
	return v - AVG
