class_name Foes
extends RefCounted
## How strong the enemy of an event is: one answer for the text, the name plate and the fight (playtest 7, note 5).
## The realm is rolled once when the text or the fight first asks, from dice of its own, and stays until the event is over.
## Encounters may fix it: "at": [realm, layer] = always so; "min": the lowest Layer that fits the person; somebody of
## People.LIST always stands at their real realm. State: life.world.foe = {enc, rl}.

const SPAR_MAX := 1.25   # in a friendly fight a stronger person holds back to this much of your power
const LAYERS := ["", "first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth",
	"eleventh", "twelfth", "thirteenth", "fourteenth", "fifteenth"]

static func power(rl: Array) -> float:
	return float(Cultivation.combat_stats(int(rl[0]), int(rl[1])).power)

## One of the twelve in this fight ("" = nobody).
static func person(enc_id: String) -> String:
	for n in ((CombatWorld.ENCOUNTERS.get(enc_id, {}) as Dictionary).get("names", {}) as Dictionary).values():
		for id in People.LIST:
			if String(n).trim_suffix(" (holding back)") == String(People.LIST[id].name):
				return id
	return ""

## [realm, layer] of the strongest enemy.
static func rl(l: Life, enc_id: String) -> Array:
	var enc: Dictionary = CombatWorld.ENCOUNTERS.get(enc_id, {})
	var who := person(enc_id)
	if who != "":
		return People.realm_of(l, who)
	if enc.has("at"):
		return enc.at
	var kept: Dictionary = l.world.get("foe", {})
	if String(kept.get("enc", "")) == enc_id:
		return [int(kept.rl[0]), int(kept.rl[1])]
	var out := _roll(l, enc_id, enc)
	l.world["foe"] = {"enc": enc_id, "rl": out}
	return out

static func forget(l: Life) -> void:
	l.world.erase("foe")

static func _roll(l: Life, enc_id: String, enc: Dictionary) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = hash("%s|%.2f|%.2f" % [enc_id, l.c.birth_day, l.c.day])
	var off := [-1, 1]
	if enc.get("enemies") is Array:
		for e in enc.enemies:
			var o: Array = CombatWorld.FOE_OFFSET.get(String(e[0]), [-1, 1])
			if int(o[1]) > int(off[1]):
				off = o
	if l.c.realm >= 2:
		return [l.c.realm, clampi(l.c.layer + r.randi_range(int(off[0]), int(off[1])), 0, 3)]
	var region := String(l.here().get("region", "qinghe"))
	var lay := maxi(l.c.layer + r.randi_range(int(off[0]), int(off[1])), int(enc.get("min", 1)))
	if not enc.get("spar", false):   # no road is safer than its region: the name plate says so too
		var floor_p := float(Life.REGION_POWER.get(region, 0.0))
		while lay < Cultivation.QC_LAYERS and power([1, lay]) < floor_p - 0.015:
			lay += 1
		if enc_id == "hunters":   # the bigger the bounty, the better the hunters
			var want := power([1, clampi(lay, 1, Cultivation.QC_LAYERS)]) * (1.0 + l.c.infamy / 150.0)
			while lay < Cultivation.QC_LAYERS and power([1, lay]) < want - 0.015:
				lay += 1
	return [1, clampi(lay, 1, Cultivation.QC_LAYERS)]

## In prose: "the sixth layer of Qi Condensation", "the early stage of Foundation Establishment".
static func words(l: Life, enc_id: String) -> String:
	var x := rl(l, enc_id)
	if int(x[0]) <= 1:
		return "the %s layer of Qi Condensation" % LAYERS[clampi(int(x[1]), 1, 15)]
	return "the %s stage of %s" % [String(Cultivation.STAGES[clampi(int(x[1]), 0, 3)]).to_lower(), Cultivation.REALMS[int(x[0])]]

## What the fight needs: {rl, scale (as a share of a Foundation fighter), held (somebody far above you holds back)}.
static func strength(l: Life, enc_id: String) -> Dictionary:
	var x := rl(l, enc_id)
	var me := power([l.c.realm, l.c.layer])
	var p := power(x)
	if (CombatWorld.ENCOUNTERS.get(enc_id, {}) as Dictionary).get("spar", false) and p > me * SPAR_MAX:
		return {"rl": x, "scale": me * SPAR_MAX, "held": true}
	if enc_id == "hunters" and l.c.realm >= 2:
		p *= 1.0 + l.c.infamy / 150.0
	return {"rl": x, "scale": p, "held": false}
