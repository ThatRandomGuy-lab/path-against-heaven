class_name Sects
extends RefCounted
## DESIGN/37 (L4d): the three sects as living houses (treasury, name, head, two factions), and the Heavenly Dao that keeps
## the balance. State: life.world.sects = {sect: {stones, name: prestige, head: id, way: "old"|"new", quarrel: day until}}.

const OLD_BASE := {"Qingxu Sect": 500.0, "Xuanji Sect": 690.0, "Xuesha Sect": 590.0}
static var BASE := OLD_BASE.duplicate()   # and those founded in this life (OwnSect.sync)
const UPKEEP := 60.0
const PAY := {"servant": 2, "outer": 5, "inner": 14, "elder": 40}
const RICH := 9000.0
const POOR := 800.0
const HEADS := {"Xuanji Sect": "p:qin_wuya", "Xuesha Sect": "p:ku_rong"}
const WAY := {"old": "the old way", "new": "the new way"}

static func state(l: Life) -> Dictionary:
	if not l.world.has("sects"):
		var s := {}
		for x in BASE:
			s[x] = {"stones": 4200.0, "name": {"Qingxu Sect": 20.0, "Xuanji Sect": 40.0, "Xuesha Sect": -20.0}[x], "head": HEADS.get(x, ""), "way": {"Qingxu Sect": "old", "Xuanji Sect": "old", "Xuesha Sect": "new"}[x], "quarrel": -1.0}
		l.world["sects"] = s
	OwnSect.sync(l)
	return l.world.sects

static func members(l: Life, sect: String) -> Array:
	return Souls.living(l).filter(func(p): return p.sect == sect)

static func elders(l: Life, sect: String) -> Array:
	return members(l, sect).filter(func(p): return p.rank == "elder")

## "old": calm, righteous, loyal. "new": hot, ruthless, free.
static func lean(p: Dictionary) -> String:
	return "old" if int(p.nat[0]) + int(p.nat[1]) + int(p.nat[4]) >= 0 else "new"

## The two factions: {old: {lead, power, n}, new: {...}}. lead = the strongest of them ({} if nobody).
static func factions(l: Life, sect: String) -> Dictionary:
	var out := {"old": {"lead": {}, "power": 0.0, "n": 0}, "new": {"lead": {}, "power": 0.0, "n": 0}}
	for p in members(l, sect):
		if p.rank in ["elder", "inner"]:
			var f: Dictionary = out[lean(p)]
			f.power += Souls.power(p)
			f.n += 1
			if (f.lead as Dictionary).is_empty() or Souls.power(p) > Souls.power(f.lead):
				f.lead = p
	return out

static func head_name(l: Life, sect: String) -> String:
	var h := String(state(l)[sect].head)
	if h == "me":
		return "%s, that is you" % l.c.name
	if h.begins_with("p:"):
		return String(People.LIST[h.trim_prefix("p:")].name)
	var p := Souls.get_soul(l, h)
	return "nobody" if p.is_empty() else ("Sect Master " + String(p.name))

static func strength(l: Life, sect: String) -> float:
	var n := 0.0
	for p in members(l, sect):
		n += pow(1.35, Souls.power(p) / 3.0)
	return n + Crowd.of_sect(l, sect) * 0.25 + (220.0 if String(state(l)[sect].head).begins_with("p:") else 0.0)

static func mood(l: Life, sect: String) -> String:
	var st: float = state(l)[sect].stones
	return "rich" if st >= RICH else "poor" if st <= POOR else "steady"

## What this does to the monthly allowance, yours too.
static func pay(l: Life, sect: String) -> float:
	if not BASE.has(sect) or not l.world.has("sects"):
		return 1.0
	return {"rich": 1.25, "poor": 0.5, "steady": 1.0}[mood(l, sect)] * OwnSect.pay(l, sect)

static func praise(l: Life, sect: String, n: float) -> void:
	if BASE.has(sect):
		var s: Dictionary = state(l)[sect]
		s.name = snappedf(clampf(float(s.name) + n, -100.0, 100.0), 0.1)

# ---------------------------------------------------------------- a month
static func month(l: Life, day: float, r: RandomNumberGenerator) -> void:
	var m := int(l.world.souls.m)
	for sect in BASE:
		var s: Dictionary = state(l)[sect]
		var them := members(l, sect)
		var cost := UPKEEP
		for p in them:
			cost += float(PAY.get(p.rank, 0)) * pay(l, sect)
		var gain: float = BASE[sect] * (1.0 + float(s.name) / 250.0) + elders(l, sect).size() * 12.0
		gain *= 0.7 + 0.3 * Crowd.size(l, sect)
		gain *= (0.85 if float(s.quarrel) > day else 1.0) * (1.12 if s.way == "new" else 1.0)
		gain = gain * OwnSect.income(l, sect) + OwnSect.more(l, sect)
		s.stones = snappedf(clampf(float(s.stones) + gain - cost, 0.0, 30000.0), 0.1)
		s.name = snappedf(float(s.name) * 0.998 + (0.05 if s.way == "old" else 0.0), 0.01)
		_head(l, sect, s, day, r)
		if m % 6 == 0:
			_care(l, sect, s, them, day, r)
		if m % 12 == 7:
			_quarrel(l, sect, s, day, r)
	if m % 12 == 9:
		_heaven(l, day, r)

## Rich houses pay the pill of their best; from poor ones people leave.
static func _care(l: Life, sect: String, s: Dictionary, them: Array, day: float, r: RandomNumberGenerator) -> void:
	if mood(l, sect) == "rich":
		var need := them.filter(func(p): return p.goal.id == "earn" and Souls.is_great(p) and int(p.fails) < 2)
		if not need.is_empty():
			var p: Dictionary = need[0]
			var pill := int(Souls.PILL[int(p.realm)])
			if float(s.stones) > pill + 500.0:
				s.stones = float(s.stones) - pill
				p.stones = int(p.stones) + pill
				Souls._note(p, day, "received a pill from the %s" % sect)
	elif mood(l, sect) == "poor" and them.size() > 12 and r.randf() < 0.8:
		var p: Dictionary = them[r.randi() % them.size()]
		if p.rank != "elder" and p.id != String(s.head):
			p.sect = ""
			p.rank = "none"
			p.home = "wanbao_city"
			Souls._note(p, day, "left the %s, for it could no longer feed its people" % sect)
			Souls._push(l, day, 12.0, "%s has left the %s. They say that the treasury of the sect is empty." % [p.name, sect], p.id)

## Who leads? When the head is gone, the stronger faction usually wins.
static func _head(l: Life, sect: String, s: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	var h := String(s.head)
	if h == "me":
		if l.c.alive and OwnSect.leads(l, sect):
			return
		h = "gone"
	if h.begins_with("p:"):
		if not l.world.flags.get({"p:qin_wuya": "settled_qin", "p:ku_rong": "settled_ku"}.get(h, ""), false):
			return
	elif h != "" and not Souls.get_soul(l, h).is_empty() and not Souls.get_soul(l, h).has("died") and Souls.get_soul(l, h).sect == sect:
		return
	var f := factions(l, sect)
	var a := float(f.old.power) * (1.25 if l.world.get("voice", {}).get(sect, "") == "old" else 1.0)
	var b := float(f["new"].power) * (1.25 if l.world.get("voice", {}).get(sect, "") == "new" else 1.0)
	if a + b <= 0.0:
		return
	if h != "" and sect == l.c.sect and l.world.get("wants_seat", false) and OwnSect.may_run(l):   # DESIGN/42 §1: your name is on the list too
		var mine := Souls.power({"realm": l.c.realm, "layer": l.c.layer}) * 1.4 + l.c.contribution / 60.0
		for p in elders(l, sect):
			mine += clampf(Bonds.opinion(l, p) / 6.0, -8.0, 14.0)
		l.world.erase("wants_seat")
		if r.randf() < clampf(mine * mine / (mine * mine + a * a + b * b), 0.03, 0.9):
			OwnSect.take_seat(l, sect)
			l.news.append("The elders have voted, and the bell has rung three times. The %s is yours." % sect)
			return
		l.news.append("The elders have voted, and your name was read out second.")
	var win := "old" if r.randf() < clampf(a * a / maxf(a * a + b * b, 0.01), 0.05, 0.95) else "new"
	var p: Dictionary = f[win].lead
	if p.is_empty():
		p = f["old" if win == "new" else "new"].lead
	var first := h == ""
	s.head = p.id
	s.way = win
	if p.rank != "elder":
		p.rank = "elder"
	Souls._note(p, day, "became Sect Master of the %s" % sect)
	if first:
		return
	if sect == l.c.sect:   # you will be called to the new head (soul_seat), who knows on which side you were
		l.world["new_seat"] = {"id": p.id, "way": win, "voice": String((l.world.get("voice", {}) as Dictionary).get(sect, ""))}
	if l.world.has("voice"):
		l.world.voice.erase(sect)
	Souls._push(l, day, 95.0 * (1.5 if sect == l.c.sect else 1.0), "The %s has a new head: %s, %s. With this, %s has won." % [sect, p.name, Cultivation.realm_label(int(p.realm), int(p.layer)), WAY[win]], p.id)
	var q: Dictionary = f["old" if win == "new" else "new"].lead
	if not q.is_empty() and q.id != p.id:
		Bonds.remember(l, q, "defeat", p.id, "%s took the seat of the Sect Master." % p.name, 3.0, day)
		if int(q.nat[3]) > 30 and r.randf() < 0.5:
			q.sect = ""
			q.rank = "none"
			q.home = "wanbao_city"
			Souls._note(q, day, "left the %s in anger" % sect)
			Souls._push(l, day, 40.0, "%s has thrown the robe of the %s into the dust and has left the mountain." % [q.name, sect], q.id)

static func _quarrel(l: Life, sect: String, s: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	var f := factions(l, sect)
	var a := float(f.old.power)
	var b := float(f["new"].power)
	if minf(a, b) < 0.65 * maxf(a, b) or minf(a, b) <= 0.0 or r.randf() > 0.5:
		return
	s.quarrel = day + 360.0
	var x: Dictionary = f.old.lead
	var y: Dictionary = f["new"].lead
	Bonds.remember(l, y, "insult", x.id, "%s spoke against %s before the whole council." % [x.name, "her" if y.g == "female" else "him"], 1.0, day)
	Souls._push(l, day, 24.0 * (1.6 if sect == l.c.sect else 1.0), "In the %s the elders are quarrelling. %s defends the old way, and %s wants a new one." % [sect, x.name, y.name], x.id)

# ---------------------------------------------------------------- the Heavenly Dao
static func _heaven(l: Life, day: float, r: RandomNumberGenerator) -> void:
	var live := Souls.living(l)
	# for the strong: somebody who can keep up with you
	var me := Souls.power({"realm": l.c.realm, "layer": l.c.layer})
	var young := live.filter(func(p): return Souls.age(p, day) < 60.0)
	var best := 0.0
	for p in young:
		best = maxf(best, Souls.power(p))
	if l.c.age_years() < 60.0 and me > best + 2.5 and not young.any(func(p): return p.get("star", false)) and r.randf() < 0.6:
		var homes := BASE.keys().filter(func(x): return x != l.c.sect)
		var q := Souls._add(l, "star|%d" % int(l.world.souls.m), homes[r.randi() % homes.size()], l.c.realm, l.c.layer, 18.0, 26.0, day)
		q["star"] = true
		q.root = 1
		q.nat[3] = 70 + r.randi() % 25
		q.rank = Souls.rank_for(q.sect, int(q.realm), int(q.layer))
		Souls._note(q, day, "was called the genius of the generation")
		Souls._push(l, day, 80.0, "A genius has appeared in the %s! %s is %d years old and stands at %s. People already ask who is stronger: %s, or you." % [
			q.sect, q.name, floori(Souls.age(q, day)), Cultivation.realm_label(int(q.realm), int(q.layer)), q.name], q.id)
	# against the overgrown
	var all := 0.0
	for x in BASE:
		all += strength(l, x)
	for x in BASE:
		if all > 0.0 and strength(l, x) / all > 0.55 and r.randf() < 0.35:
			var s: Dictionary = state(l)[x]
			match r.randi() % 3:
				0:
					s.stones = float(s.stones) * 0.45
					Souls._push(l, day, 42.0, "Fire in the treasury of the %s! More than half of its spirit stones are lost." % x, "")
				1:
					s.quarrel = day + 720.0
					Souls._push(l, day, 42.0, "The %s has grown too proud. Its elders fight each other, and its young ones have begun to take sides." % x, "")
				_:
					var strong := members(l, x)
					strong.sort_custom(func(a, b): return Souls.power(a) > Souls.power(b))
					strong[0].inj = 330.0
					Souls._note(strong[0], day, "was struck by heavenly lightning out of a clear sky")
					Souls._push(l, day, 46.0, "Heavenly lightning has struck %s of the %s out of a clear sky. Some call it an accident, and some call it a judgement." % [strong[0].name, x], strong[0].id)
	# for the empty
	for reg in WorldMap.REGIONS:
		if not live.any(func(p): return String(WorldMap.loc(p.home).get("region", "")) == reg) and r.randf() < 0.4:
			var spots := WorldMap.LOCATIONS.keys().filter(func(id): return WorldMap.LOCATIONS[id].region == reg and String(WorldMap.LOCATIONS[id].get("kind", "")) in ["town", "village", "city", "camp"])
			if not spots.is_empty():
				var q := Souls._add(l, "far|%s|%d" % [reg, int(l.world.souls.m)], "", 1, r.randi_range(4, 12), 20.0, 40.0, day)
				q.home = spots[r.randi() % spots.size()]
				q.loc = q.home

# ---------------------------------------------------------------- rankings
## The strongest under sixty: [{name, realm, sect, me}], you among them.
static func geniuses(l: Life, most := 10) -> Array:
	var out := Souls.living(l).filter(func(p): return Souls.age(p, l.c.day) < 60.0).map(func(p): return {"name": p.name, "id": p.id, "power": Souls.power(p), "realm": Cultivation.realm_label(int(p.realm), int(p.layer)), "sect": p.sect, "age": floori(Souls.age(p, l.c.day)), "me": false})
	if l.c.age_years() < 60.0:
		out.append({"name": l.c.name, "id": "me", "power": Souls.power({"realm": l.c.realm, "layer": l.c.layer}), "realm": l.c.label(), "sect": l.c.sect, "age": floori(l.c.age_years()), "me": true})
	out.sort_custom(func(a, b): return a.power > b.power if a.power != b.power else String(a.name) < String(b.name))
	for i in out.size():
		out[i]["place"] = i + 1
	return out.slice(0, most) + out.slice(most).filter(func(x): return x.me)
