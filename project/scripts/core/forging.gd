class_name Forging
extends RefCounted
## M1b.2b body forging (DESIGN/13 §13.3): forge your body like an artifact in nine stages. Each needs beast materials,
## Tempering Bath Herbs and a bath at a fitting place, then a pain check (Body + Dao Heart + Vitality against the stage).
## Your root's craft affinity helps (Fire in flame baths, Water/Ice in cold pools, Metal/Lightning in thunder baths,
## Wood in beast-blood baths). The Vajra Body forges at half cost and is never hurt by a failure.

const BATHS := {
	"flame": {"name": "flame bath", "where": "a Fire-element place (Qingxu Sect)", "els": ["fire", "magma"], "root": ["fire", "magma"]},
	"thunder": {"name": "thunder bath", "where": "a Lightning-element place (Thundercloud Cliffs)", "els": ["lightning"], "root": ["metal", "lightning"]},
	"cold": {"name": "cold-pool bath", "where": "a Water-element place (Willow Ferry, Cloudmist Town, the Spirit Spring, the marsh)", "els": ["water", "ice"], "root": ["water", "ice"]},
	"beast": {"name": "beast-blood bath", "where": "a hunting ground or the Hunters' Camp", "els": [], "root": ["wood"]},
}
const STAGES := [
	{"name": "Skin", "realm": 1, "mats": {"Coarse Beast Hide": 3}, "herbs": 1, "bath": "beast", "diff": 42.0, "attrs": {"body": 3.0}, "hp": 0.04},
	{"name": "Flesh", "realm": 1, "mats": {"Beast Bone": 3}, "herbs": 2, "bath": "beast", "diff": 50.0, "attrs": {"body": 3.0}, "hp": 0.04},
	{"name": "Sinew", "realm": 1, "mats": {"Coarse Beast Hide": 2, "Beast Bone": 2}, "herbs": 2, "bath": "flame", "diff": 58.0, "attrs": {"body": 3.0}, "hp": 0.04},
	{"name": "Bone · Golden Skeleton", "realm": 2, "mats": {"Iron Tusk": 4, "Spirit Ape Hide": 4}, "herbs": 3, "bath": "thunder", "diff": 72.0, "attrs": {"body": 4.0}, "dr": 0.05, "special": "golden_skeleton"},
	{"name": "Marrow", "realm": 2, "mats": {"Venom Sac": 4}, "herbs": 3, "bath": "cold", "diff": 80.0, "attrs": {"vitality": 4.0}, "regen": 0.002},
	{"name": "Blood · Golden Blood", "realm": 2, "mats": {"Thunder Feather": 4, "Venom Sac": 2}, "herbs": 4, "bath": "flame", "diff": 88.0, "attrs": {"body": 4.0}, "regen": 0.002, "special": "golden_blood"},
	{"name": "Organs", "realm": 3, "mats": {"Thunder Feather": 6, "Iron Tusk": 6}, "herbs": 5, "bath": "thunder", "diff": 100.0, "attrs": {"body": 5.0, "vitality": 3.0}, "hp": 0.06},
	{"name": "Meridians", "realm": 3, "mats": {"Venom Sac": 6, "Spirit Wolf Pelt": 6}, "herbs": 5, "bath": "cold", "diff": 110.0, "attrs": {"qi_control": 5.0}, "special": "meridians"},
	{"name": "Divine Body", "realm": 3, "mats": {"Thunder Feather": 8, "Spirit Ape Hide": 8}, "herbs": 6, "bath": "flame", "diff": 125.0, "attrs": {"body": 8.0, "vitality": 5.0}, "hp": 0.1, "special": "divine_body"},
]

static func stage(c: Cultivator) -> int:
	return int(c.flags.get("forge_stage", 0))

static func next_stage(c: Cultivator) -> Dictionary:
	var s := stage(c)
	return STAGES[s] if s < STAGES.size() else {}

static func bath_here(l: Life, bath: String) -> bool:
	var b: Dictionary = BATHS[bath]
	if bath == "beast":
		return WorldMap.ground_at(l.c.location) != "" or l.c.location == "hunters_camp"
	return WorldMap.place_elements(l.c.location).any(func(e): return (b.els as Array).has(e))

static func cost(c: Cultivator, st: Dictionary) -> Dictionary:
	var half := String(c.physique.get("id", "")) == "vajra"
	var out := {}
	for m in st.mats:
		out[m] = int(ceil(float(st.mats[m]) * (0.5 if half else 1.0)))
	out["Tempering Bath Herbs"] = int(ceil(float(st.herbs) * (0.5 if half else 1.0)))
	return out

## Why you cannot attempt the next stage now ("" when you can).
static func blocker(l: Life) -> String:
	var c := l.c
	var st := next_stage(c)
	if st.is_empty():
		return "Your body is fully forged."
	if c.realm < int(st.realm):
		return "Needs %s." % Cultivation.REALMS[int(st.realm)]
	if not bath_here(l, String(st.bath)):
		return "Needs a %s: go to %s." % [BATHS[st.bath].name, BATHS[st.bath].where]
	var need := cost(c, st)
	for m in need:
		var have := int(c.items.get("tempering_herbs", 0)) if m == "Tempering Bath Herbs" else int(c.materials.get(m, 0))
		if have < int(need[m]):
			var from := " Any beast leaves it, and every market sells it." if CombatWorld.COMMON_MATS.has(m) else ""
			return "Needs %s ×%d (you have %d).%s" % [m, int(need[m]), have, from]
	return ""

static func affinity(c: Cultivator, bath: String) -> float:
	var roots: Array = BATHS[bath].root
	return 10.0 if Talents.root_set(c.root).any(func(e): return roots.has(e)) else 0.0

static func score(c: Cultivator, bath: String) -> float:
	return c.attr("body") + c.attr("dao_heart") + c.attr("vitality") + affinity(c, bath)

## Chance of passing the pain check (fate adds ±10).
static func chance(c: Cultivator, st: Dictionary) -> float:
	return clampf((score(c, String(st.bath)) - float(st.diff) + 10.0) / 20.0, 0.05, 0.95)

static func attempt(l: Life) -> String:
	var c := l.c
	var why := blocker(l)
	if why != "":
		return why
	var st := next_stage(c)
	for m in cost(c, st):
		var n := int(cost(c, st)[m])
		if m == "Tempering Bath Herbs":
			c.items["tempering_herbs"] = int(c.items.get("tempering_herbs", 0)) - n
		else:
			c.materials[m] = int(c.materials.get(m, 0)) - n
			if int(c.materials[m]) <= 0:
				c.materials.erase(m)
	var roll := score(c, String(st.bath)) + l.rng.randf_range(-10.0, 10.0)
	l.pass_time(30.0, true, Cultivation.ROAD_RATE)
	if roll < float(st.diff):
		if String(c.physique.get("id", "")) != "vajra":
			c.injury_days = maxf(c.injury_days, l.rng.randf_range(20.0, 40.0))
		c.add_log("Body forging failed at the %s stage." % st.name)
		l.autosave()
		return "The %s breaks you instead of remaking you. The materials are spent%s. (Body + Dao Heart + Life Force %d against %d.)" % [
			BATHS[st.bath].name, "" if String(c.physique.get("id", "")) == "vajra" else "; weeks of injury", roundi(roll), roundi(float(st.diff))]
	c.flags["forge_stage"] = stage(c) + 1
	for k in st.attrs:
		c.add_attr(k, float(st.attrs[k]))
	var extra := _special(l, String(st.get("special", "")))
	c.add_log("Forged the body: %s stage." % st.name, true)
	l.autosave()
	return "The %s burns and you endure it. Your body reaches the %s stage.%s" % [BATHS[st.bath].name, st.name, extra]

static func _special(l: Life, sp: String) -> String:
	var c := l.c
	match sp:
		"golden_skeleton":
			if (c.bone as Dictionary).is_empty():
				c.bone = {"id": "golden_skeleton", "stage": Talents.stage_for_realm(c.realm)}
				c._mods_key = ""
				return " Your bones turn to gold: a Golden Skeleton (it counts as a bone)."
			c.bone["stage"] = mini(3, int(c.bone.get("stage", 0)) + 1)
			c._mods_key = ""
			return " Your bones turn to gold, and your %s grows a stage stronger." % Talents.data("bone", String(c.bone.id)).get("name", "bone")
		"golden_blood":
			if String(c.physique.get("id", "")) == "burning_blood":
				return " " + l.master_curse("Golden blood quenches the burning: the curse is mastered.")
			if (c.physique as Dictionary).is_empty():
				c.physique = {"id": "golden_blood", "stage": Talents.stage_for_realm(c.realm)}
				c._mods_key = ""
				return " Your blood runs gold: Golden Blood (it counts as a physique)."
			return " Your blood runs gold."
		"meridians":
			if String(c.physique.get("id", "")) == "severed_yin":
				return " " + l.master_curse("Forged meridians no longer freeze: the Severed Yin curse is mastered.")
		"divine_body":
			if (c.physique as Dictionary).is_empty() or String(c.physique.get("id", "")) == "golden_blood":
				c.physique = {"id": "divine_body", "stage": Talents.stage_for_realm(c.realm)}
				c._mods_key = ""
				return " Your body is complete: a Forged Divine Body (it becomes your physique)."
	return ""

## Forging bonuses for combat: HP %, damage taken −, regeneration.
static func combat_bonus(c: Cultivator) -> Dictionary:
	var out := {"hp": 0.0, "dr": 0.0, "regen": 0.0}
	for i in stage(c):
		var st: Dictionary = STAGES[i]
		for k in out:
			out[k] = float(out[k]) + float(st.get(k, 0.0))
	return out
