class_name Bonds
extends RefCounted
## DESIGN/35 (L4b): what people remember, who is tied to whom, and grudges. Works on the souls of DESIGN/34. "me" is you.
## A soul gets: mem [[day, kind, who, weight, text]], op (what they think of you), ties {id: kind}, grudge {id: {n, day, why}}.

const KINDS := {"favour": 8.0, "rescue": 30.0, "respect": 5.0, "insult": -15.0, "defeat": -6.0, "betrayal": -45.0, "harm": -30.0, "murder": -80.0, "peace": 20.0, "slander": -8.0}
const MEM_KEPT := 14
const SLIGHT := -8.0
const RESENT := -25.0
const FEUD := -70.0
const FADE_DAYS := {1: 360.0, 2: 2160.0}
const LEVEL := ["", "slight", "resentment", "blood feud"]
const TIE := {"friend": "friend", "sworn": "sworn sibling", "master": "master", "disciple": "disciple", "rival": "rival", "enemy": "enemy"}

static func ready(p: Dictionary) -> void:
	if not p.has("mem"):
		p["mem"] = []
		p["ties"] = {}
		p["grudge"] = {}

## How well two natures get on, -1..1. Yours is the persona your choices have made.
static func fit(a: Array, b: Array) -> float:
	var f := 0.0
	for i in 5:
		f += 1.0 - absf(float(a[i]) - float(b[i])) / 75.0
	return clampf(f / 5.0, -1.0, 1.0)

static func my_nature(l: Life) -> Array:
	return People.AXES.map(func(x): return People.persona(l, x))

## What they think of you: the first impression, and what they remember. -100..100.
static func opinion(l: Life, p: Dictionary) -> float:
	ready(p)
	var op := 12.0 * fit(my_nature(l), p.nat)
	for m in p.mem:
		if m[2] == "me":
			op += float(m[3]) * _fade(l.c.day - float(m[0]), String(m[1]))
	return clampf(op, -100.0, 100.0)

## Memories grow paler by a tenth each year. A murder does not.
static func _fade(days: float, kind: String) -> float:
	return 1.0 if kind == "murder" else maxf(0.25, pow(0.9, maxf(0.0, days) / 360.0))

static func remember(l: Life, p: Dictionary, kind: String, who: String, text: String, k := 1.0, day := -1.0) -> void:
	ready(p)
	var d := day if day >= 0.0 else l.c.day
	var w: float = KINDS[kind] * k
	if kind in ["insult", "defeat"]:   # the proud suffer more, the humble less
		w *= clampf(1.0 + int(p.nat[3]) / 110.0, 0.4, 1.8)
	elif kind in ["favour", "rescue"]:
		w *= clampf(1.0 + int(p.nat[4]) / 220.0, 0.6, 1.5)
	p.mem.append([snappedf(d, 0.1), kind, who, snappedf(w, 0.1), text])
	while p.mem.size() > MEM_KEPT:
		var least := 0
		for i in p.mem.size() - 1:   # never the newest
			if absf(float(p.mem[i][3])) < absf(float(p.mem[least][3])):
				least = i
		p.mem.remove_at(least)
	if who != "me":
		p.bonds[who] = clampi(int(p.bonds.get(who, 0)) + roundi(w), -100, 100)
	if w < 0.0 and kind != "slander":
		_grudge(p, who, w, d, text)
	elif kind in ["peace", "rescue"]:
		p.grudge.erase(who)
	_tie(l, p, who, kind)

static func _grudge(p: Dictionary, who: String, w: float, day: float, why: String) -> void:
	var g: Dictionary = p.grudge.get(who, {"n": 0.0, "day": day, "why": why})
	g.n = snappedf(float(g.n) + w * clampf(1.0 - int(p.nat[0]) / 250.0 - int(p.nat[1]) / 300.0, 0.5, 1.6), 0.1)
	g.day = day
	if absf(w) >= 10.0 and not why.begins_with("You defeated") or String(g.why) == "":   # a duel is the answer to a grudge, not its reason
		g.why = why
	if float(g.n) <= SLIGHT:
		p.grudge[who] = g

## 0 none, 1 slight, 2 resentment, 3 blood feud. The first two fade with time.
static func grudge(p: Dictionary, who: String, day: float) -> int:
	if not p.has("grudge") or not (p.grudge as Dictionary).has(who):
		return 0
	var g: Dictionary = p.grudge[who]
	var lv := 3 if float(g.n) <= FEUD else 2 if float(g.n) <= RESENT else 1
	if lv < 3 and day - float(g.day) > float(FADE_DAYS[lv]):
		p.grudge.erase(who)
		return 0
	return lv

static func _tie(l: Life, p: Dictionary, who: String, kind: String) -> void:
	var n := opinion(l, p) if who == "me" else float(p.bonds.get(who, 0))
	var t := String(p.ties.get(who, ""))
	if n >= 50.0 and t in ["", "rival", "enemy"]:
		p.ties[who] = "friend"
	elif n >= 80.0 and t == "friend" and kind == "rescue":
		p.ties[who] = "sworn"
	elif n <= -50.0:
		p.ties[who] = "enemy"
	elif t == "enemy" and n > -20.0:
		p.ties.erase(who)

static func tied(l: Life, kind: String) -> Array:
	return Souls.living(l).filter(func(p): return String((p.get("ties", {}) as Dictionary).get("me", "")) == kind)

static func name_of(l: Life, id: String) -> String:
	if id == "me":
		return "you"
	var q := Souls.get_soul(l, id)
	return q.name if not q.is_empty() else Legacy.hero_name(l, id) if Legacy.hero_name(l, id) != "" else String(Kin.tree(l).get(id, {}).get("name", "somebody"))

# ---------------------------------------------------------------- what you can do
static func gift_size(p: Dictionary) -> int:
	return roundi(12.0 * pow(float(p.realm), 2.2) / 4.0) * 4 + (8 if int(p.realm) <= 1 else 0)

## Returns the words of the result.
static func give(l: Life, p: Dictionary) -> String:
	var n := gift_size(p)
	if l.c.spirit_stones < n:
		return "You do not have that many spirit stones."
	l.c.spirit_stones -= n
	p.stones = int(p.stones) + n
	var often := 0
	for m in p.get("mem", []):
		if m[2] == "me" and m[1] == "favour" and l.c.day - float(m[0]) < 180.0:
			often += 1
	remember(l, p, "favour", "me", "You gave %d spirit stones without being asked." % n, maxf(0.15, 1.0 - 0.45 * often))
	p["gift_day"] = l.c.day
	return BondsText.gift(p, often)

static func heal(l: Life, p: Dictionary) -> String:
	if float(p.inj) <= 0.0 or int(l.c.items.get("healing_pill", 0)) <= 0:
		return ""
	l.c.items.healing_pill = int(l.c.items.healing_pill) - 1
	p.inj = 0.0
	p.goal = {"id": "train", "why": "owes you a life", "to": "", "left": 1}
	remember(l, p, "rescue", "me", "You gave a Meridian Healing Pill to heal a deep wound.")
	Souls._note(p, l.c.day, "was healed by %s" % l.c.name)
	People.shift(l, "righteous", 3.0)
	Deeds.add(l, "rescue", "me", p.id, 14.0, 2.0)
	return BondsText.healed(p)

static func mock(l: Life, p: Dictionary) -> String:
	var seen := Souls.here(l).size() > 1
	remember(l, p, "insult", "me", "You mocked %s%s." % ["her" if p.g == "female" else "him", " in front of others" if seen else ""], 1.5 if seen else 1.0)
	People.shift(l, "proud", 3.0)
	if seen:
		Deeds.add(l, "insult", "me", p.id, -6.0, 3.0)
	return BondsText.mocked(p)

static func peace_cost(p: Dictionary) -> int:
	return gift_size(p) * 4

static func make_peace(l: Life, p: Dictionary) -> String:
	var n := peace_cost(p)
	if l.c.spirit_stones < n:
		return "You do not have that many spirit stones."
	if grudge(p, "me", l.c.day) == 3 and int(p.nat[0]) < 40:
		return BondsText.no_peace(p)
	l.c.spirit_stones -= n
	p.stones = int(p.stones) + n
	remember(l, p, "peace", "me", "You bowed first, and paid for the peace.")
	People.shift(l, "humble", 4.0)
	return BondsText.peace(p)

## After a fight with somebody of the world. `spar`: friendly. Returns lines.
static func after_fight(l: Life, id: String, won: bool, spar: bool) -> Array:
	var p := Souls.get_soul(l, id)
	if p.is_empty():
		return []
	p.met = l.c.day
	if spar:
		var sour := won and int(p.nat[3]) > 45 and int(p.nat[2]) < 0
		if sour:
			remember(l, p, "defeat", "me", "You won a friendly fight, and it hurt more than it should.")
		else:
			remember(l, p, "respect", "me", "You crossed swords as friends.", 1.0 if won else 0.7)
		p["spar_day"] = l.c.day
		if won and int(p.realm) > l.c.realm:
			Deeds.add(l, "duel", "me", id, 1.0, 16.0)
		return [BondsText.spar(p, won, sour)]
	if won:
		p.inj = 150.0
		if grudge(p, "me", l.c.day) == 3 and not l.world.has("pending_event"):
			l.world["mercy"] = id   # the next scene: they lie before you (soul_mercy)
		remember(l, p, "harm", "me", "You defeated %s in earnest, and spared the life." % ("her" if p.g == "female" else "him"))
		Deeds.add(l, "duel", "me", id, -2.0, 12.0 + 4.0 * maxf(0.0, int(p.realm) - l.c.realm))
		return ["%s lies before you in the dust. You lower your sword." % p.name]
	return ["%s looks down on you. \"Remember this day,\" you hear, before everything grows dark." % p.name]

## You killed somebody: their friends will know one day.
static func killed(l: Life, p: Dictionary, how := "your hand") -> void:
	Souls._die(l, p, l.c.day, how)
	Deeds.add(l, "murder", "me", p.id, -34.0, 12.0 + 5.0 * int(p.realm))
	for q in Souls.living(l):
		if int(q.bonds.get(p.id, 0)) >= 45:
			remember(l, q, "murder", "me", "You killed %s." % p.name)

# ---------------------------------------------------------------- between others (once a month, from Souls)
## Two people who meet: friendship, mockery, a duel. Grudges grow by themselves.
static func meet(l: Life, p: Dictionary, q: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	ready(p)
	ready(q)
	var f := fit(p.nat, q.nat)
	var hot := (int(p.nat[3]) - int(p.nat[1])) / 200.0
	if grudge(p, q.id, day) >= 2 and r.randf() < 0.5:
		duel(l, p, q, day, r)
	elif r.randf() < 0.12 + maxf(0.0, hot) * 0.35 - f * 0.25 and int(p.realm) >= int(q.realm):
		remember(l, q, "insult", p.id, "%s mocked %s at %s." % [p.name, "her" if q.g == "female" else "him", WorldMap.loc(p.loc).get("name", "")], 1.0, day)
		p.bonds[q.id] = clampi(int(p.bonds.get(q.id, 0)) - 8, -100, 100)
		if r.randf() < 0.3:
			Deeds.add(l, "insult", p.id, q.id, -5.0, 2.0, p.loc, day)
	elif String(p.sect) == String(q.sect) and p.sect != "" and int(p.nat[3]) > 35 and int(q.nat[3]) > 35 and absf(Souls.power(p) - Souls.power(q)) < 3.0:
		p.ties[q.id] = "rival"
		q.ties[p.id] = "rival"

static func duel(l: Life, p: Dictionary, q: Dictionary, day: float, r: RandomNumberGenerator) -> Dictionary:
	ready(p)
	ready(q)
	var a := Souls.power(p) + r.randf_range(-3.0, 3.0) - float(p.inj) / 60.0
	var b := Souls.power(q) + r.randf_range(-3.0, 3.0) - float(q.inj) / 60.0
	var win: Dictionary = p if a >= b else q
	var lose: Dictionary = q if a >= b else p
	var place := String(WorldMap.loc(p.loc).get("name", ""))
	var lv := maxi(grudge(p, q.id, day), grudge(q, p.id, day))
	var why := String((p.grudge.get(q.id, {}) as Dictionary).get("why", ""))
	if lv == 3 and r.randf() < 0.55 or lv == 2 and r.randf() < 0.06:
		Souls._note(win, day, "killed %s at %s" % [lose.name, place])
		Souls._die(l, lose, day, "a duel with %s" % win.name)
		Deeds.add(l, "murder", win.id, lose.id, -30.0, 14.0 + 5.0 * int(lose.realm), p.loc, day)
		for s in Souls.living(l):
			if s.id != win.id and int(s.bonds.get(lose.id, 0)) >= 45:
				remember(l, s, "murder", win.id, "%s killed %s." % [win.name, lose.name], 1.0, day)
		win.grudge.erase(lose.id)
	else:
		lose.inj = snappedf(r.randf_range(50.0, 170.0), 0.1)
		Souls._note(win, day, "defeated %s in a duel at %s" % [lose.name, place])
		Souls._note(lose, day, "lost a duel against %s at %s" % [win.name, place])
		remember(l, lose, "defeat", win.id, "%s won the duel at %s." % [win.name, place], 1.6, day)
		if win.id == p.id:
			p.grudge.erase(q.id)   # satisfied
		Deeds.add(l, "duel", win.id, lose.id, 0.0, 8.0 + 4.0 * int(win.realm), p.loc, day)
	if why != "":
		Souls._tell(l, win, day, 8.0 + 6.0 * int(win.realm), "%s and %s have fought at %s. The reason is old: %s" % [p.name, q.name, place, why])
	return win

## Whom this person wants to punish now: {} or {who, lv, why}. The hot-blooded dare it earlier.
static func wants_revenge(l: Life, p: Dictionary, day: float) -> Dictionary:
	var best := {}
	for who in (p.get("grudge", {}) as Dictionary).keys():
		var lv := grudge(p, who, day)
		if lv < 2:
			continue
		var pw := _power_of(l, who)
		if pw < 0.0:
			p.grudge.erase(who)
			continue
		if Souls.power(p) + 1.5 - int(p.nat[1]) / 40.0 < pw - (3.0 if lv == 3 else 0.0):
			continue
		if best.is_empty() or lv > int(best.lv):
			best = {"who": who, "lv": lv, "why": String(p.grudge[who].why)}
	return best

static func _power_of(l: Life, who: String) -> float:
	if who == "me":
		return Souls.power({"realm": l.c.realm, "layer": l.c.layer}) if l.c.alive else -1.0
	var q := Souls.get_soul(l, who)
	return -1.0 if q.is_empty() or q.has("died") else Souls.power(q)
