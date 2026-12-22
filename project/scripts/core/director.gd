class_name Director
extends RefCounted
## M1b storyteller director (Phase 7 §2): filter events by trigger, place and conditions, multiply by weight,
## raise interesting events after quiet months, suppress repeats of the same kind, respect the event-density
## setting, then pick one. Events live in res://ink/events.ink.json; their tags in res://ink/events_index.json.

## Chance that a trigger fires an event at all (before density and the drought fix).
const BASE_CHANCE := {"travel": 0.3, "enter": 0.3, "rest": 0.35, "tavern": 0.4, "seclusion": 1.0, "month": 0.0, "service": 1.0}
const DENSITY := {"calm": 0.6, "normal": 1.0, "eventful": 1.5}
## M1b.2c: "origin" became "start"; "sect" ("" for the Wanderer) and "rank" are per-cultivator values.
## (2.1: the old origin names mortal / genius / demonic are gone; conditions may call attr("body") >= 25.)
const COND_NAMES := ["realm", "layer", "ladder", "start", "location", "region", "stones", "age", "injured", "tide",
	"tide_rumour", "spring", "male", "sect", "rank", "open_air", "infamy", "karma", "impurity", "raid", "raid_rumour",
	"root_tier", "shown_root"]
static var _index := {}

static func index() -> Dictionary:
	if _index.is_empty():
		var t := FileAccess.get_file_as_string("res://ink/events_index.json") if FileAccess.file_exists("res://ink/events_index.json") else ""
		var d = JSON.parse_string(t) if t != "" else null
		_index = d.events if d is Dictionary else {}
	return _index

## Arriving at a place (the map trip's end), in this order: the Spirit-Seeing Eye's hidden spot, missions
## (deliveries are paid here; an escort or raid may start its event), a bounty target, the law of Qinghe City. At most one event starts;
## with none, the director is asked for an "enter" event. Used by the residence scene and the balance bot.
## Returns {hidden: text, lines: mission reports, letter: what came of a letter you carried, event: id, trigger: "enter" or ""}.
static func arrival(l: Life) -> Dictionary:
	var hidden := l.collect_hidden_spot()
	var mission := MissionHall.on_arrive(l)
	var bounty := BountyHall.on_arrive(l)
	var event := String(mission.event) if String(mission.event) != "" else bounty
	if event == "":
		event = CityLaw.at_gate(l)   # DESIGN/28 d
	var letter := Wishes.on_arrive(l)   # DESIGN/28 e
	return {"hidden": hidden, "lines": mission.lines, "letter": letter, "event": event, "trigger": "enter" if event == "" else ""}

## Every event this trigger could fire right now: [[id, weight], ...].
static func candidates(l: Life, trigger: String) -> Array:
	GameSettings.load_once()
	var out := []
	var region := String(l.here().get("region", ""))
	var recent: Array = l.world.get("kinds", [])
	for id in index():
		var e: Dictionary = _index[id]
		if String(e.trigger) != trigger:
			continue
		if String(e.region) != "" and String(e.region) != region:
			continue
		if String(e.location) != "" and String(e.location) != l.c.location:
			continue
		if bool(e.once) and int(l.world.used.get(id, 0)) > 0:
			continue
		if float(e.cooldown) > 0.0 and l.world.last.has(id) and l.c.day - float(l.world.last[id]) < float(e.cooldown):
			continue
		# adult events: the 18+ toggle must be on and the cultivator an adult (the scene's own guard checks everyone again)
		if bool(e.adult) and (not GameSettings.adult or l.c.age_years() < 18.0):
			continue
		if bool(e.dark) and not GameSettings.dark:
			continue
		if not cond_ok(l, String(e.cond)):
			continue
		var w := float(e.weight)
		if recent.has(String(e.kind)):
			w *= 0.35   # repeat suppression: the same kind of event just happened
		out.append([id, w])
	return out

static func pick(l: Life, trigger: String, _ctx := {}) -> String:
	GameSettings.load_once()
	var ch := float(BASE_CHANCE.get(trigger, 0.3)) * float(DENSITY.get(GameSettings.event_density, 1.0))
	ch *= 1.0 + 0.08 * minf(float(l.world.get("quiet", 0)), 10.0)   # drought fix: quiet months raise the odds
	if ch < 1.0 and l.rng.randf() >= ch:
		return ""
	var cands := candidates(l, trigger)
	if cands.is_empty():
		return ""
	var total := 0.0
	for cnd in cands:
		total += float(cnd[1])
	var r := l.rng.randf() * total
	for cnd in cands:
		r -= float(cnd[1])
		if r <= 0.0:
			record(l, String(cnd[0]))
			return String(cnd[0])
	record(l, String(cands[-1][0]))
	return String(cands[-1][0])

static func record(l: Life, id: String) -> void:
	l.world.used[id] = int(l.world.used.get(id, 0)) + 1
	l.world.last[id] = l.c.day
	var kinds: Array = l.world.get("kinds", [])
	kinds.append(String(index().get(id, {}).get("kind", "place")))
	while kinds.size() > 3:
		kinds.pop_front()
	l.world["kinds"] = kinds
	l.world["quiet"] = 0

static func cond_ok(l: Life, cond: String) -> bool:
	if cond.strip_edges() == "":
		return true
	var e := Expression.new()
	if e.parse(cond, COND_NAMES) != OK:
		push_warning("event cond does not parse: " + cond)
		return false
	var vals := [l.c.realm, l.c.layer, l.ladder(), l.c.start, l.c.location, String(l.here().get("region", "")),
		l.c.spirit_stones, l.c.age_years(), l.c.injury_days > 0.0, World.tide_active(l), World.tide_rumoured(l),
		l.spring_flowing(), l.c.gender == "male", l.c.sect, l.c.rank, l.open_air(),
		l.c.infamy, l.c.karma, l.c.impurity, World.raid_active(l), World.raid_rumoured(l),
		Talents.tier(l.c.root), l.c.shown_root]
	var r = e.execute(vals, CondBase.new(l), false)
	return not e.has_execute_failed() and bool(r)

## Functions an event condition may call: flag("name").
class CondBase extends RefCounted:
	var life: Life
	func _init(l: Life) -> void:
		life = l
	func opinion(id: String) -> float:   # M1b.3 E
		return People.opinion(life, id)
	func persona(n: String) -> float:
		return People.persona(life, n)
	func flag(n: String) -> bool:
		return bool(life.world.flags.get(n, false))
	## DESIGN/32: the main story. The month (1 to 12, 11 holds the longest night), a story scene you have seen, a secret
	## realm whose inheritance is yours, and how many of the three keepsakes you carry.
	func month() -> int:
		return int(fposmod(life.c.day, Cultivation.DAYS_PER_YEAR) / Life.MONTH) + 1
	func saw(id: String) -> bool:
		return Story.saw(life, id)
	func realm_done(id: String) -> bool:
		return SecretRealm.inherited(life, id)
	func keepsakes() -> int:
		return Story.keepsakes(life)
	## M1b.2c 2.5: here is a raided village whose fate is not settled yet.
	func raid_village() -> bool:
		return World.raid_village_open(life)
	## M1b.2b: a talent of yours by id ("truth_eye", "emperor"...), and whether you carry a rare-or-better one.
	func talent(id: String) -> bool:
		for k in ["physique", "bone", "eye"]:
			if String((life.c.get(k) as Dictionary).get("id", "")) == id:
				return true
		return false
	## M1b.2c 2.1: an attribute's current value ("body", "fortune", "divine_sense"...), for stat-gated events.
	func attr(n: String) -> float:
		return life.c.attr(n) if Attributes.LIST.has(n) else 0.0
	## DESIGN/25: your look, the same parts as look_set in Ink: look("hair_colour") == "ffffff".
	func look(part: String) -> Variant:
		return PersonLook.read(life.c.person(), life.c.age_years(), part)
	func rare_talent() -> bool:
		for k in ["physique", "bone"]:
			var t: Dictionary = life.c.get(k)
			if Talents.is_rare_plus(k, t):
				return true
		return false

## The kind of an event ("ambush", "fight", ...), from the events index.
static func kind_of(id: String) -> String:
	return String(index().get(id, {}).get("kind", ""))
