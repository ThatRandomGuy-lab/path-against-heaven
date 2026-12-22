class_name World
extends RefCounted
## M1b world events on the monthly tick. Every world event is announced by rumours first, then happens,
## then leaves an aftermath (Phase 7 §5).

static func month(l: Life) -> void:
	_tide(l)
	_spring(l)
	_raid(l)

# ---------------------------------------------------------------- Baishou Beast Tide
## About every 4–6 years (the first 2–4 years into a life): rumour 1–2 months ahead, then 2 months of tide.
## While it lasts: hunts on the Qinghe border (Baishou Forest Edge, Iron-Tusk Hills) yield double cores,
## prices in the Qinghe towns move (Prices), and Willow Ferry begs for defenders (an event).
static func _tide(l: Life) -> void:
	var t: Dictionary = l.world.tide
	var d := l.c.day
	match String(t.get("stage", "")):
		"":
			if not t.has("next"):
				t["next"] = d + l.rng.randf_range(2.0, 4.0) * 360.0
			if d >= float(t.next):
				t["stage"] = "rumour"
				t["start"] = d + l.rng.randf_range(30.0, 60.0)
				l.add_rumour("Hunters say that the beasts of Baishou Forest are restless. A beast tide will soon break over the Qinghe border.")
		"rumour":
			if d >= float(t.start):
				t["stage"] = "active"
				t["end"] = d + 60.0
				l.news.append("The Baishou Beast Tide has begun! Beasts flood the Qinghe border: hunts there yield double cores, and Willow Ferry needs defenders.")
				l.c.add_log("The Baishou Beast Tide broke over the Qinghe border.")
		"active":
			if d >= float(t.end):
				t["stage"] = ""
				t["next"] = d + l.rng.randf_range(4.0, 6.0) * 360.0
				t["count"] = int(t.get("count", 0)) + 1
				var saved := bool(l.world.flags.get("ferry_defended_%d" % int(t.count), false))
				l.add_rumour("The beast tide has ebbed. %s" % ("Willow Ferry still stands, and its people speak your name with gratitude." if saved else "The people of Willow Ferry are burying their dead."))
				l.c.add_log("The beast tide ebbed%s." % (" (you defended Willow Ferry)" if saved else ""))
	l.world.tide = t

static func tide_active(l: Life) -> bool:
	return String(l.world.tide.get("stage", "")) == "active"

static func tide_rumoured(l: Life) -> bool:
	return String(l.world.tide.get("stage", "")) == "rumour"

# ---------------------------------------------------------------- the Spirit Spring
## Some years the hidden spring in Baishou runs with spirit qi for three months (qi density 2.0 there).
static func _spring(l: Life) -> void:
	if l.spring_flowing():
		return
	if l.rng.randf() < 0.012:   # ≈ once every 7 years
		l.world.flags["spring_until"] = l.c.day + 90.0
		l.add_rumour("Hunters swear that the hidden Spirit Spring in Baishou Forest is flowing with Qi again. It never lasts for long.")

# ---------------------------------------------------------------- M1b.2c 2.5: the Xuesha raids 血煞宗劫掠
## Your answers (2026-12-22): every 3–5 years (the first 1.5–3 years into a life), 3 months, rumoured 1–2 months
## ahead. While it lasts: Xuesha raiders ambush the Qinghe roads, Willow Ferry and Qinghe Outskirts must be
## defended, and Puppet Village sells caged captives and dark goods. An undefended village burns: Willow Ferry's
## inn is closed for a year; the Wanderer's hut at the Outskirts is ruined for a month. Xuesha disciples raid
## on their sect's side (raid missions; "lead the raid" at a village).
const RAID_VILLAGES := ["willow_ferry", "qinghe_outskirts"]
const RAID_DAYS := 90.0
const BURN_DAYS := 360.0
const HUT_RUIN_DAYS := 30.0

static func raid(l: Life) -> Dictionary:
	if not l.world.has("raid"):
		l.world["raid"] = {}
	return l.world.raid

static func _raid(l: Life) -> void:
	var t := raid(l)
	var d := l.c.day
	match String(t.get("stage", "")):
		"":
			if not t.has("next"):
				t["next"] = d + l.rng.randf_range(1.5, 3.0) * 360.0
			if d >= float(t.next):
				t["stage"] = "rumour"
				t["start"] = d + l.rng.randf_range(30.0, 60.0)
				l.add_rumour("Red-robed cultivators have been seen on the Qinghe roads at night. The Xuesha Sect is hunting for captives again.")
		"rumour":
			if d >= float(t.start):
				t["stage"] = "active"
				t["end"] = d + RAID_DAYS
				t["count"] = int(t.get("count", 0)) + 1
				l.news.append("The Xuesha raids have begun! Raiders ambush the Qinghe roads, %s need%s defenders, and Puppet Village is selling captives." % [" and ".join(raid_villages(l).map(func(x): return String(WorldMap.loc(x).name))), "s" if raid_villages(l).size() == 1 else ""])
				l.c.add_log("The Xuesha Sect began raiding the Qinghe Kingdom.")
		"active":
			if d >= float(t.end):
				t["stage"] = ""
				t["next"] = d + l.rng.randf_range(3.0, 5.0) * 360.0
				var burned := []
				for v in raid_villages(l):
					if not village_defended(l, v):
						burned.append(v)
						_burn(l, v)
				l.add_rumour("The Xuesha raiders have gone back to the marsh. %s" % ("All the villages are still standing." if burned.is_empty() else "%s burned." % " and ".join(burned.map(func(x): return String(WorldMap.loc(x).name)))))
				l.c.add_log("The Xuesha raids ended%s." % ("" if burned.is_empty() else " (%s burned)" % ", ".join(burned.map(func(x): return String(WorldMap.loc(x).name)))))

## The villages a raid can strike: only places on this cultivator's map (M1b.3).
static func raid_villages(l: Life) -> Array:
	return RAID_VILLAGES.filter(func(v): return WorldMap.shown(l.c, v))

static func raid_active(l: Life) -> bool:
	return String(raid(l).get("stage", "")) == "active"

static func raid_rumoured(l: Life) -> bool:
	return String(raid(l).get("stage", "")) == "rumour"

static func village_defended(l: Life, v: String) -> bool:
	return bool(l.world.flags.get("raid_defended_%s_%d" % [v, int(raid(l).get("count", 0))], false))

static func defend_village(l: Life, v: String) -> void:
	l.world.flags["raid_defended_%s_%d" % [v, int(raid(l).get("count", 0))]] = true

## Here is a raided village whose fate is not settled yet (no one has defended or led the raid on it).
static func raid_village_open(l: Life) -> bool:
	var v := l.c.location
	return raid_active(l) and v in RAID_VILLAGES and not village_defended(l, v) and not bool(l.world.flags.get("raid_led_%s_%d" % [v, int(raid(l).get("count", 0))], false))

## You beat the village's defenders for the Xuesha Sect: it burns when the raids end (it was not defended).
static func lead_raid(l: Life, v: String) -> void:
	l.world.flags["raid_led_%s_%d" % [v, int(raid(l).get("count", 0))]] = true

## Bought or freed captives at Puppet Village during a raid.
static func captive_offer(l: Life) -> Dictionary:
	var npc := Talents.roll_set(l.rng)
	npc["root"] = Talents.roll_root(l.rng)
	return {"kind": "cultivator", "name": "a captive from a minor sect", "realm": 1, "layer": l.rng.randi_range(2, 6), "npc": npc}

static func _burn(l: Life, v: String) -> void:
	l.world.flags["burned_%s" % v] = l.c.day + BURN_DAYS
	var cv: Dictionary = l.c.caves.get(v, {})
	if not cv.is_empty():
		cv["ruined_until"] = l.c.day + HUT_RUIN_DAYS
		l.news.append("Raiders burned %s while you were away. Your hut there lies in ashes, and it will take a month to build it up again." % WorldMap.loc(v).name)

## A burned village's inn stays closed for a year.
static func burned(l: Life, v: String) -> bool:
	return l.c.day < float(l.world.flags.get("burned_%s" % v, -1.0))
