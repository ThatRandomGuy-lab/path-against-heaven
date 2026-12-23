class_name Children
extends RefCounted
## DESIGN/40 §4 (L6): children take after both parents, grow up, and step into the world as adults. Until 18 a child is not a
## soul: it lives in its own list and nothing romantic can reach it (Kin.can_love says "too young", and Love only looks at
## souls). State: life.world.kids = {id: child}; a child has the same fields as a soul, plus f, m, care (0..100: how close it
## is to the hero's family), ups [what you chose].

const PREGNANT := 270.0
const GROWN := 18.0
const HEIR := 15.0
const MOST := 4             # children of one couple
## scenes of growing up: id -> age
const SCENES := {"child_word": 1.0, "child_question": 5.0, "child_sword": 8.0, "child_secret": 12.0, "child_road": 15.0}

static func all(l: Life) -> Dictionary:
	if not l.world.has("kids"):
		l.world["kids"] = {}
	return l.world.kids

static func age(l: Life, k: Dictionary) -> float:
	return (l.c.day - float(k.born)) / Cultivation.DAYS_PER_YEAR

static func mine(l: Life) -> Array:
	var me := Kin.me(l)
	return all(l).values().filter(func(k): return k.f == me or k.m == me)

## Your grown children, who are souls now.
static func grown(l: Life) -> Array:
	return Kin.children(l, "me").map(func(id): return Souls.get_soul(l, id)).filter(func(p): return not p.is_empty() and not p.has("died"))

# ---------------------------------------------------------------- a couple of others
static func maybe(l: Life, p: Dictionary, q: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	var m: Dictionary = p if p.g == "female" else q
	var f: Dictionary = q if p.g == "female" else p
	if r.randf() > 0.007 / maxf(1.0, int(m.realm)) or Kin.can_love(l, m.id, f.id) != "" or Souls.age(m, day) > Souls.lifespan(m) * 0.5:
		return
	if Kin.children(l, m.id).size() >= MOST or all(l).size() >= 60:
		return
	born(l, f.id, m.id, day, r)

# ---------------------------------------------------------------- yours
## The chance in a month that a child is on its way, when both of you want one.
static func hope(l: Life, p: Dictionary) -> float:
	if Love.bond(p) == "" or String(p.get("wish", "")) != "yes" or not l.world.get("wants_child", false) or not Kin.allowed(l, "me", p.id):
		return 0.0
	var mother_age := l.c.age_years() / l.c.lifespan() if l.c.gender == "female" else Souls.age(p, l.c.day) / Souls.lifespan(p)
	if mother_age > 0.5 or mine(l).filter(func(k): return p.id in [k.f, k.m]).size() >= MOST:
		return 0.0
	return 0.05 / maxf(1.0, float(maxi(l.c.realm, int(p.realm))) * 0.7)

static func month(l: Life, day: float, r: RandomNumberGenerator) -> void:
	for p in Love.partners(l):
		if not l.world.has("due") and (p.loc == l.c.location or l.c.caves.has(String(p.loc)) or Party.has(l, p.id)) and r.randf() < hope(l, p):
			l.world["due"] = {"day": day + PREGNANT, "with": p.id}
			l.news.append("There will be a child! %s takes your hand and lays it down very carefully." % p.name if l.c.gender == "male" else "You are going to have a child! %s has to sit down, and gets up again, and sits down again." % p.name)
	if l.world.has("due") and day >= float(l.world.due.day):
		var w := String(l.world.due.with)
		l.world.erase("due")
		if l.c.gender == "male" and (Souls.get_soul(l, w).is_empty() or Souls.get_soul(l, w).has("died")):   # mother and child
			l.news.append("With her a second small life has gone, before it had a name.")
			return
		var k := born(l, "me" if l.c.gender == "male" else w, w if l.c.gender == "male" else "me", day, r)
		if not k.is_empty():
			k.care = 60.0
			l.world["newborn"] = k.id   # child_birth: you give the name
	for id in all(l).keys():
		var k: Dictionary = all(l)[id]
		if Kin.me(l) in [k.f, k.m]:
			var near := String(k.loc) == l.c.location or l.c.caves.has(String(k.loc))
			k.care = clampf(float(k.care) + (0.15 if near else -0.35), 0.0, 100.0)
		if age(l, k) >= GROWN:
			_grow_up(l, k, day)

static func born(l: Life, father: String, mother: String, day: float, r: RandomNumberGenerator) -> Dictionary:
	if Kin.can_love(l, father, mother) != "" and not Kin.loved(l, father, mother):
		return {}
	var s: Dictionary = l.world.souls
	var id := "k%d" % int(s.next)
	s.next = int(s.next) + 1
	var a := _parent(l, father)
	var b := _parent(l, mother)
	var g := "female" if r.randf() < 0.5 else "male"
	var nat := []
	for i in 5:
		nat.append(clampi(roundi(lerpf(float(a.nat[i]), float(b.nat[i]), r.randf()) * 0.7 + r.randfn(0.0, 22.0)), -95, 95))
	var root := clampi(roundi((int(a.root) + int(b.root)) / 2.0 + r.randfn(0.0, 0.9)), 1, 5)
	var nm := CharNames.random(g, r, "")
	var home := l.c.location if "me" in [father, mother] else String(b.home)
	var k := {"id": id, "name": "%s %s" % [String(a.name).get_slice(" ", 0), nm.given], "g": g, "born": snappedf(day, 0.1), "span": snappedf(r.randf_range(0.92, 1.12), 0.01), "look": mix(a.look, b.look, g, r), "nat": nat, "root": root,
		"realm": 0, "layer": 0, "prog": 0.0, "loc": home, "home": home, "sect": "", "rank": "none", "inj": 0.0, "stones": 0, "goal": {"id": "train", "why": "", "to": "", "left": 0}, "fails": 0, "met": -1.0, "bonds": {}, "bio": [],
		"f": Kin.real(l, father), "m": Kin.real(l, mother), "care": 50.0, "ups": []}
	if "me" in [father, mother]:
		k["elements"] = _root_of(l, a, b, r)
	all(l)[id] = k
	Kin.add(l, id, father, mother, k.name, g, k.born)
	for pid in [father, mother]:
		if pid != "me":
			Souls._note(Souls.get_soul(l, pid), day, "had a %s, %s" % ["daughter" if g == "female" else "son", k.name])
	if not "me" in [father, mother]:
		Souls._tell(l, Souls.get_soul(l, mother), day, 7.0, "%s and %s have a %s: %s." % [a.name, b.name, "daughter" if g == "female" else "son", k.name])
	return k

static func _parent(l: Life, id: String) -> Dictionary:
	if id == "me":
		return {"name": l.c.name, "nat": Bonds.my_nature(l), "look": l.c.person(), "root": Talents.tier(l.c.root), "elements": l.c.root, "home": l.c.location}
	var p := Souls.get_soul(l, id)
	var out := p.duplicate()
	var r := Souls.dice(l, "root|" + id)
	out["elements"] = {"elements": {Party.element_of(p) if Party.element_of(p) in Talents.FIVE else Talents.FIVE[r.randi() % 5]: 60 + r.randi() % 30}, "fused": []}
	return out

## Hair, eyes, skin and body from both, with a little of its own. The face comes from the pool of its own gender.
static func mix(a: Dictionary, b: Dictionary, g: String, r: RandomNumberGenerator) -> Dictionary:
	var out := PersonLook.make(r, g, "village")
	var own: Dictionary = a if a.get("gender", "") == g else b
	out.skin = snappedf(clampf(lerpf(float(a.get("skin", 0.4)), float(b.get("skin", 0.4)), r.randf_range(0.2, 0.8)) + r.randfn(0.0, 0.03), 0.0, 1.0), 0.001)
	out.hair.col = String((a if r.randf() < 0.5 else b).get("hair", {}).get("col", out.hair.col))
	out.eyes.col = String((a if r.randf() < 0.5 else b).get("eyes", {}).get("col", out.eyes.col))
	if r.randf() < 0.6 and own.has("face"):   # her mother's face, his father's face
		out.face = own.face
	for s in out.body:
		var x := float((a.get("body", {}) as Dictionary).get(s, 0.0))
		var y := float((b.get("body", {}) as Dictionary).get(s, 0.0))
		out.body[s] = snappedf(clampf(lerpf(x, y, r.randf()) * 0.7 + r.randfn(0.0, 0.15), -1.0, 1.0), 0.001)
	for s in ["beard", "mark", "jewel"]:
		out[s] = ""
	return out

## A spiritual root between the parents: elements of both, a mutated one can be inherited.
static func _root_of(l: Life, a: Dictionary, b: Dictionary, r: RandomNumberGenerator) -> Dictionary:
	var pool := {}
	for x in [a, b]:
		var els: Dictionary = (x.elements as Dictionary).get("elements", {})
		for e in els:
			if r.randf() < 0.62:
				pool[e] = maxi(int(pool.get(e, 0)), clampi(int(els[e]) + r.randi_range(-12, 12), 5, 100))
	if pool.is_empty() or pool.size() > 5:
		return Talents.roll_root(r)
	var fused: Array = (a.elements as Dictionary).get("fused", []) if pool.keys().any(func(e): return not e in Talents.FIVE) else []
	return {"elements": pool, "fused": fused.duplicate()}

static func _grow_up(l: Life, k: Dictionary, day: float) -> void:
	all(l).erase(k.id)
	k.realm = 1
	k.layer = clampi(7 - int(k.root) + int(k.get("skill", 0)), 1, 9)
	var dad := Souls.get_soul(l, k.f)
	var mum := Souls.get_soul(l, k.m)
	var house := ""
	for x in [mum, dad]:
		if not x.is_empty() and String(x.get("sect", "")) != "":
			house = x.sect
	if Kin.me(l) in [k.f, k.m] and l.c.sect != "":
		house = l.c.sect
	k.sect = house if int(k.root) <= 4 else ""
	k.rank = Souls.rank_for(k.sect, 1, int(k.layer))
	if k.sect != "":
		k.home = Souls.SECTS[k.sect]
	k.loc = k.home
	k.prog = 0.2
	k.stones = 40
	for x in [dad, mum]:
		if not x.is_empty():
			k.bonds[x.id] = 70
			x.bonds[k.id] = 75
	l.world.souls.list[k.id] = k
	Souls._note(k, day, "grew up, and set out into the world")
	if Kin.me(l) in [k.f, k.m]:
		k.met = day
		Bonds.remember(l, k, "favour", "me", "You raised %s." % ("her" if k.g == "female" else "him"), (float(k.care) - 30.0) / 10.0, day)
		l.news.append("%s is eighteen today, and packs a bag. \"I will write,\" you hear, and the door is already open." % k.name)

# ---------------------------------------------------------------- growing up with you
## The next scene of a child of yours: [event, child] or [].
static func next_scene(l: Life) -> Array:
	if l.world.has("newborn") and all(l).has(l.world.newborn):
		return ["child_birth", all(l)[l.world.newborn]]
	for k in mine(l):
		for ev in SCENES:
			var a := age(l, k)
			if a >= float(SCENES[ev]) and a < float(SCENES[ev]) + 2.5 and not (k.ups as Array).any(func(u): return u[0] == ev):
				return [ev, k]
	return []

## What a choice in a scene does: nature, skill, closeness.
static func shape(k: Dictionary, what: String) -> void:
	match what:
		"love": k.care = minf(100.0, float(k.care) + 12.0)
		"cold": k.care = maxf(0.0, float(k.care) - 14.0)
		"skill": k["skill"] = int(k.get("skill", 0)) + 1
		_:
			for i in 5:
				if People.AXES[i] == what:
					k.nat[i] = clampi(int(k.nat[i]) + 22, -95, 95)
				elif People.OPPOSITE[People.AXES[i]] == what:
					k.nat[i] = clampi(int(k.nat[i]) - 22, -95, 95)

static func words(l: Life, k: Dictionary) -> String:
	var a := age(l, k)
	return "%s, %s" % [k.name, "newborn" if a < 1.0 else "%d year%s old" % [floori(a), "" if floori(a) == 1 else "s"]]
