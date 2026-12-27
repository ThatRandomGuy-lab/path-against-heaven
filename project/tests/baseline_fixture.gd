extends RefCounted
## Phase 1, section 1.0: fixed starting points for tests. Preload it: const Fix := preload("res://tests/baseline_fixture.gd").
## Every slot begins with "test", so no snapshot is written and no slot of the player is touched.
## A record holds: day, goal, timer, target, injury, realm, layer, progress, money, cause. null = does not apply.
const SLOT_A := "test_base_a"
const SLOT_B := "test_base_b"
const YEAR := Cultivation.DAYS_PER_YEAR

## A life in which everything random comes from the seed, the name and the birthday.
static func world(slot := SLOT_A, hero := "Lin Base", seed_val := 4101) -> Life:
	var r := RandomNumberGenerator.new()
	r.seed = seed_val
	var c := Cultivator.create(hero, "male", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	c.birth_day = c.day - 20.0 * YEAR   # Souls.dice() is made from the name and the birthday
	c.spirit_stones = 1000 + seed_val % 100
	var l := Life.start_new(c, seed_val, slot)
	Souls.state(l)
	return l

## The first healthy Qi Condensation cultivator from this layer on, by order of id.
static func _somebody(l: Life, least_layer: int) -> Dictionary:
	var all := Souls.living(l).filter(func(p): return int(p.realm) == 1 and int(p.layer) >= least_layer and float(p.inj) == 0.0)
	all.sort_custom(func(a, b): return int(String(a.id).substr(1)) < int(String(b.id).substr(1)))
	return all[0]

static func _healthy(l: Life, p: Dictionary, years: float) -> void:
	p.born = l.c.day - years * YEAR
	p.span = 1.0
	p.inj = 0.0
	p.fails = 0
	p.goal = {"id": "train", "why": "", "to": "", "left": 0}

## Somebody strong enough to come for you, with a blood feud.
static func rival(l: Life) -> Dictionary:
	var p := _somebody(l, 5)
	_healthy(l, p, 24.0)
	p.nat = [-40, 40, 0, 30, 0]
	p.stones = 500
	Bonds.remember(l, p, "harm", "me", "You broke an arm.", 4.0)
	return p

## Tenth Layer, full bar, money for the pill, and a nature that waits for the thirteenth.
static func patient(l: Life) -> Dictionary:
	var p := _somebody(l, 5)
	_healthy(l, p, 20.0)
	p.nat = [0, 70, 0, 0, 0]
	p.layer = 10
	p.prog = 1.0
	p.root = 2
	p.stones = 5000
	Bonds.ready(p)
	p.grudge = {}
	return p

## An adult disciple who can carry on.
static func successor(l: Life) -> Dictionary:
	var p := _somebody(l, 3)
	_healthy(l, p, 25.0)
	Bonds.ready(p)
	p.ties["me"] = "disciple"
	return p

static func record(p: Dictionary, day: float) -> Dictionary:
	var cause := {"from": "goal.why", "text": String(p.goal.why)}
	if p.has("died"):
		cause = {"from": "bio", "text": str((p.bio as Array).back())}
	return {"who": p.id, "day": day, "goal": p.goal.id, "timer": int(p.goal.left), "target": p.goal.to if String(p.goal.to) != "" else null,
		"injury": float(p.inj), "realm": int(p.realm), "layer": int(p.layer), "progress": float(p.prog), "money": int(p.stones), "cause": cause}

static func hero_record(l: Life, from: String, why: String) -> Dictionary:
	return {"who": l.c.name, "day": l.c.day, "goal": null, "timer": null, "target": null, "injury": l.c.injury_days, "realm": l.c.realm,
		"layer": l.c.layer, "progress": l.c.base, "money": l.c.spirit_stones, "cause": {"from": from, "text": why}}

## Lets months pass the way the game does it, and keeps a record of every month.
static func follow(l: Life, id: String, months: int) -> Array:
	var out := [record(Souls.get_soul(l, id), l.c.day)]
	for m in months:
		l.pass_time(30.0)
		var p := Souls.get_soul(l, id)
		if p.is_empty():
			break
		out.append(record(p, l.c.day))
		if p.has("died") or not l.c.alive:
			break
	return out

static func clean() -> void:
	if not DirAccess.dir_exists_absolute(SaveSystem.DIR):
		return
	for n in DirAccess.get_files_at(SaveSystem.DIR):
		if n.get_basename() in [SLOT_A, SLOT_B] and n.get_extension() in ["json", "bak", "tmp"]:
			DirAccess.remove_absolute(SaveSystem.DIR + n)
