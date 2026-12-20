class_name Gear
extends RefCounted
## M1b.1 basic equipment: four slots (weapon, robe, accessory, flying treasure), three grades.
## Stats: power (+% damage), hp (+% HP), dr (damage taken −), qi_regen (+%), crit (chance), move (+% speed),
## travel (× travel days). Refining, grade-ups and bonding come with the treasures phase.

const SLOTS := ["weapon", "robe", "accessory", "flying"]
const SLOT_NAME := {"weapon": "Weapon", "robe": "Robe", "accessory": "Accessory", "flying": "Flying treasure"}

const ITEMS := {
	# weapons follow your basic art's form ("Iron Sword", "Iron Spear"...)
	"weapon_mortal": {"name": "Iron %s", "slot": "weapon", "grade": "mortal", "price": 60, "stats": {"power": 0.05}},
	"weapon_spirit": {"name": "Spirit-Iron %s", "slot": "weapon", "grade": "spirit", "price": 320, "stats": {"power": 0.12}},
	"weapon_earth": {"name": "Earthflame %s", "slot": "weapon", "grade": "earth", "price": 950, "stats": {"power": 0.2}},
	"robe_mortal": {"name": "Hemp Daoist Robe", "slot": "robe", "grade": "mortal", "price": 50, "stats": {"hp": 0.08}},
	"robe_spirit": {"name": "Cloudsilk Robe", "slot": "robe", "grade": "spirit", "price": 300, "stats": {"hp": 0.15, "dr": 0.05}},
	"robe_earth": {"name": "Black Tortoise Robe", "slot": "robe", "grade": "earth", "price": 900, "stats": {"hp": 0.25, "dr": 0.1}},
	"acc_jade": {"name": "Jade Pendant", "slot": "accessory", "grade": "spirit", "price": 250, "stats": {"qi_regen": 0.25}},
	"acc_tiger": {"name": "Tiger-Eye Ring", "slot": "accessory", "grade": "spirit", "price": 280, "stats": {"crit": 0.06}},
	"acc_wind": {"name": "Swallow-Feather Charm", "slot": "accessory", "grade": "spirit", "price": 260, "stats": {"move": 0.08}},
	"acc_jade_e": {"name": "Dragon-Vein Jade", "slot": "accessory", "grade": "earth", "price": 900, "stats": {"qi_regen": 0.5}},
	"acc_tiger_e": {"name": "Blood Tiger Ring", "slot": "accessory", "grade": "earth", "price": 950, "stats": {"crit": 0.1}},
	"acc_wind_e": {"name": "Gale-Feather Charm", "slot": "accessory", "grade": "earth", "price": 900, "stats": {"move": 0.14}},
	"fly_wind": {"name": "Wind-Riding Sword", "slot": "flying", "grade": "spirit", "price": 840, "stats": {"travel": 0.5}},
	"fly_cloud": {"name": "Cloud-Piercing Sword", "slot": "flying", "grade": "earth", "price": 2520, "stats": {"travel": 0.33}},
	"fly_boat": {"name": "Cloud Boat", "slot": "flying", "grade": "heaven", "price": 6000, "stats": {"travel": 0.25}},
}
const EARTH_DROPS := ["weapon_earth", "robe_earth", "acc_jade_e", "acc_tiger_e", "acc_wind_e"]

static func item_name(id: String, form := "sword") -> String:
	var it: Dictionary = ITEMS.get(id, {})
	var n := String(it.get("name", id))
	return n % Arts.FORMS[form].name if n.contains("%s") else n

static func describe(id: String) -> String:
	var st: Dictionary = ITEMS.get(id, {}).get("stats", {})
	var out := []
	if st.has("power"): out.append("+%d%% power" % roundi(float(st.power) * 100))
	if st.has("hp"): out.append("+%d%% HP" % roundi(float(st.hp) * 100))
	if st.has("dr"): out.append("−%d%% damage taken" % roundi(float(st.dr) * 100))
	if st.has("qi_regen"): out.append("+%d%% qi regen" % roundi(float(st.qi_regen) * 100))
	if st.has("crit"): out.append("+%d%% crit" % roundi(float(st.crit) * 100))
	if st.has("move"): out.append("+%d%% move speed" % roundi(float(st.move) * 100))
	if st.has("travel"): out.append("travel days ×%.2f" % float(st.travel))
	return ", ".join(out)

## Sum of the equipped gear's stats.
static func totals(equipped: Dictionary) -> Dictionary:
	var t := {"power": 0.0, "hp": 0.0, "dr": 0.0, "qi_regen": 0.0, "crit": 0.0, "move": 0.0, "travel": 1.0}
	for slot in SLOTS:
		var id := String(equipped.get(slot, ""))
		if id == "" or not ITEMS.has(id):
			continue
		var st: Dictionary = ITEMS[id].stats
		for k in st:
			if k == "travel":
				t.travel = minf(float(t.travel), float(st.travel))
			else:
				t[k] = float(t[k]) + float(st[k])
	return t

## M1b.2: attribute bonuses from equipped gear (the 11-slot gear of build 2b adds these; none yet).
static func attr_bonus(equipped: Dictionary, k: String) -> float:
	var t := 0.0
	for slot in equipped:
		var id := String(equipped[slot])
		if id != "" and ITEMS.has(id):
			t += float(ITEMS[id].get("attrs", {}).get(k, 0.0))
	return t
