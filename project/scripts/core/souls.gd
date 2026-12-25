class_name Souls
extends RefCounted
## DESIGN/34 (L4a): everybody who lives in the world. Cultivators live month by month: a goal with a reason, training,
## breakthroughs, journeys, wounds, old age, death; newcomers follow. The 12 written people (People) and the townsfolk
## (Town) are seen through the same functions. State in life.world.souls:
##   {start, m: months lived, next: number, list: {id: soul}, news: [[day, weight, text, id]], dead: n}
## A soul: {id, name, g, born, span, look, nat: [5], root, realm, layer, prog, loc, home, sect, rank, inj, stones, goal: {id, why, to, left},
##   fails, met, bonds: {id: n}, bio: [[day, text]], died}
## Every soul has its own dice (life, id, month), so that a life tells the same story again after loading.

const OLD_SECTS := {"Qingxu Sect": "qingxu_sect", "Xuanji Sect": "xuanji_sect", "Xuesha Sect": "xuesha_sect"}
static var SECTS := OLD_SECTS.duplicate()   # and those founded in this life (OwnSect.sync)
## [how many, realm, lowest layer, highest layer, youngest, oldest] (DESIGN/38: about 240 cultivators)
const START := [[17, 1, 1, 4, 18, 24], [15, 1, 5, 9, 19, 34], [10, 1, 10, 14, 26, 60], [8, 2, 0, 1, 42, 110], [4, 2, 2, 3, 80, 180], [4, 3, 0, 2, 140, 330]]
const WANDER := [[19, 1, 2, 7, 19, 40], [19, 1, 8, 14, 26, 70], [14, 2, 0, 1, 45, 130], [8, 2, 2, 3, 90, 200], [6, 3, 0, 2, 160, 400]]
const SECT_MIN := 56
const SECT_MAX := 63
const WANDER_MIN := 66
const LAYER_MONTHS := [0, 5, 8, 12, 17, 24]
const STAGE_MONTHS := [0, 50, 80, 125, 200, 320]
const REALM_SLOW := {2: 1.0, 3: 3.2, 4: 8.0}
const PILL := {1: 300, 2: 1500, 3: 6000}
const GREAT := {1: 0.17, 2: 0.11, 3: 0.08}
const GREAT_DEATH := {1: 0.2, 2: 0.22, 3: 0.28}
const ROOTS := [1, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5]
const NEWS_KEPT := 300
const MONTH := 30.0
## The six town traits in the five pairs of the persona.
const OF_TRAIT := {"kind": [60, 20, 30, -20, 30], "gruff": [10, -45, 45, 20, 10], "nosy": [0, -20, -25, 0, -10], "shy": [20, 40, 20, -60, 20], "merry": [25, -30, 10, 0, 15], "proud": [0, 20, 10, 70, 25]}
const SAFE := ["qinghe_city", "wanbao_city", "cloudmist_town"]

# ---------------------------------------------------------------- state
static func state(l: Life) -> Dictionary:
	if not l.world.has("souls"):
		l.world["souls"] = {"start": l.c.day, "m": 0, "next": 1, "list": {}, "news": [], "dead": 0}
		_first(l)
	OwnSect.sync(l)
	return l.world.souls

static func dice(l: Life, salt: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash("soul|%s|%.1f|%s" % [l.c.name, l.c.birth_day, salt])
	r.randf()   # neighbouring months have neighbouring hashes: the first throws would all be alike
	r.randf()
	return r

static func get_soul(l: Life, id: String) -> Dictionary:
	return (state(l).list as Dictionary).get(id, {})

static var _pay := {}         # what the sects pay this month
static var _at := {}
static var _learn := {}       # how much faster a sect learns (DESIGN/42)
static var _all := []          # everybody alive, kept until somebody comes, dies or is forgotten
static var _all_of := {}
static var _all_key := []

## Everybody alive, in the order they came into the story. Do not change this list: filter or duplicate it.
static func living(l: Life) -> Array:
	var s := state(l)
	var key := [int(s.next), int(s.dead), (s.list as Dictionary).size()]
	if not is_same(_all_of, s.list) or key != _all_key:
		_all = (s.list as Dictionary).values().filter(func(p): return not p.has("died"))
		_all_of = s.list
		_all_key = key
	return _all

## A loaded save may have its keys in another order: put everybody back in the order of their birth into the story.
static func in_order(l: Life) -> void:
	if not l.world.has("souls"):
		return
	var old: Dictionary = l.world.souls.list
	var ids := old.keys()
	ids.sort_custom(func(a, b): return int(String(a).substr(1)) < int(String(b).substr(1)))
	var all := {}
	for id in ids:
		all[id] = old[id]
	l.world.souls.list = all

static func _first(l: Life) -> void:
	for sect in SECTS.keys() + [""]:
		for row in (START if sect != "" else WANDER):
			for i in int(row[0]):
				var salt := "first|%s|%s|%d" % [sect, str(row), i]
				_add(l, salt, sect, row[1], dice(l, "layer" + salt).randi_range(row[2], row[3]), row[4], row[5], l.c.day)

static func _add(l: Life, salt: String, sect: String, realm: int, layer: int, from: float, to: float, day: float) -> Dictionary:
	var s: Dictionary = l.world.souls
	var r := dice(l, salt)
	var id := "c%d" % int(s.next)
	s.next = int(s.next) + 1
	var g := "female" if r.randf() < 0.5 else "male"
	var taken: Array = (s.list as Dictionary).values().map(func(p): return p.name)
	var nm := CharNames.random(g, r, l.c.name)
	while taken.has("%s %s" % [nm.surname, nm.given]):
		nm = CharNames.random(g, r, l.c.name)
	var nat := []
	for i in 5:
		nat.append(clampi(roundi(r.randfn(0.0, 42.0)), -95, 95))
	if sect == "Xuesha Sect":
		nat[0] = clampi(int(nat[0]) - 30, -95, 95)
	elif sect == "Qingxu Sect":
		nat[0] = clampi(int(nat[0]) + 20, -95, 95)
	var root: int = ROOTS[r.randi() % ROOTS.size()]
	if realm >= 2:   # who has come far had a better root
		root = maxi(1, root - (2 if realm >= 3 else 1))
	var home: String = SECTS.get(sect, "") if sect != "" else ["wanbao_city", "qinghe_city", "cloudmist_town", "hunters_camp", "willow_ferry"][r.randi() % 5]
	var p := {"id": id, "name": "%s %s" % [nm.surname, nm.given], "g": g, "born": snappedf(day - r.randf_range(from, to) * Cultivation.DAYS_PER_YEAR, 0.1),
		"span": snappedf(r.randf_range(0.9, 1.1), 0.01), "look": PersonLook.make(r, g, "village"), "nat": nat, "root": root, "realm": realm, "layer": layer,
		"prog": snappedf(r.randf_range(0.0, 0.9), 0.01), "loc": home, "home": home, "sect": sect, "rank": rank_for(sect, realm, layer), "inj": 0.0,
		"stones": int(r.randf_range(10, 60) * pow(realm, 2.2)), "goal": {"id": "train", "why": "", "to": "", "left": 0}, "fails": 0, "met": -1.0, "bonds": {}, "bio": []}
	s.list[id] = p
	return p

static func rank_for(sect: String, realm: int, layer: int) -> String:
	return "none" if sect == "" else "elder" if realm >= 3 else "inner" if realm == 2 else "outer" if layer >= 5 else "servant"

# ---------------------------------------------------------------- reading a soul
static func age(p: Dictionary, day: float) -> float:
	return (float(p.get("died", day)) - float(p.born)) / Cultivation.DAYS_PER_YEAR

static func lifespan(p: Dictionary) -> float:
	return Cultivation.lifespan(int(p.realm)) * float(p.span)

static func power(p: Dictionary) -> float:
	return int(p.realm) * 10.0 + (int(p.layer) * 0.6 if int(p.realm) <= 1 else int(p.layer) * 2.2)

## The realm everybody believes this person stands at (DESIGN/41: one of the companions hides hers).
static func shown(p: Dictionary) -> String:
	var r := Companions.seen_realm(p)
	return Cultivation.realm_label(int(r[0]), int(r[1]))

## The strongest side of somebody's nature: "calm", "ruthless" ...
static func leaning(p: Dictionary) -> String:
	var best := 0
	for i in 5:
		if absi(int(p.nat[i])) > absi(int(p.nat[best])):
			best = i
	var a: String = People.AXES[best]
	return a if int(p.nat[best]) >= 0 else People.OPPOSITE[a]

## The nature of anybody: a soul, one of the 12 (id "p:old_liu") or somebody of a town (their dictionary).
static func nature(p: Dictionary) -> Array:
	return p.nat if p.has("nat") else OF_TRAIT.get(String(p.get("trait", "")), [0, 0, 0, 0, 0])

static func layers(l: Life, p: Dictionary) -> Array:
	return Looks.member_layers(p.look, age(p, l.c.day), lifespan(p), p.sect, p.rank, String(p.name), int(p.realm) >= 2)

static func title(p: Dictionary) -> String:
	return ("Rogue cultivator" if p.sect == "" else "%s of the %s" % [String(Cultivation.RANKS.get(p.rank, "Elder")).capitalize() if p.rank != "elder" else "Elder", p.sect])

static func where(l: Life, loc: String) -> Array:
	return living(l).filter(func(p): return p.loc == loc)

## Who can be met here today: not those behind a closed door. In a full sect only some cross your way, those you know first.
const SEEN := 12
static func here(l: Life) -> Array:
	var out := where(l, l.c.location).filter(func(p): return not hidden(l, p))
	if out.size() <= SEEN:
		return out
	var d := floori(l.c.day / 3.0)
	out.sort_custom(func(a, b): return _near_you(a, d) > _near_you(b, d))
	return out.slice(0, SEEN)

static func _near_you(p: Dictionary, d: int) -> float:
	return (1.5 if float(p.met) >= 0.0 else 0.0) + (absi(hash("%s|%d" % [p.id, d])) % 1000) / 1000.0

static func hidden(l: Life, p: Dictionary) -> bool:
	if String(p.goal.id) in ["break", "live"]:
		return true
	return String(p.goal.id) == "train" and absi(hash("%s|%d" % [p.id, floori(l.c.day / 5.0)])) % 10 < 5

# ---------------------------------------------------------------- a month
static func month(l: Life) -> void:
	var s := state(l)
	s.m = int(s.m) + 1
	var day := minf(float(s.start) + float(s.m) * MONTH, l.c.day)
	Companions.ensure(l)
	GreatDays.month(l, day)
	for x in SECTS:
		_pay[x] = Sects.pay(l, x)
		_learn[x] = OwnSect.learn(l, x)
	_at = {}   # who is where when the month begins
	for p in living(l):
		if not _at.has(p.loc):
			_at[p.loc] = []
		_at[p.loc].append(p)
	for p in living(l).duplicate():
		_live(l, p, day, dice(l, "%s|%d" % [p.id, int(s.m)]))
	_meetings(l, day, dice(l, "meet|%d" % int(s.m)))
	Deeds.month(l, day, dice(l, "deeds|%d" % int(s.m)))
	Sects.month(l, day, dice(l, "sects|%d" % int(s.m)))
	Contest.month(l, day, dice(l, "contest|%d" % int(s.m)))
	Nature.month(l, dice(l, "nature|%d" % int(s.m)))
	Goods.month(l, day, dice(l, "goods|%d" % int(s.m)))
	Party.follow(l)
	Love.month(l, day, dice(l, "love|%d" % int(s.m)))
	Children.month(l, day, dice(l, "kids|%d" % int(s.m)))
	Afar.month(l, day, dice(l, "afar|%d" % int(s.m)))
	_newcomers(l, day, dice(l, "new|%d" % int(s.m)))
	_town(l, day)
	if float(l.world.get("shut", 0.0)) <= 0.0:   # you hear of great things at once, unless you sit behind a closed door
		for n in s.news:
			if float(n[0]) == snappedf(day, 0.1) and float(n[1]) >= 62.0:
				l.news.append(String(n[2]))
	if (s.news as Array).size() > NEWS_KEPT + 60:
		_forget_news(s)
	if int(s.m) % 12 == 0:
		Crowd.year(l, dice(l, "crowd|%d" % int(s.m)))
		if int(s.m) % 120 == 0:
			l.snapshot()
	OwnSect.month(l, day, dice(l, "own|%d" % int(s.m)))
	var ids: Array = (s.list as Dictionary).keys()
	for id in ids:   # the long dead are forgotten, unless you knew them
		var q: Dictionary = s.list[id]
		if q.has("died") and float(q.met) < 0.0 and day - float(q.died) > 5.0 * Cultivation.DAYS_PER_YEAR:
			s.list.erase(id)

## Of the older half the light news go first: after a hundred years the great names are still there.
static func _forget_news(s: Dictionary) -> void:
	var all: Array = s.news
	var half := all.size() / 2
	var w := all.slice(0, half).map(func(n): return float(n[1]))
	w.sort()
	var limit: float = w[mini(half - 1, all.size() - NEWS_KEPT)]
	s.news = all.slice(0, half).filter(func(n): return float(n[1]) > limit) + all.slice(half)

## What the world has counted so far; the recap shows the difference (DESIGN/38 §4).
static func count(l: Life) -> Dictionary:
	var s := state(l)
	return {"dead": int(s.dead), "came": int(s.next), "rose": int(s.get("rose", 0))}

static func sum_text(l: Life, before: Dictionary) -> String:
	var now := count(l)
	var parts := []
	for x in [["rose", "%d broke through to a new realm", "one broke through to a new realm"], ["dead", "%d died", "one died"], ["came", "%d new faces appeared", "one new face appeared"]]:
		var n := int(now[x[0]]) - int(before.get(x[0], now[x[0]]))
		if n > 0:
			parts.append(x[2] if n == 1 else x[1] % n)
	return "" if parts.is_empty() else "Of all the cultivators you could know by name, %s." % (", ".join(parts.slice(0, -1)) + " and " + parts[-1] if parts.size() > 1 else parts[0])

## Who shares a place gets to know each other, for better or worse: up to two meetings at each place in a month.
static func _meetings(l: Life, day: float, r: RandomNumberGenerator) -> void:
	var at := {}
	for p in living(l):
		if not at.has(p.loc):
			at[p.loc] = []
		at[p.loc].append(p)
	for loc in at:
		var there: Array = at[loc]
		for i in maxi(2, there.size() / 9):
			if there.size() < 2 or r.randf() > 0.4:
				continue
			var a: Dictionary = there[r.randi() % there.size()]
			var b: Dictionary = there[r.randi() % there.size()]
			if a.id != b.id and not a.has("died") and not b.has("died"):
				Bonds.meet(l, a, b, day, r)

static func _live(l: Life, p: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	if age(p, day) >= lifespan(p):
		_die(l, p, day, "old age")
		return
	var was := String(p.goal.id)
	if was == "with":   # DESIGN/39: on the road with you
		if Party.has(l, p.id):
			p.loc = l.c.location
			p.inj = maxf(0.0, float(p.inj) - MONTH)
			_train(p, 0.8)
			return
		p.goal.left = 0
	if was == "revenge" and p.goal.to == "me" and (float(p.inj) > 0.0 or String(Bonds.wants_revenge(l, p, day).get("who", "")) != "me"):
		p.goal.left = 0   # wounded, reconciled, or you have grown too strong: the hunt is over
	if int(p.goal.left) > 0:
		p.goal.left = int(p.goal.left) - 1
	else:
		_choose(l, p, day, r)
	if float(p.inj) > 0.0:
		p.inj = maxf(0.0, float(p.inj) - (MONTH * 2.0 if p.goal.id == "heal" else MONTH))
		if p.inj == 0.0 and was == "heal":
			_note(p, day, "recovered from %s wounds" % ("her" if p.g == "female" else "his"))
	match String(p.goal.id):
		"train": _train(p, float(_learn.get(p.sect, 1.0)))
		"task": OwnSect.work(l, p, r)
		"earn": p.stones = int(p.stones) + int(r.randf_range(8, 22) * pow(int(p.realm), 2.0))
		"break": _break(l, p, day, r, false)
		"live": _live_longer(l, p, day, r)
		"travel": _travel(l, p, day, r)
		"flee": _go(p, p.goal.to if p.goal.to != "" else SAFE[0])
		"befriend": _befriend(l, p, day, r)
		"revenge": _revenge(l, p, day, r)
	if p.has("died"):
		return
	if p.sect != "":   # the monthly allowance
		p.stones = int(p.stones) + roundi(float(Sects.PAY.get(p.rank, 0)) * float(_pay.get(p.sect, 1.0)))
	if not String(p.goal.id) in ["travel", "flee", "revenge"] and p.loc != p.home:
		_go(p, p.home)

## The goals with their urgency and their reason; the strongest wins.
static func wishes(l: Life, p: Dictionary, day: float) -> Array:
	var n: Array = p.nat
	var left := lifespan(p) - age(p, day)
	var out := []
	if float(p.inj) > 0.0:
		out.append(["heal", 60.0 + minf(float(p.inj) / 4.0, 35.0), "wounded"])
	if _danger(l, p.home) and int(p.realm) <= 1:
		out.append(["flee", 82.0 - int(n[3]) * 0.15, "home is in danger"])
	if left < lifespan(p) / 6.0 and int(p.realm) < 4:
		out.append(["live", 72.0 + (10.0 if left < lifespan(p) / 12.0 else 0.0), "the lifespan is running out"])
	var great := is_great(p)
	if float(p.prog) >= 1.0 and int(p.fails) < 3 or float(p.prog) >= 1.0 and not great:
		if not great:
			out.append(["break", 74.0, "the bar is full"])
		elif int(p.stones) >= int(PILL.get(int(p.realm), 0)) or p.get("pill", false):
			var patient := int(p.realm) == 1 and int(p.layer) < 10 + clampi(int(n[1]) / 20, 0, 4) and left > 30.0
			if patient:   # first the hidden layers above the tenth: no pill, no lightning
				out.append(["break", 74.0, "wants a deeper Foundation", "layer"])
			elif break_chance(p, false) > 0.0:
				out.append(["break", 78.0, "the pill is ready"])
		else:
			out.append(["earn", 66.0, "a pill for the next realm costs %d spirit stones" % PILL.get(int(p.realm), 0)])
	var foe := Bonds.wants_revenge(l, p, day)
	if not foe.is_empty() and float(p.inj) <= 0.0:
		out.append(["revenge", 58.0 + 12.0 * int(foe.lv) - int(n[1]) * 0.12 - int(n[0]) * 0.08, String(foe.why), foe.who])
	if int(p.stones) < 15 * int(p.realm):
		out.append(["earn", 52.0, "the purse is empty"])
	if float(p.prog) < 1.0:
		out.append(["train", 46.0 + int(n[3]) * 0.12 + int(n[1]) * 0.08, "wants to grow stronger"])
	out.append(["travel", 27.0 - int(n[4]) * 0.2 + (22.0 if int(p.fails) >= 3 else 0.0) + (10.0 if p.sect == "" else 0.0), "looks for a fated encounter" if int(p.fails) < 3 else "is stuck, and looks for a new way"])
	out.append(["befriend", 30.0 + int(n[4]) * 0.12 + int(n[0]) * 0.06, "does not want to be alone"])
	return out

static func is_great(p: Dictionary) -> bool:
	return int(p.layer) >= 10 if int(p.realm) == 1 else int(p.layer) >= 3

static func _choose(l: Life, p: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	var best := []
	var top := -1000.0
	for w in wishes(l, p, day):
		var v := float(w[1]) + r.randf_range(-15.0, 15.0) + (5.0 if w[0] == p.goal.id else 0.0)
		if v > top:
			top = v
			best = w
	var g := {"id": best[0], "why": best[2], "to": "", "left": 0}
	match String(best[0]):
		"travel":
			g.to = _somewhere(p, r)
			g.left = r.randi_range(0, 3)
		"flee":
			g.to = SAFE[r.randi() % SAFE.size()]
			g.left = 2
		"train": g.left = r.randi_range(1, 5)
		"heal": g.left = 0
		"revenge":
			g.to = best[3]
			g.left = 2 if g.to == "me" else 0
		"break": g.to = "layer" if best.size() > 3 else ""
	p.goal = g

static func _danger(l: Life, loc: String) -> bool:
	return World.burned(l, loc) or (World.raid_active(l) and loc in World.RAID_VILLAGES) or (World.tide_active(l) and String(WorldMap.loc(loc).get("region", "")) == "qinghe")

static func _go(p: Dictionary, loc: String) -> void:
	p.loc = loc

static func _somewhere(p: Dictionary, r: RandomNumberGenerator) -> String:
	var all := WorldMap.LOCATIONS.keys().filter(func(id): return id != p.home and not String(id) in SECTS.values() and id != "qinghe_outskirts")
	var near := all.filter(func(id): return WorldMap.LOCATIONS[id].get("region", "") == WorldMap.LOCATIONS[p.home].get("region", ""))
	var pool: Array = near if not near.is_empty() and r.randf() < 0.55 else all
	return pool[r.randi() % pool.size()]

# ---------------------------------------------------------------- the goals at work
static func months_for(p: Dictionary) -> float:
	var t := clampi(int(p.root), 1, 5)
	var k := 0.66 if p.get("star", false) else 1.0   # a genius of the generation (DESIGN/37 §4)
	return k * float(LAYER_MONTHS[t]) if int(p.realm) <= 1 else k * float(STAGE_MONTHS[t]) * float(REALM_SLOW.get(int(p.realm), 8.0))

static func _train(p: Dictionary, k: float) -> void:
	if int(p.realm) >= 4 and int(p.layer) >= 3:
		return
	p.prog = minf(1.0, snappedf(float(p.prog), 0.0001) + k * (0.6 if float(p.inj) > 0.0 else 1.0) / months_for(p))
	p.prog = snappedf(float(p.prog), 0.0001)

## The chance of a great breakthrough. Zero for some poor roots in high realms: they need luck, a star or somebody's help.
static func break_chance(p: Dictionary, forced: bool) -> float:
	var realm := int(p.realm)
	return clampf(float(GREAT.get(realm, 0.0)) + (3 - int(p.root)) * 0.07 + (0.03 * (int(p.layer) - 10) if realm == 1 else 0.0) - (0.15 if forced else 0.0) + float(p.get("luck", 0.0)) + (0.2 if p.get("star", false) else 0.0), 0.0, 1.0)

static func _break(l: Life, p: Dictionary, day: float, r: RandomNumberGenerator, forced: bool) -> void:
	var great: bool = is_great(p) and not (int(p.realm) == 1 and p.goal.id == "break" and String(p.goal.to) == "layer")
	if not great:
		if r.randf() < 0.82 - 0.05 * int(p.fails):
			_rise(l, p, day, false)
		else:
			p.prog = 0.6
			p.inj = snappedf(r.randf_range(20.0, 80.0), 0.1)
		return
	var realm := int(p.realm)
	if realm >= 4:
		return
	var ch := break_chance(p, forced)
	if ch <= 0.0:   # hopeless: nobody wastes a pill or their life on it
		return
	if p.get("pill", false):   # bought from you
		p.erase("pill")
	elif not forced:
		p.stones = maxi(0, int(p.stones) - int(PILL[realm]))
	if r.randf() < ch:
		_rise(l, p, day)
		return
	p.fails = int(p.fails) + 1
	if r.randf() < float(GREAT_DEATH[realm]) * (2.0 if forced else 1.0):
		_die(l, p, day, "a failed breakthrough to %s" % Cultivation.REALMS[realm + 1])
		return
	p.inj = snappedf(r.randf_range(120.0, 260.0), 0.1)
	p.prog = 0.5
	if r.randf() < 0.3 and int(p.layer) > 0:
		p.layer = int(p.layer) - 1
	_note(p, day, "failed to break through to %s, and was badly wounded" % Cultivation.REALMS[realm + 1])
	_tell(l, p, day, 14.0 + 8.0 * realm, SoulsText.pick(SoulsText.FAIL, p, day) % [p.name, Cultivation.REALMS[realm + 1]])

static func _rise(l: Life, p: Dictionary, day: float, great := true) -> void:
	great = great and is_great(p)
	p.prog = 0.0
	p.fails = 0
	if great:
		p.realm = int(p.realm) + 1
		p.layer = 0
	else:
		p.layer = int(p.layer) + 1
	var rank := rank_for(p.sect, int(p.realm), int(p.layer))
	var order := ["none", "servant", "outer", "inner", "elder"]
	if order.find(rank) < order.find(String(p.rank)) and p.sect != "":   # raised by you: nobody falls back by growing stronger
		rank = p.rank
	var label := Cultivation.realm_label(int(p.realm), int(p.layer))
	if great:
		Sects.praise(l, p.sect, 1.5 * int(p.realm))
		p["rose"] = day
		l.world.souls["rose"] = int(l.world.souls.get("rose", 0)) + 1
		p.erase("luck")
		_note(p, day, "broke through to %s at the age of %d" % [Cultivation.REALMS[int(p.realm)], floori(age(p, day))])
		Deeds.add(l, "rise", p.id, "", 0.0, 10.0 + 9.0 * int(p.realm), p.loc, day)["whom"] = Cultivation.REALMS[int(p.realm)]
		_tell(l, p, day, 26.0 + 22.0 * int(p.realm), SoulsText.pick(SoulsText.RISE, p, day) % [p.name, Cultivation.REALMS[int(p.realm)]])
	else:
		_tell(l, p, day, 3.0 + int(p.realm) * 4.0, "%s has reached %s." % [p.name, label])
	if rank != p.rank and p.sect != "":
		p.rank = rank
		_note(p, day, "became %s of the %s" % ["an elder" if rank == "elder" else Cultivation.rank_with_article(rank), p.sect])
		if rank == "elder":
			_tell(l, p, day, 60.0, "The %s has a new elder: %s." % [p.sect, p.name])

static func _live_longer(l: Life, p: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	if r.randf() < 0.012:
		p.span = float(p.span) + 0.12
		_note(p, day, "found a longevity fruit, and gained years")
		_tell(l, p, day, 26.0, "%s has found a longevity fruit, and has won back many years of life." % p.name)
	elif float(p.prog) >= 1.0 and r.randf() < 0.12:
		_break(l, p, day, r, true)
	else:
		_train(p, 1.2)

static func _travel(l: Life, p: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	_go(p, p.goal.to if p.goal.to != "" else p.home)
	var pl: Dictionary = WorldMap.loc(p.loc)
	var risk := 0.35 if String(pl.get("kind", "")) in ["town", "village", "city", "sect"] else 1.0
	var x := r.randf()
	if x < 0.006 * risk / maxf(1.0, int(p.realm) - 0.5):
		_die(l, p, day, "a fight at %s" % pl.get("name", "a far place"))
	elif x < 0.03 * risk + 0.004:
		p.goal.left = 0
		p.inj = snappedf(r.randf_range(30.0, 140.0), 0.1)
		_note(p, day, "was wounded at %s" % pl.get("name", "a far place"))
	elif x > 0.965:
		p.goal.left = 0   # one find is enough for a journey
		var k := r.randi() % 3
		if k == 0:
			var st := int(r.randf_range(60, 260) * pow(int(p.realm), 2.0))
			p.stones = int(p.stones) + st
			_note(p, day, "found a treasure at %s" % pl.get("name", "a far place"))
			_tell(l, p, day, 11.0, "%s has found a treasure at %s. People speak of %d spirit stones." % [p.name, pl.get("name", "a far place"), st])
		elif k == 1:
			p.prog = minf(1.0, float(p.prog) + 0.5)
			p.fails = maxi(0, int(p.fails) - 1)
			_note(p, day, "had an insight at %s" % pl.get("name", "a far place"))
		else:
			_befriend(l, p, day, r)

## They go to the one they hate. If that is you, they wait for you: an event comes to your door (L4c).
static func _revenge(l: Life, p: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	var who := String(p.goal.to)
	if who == "me":   # two months more, then they think again (the hunt can be chosen anew)
		_go(p, l.c.location if r.randf() < 0.6 else p.home)
		if Bonds.grudge(p, "me", day) < 3 and r.randf() < 0.35:
			Deeds.add(l, "insult", "me", p.id, -7.0, 0.0, p.loc, day)   # speaks ill of you
		return
	var q := get_soul(l, who)
	if q.is_empty() or q.has("died"):
		return
	_go(p, q.loc)
	Bonds.duel(l, p, q, day, r)

static func _befriend(l: Life, p: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	var near: Array = _at.get(p.loc, []).filter(func(q): return q.id != p.id and q.loc == p.loc and not q.has("died") and absi(int(q.realm) - int(p.realm)) <= 1)
	if near.is_empty():
		return
	var q: Dictionary = near[r.randi() % near.size()]
	var dear := near.filter(func(x): return int(p.bonds.get(x.id, 0)) > 0)   # one goes back to those one likes
	if not dear.is_empty() and r.randf() < 0.75:
		q = dear.reduce(func(a, b): return a if int(p.bonds[a.id]) >= int(p.bonds[b.id]) else b)
	elif r.randf() < 0.4:
		Bonds.meet(l, p, q, day, r)
		return
	var fit := 0.0
	for i in 5:
		fit += 1.0 - absf(int(p.nat[i]) - int(q.nat[i])) / 90.0
	var n := roundi(4.0 + fit * 2.0 + r.randf_range(-3.0, 3.0))
	for pair in [[p, q], [q, p]]:
		var old := int(pair[0].bonds.get(pair[1].id, 0))
		pair[0].bonds[pair[1].id] = clampi(old + n, -100, 100)
		if old < 50 and old + n >= 50:
			Bonds.ready(pair[0])
			pair[0].ties[pair[1].id] = "friend"
			_note(pair[0], day, "became a close friend of %s" % pair[1].name)

static func _die(l: Life, p: Dictionary, day: float, how: String) -> void:
	if p.has("fix") and how != "old age" and how != "your hand":   # DESIGN/41: the two companions do not die by chance
		p.inj = 300.0
		_note(p, day, "came back from the dead more than from the road")
		return
	p["died"] = day
	p["how"] = how
	l.world.souls.dead = int(l.world.souls.dead) + 1
	Sects.praise(l, p.sect, -0.5 * int(p.realm))
	_note(p, day, "died of %s at the age of %d, at %s" % [how, floori(age(p, day)), Cultivation.realm_label(int(p.realm), int(p.layer))])
	var line: String = SoulsText.pick(SoulsText.OLD_AGE if how == "old age" else SoulsText.DEATH, p, day)
	_tell(l, p, day, 18.0 + 24.0 * int(p.realm), line % ([p.name, floori(age(p, day))] if how == "old age" else [p.name, how]))
	for q in living(l):
		if int(q.bonds.get(p.id, 0)) >= 50:
			_note(q, day, "lost a close friend, %s" % p.name)

# ---------------------------------------------------------------- newcomers and the towns
static func _newcomers(l: Life, day: float, r: RandomNumberGenerator) -> void:
	var m := int(l.world.souls.m)
	if m % 12 == 2:   # spring: the gates of the sects open
		for sect in SECTS:
			var n := living(l).filter(func(p): return p.sect == sect).size()
			var rich := Sects.mood(l, sect)
			var led: bool = (Sects.state(l)[sect] as Dictionary).has("build")   # DESIGN/42: run by decisions
			var plan: Array = OwnSect.spring(l, sect, n, r) if led else []
			var want := clampi(SECT_MIN - n, 0, 5) + (r.randi_range(1, 2) if n < SECT_MAX + (8 if rich == "rich" else 0) and r.randf() < {"rich": 0.7, "poor": 0.0, "steady": 0.4}[rich] else 0)
			if led:
				want = plan[0]
			var names := []
			for i in want:
				var q := _add(l, "in|%d|%s|%d" % [m, sect, i], sect, 1, r.randi_range(1, 4), 18.0, 21.9, day)
				if led:
					q.root = 1 + r.randi() % 2 if i < int(plan[2]) else mini(int(q.root), int(plan[1]))
				_note(q, day, "entered the %s" % sect)
				names.append(q.name)
			if not names.is_empty():
				_push(l, day, 9.0 * (1.6 if sect == l.c.sect else 0.6), "The %s has taken in new disciples: %s." % [sect, ", ".join(names)], "")
	if living(l).filter(func(p): return p.sect == "").size() < WANDER_MIN and r.randf() < 0.6:
		var q := _add(l, "w|%d" % m, "", 1, r.randi_range(3, 11), 19.0, 45.0, day)
		_note(q, day, "came to %s from far away" % WorldMap.loc(q.home).get("name", "this land"))

static func _town(l: Life, day: float) -> void:
	var s: Dictionary = l.world.souls
	if not s.has("gen"):
		s["gen"] = {}
	for loc in Town.TOWNS:
		for p in Town.folk(l, loc):
			var k := "%s|%s" % [loc, p.role]
			if s.gen.has(k) and int(s.gen[k][0]) != int(p.gen):
				_push(l, day, 12.0 * (2.2 if bool(s.gen[k][2]) else 0.6) * (1.3 if l.c.location == loc else 1.0), "%s of %s has died of old age. %s now does the work: %s." % [
					s.gen[k][1], WorldMap.loc(loc).get("name", ""), p.name, Town.job(p).to_lower()], "")
			s.gen[k] = [int(p.gen), p.name, float(p.met) >= 0.0]

# ---------------------------------------------------------------- what is told
static func _note(p: Dictionary, day: float, text: String) -> void:
	p.bio.append([snappedf(day, 0.1), text])
	while p.bio.size() > 24:
		p.bio.remove_at(1)

static func _tell(l: Life, p: Dictionary, day: float, weight: float, text: String) -> void:
	var w := weight * (1.9 if float(p.met) >= 0.0 else 1.0) * (1.5 if p.sect != "" and p.sect == l.c.sect else 1.0)
	if String(WorldMap.loc(p.home).get("region", "")) != String(l.here().get("region", "")):
		w *= 0.75
	_push(l, day, w, text, p.id)

static func _push(l: Life, day: float, w: float, text: String, id: String) -> void:
	l.world.souls.news.append([snappedf(day, 0.1), snappedf(w, 0.1), text, id])
	if w >= Annals.LEAST:
		Annals.write(l, day, w, text)

## What has happened since a day: the weightiest first. Small things about strangers are left out.
static func recap(l: Life, since: float, least := 9.0) -> Array:
	var out: Array = (state(l).news as Array).filter(func(n): return float(n[0]) > since and float(n[1]) >= least)
	out.sort_custom(func(a, b): return float(a[1]) > float(b[1]) if a[1] != b[1] else float(a[0]) < float(b[0]))
	return out

## You greet somebody.
static func meet(l: Life, p: Dictionary) -> Array:
	var first := float(p.met) < 0.0
	p.met = l.c.day
	return SoulsText.talk(l, p, first)
