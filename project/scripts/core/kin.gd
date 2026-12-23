class_name Kin
extends RefCounted
## DESIGN/40 §1 (L6): the family tree across all heirs, and the one question that stands before every romantic word, gesture,
## scene, wedding and night, for you and for everybody else: Kin.can_love(). Nothing else in the game may decide this.
## State: life.world.hero = "h1" (your id in the tree; the next heir gets a new one);
##   life.world.kin = {id: {f: father, m: mother, step: [ids], by: [who raised them], name, g, born}};
##   life.world.mates = {id: [everybody they ever loved]}, kept for ever;
##   life.world.young = [[teacher, pupil]]: taken as a disciple before the pupil was 18.
## "me" always means the hero who lives now.

const ADULT := 18.0
const NEAR := 4            # steps through a common ancestor that count as family: cousins are 2 + 2

static func me(l: Life) -> String:
	return String(l.world.get("hero", "h1"))

static func tree(l: Life) -> Dictionary:
	if not l.world.has("kin"):
		l.world["kin"] = {}
	return l.world.kin

static func real(l: Life, id: String) -> String:
	return me(l) if id == "me" else id

static func add(l: Life, id: String, father: String, mother: String, nm: String, g: String, born: float) -> void:
	tree(l)[id] = {"f": real(l, father) if father != "" else "", "m": real(l, mother) if mother != "" else "", "step": [], "by": [], "name": nm, "g": g, "born": born}
	_changed(l)

static func note(l: Life, id: String) -> Dictionary:
	var i := real(l, id)
	if not tree(l).has(i):
		var p := person(l, i)
		tree(l)[i] = {"f": "", "m": "", "step": [], "by": [], "name": p.get("name", ""), "g": p.get("g", ""), "born": p.get("born", 0.0)}
	return tree(l)[i]

## {name, g, age, alive} of the hero, a soul or a child; {} if nobody knows them.
static func person(l: Life, id: String) -> Dictionary:
	if id == "me" or id == me(l):
		return {"name": l.c.name, "g": l.c.gender, "born": l.c.birth_day, "age": l.c.age_years(), "alive": l.c.alive}
	var p := Souls.get_soul(l, id)
	if not p.is_empty():
		return {"name": p.name, "g": p.g, "born": p.born, "age": Souls.age(p, l.c.day), "alive": not p.has("died")}
	var k: Dictionary = (l.world.get("kids", {}) as Dictionary).get(id, {})
	if not k.is_empty():
		return {"name": k.name, "g": k.g, "born": k.born, "age": (l.c.day - float(k.born)) / Cultivation.DAYS_PER_YEAR, "alive": not k.has("died")}
	return {}

# ---------------------------------------------------------------- family
static func parents(l: Life, id: String, with_step := true) -> Array:
	var k: Dictionary = tree(l).get(real(l, id), {})
	if k.is_empty():
		return []
	var out := [k.f, k.m]
	if with_step:
		out.append_array(k.step)
		out.append_array(k.by)
	return out.filter(func(x): return String(x) != "")

static func children(l: Life, id: String) -> Array:
	var i := real(l, id)
	return tree(l).keys().filter(func(x): return tree(l)[x].f == i or tree(l)[x].m == i)

## Everybody above somebody, with the number of steps: {id: steps}. The person is in it with 0.
static func above(l: Life, id: String, most := NEAR) -> Dictionary:
	var out := {real(l, id): 0}
	var now := [real(l, id)]
	for n in range(1, most + 1):
		var next := []
		for x in now:
			for p in parents(l, x):
				if not out.has(p):
					out[p] = n
					next.append(p)
		now = next
	return out

## Blood, step and foster family up to cousins, and whoever was the husband, the wife or the lover of a parent or a child.
static func related(l: Life, a: String, b: String) -> bool:
	var key := "%s|%s" % [real(l, a), real(l, b)]
	if not is_same(_known_of, tree(l)) or _known_v != int(l.world.get("kin_v", 0)):
		_known = {}
		_known_of = tree(l)
		_known_v = int(l.world.get("kin_v", 0))
	if not _known.has(key):
		_known[key] = _related(l, a, b)
	return _known[key]

static var _known := {}        # answers, until the family tree changes (life.world.kin_v)
static var _known_of := {}
static var _known_v := -1

static func _changed(l: Life) -> void:
	l.world["kin_v"] = int(l.world.get("kin_v", 0)) + 1

static func _related(l: Life, a: String, b: String) -> bool:
	var x := above(l, a)
	var y := above(l, b)
	for id in x:
		if y.has(id) and int(x[id]) + int(y[id]) <= NEAR:
			return true
	# whoever one of them has loved is a parent, a grandparent, a child or a grandchild of the other
	for pair in [[a, b, y], [b, a, x]]:
		for z in mates(l, pair[0]):
			if (pair[2] as Dictionary).has(z) and int(pair[2][z]) > 0 or int(above(l, z).get(real(l, pair[1]), 0)) > 0:
				return true
	return false

## Were these two ever a couple? Kept for ever, also after a parting and after death.
static func loved(l: Life, a: String, b: String) -> bool:
	return mates(l, a).has(real(l, b))

static func mates(l: Life, id: String) -> Array:
	return (l.world.get("mates", {}) as Dictionary).get(real(l, id), [])

static func note_couple(l: Life, a: String, b: String) -> void:
	if not l.world.has("mates"):
		l.world["mates"] = {}
	for pair in [[real(l, a), real(l, b)], [real(l, b), real(l, a)]]:
		if not l.world.mates.has(pair[0]):
			l.world.mates[pair[0]] = []
		if not (l.world.mates[pair[0]] as Array).has(pair[1]):
			l.world.mates[pair[0]].append(pair[1])
	_changed(l)

## A new husband or wife becomes the step-parent of all children the other one has.
static func note_marriage(l: Life, a: String, b: String) -> void:
	note_couple(l, a, b)
	for pair in [[a, b], [b, a]]:
		for k in children(l, pair[0]):
			var t: Dictionary = tree(l)[k]
			if not real(l, pair[1]) in [t.f, t.m] and not (t.step as Array).has(real(l, pair[1])):
				t.step.append(real(l, pair[1]))
	_changed(l)

## Somebody raises a child that is not theirs.
static func note_raised(l: Life, child: String, by: String) -> void:
	note(l, child).by.append(real(l, by))
	_changed(l)

static func taught_young(l: Life, teacher: String, pupil: String) -> void:
	if not l.world.has("young"):
		l.world["young"] = []
	l.world.young.append([real(l, teacher), real(l, pupil)])

# ---------------------------------------------------------------- the question
## "" if a romance between these two is allowed at all, or the reason why it is not. Ask it before everything romantic.
static func can_love(l: Life, a: String, b: String) -> String:
	var i := real(l, a)
	var j := real(l, b)
	if i == j or i == "" or j == "":
		return "nobody"
	for id in [i, j]:   # only you and generated people: never the twelve, the four disciples of the story or the townsfolk
		if not id.left(1) in ["h", "c", "k"] or not id.substr(1).is_valid_int():
			return "not for them"
	var p := person(l, i)
	var q := person(l, j)
	if p.is_empty() or q.is_empty() or not p.alive or not q.alive:
		return "nobody"
	if float(p.age) < ADULT or float(q.age) < ADULT:
		return "too young"
	if p.g == q.g:
		return "not for them"
	if related(l, i, j):
		return "family"
	for t in l.world.get("young", []):
		if t[0] == i and t[1] == j or t[0] == j and t[1] == i:
			return "raised or taught as a child"
	return ""

static func allowed(l: Life, a: String, b: String) -> bool:
	return can_love(l, a, b) == ""

# ---------------------------------------------------------------- after a death
## The heir takes your place: a new id in the tree. What others remember about "me" is moved by Legacy.
static func next_hero(l: Life, id: String) -> void:
	l.world["hero"] = id

## Words for a family member: "daughter", "stepson", "grandfather" ... "" if not close.
static func word(l: Life, who: String, of: String) -> String:
	var i := real(l, who)
	var j := real(l, of)
	var g := String(person(l, i).get("g", tree(l).get(i, {}).get("g", "male"))) == "female"
	var mine: Dictionary = tree(l).get(j, {})
	var theirs: Dictionary = tree(l).get(i, {})
	if not mine.is_empty():
		if i in [mine.f, mine.m]:
			return "mother" if g else "father"
		if i in mine.step:
			return "stepmother" if g else "stepfather"
	if not theirs.is_empty():
		if j in [theirs.f, theirs.m]:
			return "daughter" if g else "son"
		if j in theirs.step:
			return "stepdaughter" if g else "stepson"
	if not mine.is_empty() and not theirs.is_empty():
		var own := [mine.f, mine.m].filter(func(x): return x != "" and x in [theirs.f, theirs.m])
		if own.size() == 2:
			return "sister" if g else "brother"
		if own.size() == 1:
			return "half-sister" if g else "half-brother"
	var up := above(l, j, 3)
	if int(up.get(i, 0)) == 2:
		return "grandmother" if g else "grandfather"
	var down := above(l, i, 3)
	if int(down.get(j, 0)) == 2:
		return "granddaughter" if g else "grandson"
	return "relative" if related(l, i, j) else ""
