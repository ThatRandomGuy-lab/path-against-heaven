class_name Deeds
extends RefCounted
## DESIGN/35 §4, §5 (L4b): what others saw, how word of it travels along the roads, how it changes on the way, and the name
## it makes for you in every place. State: life.world.deeds = [{n, day, kind, by, to, good, might, at, known: {place: [how, from, day]}}]
## how: "true", "big" (told too big), "small", "wrong" (told of the wrong person: `liar` = of whom).

const KEEP_DAYS := {"insult": 720.0, "duel": 1800.0, "rescue": 2880.0, "robbery": 3240.0, "murder": 5400.0, "rise": 2160.0, "contest": 2520.0, "raid": 5400.0, "theft": 1800.0, "craft": 1800.0, "found": 7200.0, "price": 2880.0}
const MOST := 160

static func all(l: Life) -> Array:
	if not l.world.has("deeds"):
		l.world["deeds"] = []
	return l.world.deeds

static func add(l: Life, kind: String, by: String, to: String, good: float, might: float, at := "", day := -1.0) -> Dictionary:
	var loc := at if at != "" else l.c.location
	var d := day if day >= 0.0 else l.c.day
	var n := int(l.world.get("deed_n", 0)) + 1
	l.world["deed_n"] = n
	var e := {"n": n, "day": snappedf(d, 0.1), "kind": kind, "by": by, "to": to, "name": Bonds.name_of(l, by) if by != "me" else l.c.name, "whom": Bonds.name_of(l, to) if to != "me" else l.c.name,
		"good": good, "might": might, "at": loc, "known": {loc: ["true", "", snappedf(d, 0.1)]}}
	all(l).append(e)
	while all(l).size() > MOST:
		all(l).pop_front()
	return e

static func weight(e: Dictionary) -> float:
	return absf(float(e.good)) + absf(float(e.might))

static var _near := {}
static func near(loc: String) -> Array:
	if not _near.has(loc):
		_near[loc] = WorldMap.neighbors(loc)
	return _near[loc]

## Once a month: word travels to the neighbouring places, and may change on the way.
static func month(l: Life, day: float, r: RandomNumberGenerator) -> void:
	var left := []
	for e in all(l):
		if day - float(e.day) > float(KEEP_DAYS.get(e.kind, 1800.0)):
			continue
		left.append(e)
		if e.get("full", false):   # everybody has heard it
			continue
		var open := false
		var fast := clampf(weight(e) / 60.0, 0.06, 0.6)
		var places: Array = (e.known as Dictionary).keys()
		places.sort()
		for loc in places:
			if float(e.known[loc][2]) >= day:
				open = true
				continue
			for nb in near(loc):
				if (e.known as Dictionary).has(nb[0]):
					continue
				open = true
				if r.randf() > fast * 10.0 / (8.0 + float(nb[1])):
					continue
				var how := String(e.known[loc][0])
				if r.randf() < 0.125:
					how = ["big", "big", "small", "wrong"][r.randi() % 4]
					if how == "wrong":
						_blame(l, e, r)
				e.known[nb[0]] = [how, loc, snappedf(day, 0.1)]
		if not open:
			e["full"] = true
	l.world["deeds"] = left

## The wrong person: somebody of a similar kind, now and then you.
static func _blame(l: Life, e: Dictionary, r: RandomNumberGenerator) -> void:
	if e.has("liar"):
		return
	var pool := Souls.living(l).filter(func(p): return p.id != e.by and p.id != e.to)
	if e.by != "me" and float(l.c.age_years()) >= 18.0 and r.randf() < 0.2 or pool.is_empty():
		e["liar"] = "me" if e.by != "me" else ""
		e["liar_name"] = l.c.name if e.by != "me" else ""
		return
	var p: Dictionary = pool[r.randi() % pool.size()]
	e["liar"] = p.id
	e["liar_name"] = p.name

## Who did it, as it is told in a place, and how big it is told.
static func told(e: Dictionary, loc: String) -> Dictionary:
	var how: String = (e.known as Dictionary).get(loc, ["", "", 0.0])[0]
	var wrong := how == "wrong" and String(e.get("liar_name", "")) != ""
	return {"by": String(e.liar) if wrong else String(e.by), "name": String(e.liar_name) if wrong else String(e.name), "k": {"big": 1.6, "small": 0.5}.get(how, 1.0), "how": how}

## Your name in a place: {good, might, word, best: the deed most spoken of}.
static func fame(l: Life, loc: String) -> Dictionary:
	var good := 0.0
	var might := 0.0
	var best := {}
	var top := 0.0
	for e in all(l):
		if not (e.known as Dictionary).has(loc):
			continue
		var t := told(e, loc)
		if t.by != "me":
			continue
		var f := clampf(1.0 - (l.c.day - float(e.day)) / float(KEEP_DAYS.get(e.kind, 1800.0)), 0.0, 1.0) * float(t.k)
		good += float(e.good) * f
		might += float(e.might) * f
		if weight(e) * f > top:
			top = weight(e) * f
			best = e
	return {"good": good, "might": might, "word": word(good, might), "best": best}

static func word(good: float, might: float) -> String:
	if good <= -45.0:
		return "a demon" if might >= 25.0 else "a scoundrel"
	if good <= -14.0:
		return "feared" if might >= 25.0 else "a troublemaker"
	if good >= 45.0:
		return "a hero" if might >= 30.0 else "a benefactor"
	if good >= 12.0:
		return "a kind stranger"
	if might >= 55.0:
		return "famous"
	if might >= 18.0:
		return "promising"
	return "unknown"

## What people in a place talk about: the newest and heaviest first.
static func heard(l: Life, loc: String, most := 5) -> Array:
	var out := all(l).filter(func(e): return (e.known as Dictionary).has(loc))
	out.sort_custom(func(a, b): return weight(a) - (l.c.day - float(a.known[loc][2])) / 40.0 > weight(b) - (l.c.day - float(b.known[loc][2])) / 40.0)
	return out.slice(0, most)

## The road a story took to a place: ["Willow Ferry", "Qinghe City"].
static func way(e: Dictionary, loc: String) -> Array:
	var out := []
	var at := loc
	while at != "" and out.size() < 12:
		out.push_front(String(WorldMap.loc(at).get("name", at)))
		at = String((e.known as Dictionary).get(at, ["", "", 0.0])[1])
	return out
