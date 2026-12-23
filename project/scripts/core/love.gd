class_name Love
extends RefCounted
## DESIGN/40 §2, §3 (L6): hearts, courting, Dao companions, jealousy and partings, for you and among all others.
## Kin.can_love() stands before everything here; without its "" nothing in this file changes anybody's heart.
## A soul gets: heart {id: 0..100} ("me" is you), love {id: {k: "lover" | "spouse", since: day}}, ex [ids], no_until (day),
##   wish ("" | "yes" | "no": a child), knows [ids of your other loves they have heard of].

const ALONE := 25          # out of 100 walk the Dao alone
const SPARK := 25.0
const COURT := 50.0
const VOW := 75.0
const WALK_DAYS := 10.0
const NO_DAYS := 720.0
const HEARTS := 10         # so many people one heart can think of

# ---------------------------------------------------------------- reading
static func alone(p: Dictionary) -> bool:
	if p.has("fix"):
		return false
	return absi(hash("alone|%s|%s" % [p.id, p.name])) % 100 < ALONE

static func heart(p: Dictionary, who := "me") -> float:
	return float((p.get("heart", {}) as Dictionary).get(who, 0.0))

static func bond(p: Dictionary, who := "me") -> String:
	return String(((p.get("love", {}) as Dictionary).get(who, {}) as Dictionary).get("k", ""))

static func open(l: Life, p: Dictionary) -> bool:
	return Kin.can_love(l, "me", p.id) == ""

## "", "spark", "court", "lover", "spouse"
static func stage(l: Life, p: Dictionary) -> String:
	if not open(l, p):
		return ""
	var b := bond(p)
	return b if b != "" else "court" if heart(p) >= COURT else "spark" if heart(p) >= SPARK else ""

static func partners(l: Life) -> Array:
	return Souls.living(l).filter(func(p): return bond(p) != "")

static func spouses(l: Life) -> Array:
	return partners(l).filter(func(p): return bond(p) == "spouse")

## Would this person share you with somebody else?
static func shares(p: Dictionary) -> bool:
	return int(p.nat[4]) <= -15 or int(p.nat[4]) < 30 and heart(p) >= 85.0

## The other loves of a person (not `who`), alive.
static func others(l: Life, p: Dictionary, who: String) -> Array:
	return (p.get("love", {}) as Dictionary).keys().filter(func(x): return x != who and (x == "me" and l.c.alive or not Souls.get_soul(l, x).is_empty() and not Souls.get_soul(l, x).has("died")))

# ---------------------------------------------------------------- hearts
## The only way a heart moves. Refuses whatever Kin refuses.
static func warm(l: Life, p: Dictionary, who: String, n: float) -> float:
	if Kin.can_love(l, who, p.id) != "":
		return heart(p, who)
	if not p.has("heart"):
		p["heart"] = {}
	var top := 20.0 if alone(p) else 100.0
	var v := snappedf(clampf(heart(p, who) + n, 0.0, maxf(top, heart(p, who))), 0.1)
	p.heart[who] = v
	if v < 2.0:   # nothing worth remembering
		p.heart.erase(who)
	elif (p.heart as Dictionary).size() > HEARTS:   # the faintest one is forgotten
		var least := ""
		for x in p.heart:
			if x != "me" and x != who and not (p.get("love", {}) as Dictionary).has(x) and (least == "" or float(p.heart[x]) < float(p.heart[least])):
				least = x
		p.heart.erase(least)
	return v

## How well two hearts fit, about 0.4 .. 1.7: natures, and charm for you.
static func fit(l: Life, p: Dictionary, who: String) -> float:
	var nat: Array = Bonds.my_nature(l) if who == "me" else Souls.get_soul(l, who).nat
	var charm := Attributes.d(l.c.attr("charm")) / 80.0 if who == "me" else 0.0
	return clampf(1.0 + 0.45 * Bonds.fit(nat, p.nat) + charm, 0.4, 1.8)

static func join(l: Life, p: Dictionary, who: String, k: String, day: float) -> bool:
	if Kin.can_love(l, who, p.id) != "":
		return false
	for pair in [[p, who], [Souls.get_soul(l, who) if who != "me" else {}, p.id]]:
		if not (pair[0] as Dictionary).is_empty():
			if not pair[0].has("love"):
				pair[0]["love"] = {}
			pair[0].love[pair[1]] = {"k": k, "since": snappedf(day, 0.1)}
	if k == "spouse":
		Kin.note_marriage(l, who, p.id)
	else:
		Kin.note_couple(l, who, p.id)
	_clear(l)
	return true

## A new couple makes new family: whatever anybody felt for somebody who is family now ends here.
static func _clear(l: Life) -> void:
	for p in Souls.living(l):
		if not p.has("heart"):
			continue
		for x in (p.heart as Dictionary).keys():
			if Kin.related(l, p.id, x):
				p.heart.erase(x)
				if bond(p, x) != "":
					leave(l, p, x)

static func leave(l: Life, p: Dictionary, who: String) -> void:
	for pair in [[p, who], [Souls.get_soul(l, who) if who != "me" else {}, p.id]]:
		if not (pair[0] as Dictionary).is_empty():
			(pair[0].get("love", {}) as Dictionary).erase(pair[1])
			if not pair[0].has("ex"):
				pair[0]["ex"] = []
			pair[0].ex.append(pair[1])
			if (pair[0].get("heart", {}) as Dictionary).has(pair[1]):
				pair[0].heart[pair[1]] = minf(15.0, heart(pair[0], pair[1]))

# ---------------------------------------------------------------- you and somebody
static func days_to_walk(l: Life, p: Dictionary) -> int:
	return maxi(0, ceili(float(p.get("walk_day", -1000.0)) + WALK_DAYS - l.c.day))

static func walk_block(l: Life, p: Dictionary) -> String:
	if not open(l, p):
		return "never"
	if Bonds.opinion(l, p) < 25.0 and bond(p) == "":
		return "you do not know each other well enough"
	if float(p.inj) > 60.0:
		return "wounded"
	var w := days_to_walk(l, p)
	return "in %d day%s" % [w, "" if w == 1 else "s"] if w > 0 else ""

## A day together. Returns words; `ev` may name a scene that plays instead.
static func walk(l: Life, p: Dictionary) -> Dictionary:
	if walk_block(l, p) != "":
		return {"text": "", "ev": ""}
	var first := not p.has("walk_day")
	p["walk_day"] = l.c.day
	var before := heart(p)
	warm(l, p, "me", (6.0 + l.rng.randf_range(0.0, 5.0)) * fit(l, p, "me"))
	Bonds.remember(l, p, "respect", "me", "You spent a day together.", 0.6)
	l.pass_time(1.0)
	var ev := ""
	if first and not alone(p):
		ev = "love_walk"
	elif before < SPARK and heart(p) >= SPARK:
		ev = "love_rain"
	elif before < 40.0 and heart(p) >= 40.0:
		ev = "love_gift"
	return {"text": LoveText.walk(l, p), "ev": ev}

static func present_cost(p: Dictionary) -> int:
	return Bonds.gift_size(p) * 2

static func present(l: Life, p: Dictionary) -> String:
	var n := present_cost(p)
	if not open(l, p) or l.c.spirit_stones < n:
		return ""
	l.c.spirit_stones -= n
	var soon := l.c.day - float(p.get("present_day", -1000.0)) < 60.0
	p["present_day"] = l.c.day
	warm(l, p, "me", (2.0 if soon else 9.0) * fit(l, p, "me"))
	return LoveText.present(p, soon)

## What they answer when you say what you feel: "yes", "wait" (not yet), "no" (alone, or their heart is elsewhere).
static func answer(l: Life, p: Dictionary) -> String:
	if not open(l, p) or alone(p):
		return "no"
	var mine := partners(l).filter(func(q): return q.id != p.id)
	if not mine.is_empty() and not shares(p):
		return "no"
	if not others(l, p, "me").is_empty() and int(p.nat[4]) > -30:
		return "no"
	return "yes" if heart(p) >= COURT else "wait" if heart(p) >= SPARK else "no"

static func speak_block(l: Life, p: Dictionary) -> String:
	var w := ceili(float(p.get("no_until", -1000.0)) - l.c.day)
	return "you have your answer" if w > 0 else ""

static func refused(l: Life, p: Dictionary) -> void:
	p["no_until"] = l.c.day + NO_DAYS

static func vow_block(l: Life, p: Dictionary) -> String:
	if bond(p) != "lover":
		return "first you must be lovers"
	if heart(p) < VOW:
		return "it is too early"
	if l.c.day - float(p.love.me.since) < 180.0:
		return "half a year must pass"
	if not spouses(l).is_empty() and not shares(p):
		return "not beside somebody else"
	return ""

## A joint seclusion of a month: more for both. Returns {gain, text}.
static func together(l: Life, p: Dictionary) -> Dictionary:
	if bond(p) == "" or not open(l, p):
		return {}
	var often := maxf(0.0, 3.0 - (l.c.day - float(p.get("dual_day", -1000.0))) / 60.0)
	p["dual_day"] = l.c.day
	var el := Party.element_of(p)
	var mine: Array = (l.c.root.get("elements", {}) as Dictionary).keys()
	var harmony := 0.45 if mine.has(el) else 0.2 + 0.03 * mine.size()
	harmony = clampf(harmony * (1.0 - 0.3 * minf(often, 2.0)) * (0.6 + heart(p) / 250.0), 0.05, 0.45)
	var b := l.speed_here() * 30.0 * (1.0 + harmony)
	l.c.base = minf(l.c.base + b, l.c.needed() * 1.5)
	p.prog = minf(1.0, float(p.prog) + 1.4 / Souls.months_for(p))
	warm(l, p, "me", 3.0)
	l.pass_time(30.0, false)
	return {"gain": b, "bonus": harmony, "text": LoveText.together(p)}

static func part(l: Life, p: Dictionary, hurt := 1.0) -> void:
	leave(l, p, "me")
	p["no_until"] = l.c.day + NO_DAYS
	if hurt > 0.0:
		Bonds.remember(l, p, "insult", "me", "You ended it.", 1.6 * hurt)

# ---------------------------------------------------------------- a month
static func month(l: Life, day: float, r: RandomNumberGenerator) -> void:
	_mine(l, day, r)
	_theirs(l, day, r)

## Your loves: distance cools, rumours hurt.
static func _mine(l: Life, day: float, r: RandomNumberGenerator) -> void:
	var them := partners(l)
	for p in them:
		var near: bool = p.loc == l.c.location or Party.has(l, p.id)
		warm(l, p, "me", 0.4 if near else (-0.7 if bond(p) == "spouse" else -1.3) * (0.6 if int(p.nat[4]) > 30 else 1.0))
		if near:
			p["seen_day"] = day
		for q in them:
			if q.id != p.id and not (p.get("knows", []) as Array).has(q.id) and r.randf() < (0.2 if near and q.loc == p.loc else 0.05):
				if not p.has("knows"):
					p["knows"] = []
				p.knows.append(q.id)
				if not shares(p):
					p["asks"] = q.id   # love_other: "Is it true?"

## The others. Only pairs that Kin allows ever get as far as a first look.
static func _theirs(l: Life, day: float, r: RandomNumberGenerator) -> void:
	var at := {}
	for p in Souls.living(l):
		if Souls.age(p, day) >= Kin.ADULT and not alone(p) and not p.has("fix"):   # the companions wait for their own story
			if not at.has(p.loc):
				at[p.loc] = []
			at[p.loc].append(p)
	for loc in at:
		if (absi(hash(loc)) + int(l.world.souls.m)) % 2 == 0:   # every place every second month
			continue
		var there: Array = at[loc]
		var ids := {}
		for p in there:
			ids[p.id] = true
		for i in maxi(1, there.size() / 5):
			if there.size() < 2:
				break
			var a: Dictionary = there[r.randi() % there.size()]
			var dear: Array = (a.get("heart", {}) as Dictionary).keys().filter(func(x): return x != "me" and ids.has(x) and heart(a, x) >= 12.0)
			var b: Dictionary = Souls.get_soul(l, dear[r.randi() % dear.size()]) if not dear.is_empty() and r.randf() < 0.8 else there[r.randi() % there.size()]
			if a.id == b.id or a.g == b.g or absf(Souls.power(a) - Souls.power(b)) > 14.0 or Kin.can_love(l, a.id, b.id) != "":
				continue
			var taken := not others(l, a, b.id).is_empty() or not others(l, b, a.id).is_empty()
			if taken and (int(a.nat[4]) > -35 or int(b.nat[4]) > -35):
				continue
			var n := (Bonds.fit(a.nat, b.nat) + 0.55) * 13.0 + r.randf_range(-3.0, 6.0)
			warm(l, a, b.id, n)
			warm(l, b, a.id, n * r.randf_range(0.7, 1.2))
			if bond(a, b.id) == "" and heart(a, b.id) >= COURT and heart(b, a.id) >= COURT:
				join(l, a, b.id, "lover", day)
				Souls._note(a, day, "fell in love with %s" % b.name)
				Souls._note(b, day, "fell in love with %s" % a.name)
				if taken:
					_betrayed(l, a, b, day)
	for p in Souls.living(l):
		for who in (p.get("love", {}) as Dictionary).keys():
			if who == "me" or String(who) < String(p.id):   # each couple once
				continue
			var q := Souls.get_soul(l, who)
			if q.is_empty() or q.has("died"):
				p.love.erase(who)
				continue
			var fits := Bonds.fit(p.nat, q.nat)
			if bond(p, who) == "lover" and day - float(p.love[who].since) > 360.0 and r.randf() < 0.022:
				join(l, p, who, "spouse", day)
				for pair in [[p, q], [q, p]]:
					Souls._note(pair[0], day, "became the Dao companion of %s" % pair[1].name)
					pair[0].bonds[pair[1].id] = maxi(75, int(pair[0].bonds.get(pair[1].id, 0)))
				Souls._tell(l, p, day, 13.0 + 4.0 * int(p.realm), "%s and %s have bowed three times before Heaven. They are Dao companions now." % [p.name, q.name])
			elif r.randf() < (0.004 if bond(p, who) == "spouse" else 0.03) * (1.0 - fits) * (2.0 if Bonds.grudge(p, who, day) >= 2 or Bonds.grudge(q, p.id, day) >= 2 else 1.0):
				var was := bond(p, who)
				leave(l, p, who)
				Bonds.remember(l, q, "insult", p.id, "%s went away one morning and did not look back." % p.name, 1.2, day)
				Souls._note(q, day, "was left by %s" % p.name)
				if was == "spouse":
					Souls._tell(l, p, day, 12.0, "%s and %s have cut the red string between them. Nobody wants to say why." % [p.name, q.name])
			elif bond(p, who) == "spouse":
				Children.maybe(l, p, q, day, r)

## Somebody was already loved: the one at home hears of it.
static func _betrayed(l: Life, a: Dictionary, b: Dictionary, day: float) -> void:
	for pair in [[a, b], [b, a]]:
		for who in others(l, pair[0], pair[1].id):
			var h := Souls.get_soul(l, who)
			if h.is_empty():
				continue
			Bonds.remember(l, h, "betrayal", pair[0].id, "%s loved somebody else in secret." % pair[0].name, 0.8, day)
			Bonds.remember(l, h, "insult", pair[1].id, "%s came between them." % pair[1].name, 2.0, day)
			leave(l, h, pair[0].id)
			Souls._tell(l, h, day, 15.0, "%s has found out about %s and %s. The plates could be heard three houses away." % [h.name, pair[0].name, pair[1].name])
