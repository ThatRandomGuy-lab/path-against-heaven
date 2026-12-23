class_name Legacy
extends RefCounted
## DESIGN/40 §5 (L6): the world goes on when you die, and so do you: as your child, your disciple, or a stranger who finds
## your grave twenty years later. The same people, sects and grudges stay; what they remember about the dead hero is moved to
## the hero's own name in the tree. State: life.world.heroes = [{id, name, g, born, died, how, realm, sect}], graves
## {hero id: {manual, gear, loc}}, heir {how, of, day}.

const YEARS_LATER := 20.0

static func heroes(l: Life) -> Array:
	return l.world.get("heroes", [])

static func hero_name(l: Life, id: String) -> String:
	for h in heroes(l):
		if h.id == id:
			return h.name
	return ""

# ---------------------------------------------------------------- who can go on
static func heirs(l: Life) -> Array:
	var out := []
	for k in Children.mine(l):
		out.append({"how": "child", "id": k.id, "p": k, "age": Children.age(l, k)})
	for p in Children.grown(l):
		out.append({"how": "child", "id": p.id, "p": p, "age": Souls.age(p, l.c.day)})
	for p in Souls.living(l):
		if String((p.get("ties", {}) as Dictionary).get("me", "")) == "disciple" and not out.any(func(x): return x.id == p.id):
			out.append({"how": "pupil", "id": p.id, "p": p, "age": Souls.age(p, l.c.day)})
	out.sort_custom(func(a, b): return (a.how == "child" and b.how != "child") if a.how != b.how else float(a.age) > float(b.age))
	return out

static func words(l: Life, h: Dictionary) -> String:
	var p: Dictionary = h.p
	var what := Kin.word(l, h.id, "me") if h.how == "child" else "disciple"
	return "%s, your %s, %d%s" % [p.name, what, floori(float(h.age)), " · " + Cultivation.realm_label(int(p.realm), int(p.layer)) if int(p.realm) > 0 else ""] + (" (the years pass until %s is fifteen)" % ("she" if p.g == "female" else "he") if float(h.age) < Children.HEIR else "")

# ---------------------------------------------------------------- going on
## You are your child or your disciple now. The same Life goes on. Returns false if that person cannot be found.
static func go_on(l: Life, how: String, id: String) -> bool:
	var p: Dictionary = Children.all(l).get(id, Souls.get_soul(l, id))
	if p.is_empty() or p.has("died") or l.c.alive:
		return false
	var old := l.c
	var was := _bury(l)
	var r := Souls.dice(l, "heir|" + id)
	var c := _become(l, p, r)
	(Children.all(l) as Dictionary).erase(id)
	(l.world.souls.list as Dictionary).erase(id)
	_move_memories(l, was, how, id)
	Kin.next_hero(l, id)
	l.c = c
	_inherit(l, old, how, r)
	l.world["heir"] = {"how": how, "of": was, "day": c.day}
	_clean(l)
	while c.age_years() < Children.HEIR and c.alive:   # the family raises the child
		l.pass_time(30.0, false)
	c.add_log("%s died. You are %s, and the road goes on." % [old.name, c.name], true)
	c.flags["recruit_done"] = true
	if Looks.adult(c.age_years()):
		c.flags["came_of_age"] = true
	l.news.clear()
	l.autosave()
	return true

## Somebody new, made on the creation screen, finds the grave twenty years later.
static func as_stranger(l: Life, c: Cultivator) -> void:
	var old := l.c
	var was := _bury(l)
	var years := YEARS_LATER * Cultivation.DAYS_PER_YEAR
	for m in int(years / 30.0):   # the world lives on alone
		old.day += 30.0
		l.world["alone"] = true
		l._world_month()
	l.world.erase("alone")
	var young := c.age_years()
	c.day = old.day
	c.birth_day = c.day - young * Cultivation.DAYS_PER_YEAR
	_move_memories(l, was, "stranger", "")
	l.world["heroes_n"] = int(l.world.get("heroes_n", 1)) + 1
	Kin.next_hero(l, "h%d" % int(l.world.heroes_n))
	l.c = c
	l.news.clear()
	_inherit(l, old, "stranger", Souls.dice(l, "stranger"))
	l.world["heir"] = {"how": "stranger", "of": was, "day": c.day}
	_clean(l)
	c.add_log("Found an old grave, and in it more than bones: the legacy of %s." % old.name, true)
	l.autosave()

static func _bury(l: Life) -> String:
	var c := l.c
	var id := Kin.me(l)
	if not l.world.has("heroes"):
		l.world["heroes"] = []
	l.world.heroes.append({"id": id, "name": c.name, "g": c.gender, "born": c.birth_day, "died": c.day, "how": c.cause_of_death, "realm": c.label(), "sect": c.sect, "loc": c.location})
	var n := Kin.note(l, id)
	n.name = c.name
	n.g = c.gender
	n.born = c.birth_day
	Annals.write(l, c.day, 99.0, "%s is dead, at the age of %d, at %s. It was %s." % [c.name, floori(c.age_years()), c.label(), c.cause_of_death])
	return id

## The person's own body, look, root and rank become the hero's.
static func _become(l: Life, p: Dictionary, r: RandomNumberGenerator) -> Cultivator:
	var root: Dictionary = p.get("elements", {})
	if root.is_empty():
		root = Talents.roll_root(r)
		for i in 40:
			if Talents.tier(root) == int(p.root):
				break
			root = Talents.roll_root(r)
	var home := String(p.home) if Cultivation.HOMES.has(String(p.home)) else "willow_ferry"
	var c := Cultivator.create(p.name, p.g, home, root, l.c.root_mode, l.c.difficulty, l.c.death_mode, r, {"look": p.look})
	c.day = l.c.day
	c.birth_day = float(p.born)
	c.look = PersonLook.tidy(p.look, p.g, c.age_years())
	c.realm = maxi(1, int(p.realm))
	c.layer = maxi(1, int(p.layer)) if c.realm == 1 else int(p.layer)
	if c.realm >= 2:
		c.foundation = 2
		c.foundation_score = 10.0
	if c.realm >= 3 and "core" in c:
		c.set("core", 5)
	c.base = 0.0
	c.sect = p.sect
	c.rank = p.rank if p.rank != "elder" else "core"
	c.location = p.loc if WorldMap.LOCATIONS.has(String(p.loc)) else home
	c.log.clear()
	c.chronicle.clear()
	c.contribution = 0
	return c

## What comes with you: DESIGN/40 §5.
static func _inherit(l: Life, old: Cultivator, how: String, r: RandomNumberGenerator) -> void:
	var c := l.c
	var share: float = {"child": 0.5, "pupil": 0.33, "stranger": 0.0}[how]
	c.spirit_stones += roundi(old.spirit_stones * share)
	c.seed_mult = maxf(c.seed_mult, old.seed_mult * {"child": 0.85, "pupil": 0.8, "stranger": 0.7}[how]) if Story.has_gem(l) else c.seed_mult
	var made: Dictionary = l.world.get("forged", {})
	var own: Array = old.gear.keys().filter(func(id): return made.has(id))
	own.sort_custom(func(a, b): return int(Gear.item(a).get("price", 0)) > int(Gear.item(b).get("price", 0)))
	var rest: Array = old.gear.keys().filter(func(id): return not made.has(id))
	rest.sort_custom(func(a, b): return int(Gear.item(a).get("price", 0)) > int(Gear.item(b).get("price", 0)))
	var get: Array = own + rest if how == "child" else (own + rest).slice(0, 1)
	for id in get:
		c.gear[id] = int(old.gear[id]) if how == "child" else 1
	for id in get.slice(0, 6):
		l.equip(id)
	if how == "child":
		for loc in old.caves:
			if String(old.caves[loc].kind) == "own":
				c.caves[loc] = (old.caves[loc] as Dictionary).duplicate()
		for bag in [["items", 0.5], ["materials", 1.0], ["combat_items", 0.5]]:
			for id in old.get(bag[0]):
				var n := floori(int(old.get(bag[0])[id]) * float(bag[1]))
				if n > 0:
					c.get(bag[0])[id] = int(c.get(bag[0]).get(id, 0)) + n
	var arts := old.manuals.duplicate(true)
	arts.sort_custom(func(a, b): return ["mortal", "spirit", "earth", "heaven", "jiuchong"].find(String(a.get("grade", ""))) > ["mortal", "spirit", "earth", "heaven", "jiuchong"].find(String(b.get("grade", ""))))
	if not arts.is_empty() and not c.manuals.any(func(m): return m.get("name", "") == arts[0].get("name", "")):
		arts[0]["mastery"] = 2
		c.manuals.append(arts[0])
	if how != "stranger" and old.flags.has("craft"):   # the recipes in the old book, not the skill of the hands
		Craft.data(c).known = (old.flags.craft.known as Dictionary).duplicate()
		for x in (old.flags.craft.xp as Dictionary):
			Craft.data(c).xp[x] = float(old.flags.craft.xp[x]) * 0.1

# ---------------------------------------------------------------- what others remember
static func _move_memories(l: Life, was: String, how: String, id: String) -> void:
	var dead := hero_name(l, was)
	var k: float = {"child": 0.75, "pupil": 0.45, "stranger": 0.0}[how]
	for p in (l.world.souls.list as Dictionary).values():
		Bonds.ready(p)
		var op := 0.0   # what they thought of the dead one, without the first impression
		for m in p.mem:
			if m[2] == "me":
				op += float(m[3])
				m[2] = was
				m[4] = _named(String(m[4]), dead)
		for d in ["ties", "grudge", "heart", "love"]:
			if p.has(d) and (p[d] as Dictionary).has("me"):
				p[d][was] = p[d]["me"]
				p[d].erase("me")
		if (p.get("love", {}) as Dictionary).has(was):
			p.love.erase(was)
			Souls._note(p, l.c.day, "buried %s" % dead)
		for d in ["walk_day", "present_day", "dual_day", "no_until", "wish", "knows", "asks", "bet", "loan", "watch", "went", "spar_day", "gift_day", "side_day"]:
			p.erase(d)
		p.met = -1.0
		if id != "":   # what they think of the heir
			for m in p.mem:
				if m[2] == id:
					m[2] = "me"
			for d in ["ties", "grudge"]:
				if (p[d] as Dictionary).has(id):
					p[d]["me"] = p[d][id]
					p[d].erase(id)
			var b := int(p.bonds.get(id, 0))
			p.bonds.erase(id)
			if b != 0:
				p.met = l.c.day
				p.mem.append([l.c.day, "respect" if b > 0 else "slander", "me", b * 0.6, "You have known each other for a long time."])
		if k > 0.0 and op >= 15.0:
			p.mem.append([l.c.day, "favour", "me", snappedf(op * 0.4, 0.1), "You are the %s of %s." % [_role(l, how, id), dead]])
		if k > 0.0 and (p.grudge as Dictionary).has(was) and not (p.grudge as Dictionary).has("me"):
			var g: Dictionary = p.grudge[was]
			p.grudge["me"] = {"n": snappedf(float(g.n) * k, 0.1), "day": l.c.day, "why": "You are the %s of %s. %s" % [_role(l, how, id), dead, _named(String(g.why), dead)]}
	for e in Deeds.all(l):
		for f in ["by", "to", "liar"]:
			if String(e.get(f, "")) == "me":
				e[f] = was

## "You broke an arm." -> "Lin Mo broke an arm."; "You are the son of A. A broke an arm." -> the older story stays, without "you".
static func _named(why: String, dead: String) -> String:
	var t := why
	if t.begins_with("You are the "):
		t = t.substr(t.find(". ") + 2) if t.contains(". ") else ""
	t = t.replace("You have ", dead + " has ").replace("You were ", dead + " was ").replace("You are ", dead + " is ").replace("You ", dead + " ").replace("Your ", dead + "'s ")
	return t.replace(" your ", " " + dead + "'s ").replace(" you ", " " + dead + " ").replace(" you.", " " + dead + ".")

static func _role(l: Life, how: String, id: String) -> String:
	var g := String(Kin.tree(l).get(id, {}).get("g", ""))
	return "disciple" if how == "pupil" else "daughter" if g == "female" else "son"

## Things that belonged to the dead hero's days and not to the world.
static func _clean(l: Life) -> void:
	var led := OwnSect.lead(l)   # DESIGN/42 §5: a grown child of the house may keep the seat, if the elders accept it
	if led != "":
		var s: Dictionary = Sects.state(l)[led]
		if l.world.get("heir", {}).get("how", "") == "child" and l.c.sect == led and l.c.realm >= 2 and float(s.get("loyal", 0.0)) >= 45.0:
			l.c.rank = "master"
		else:
			s.head = "gone"
			l.world.erase("lead")
	for k in ["party", "soul_ev", "soul_foe", "mercy", "pending_event", "spoils", "due", "newborn", "wants_child", "voice", "new_seat", "sponsor", "post", "heads", "shut", "my_sales", "angry_foes", "arcs"]:
		l.world.erase(k)
	if l.world.has("contest"):
		l.world.contest.me = false
		l.world.contest.out = true
		l.world.contest.foe = ""
	if l.world.has("missions"):
		l.world.missions["active"] = []
	Craft.sync(l)
