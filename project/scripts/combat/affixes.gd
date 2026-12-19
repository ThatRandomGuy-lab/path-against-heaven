class_name Affixes
extends RefCounted
## Random art affixes (Tale of Immortal style). Data-driven: each entry modifies a shot spec.
## Count by grade; mastery unlocks slots (Novice = none active ... Perfected = all).

const GRADES := ["mortal", "spirit", "earth", "heaven", "jiuchong"]
const GRADE_ROLLS := {"mortal": [0, 1], "spirit": [1, 2], "earth": [2, 3], "heaven": [3, 4], "jiuchong": [4, 5]}
const GRADE_COL := {"mortal": Color(0.8, 0.8, 0.8), "spirit": Color(0.5, 0.9, 0.5), "earth": Color(0.4, 0.7, 1.0),
	"heaven": Color(1.0, 0.8, 0.3), "jiuchong": Color(1.0, 0.4, 0.9)}

const POOL := {
	"proj1":   {"name": "Twin Shadow",      "desc": "+1 projectile",              "add": {"count": 1, "spread": 14.0}},
	"proj2":   {"name": "Myriad Shadows",   "desc": "+2 projectiles",             "add": {"count": 2, "spread": 22.0}, "min_grade": 2},
	"pierce":  {"name": "Piercing Intent",  "desc": "+1 pierce",                  "add": {"pierce": 1}},
	"bounce":  {"name": "Rebounding Qi",    "desc": "bounces to 1 more enemy",    "fx": {"bounce": 1}},
	"homing":  {"name": "Seeking Spirit",   "desc": "projectiles home in",        "fx": {"homing": 1.0}},
	"split":   {"name": "Shattering Star",  "desc": "splits into 3 on hit",       "fx": {"split": 3}, "min_grade": 1},
	"area":    {"name": "Vast Domain",      "desc": "+25% size",                  "mul": {"radius": 1.25}},
	"refund":  {"name": "Returning Breath", "desc": "+1 qi on hit",               "fx": {"qi_refund": 1.0}},
	"haste":   {"name": "Swift Hand",       "desc": "-15% attack interval",       "mul": {"interval": 0.85}},
	"leech":   {"name": "Blood Drinker",    "desc": "5% life steal",              "fx_add": {"lifesteal": 0.05}},
	"burn":    {"name": "Heart Fire",       "desc": "adds burn",                  "fx_add": {"burn": 3.0}},
	"chain":   {"name": "Thunder Thread",   "desc": "chains to 1 enemy",          "fx_add": {"chain": 1}},
	"crit":    {"name": "Fatal Point",      "desc": "+10% crit chance",           "fx_add": {"crit": 0.10}},
	"execute": {"name": "Cruel Edge",       "desc": "+40% vs stunned/frozen",     "fx": {"vs_disabled": 0.4}},
	"power":   {"name": "Deep Foundation",  "desc": "+15% damage",                "mul": {"dmg": 1.15}},
}

static func roll(grade: String, rng: RandomNumberGenerator) -> Array:
	var r: Array = GRADE_ROLLS[grade]
	var n := rng.randi_range(r[0], r[1])
	var gi := GRADES.find(grade)
	var pool: Array = []
	for k in POOL:
		if gi >= int(POOL[k].get("min_grade", 0)):
			pool.append(k)
	var out: Array = []
	while out.size() < n and pool.size() > 0:
		var k: String = pool[rng.randi_range(0, pool.size() - 1)]
		pool.erase(k)
		out.append(k)
	return out

static func active_count(affixes: Array, mastery: int) -> int:
	# Novice(1)=0, Adept(2)=1, Skilled(3)=2, Master(4)=3, Perfected(5)=all
	return affixes.size() if mastery >= 5 else mini(affixes.size(), maxi(0, mastery - 1))

static func apply(spec: Dictionary, affixes: Array, mastery: int) -> void:
	var n := active_count(affixes, mastery)
	for i in n:
		var a: Dictionary = POOL.get(affixes[i], {})
		for k in a.get("add", {}):
			if k == "pierce" and int(spec.pierce) < 0:
				continue
			spec[k] = spec[k] + a.add[k]
		for k in a.get("mul", {}):
			spec[k] = spec[k] * a.mul[k]
		for k in a.get("fx", {}):
			spec.fx[k] = a.fx[k]
		for k in a.get("fx_add", {}):
			spec.fx[k] = spec.fx.get(k, 0) + a.fx_add[k]

static func describe(affixes: Array, mastery: int) -> String:
	var n := active_count(affixes, mastery)
	var parts: Array = []
	for i in affixes.size():
		var a: Dictionary = POOL[affixes[i]]
		parts.append(("" if i < n else "[locked] ") + "%s: %s" % [a.name, a.desc])
	return "\n".join(parts) if parts.size() > 0 else "(no affixes)"
