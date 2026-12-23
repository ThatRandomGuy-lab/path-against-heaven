class_name Companions
extends RefCounted
## DESIGN/41 §5 (L7): Hua Yeying and Ye Wuhen are souls like all others, with a fixed name, face and nature (`fix`: "hua", "ye").
## Memory, rumours, party, letters, love and family work with them as with everybody; Kin.can_love decides as for everybody.
## They do not die by chance, and nobody in the world courts them: their story waits for you.
## State: life.world.routes = {hua: scenes played, ye: ...}, life.world.route_day = {hua: day of the last scene}.

const WHO := {
	"hua": {"name": "Hua Yeying", "g": "female", "age": 31.0, "realm": 3, "layer": 0, "mask": [2, 3], "home": "wanbao_city", "nat": [15, 25, -55, 30, -20], "root": 2, "stones": 9000,
		"look": {"hair": "high_bun", "hair_col": "2a2230", "eye_col": "7a4f86", "skin": 0.2, "face": "proud", "robe": "inner", "robe_col": "b89ad0"}},
	"ye": {"name": "Ye Wuhen", "g": "male", "age": 35.0, "realm": 2, "layer": 3, "mask": [], "home": "wanbao_city", "nat": [-20, 55, -10, 5, 45], "root": 2, "stones": 3000,
		"look": {"hair": "long_loose", "hair_col": "1c1b22", "eye_col": "6f7f90", "skin": 0.28, "face": "sharp", "robe": "disciple", "robe_col": "55586a"}},
}
## Per scene: [least opinion, days since the last scene, where: "near" (they are where you are) or "comes" (they come to you), least realm]
const STEPS := {
	"hua": [[-100, 0, "near", 1], [-20, 30, "near", 1], [5, 60, "near", 1], [12, 90, "comes", 2], [20, 60, "near", 2], [28, 90, "near", 2], [35, 60, "comes", 2], [40, 120, "near", 2], [45, 90, "near", 2], [50, 60, "near", 2]],
	"ye": [[-100, 0, "comes", 1], [-100, 40, "comes", 1], [-20, 60, "near", 1], [5, 90, "comes", 2], [15, 60, "comes", 2], [25, 90, "near", 2], [32, 90, "comes", 2], [40, 120, "comes", 2], [45, 60, "near", 2], [50, 60, "near", 2]],
}

static func get_one(l: Life, who: String) -> Dictionary:
	for p in Souls.living(l):
		if String(p.get("fix", "")) == who:
			return p
	return {}

## Put them into the world, once. In old saves they arrive in the next month.
static func ensure(l: Life) -> void:
	if l.world.has("routes"):
		return
	l.world["routes"] = {"hua": 0, "ye": 0}
	l.world["route_day"] = {}
	for who in WHO:
		var w: Dictionary = WHO[who]
		var p := Souls._add(l, "fix|" + who, "", int(w.realm), int(w.layer), float(w.age), float(w.age) + 0.5, l.c.day)
		p.name = w.name
		p.g = w.g
		p.born = snappedf(l.c.day - float(w.age) * Cultivation.DAYS_PER_YEAR, 0.1)
		p.home = w.home
		p.loc = w.home
		p.nat = (w.nat as Array).duplicate()
		p.root = int(w.root)
		p.stones = int(w.stones)
		p.look = _look(w, l)
		p["fix"] = who
		if not (w.mask as Array).is_empty():
			p["mask"] = w.mask

static func _look(w: Dictionary, l: Life) -> Dictionary:
	var out := PersonLook.make(Souls.dice(l, "look|" + String(w.name)), w.g, w.look.robe)
	out.hair = {"id": w.look.hair, "col": w.look.hair_col}
	out.face = w.look.face
	out.eyes.col = w.look.eye_col
	out.skin = w.look.skin
	out.robe = {"id": w.look.robe, "col": w.look.robe_col}
	for s in ["beard", "mark", "jewel"]:
		out[s] = ""
	return out

static func is_fixed(p: Dictionary) -> bool:
	return p.has("fix")

## What others believe about somebody's realm: Hua Yeying hides hers until she tells you.
static func seen_realm(p: Dictionary) -> Array:
	return p.mask if p.has("mask") else [int(p.realm), int(p.layer)]

## The next scene of a route that could play now: [event, soul] or [].
static func next_scene(l: Life) -> Array:
	if not l.world.has("routes"):
		return []
	for who in WHO:
		var n := int(l.world.routes[who])
		if n >= (STEPS[who] as Array).size():
			continue
		var p := get_one(l, who)
		if p.is_empty() or who == "ye" and l.c.age_years() < Kin.ADULT:   # nobody sends an assassin after a child
			continue
		var s: Array = STEPS[who][n]
		if n > 0 and l.c.day - float(l.world.route_day.get(who, -1000.0)) < float(s[1]) or l.c.realm < int(s[3]) or n > 0 and Bonds.opinion(l, p) < float(s[0]):
			continue
		if s[2] == "near" and p.loc != l.c.location and not Party.has(l, p.id):
			continue
		if who == "ye" and n == 0 and Deeds.fame(l, "wanbao_city").word == "unknown" and l.c.realm < 2:   # first somebody must have noticed you
			continue
		return ["%s_%d" % [who, n + 1], p]
	return []

static func played(l: Life, ev: String) -> void:
	var who := ev.get_slice("_", 0)
	if WHO.has(who):
		l.world.routes[who] = maxi(int(l.world.routes[who]), int(ev.get_slice("_", 1)))
		l.world.route_day[who] = l.c.day

static func done(l: Life, who: String) -> bool:
	return int((l.world.get("routes", {}) as Dictionary).get(who, 0)) >= (STEPS[who] as Array).size()
