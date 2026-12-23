class_name Gear
extends RefCounted
## Equipment. M1b.1 started with four slots; M1b.2b (DESIGN/13 §5, your note 5 of M1b.1) has eleven:
## head, robe, belt, boots, weapon, pendant, two rings, two artifacts, flying treasure.
## stats: power (+% damage), hp (+% HP), dr (damage taken −), qi_regen (+%), crit, move (+% speed), qi (+% max qi),
## stamina (+% stamina regen), travel (× travel days). attrs: attribute bonuses (Attributes.LIST).
## Artifacts carry an active skill (Talents.SKILLS "tk_ar_*") on Z (artifact 1) and C (artifact 2).
## Refining, grade-ups and bonding come with the treasures phase.

const SLOTS := ["head", "robe", "belt", "boots", "weapon", "pendant", "ring1", "ring2", "artifact1", "artifact2", "flying"]
const SLOT_TYPE := {"head": "head", "robe": "robe", "belt": "belt", "boots": "boots", "weapon": "weapon", "pendant": "pendant",
	"ring1": "ring", "ring2": "ring", "artifact1": "artifact", "artifact2": "artifact", "flying": "flying"}
const SLOT_NAME := {"head": "Head", "robe": "Robe", "belt": "Belt", "boots": "Boots", "weapon": "Weapon", "pendant": "Pendant",
	"ring1": "Ring", "ring2": "Ring", "artifact1": "Artifact (Z)", "artifact2": "Artifact (C)", "flying": "Flying treasure",
	"ring": "Ring", "artifact": "Artifact", "accessory": "Accessory"}
const ARTIFACT2_DS := 40.0   # the second artifact slot opens at Foundation with Divine Sense 40

const ITEMS := {
	# weapons follow your basic art's form ("Iron Sword", "Iron Spear"...)
	"weapon_mortal": {"name": "Iron %s", "slot": "weapon", "grade": "mortal", "price": 60, "stats": {"power": 0.05}},
	"weapon_spirit": {"name": "Spirit-Iron %s", "slot": "weapon", "grade": "spirit", "price": 320, "stats": {"power": 0.12}},
	"weapon_earth": {"name": "Earthflame %s", "slot": "weapon", "grade": "earth", "price": 950, "stats": {"power": 0.2}},
	"robe_mortal": {"name": "Hemp Daoist Robe", "slot": "robe", "grade": "mortal", "price": 50, "stats": {"hp": 0.08}},
	"robe_spirit": {"name": "Cloudsilk Robe", "slot": "robe", "grade": "spirit", "price": 300, "stats": {"hp": 0.15, "dr": 0.05}},
	"robe_earth": {"name": "Black Tortoise Robe", "slot": "robe", "grade": "earth", "price": 900, "stats": {"hp": 0.25, "dr": 0.1}},
	"head_mortal": {"name": "Wooden Hairpin", "slot": "head", "grade": "mortal", "price": 40, "stats": {}, "attrs": {"divine_sense": 2}},
	"head_spirit": {"name": "Jade Crown Pin", "slot": "head", "grade": "spirit", "price": 280, "stats": {}, "attrs": {"divine_sense": 4, "soul": 2}},
	"head_earth": {"name": "Starlight Crown", "slot": "head", "grade": "earth", "price": 880, "stats": {}, "attrs": {"divine_sense": 8, "soul": 4}},
	"belt_mortal": {"name": "Hemp Sash", "slot": "belt", "grade": "mortal", "price": 40, "stats": {"qi": 0.05}},
	"belt_spirit": {"name": "Cloud-Silk Belt", "slot": "belt", "grade": "spirit", "price": 270, "stats": {"qi": 0.12}, "attrs": {"qi_control": 3}},
	"belt_earth": {"name": "Dragon-Hide Belt", "slot": "belt", "grade": "earth", "price": 860, "stats": {"qi": 0.2}, "attrs": {"qi_control": 6}},
	"boots_mortal": {"name": "Cloth Boots", "slot": "boots", "grade": "mortal", "price": 45, "stats": {"move": 0.04}},
	"boots_spirit": {"name": "Cloud-Step Boots", "slot": "boots", "grade": "spirit", "price": 290, "stats": {"move": 0.08, "stamina": 0.15}},
	"boots_earth": {"name": "Wind-Chaser Boots", "slot": "boots", "grade": "earth", "price": 900, "stats": {"move": 0.12, "stamina": 0.3}},
	"pendant_mortal": {"name": "Taiji Peace Amulet", "slot": "pendant", "grade": "mortal", "price": 50, "stats": {}, "attrs": {"dao_heart": 2}},
	"acc_jade": {"name": "Jade Pendant", "slot": "pendant", "grade": "spirit", "price": 250, "stats": {"qi_regen": 0.25}, "attrs": {"dao_heart": 2}},
	"acc_jade_e": {"name": "Dragon-Vein Jade", "slot": "pendant", "grade": "earth", "price": 900, "stats": {"qi_regen": 0.5}, "attrs": {"dao_heart": 4}},
	"ring_mortal": {"name": "Copper Ring", "slot": "ring", "grade": "mortal", "price": 40, "stats": {}, "attrs": {"fortune": 2}},
	"ring_charm": {"name": "Peach-Blossom Ring", "slot": "ring", "grade": "spirit", "price": 260, "stats": {}, "attrs": {"charm": 5}},
	"ring_fortune": {"name": "Qilin Ring", "slot": "ring", "grade": "spirit", "price": 300, "stats": {}, "attrs": {"fortune": 5}},
	"acc_tiger": {"name": "Tiger-Eye Ring", "slot": "ring", "grade": "spirit", "price": 280, "stats": {"crit": 0.06}},
	"acc_wind": {"name": "Swallow-Feather Charm", "slot": "ring", "grade": "spirit", "price": 260, "stats": {"move": 0.08}},
	"acc_tiger_e": {"name": "Blood Tiger Ring", "slot": "ring", "grade": "earth", "price": 950, "stats": {"crit": 0.1}},
	"acc_wind_e": {"name": "Gale-Feather Charm", "slot": "ring", "grade": "earth", "price": 900, "stats": {"move": 0.14}},
	# artifacts: bonded magic treasures with an active skill (Z / C)
	"art_bell": {"name": "Purple-Gold Bell", "slot": "artifact", "grade": "spirit", "price": 700, "stats": {}, "skill": "tk_ar_bell"},
	"art_mirror": {"name": "Mirror of Reflection", "slot": "artifact", "grade": "spirit", "price": 760, "stats": {}, "skill": "tk_ar_mirror"},
	"art_seal": {"name": "Mountain Seal", "slot": "artifact", "grade": "spirit", "price": 680, "stats": {}, "skill": "tk_ar_seal"},
	"art_gourd": {"name": "Spirit-Swallowing Gourd", "slot": "artifact", "grade": "earth", "price": 1100, "stats": {}, "skill": "tk_ar_gourd"},
	"art_pagoda": {"name": "Prison Pagoda", "slot": "artifact", "grade": "earth", "price": 1200, "stats": {}, "skill": "tk_ar_pagoda"},
	"art_needles": {"name": "Thousand-Needle Box", "slot": "artifact", "grade": "spirit", "price": 600, "stats": {}, "skill": "tk_ar_needles"},
	"art_banner": {"name": "Soul Banner", "slot": "artifact", "grade": "earth", "price": 1300, "stats": {}, "skill": "tk_ar_banner", "demonic": true},
	"fly_wind": {"name": "Wind-Riding Sword", "slot": "flying", "grade": "spirit", "price": 840, "stats": {"travel": 0.5}},
	"fly_cloud": {"name": "Cloud-Piercing Sword", "slot": "flying", "grade": "earth", "price": 2520, "stats": {"travel": 0.33}},
	"fly_boat": {"name": "Cloud Boat", "slot": "flying", "grade": "heaven", "price": 6000, "stats": {"travel": 0.25}},
}
const EARTH_DROPS := ["weapon_earth", "robe_earth", "acc_jade_e", "acc_tiger_e", "acc_wind_e", "head_earth", "belt_earth", "boots_earth", "art_gourd", "art_pagoda"]
const GRADE_COL := {"mortal": Color(0.55, 0.55, 0.5), "spirit": Color(0.25, 0.5, 0.8), "earth": Color(0.75, 0.55, 0.15), "heaven": Color(0.7, 0.25, 0.75)}

static var forged := {}   # DESIGN/39: pieces made in this life ("f12": {base, q, name, form ...}), set by Craft.sync

## Any piece of equipment: from the list above, or one that somebody forged. {} if unknown.
static func item(id: String) -> Dictionary:
	if ITEMS.has(id) or not forged.has(id):
		return ITEMS.get(id, {})
	var f: Dictionary = forged[id]
	var it: Dictionary = (ITEMS[f.base] as Dictionary).duplicate(true)
	var k: float = Craft.Q_STATS[int(f.q)]
	for s in it.stats:
		it.stats[s] = float(it.stats[s]) * k if s != "travel" else 1.0 - (1.0 - float(it.stats[s])) * lerpf(1.0, k, 0.5)
	for a in it.get("attrs", {}):
		it.attrs[a] = roundi(float(it.attrs[a]) * k)
	it.price = roundi(float(it.price) * float(Craft.Q_PRICE[int(f.q)]))
	it["q"] = int(f.q)
	if String(f.name) != "":
		it.name = f.name
	else:
		it.name = "%s %s" % [{1: "Crude", 3: "Fine", 4: "Peerless"}.get(int(f.q), ""), it.name]
	return it

## The id whose picture this piece uses.
static func base(id: String) -> String:
	return String(forged[id].base) if forged.has(id) else id

static func item_type(id: String) -> String:
	return String(item(id).get("slot", ""))

## Slots that accept an item ("ring1", "ring2" for a ring...).
static func slots_for(id: String) -> Array:
	var t := item_type(id)
	return SLOTS.filter(func(s): return SLOT_TYPE[s] == t)

static func item_name(id: String, form := "sword") -> String:
	var it: Dictionary = item(id)
	var n := String(it.get("name", id))
	return n % Arts.FORMS[form].name if n.contains("%s") else n

static func describe(id: String) -> String:
	var it: Dictionary = item(id)
	var st: Dictionary = it.get("stats", {})
	var out := []
	if st.has("power"): out.append("+%d%% power" % roundi(float(st.power) * 100))
	if st.has("hp"): out.append("+%d%% Vitality" % roundi(float(st.hp) * 100))
	if st.has("dr"): out.append("−%d%% damage taken" % roundi(float(st.dr) * 100))
	if st.has("qi"): out.append("+%d%% Qi" % roundi(float(st.qi) * 100))
	if st.has("qi_regen"): out.append("+%d%% Qi regen" % roundi(float(st.qi_regen) * 100))
	if st.has("crit"): out.append("+%d%% crit" % roundi(float(st.crit) * 100))
	if st.has("move"): out.append("+%d%% move speed" % roundi(float(st.move) * 100))
	if st.has("stamina"): out.append("+%d%% stamina regen" % roundi(float(st.stamina) * 100))
	if st.has("travel"): out.append("travel days ×%.2f" % float(st.travel))
	var at: Dictionary = it.get("attrs", {})
	for k in at:
		out.append("%s +%d" % [Attributes.NAME[k], int(at[k])])
	if it.has("skill"):
		var sk := Arts.tech(String(it.skill))
		out.append("ability: %s (cooldown %ds)" % [sk.get("name", "?"), roundi(float(sk.get("cd", 0)))])
	return ", ".join(out) if not out.is_empty() else "no bonus"

## Sum of the equipped gear's stats.
static func totals(equipped: Dictionary) -> Dictionary:
	var t := {"power": 0.0, "hp": 0.0, "dr": 0.0, "qi_regen": 0.0, "crit": 0.0, "move": 0.0, "qi": 0.0, "stamina": 0.0, "travel": 1.0}
	for slot in equipped:
		var id := String(equipped[slot])
		if id == "" or item(id).is_empty():
			continue
		var st: Dictionary = item(id).stats
		for k in st:
			if k == "travel":
				t.travel = minf(float(t.travel), float(st.travel))
			else:
				t[k] = float(t.get(k, 0.0)) + float(st[k])
	return t

## Attribute bonuses from equipped gear.
static func attr_bonus(equipped: Dictionary, k: String) -> float:
	var t := 0.0
	for slot in equipped:
		var id := String(equipped[slot])
		if id != "" and not item(id).is_empty():
			t += float(item(id).get("attrs", {}).get(k, 0.0))
	return t

## The artifact skills on Z and C ([skill id, level] each; "" when empty).
static func artifact_skills(equipped: Dictionary, realm: int) -> Array:
	var out := []
	for s in ["artifact1", "artifact2"]:
		var id := String(equipped.get(s, ""))
		out.append([String(item(id).get("skill", "")), 2 if realm >= 2 else 1] if id != "" else ["", 0])
	return out
