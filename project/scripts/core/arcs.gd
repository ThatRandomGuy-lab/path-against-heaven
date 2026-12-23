class_name Arcs
extends RefCounted
## DESIGN/36 (L4c): events grow from lives. At a quiet moment the most urgent event whose condition fits a living person is
## played (Ink trigger "soul"). State: life.world.arcs = {last: day, seen: {event: day}, bets: ...}; world.soul_ev = the people
## of the event that is playing: {ev, id, other, n}.

const EVERY := 40.0
## id: [urgency, days until it may come again at all, days until it may come again with the same person]
const EVENTS := {
	"soul_mercy": [100, 0, 0], "soul_ambush": [90, 120, 300], "soul_avenger": [88, 120, 600], "soul_rival_day": [85, 0, 0], "soul_seat": [84, 0, 0], "soul_farewell": [80, 30, 100000], "soul_factions": [64, 2400, 100000],
	"soul_guard": [72, 500, 1500], "soul_funeral": [70, 30, 100000], "soul_debt": [68, 30, 100000], "soul_warning": [66, 240, 1500], "soul_traitor": [60, 900, 100000],
	"soul_blamed": [58, 900, 100000], "soul_wounded": [55, 600, 100000], "soul_quarrel": [50, 900, 3600], "soul_loan": [48, 700, 3600], "soul_rival_wall": [46, 500, 100000],
	"soul_sworn": [45, 500, 100000], "soul_rival_bet": [40, 1100, 3600], "soul_feast": [38, 700, 3600], "soul_pupil": [30, 1400, 100000], "soul_senior": [30, 1100, 100000],
	# DESIGN/41: the two companions, scene by scene
	"hua_1": [61, 0, 0], "hua_2": [61, 0, 0], "hua_3": [61, 0, 0], "hua_4": [61, 0, 0], "hua_5": [61, 0, 0], "hua_6": [61, 0, 0], "hua_7": [61, 0, 0], "hua_8": [61, 0, 0], "hua_9": [61, 0, 0], "hua_10": [61, 0, 0],
	"ye_1": [62, 0, 0], "ye_2": [62, 0, 0], "ye_3": [62, 0, 0], "ye_4": [62, 0, 0], "ye_5": [62, 0, 0], "ye_6": [62, 0, 0], "ye_7": [62, 0, 0], "ye_8": [62, 0, 0], "ye_9": [62, 0, 0], "ye_10": [62, 0, 0],
	"soul_door": [58, 60, 700],
	# DESIGN/40: love, children, and what the dead leave
	"heir_funeral": [98, 0, 100000], "child_birth": [97, 0, 0], "love_death": [79, 30, 100000], "child_lost": [78, 30, 100000], "love_other": [76, 0, 700], "love_part": [74, 60, 1500], "love_danger": [73, 400, 1500], "heir_enemy": [71, 200, 100000],
	"child_word": [69, 0, 100000], "child_question": [69, 0, 100000], "child_sword": [69, 0, 100000], "child_secret": [69, 0, 100000], "child_road": [69, 0, 100000], "child_other": [46, 900, 100000], "heir_friend": [67, 100, 100000], "love_asks": [65, 200, 2000], "child_absent": [63, 1500, 100000],
	"love_rival": [59, 900, 100000], "love_wish": [57, 300, 1080], "love_family": [56, 300, 100000], "love_far": [54, 400, 1200], "love_quarrel": [47, 700, 2400], "love_old": [44, 900, 100000], "child_proud": [42, 200, 100000], "heir_secret": [41, 0, 100000],
	"soul_thanks": [28, 1100, 100000], "soul_drink": [26, 400, 1800],
}

static func state(l: Life) -> Dictionary:
	if not l.world.has("arcs"):
		l.world["arcs"] = {"last": l.c.day, "seen": {}, "with": {}}
	return l.world.arcs

## The event that comes now: {ev, id, other, n}, or {}.
static func due(l: Life) -> Dictionary:
	var s := state(l)
	if l.c.day - float(s.last) < EVERY and not l.world.has("mercy") and not l.world.has("newborn") and not l.world.has("heir"):
		return {}
	var ids := EVENTS.keys()
	ids.sort_custom(func(a, b): return int(EVENTS[a][0]) > int(EVENTS[b][0]))
	var r := Souls.dice(l, "arc|%d" % floori(l.c.day))
	for ev in ids:
		if not Director.index().has(ev) or l.c.day - float(s.seen.get(ev, -100000.0)) < float(EVENTS[ev][1]):
			continue
		if int(EVENTS[ev][0]) < 60 and r.randf() < 0.55:   # the everyday ones do not come at the first chance
			continue
		var them := candidates(l, ev).filter(func(p): return l.c.day - float(s["with"].get("%s|%s" % [ev, p.id], -200000.0)) >= float(EVENTS[ev][2]))
		if them.is_empty():
			continue
		var p: Dictionary = them[r.randi() % them.size()]
		return {"ev": ev, "id": p.id, "other": _other(l, ev, p, r), "n": sum_of(l, ev, p)}
	return {}

## A scene that you start yourself (a walk, a word, a night). The same bookkeeping, no dice.
static func start(l: Life, ev: String, id: String, other := "") -> String:
	var s := state(l)
	s.last = l.c.day
	s.seen[ev] = l.c.day
	s["with"]["%s|%s" % [ev, id]] = l.c.day
	l.world["soul_ev"] = {"ev": ev, "id": id, "other": other, "n": sum_of(l, ev, Souls.get_soul(l, id)) if not Souls.get_soul(l, id).is_empty() else 0}
	l.world["soul_foe"] = id
	return ev

## The same, and it counts as played. Returns the event's id.
static func take(l: Life) -> String:
	if not l.c.alive or not l.world.has("souls") or l.world.has("pending_event"):
		return ""
	var d := due(l)
	if d.is_empty():
		return ""
	var s := state(l)
	s.last = l.c.day
	s.seen[d.ev] = l.c.day
	s["with"]["%s|%s" % [d.ev, d.id]] = l.c.day
	l.world["soul_ev"] = d
	l.world["soul_foe"] = d.id
	l.world.erase("mercy")
	Companions.played(l, d.ev)
	if d.ev == "child_birth":
		l.world.erase("newborn")
	if d.ev == "soul_seat":
		l.world.new_seat["done"] = true
	return d.ev

static func candidates(l: Life, ev: String) -> Array:
	var c := l.c
	if ev.get_slice("_", 0) in Companions.WHO:
		var ns := Companions.next_scene(l)
		return [ns[1]] if not ns.is_empty() and ns[0] == ev else []
	var day := c.day
	var me := Souls.power({"realm": c.realm, "layer": c.layer})
	var live := Souls.living(l)
	var near := live.filter(func(p): return p.loc == c.location)
	match ev:
		"soul_mercy":
			return live.filter(func(p): return p.id == String(l.world.get("mercy", "")))
		"soul_factions":   # DESIGN/37 §2: the leader of the old way asks you; the other one is of the new way
			if not Sects.BASE.has(c.sect) or c.rank == "servant" or c.location != Souls.SECTS[c.sect] or float(Sects.state(l)[c.sect].quarrel) < day:
				return []
			var fa := Sects.factions(l, c.sect)
			return [] if (fa.old.lead as Dictionary).is_empty() or (fa["new"].lead as Dictionary).is_empty() else [fa.old.lead]
		"soul_seat":
			var ns: Dictionary = l.world.get("new_seat", {})
			return live.filter(func(p): return p.id == ns.get("id", "") and not ns.get("done", false) and p.sect == c.sect and c.location == Souls.SECTS.get(c.sect, "?"))
		"soul_door":   # DESIGN/41 §3: somebody else stands before the secret realm
			return near.filter(func(p): return SecretRealm.at(c.location) != "" and SecretRealm.is_open(l, c.location) and absi(int(p.realm) - c.realm) <= 1)
		"soul_warning":
			return live.filter(func(p): return Bonds.grudge(p, "me", day) >= 2)
		"soul_ambush":
			return live.filter(func(p): return Bonds.grudge(p, "me", day) >= 2 and p.goal.id == "revenge" and p.goal.to == "me" and float(p.inj) <= 0.0 and _with(l, "soul_warning", p) > 30.0 and not _killed_friend(p))
		"soul_avenger":
			return live.filter(func(p): return _killed_friend(p) and Bonds.grudge(p, "me", day) >= 1 and float(p.inj) <= 0.0 and Souls.power(p) > me - 6.0)
		"soul_rival_bet":
			return near.filter(func(p): return c.sect != "" and p.sect == c.sect and absf(Souls.power(p) - me) < 3.5 and int(p.nat[3]) > 20 and float(p.inj) <= 0.0)
		"soul_rival_day":
			return live.filter(func(p): return p.has("bet") and day >= float(p.bet))
		"soul_rival_wall":
			return live.filter(func(p): return String(p.get("ties", {}).get("me", "")) == "rival" and int(p.fails) >= 1)
		"soul_drink":
			return near.filter(func(p): return Bonds.opinion(l, p) >= 20.0 and float(p.met) >= 0.0)
		"soul_loan":
			return live.filter(func(p): return Bonds.opinion(l, p) >= 30.0 and p.goal.id == "earn" and Souls.is_great(p) and int(p.realm) <= c.realm + 1 and not p.has("loan"))
		"soul_debt":
			return live.filter(func(p): return p.has("loan") and day - float(p.loan[1]) >= 360.0)
		"soul_sworn":
			return live.filter(func(p): return Bonds.opinion(l, p) >= 75.0 and String(p.get("ties", {}).get("me", "")) == "friend" and Souls.age(p, day) >= 18.0)
		"soul_guard":
			return live.filter(func(p): return float(p.prog) >= 1.0 and Souls.is_great(p) and int(p.realm) < 4 and (Bonds.opinion(l, p) >= 35.0 or p.sect != "" and p.sect == c.sect and p.rank == "elder"))
		"soul_farewell":
			return live.filter(func(p): return Bonds.opinion(l, p) >= 35.0 and Souls.lifespan(p) - Souls.age(p, day) < 2.0)
		"soul_traitor":
			return live.filter(func(p): return Bonds.opinion(l, p) >= 25.0 and int(p.nat[2]) < -35 and int(p.nat[4]) < 20)
		"soul_wounded":
			return near.filter(func(p): return float(p.inj) > 50.0 and Bonds.grudge(p, "me", day) == 0)
		"soul_pupil":
			return near.filter(func(p): return int(p.realm) < c.realm and int(p.realm) <= 1 and int(p.nat[3]) < 10 and Bonds.opinion(l, p) > -10.0)
		"soul_senior":
			return near.filter(func(p): return int(p.realm) > c.realm and int(p.nat[1]) > -10 and int(p.nat[0]) > -20 and Bonds.opinion(l, p) > -15.0)
		"soul_blamed":
			var lie := false_story(l)
			return [] if lie.is_empty() else near.filter(func(p): return p.id != lie.by and p.id != lie.to and int(p.nat[0]) > -10)
		"soul_thanks":
			return near.filter(func(p): return Bonds.opinion(l, p) > -5.0 and float(p.met) < 0.0) if Deeds.fame(l, c.location).good >= 12.0 else []
		"soul_quarrel":
			return near.filter(func(p): return near.any(func(q): return q.id != p.id and Bonds.grudge(p, q.id, day) >= 1))
		"soul_feast":
			return live.filter(func(p): return p.has("rose") and day - float(p.rose) < 120.0 and (Bonds.opinion(l, p) >= 25.0 or p.sect != "" and p.sect == c.sect))
		# --- love: every one of these has gone through Kin.can_love first (Love.open)
		"love_asks":
			return near.filter(func(p): return Love.bond(p) == "" and Love.open(l, p) and Love.heart(p) >= Love.COURT and Souls.leaning(p) in ["hot", "proud", "honest"] and Love.answer(l, p) == "yes" and Love.speak_block(l, p) == "")
		"love_family":
			return near.filter(func(p): return Love.bond(p) == "lover" and Love.open(l, p) and day - float(p.love.me.since) > 60.0 and p.sect != "" and p.sect != c.sect)
		"love_far":
			return Love.partners(l).filter(func(p): return p.loc != c.location and day - float(p.get("seen_day", p.love.me.since)) > 300.0)
		"love_other":
			return near.filter(func(p): return p.has("asks") and Love.bond(p) != "" and Love.open(l, p))
		"love_rival":
			return near.filter(func(p): return (Love.bond(p) == "lover" or Love.heart(p) >= 40.0) and Love.open(l, p) and _rival(l, p, near) != "")
		"love_danger":
			return near.filter(func(p): return Love.bond(p) != "" and Love.open(l, p) and (float(p.inj) > 80.0 or c.injury_days > 50.0))
		"love_quarrel":
			return near.filter(func(p): return Love.bond(p) != "" and Love.open(l, p) and Bonds.fit(Bonds.my_nature(l), p.nat) < 0.05 and Love.heart(p) < 80.0)
		"love_part":
			return near.filter(func(p): return Love.bond(p) != "" and Love.open(l, p) and Love.heart(p) < 22.0)
		"love_old":
			return near.filter(func(p):
				var a := Souls.age(p, day) / Souls.lifespan(p)
				var b := c.age_years() / c.lifespan()
				return Love.bond(p) != "" and Love.open(l, p) and maxf(a, b) > 0.75 and minf(a, b) < 0.5)
		"love_death":
			return (l.world.souls.list as Dictionary).values().filter(func(p): return p.has("died") and day - float(p.died) < 300.0 and Love.bond(p) != "")
		"love_wish":
			return near.filter(func(p): return Love.bond(p) == "spouse" and Love.open(l, p) and String(p.get("wish", "")) == "" and Souls.age(p, day) < Souls.lifespan(p) * 0.5 and c.age_years() < c.lifespan() * 0.5)
		# --- children
		"child_birth", "child_word", "child_question", "child_sword", "child_secret", "child_road":
			var nx := Children.next_scene(l)
			return [nx[1]] if not nx.is_empty() and nx[0] == ev and (ev == "child_birth" or nx[1].loc == c.location) else []
		"child_other":   # the two parents, and somebody small behind the door
			return Children.mine(l).filter(func(k): return k.loc == c.location and Children.age(l, k) >= 5.0 and Children.age(l, k) < 12.5 and near.any(func(p): return p.id == (k.m if c.gender == "male" else k.f) and Love.heart(p) < 80.0))
		"child_absent":
			return Children.mine(l).filter(func(k): return float(k.care) < 22.0 and Children.age(l, k) >= 9.0)
		"child_proud":
			return Children.grown(l).filter(func(p): return p.has("rose") and day - float(p.rose) < 150.0)
		"child_lost":
			return Kin.children(l, "me").map(func(id): return Souls.get_soul(l, id)).filter(func(p): return p.has("died") and day - float(p.died) < 300.0)
		# --- after a succession
		"heir_funeral":
			return near.slice(0, 1) if l.world.has("heir") and day - float(l.world.heir.day) < 90.0 else []
		"heir_friend":
			return near.filter(func(p): return l.world.has("heir") and l.world.heir.how != "stranger" and (p.get("mem", []) as Array).any(func(m): return m[1] == "favour" and m[2] == "me" and String(m[4]).begins_with("You are the")))
		"heir_enemy":
			return live.filter(func(p): return l.world.has("heir") and Bonds.grudge(p, "me", day) >= 2 and String(p.grudge.me.why).begins_with("You are the") and float(p.inj) <= 0.0 and Souls.power(p) < me + 6.0)
		"heir_secret":
			return near.filter(func(p): return l.world.has("heir") and day - float(l.world.heir.day) > 400.0 and (p.get("mem", []) as Array).any(func(m): return m[2] == l.world.heir.of and absf(float(m[3])) >= 8.0))
		"soul_funeral":
			return (l.world.souls.list as Dictionary).values().filter(func(p): return p.has("died") and day - float(p.died) < 200.0 and String(p.get("how", "")) != "your hand" and Bonds.opinion(l, p) >= 35.0)
	return []

## Somebody of your gender who has an eye on the one you love ("" if there is nobody).
static func _rival(l: Life, p: Dictionary, near: Array) -> String:
	for q in near:
		if q.id != p.id and q.g == l.c.gender and not Love.alone(q) and Kin.can_love(l, q.id, p.id) == "" and (Love.heart(p, q.id) >= 12.0 or int(q.nat[3]) > 30) and Love.others(l, q, p.id).is_empty():
			return q.id
	return ""

static func _with(l: Life, ev: String, p: Dictionary) -> float:
	return l.c.day - float(state(l)["with"].get("%s|%s" % [ev, p.id], l.c.day))

static func _killed_friend(p: Dictionary) -> bool:
	return (p.get("mem", []) as Array).any(func(m): return m[1] == "murder" and m[2] == "me")

## A story that is told here about you and is not true: {} or the deed.
static func false_story(l: Life) -> Dictionary:
	for e in Deeds.all(l):
		if String(e.get("liar", "")) == "me" and e.to != "me" and not e.get("cleared", false) and String((e.known as Dictionary).get(l.c.location, ["", "", 0])[0]) == "wrong" and float(e.good) < 0.0:
			return e
	return {}

static func _other(l: Life, ev: String, p: Dictionary, r: RandomNumberGenerator) -> String:
	match ev:
		"soul_quarrel":
			for q in Souls.where(l, l.c.location):
				if q.id != p.id and Bonds.grudge(p, q.id, l.c.day) >= 1:
					return q.id
		"soul_factions":
			return Sects.factions(l, l.c.sect)["new"].lead.id
		"love_rival": return _rival(l, p, Souls.where(l, l.c.location))
		"love_other": return String(p.get("asks", ""))
		"heir_funeral", "heir_friend", "heir_enemy", "heir_secret": return "=" + Legacy.hero_name(l, String(l.world.heir.of))
		"child_birth", "child_word", "child_question", "child_sword", "child_secret", "child_road", "child_absent", "child_proud", "child_lost", "child_other":
			return String(p.m if l.c.gender == "male" else p.f)   # the other parent
		"soul_avenger":
			for m in p.mem:
				if m[1] == "murder" and m[2] == "me":
					return "=" + String(m[4]).trim_prefix("You killed ").trim_suffix(".")
		"soul_farewell", "soul_traitor", "soul_funeral":
			var all := Souls.living(l).filter(func(q): return q.id != p.id)
			all.sort_custom(func(a, b): return int(p.bonds.get(a.id, 0)) > int(p.bonds.get(b.id, 0)))
			if not all.is_empty():
				return all[0 if ev != "soul_traitor" else r.randi() % all.size()].id
		"soul_blamed":
			return "=" + String(false_story(l).get("whom", "somebody"))
	return ""

static func sum_of(l: Life, ev: String, p: Dictionary) -> int:
	match ev:
		"soul_loan": return maxi(60, roundi((int(Souls.PILL.get(int(p.realm), 300)) - int(p.stones)) * 0.5 / 10.0) * 10)
		"soul_debt": return int((p.get("loan", [0, 0]) as Array)[0])
		"soul_warning", "soul_ambush": return Bonds.peace_cost(p)
		"soul_farewell": return 100 + 60 * int(p.realm) * int(p.realm)
		"soul_traitor": return 120 + 40 * int(p.realm)
		"soul_feast": return Bonds.gift_size(p)
		"soul_rival_bet", "soul_rival_day": return 60 * int(p.realm) * int(p.realm)
	return Bonds.gift_size(p)

# ---------------------------------------------------------------- what Ink asks for
static func who(l: Life) -> Dictionary:
	return find(l, String((l.world.get("soul_ev", {}) as Dictionary).get("id", "")))

## A soul, or a child.
static func find(l: Life, id: String) -> Dictionary:
	var p := Souls.get_soul(l, id)
	return p if not p.is_empty() else Children.all(l).get(id, {})

static func other(l: Life) -> Dictionary:
	return Souls.get_soul(l, String((l.world.get("soul_ev", {}) as Dictionary).get("other", "")))

static func word(l: Life, what: String) -> String:
	var ev: Dictionary = l.world.get("soul_ev", {})
	var p := who(l)
	if what.begins_with("other"):
		if String(ev.get("ev", "")).begins_with("heir_") and what != "other":   # the dead hero
			var dead: Array = Legacy.heroes(l).filter(func(h): return h.id == String((l.world.get("heir", {}) as Dictionary).get("of", "")))
			return _pronoun({"g": dead[0].g if not dead.is_empty() else "male"}, what.trim_prefix("other_"))
		var o := String(ev.get("other", ""))
		var q := other(l)
		if what == "other":
			return o.trim_prefix("=") if o.begins_with("=") else String(q.get("name", "somebody"))
		return _pronoun(q, what.trim_prefix("other_"))
	if p.is_empty():
		return ""
	match what:
		"name": return p.name
		"given": return String(p.name).get_slice(" ", 1)
		"title": return Souls.title(p)
		"realm": return Souls.shown(p)
		"age": return str(floori(Souls.age(p, l.c.day)))
		"sect": return p.sect
		"place": return String(l.here().get("name", ""))
		"n": return str(int(ev.get("n", 0)))
		"why":   # in a quarrel: what the other one has done
			var whom := String(ev.get("other", "")) if String(ev.get("ev", "")) == "soul_quarrel" else "me"
			return String((p.get("grudge", {}).get(whom, {}) as Dictionary).get("why", "It is an old story."))
		"child": return "daughter" if p.g == "female" else "son"
		"parent": return "mother" if l.c.gender == "female" else "father"
		"role": return Legacy._role(l, String((l.world.get("heir", {}) as Dictionary).get("how", "")), Kin.me(l))
		"spouse": return "wife" if p.g == "female" else "husband"
		"name1", "name2", "name3":
			var r := Souls.dice(l, "names|%s" % p.id)
			var out := ""
			for i in int(what.right(1)):
				out = "%s %s" % [String(p.name).get_slice(" ", 0), CharNames.random(p.g, r, "").given]
			return out
		"winner": return String(ev.get("winner", "nobody"))
		"how": return String(p.get("how", ""))
		"rumour":
			var e := false_story(l) if String(ev.get("ev", "")) == "soul_blamed" else Deeds.fame(l, l.c.location).best as Dictionary
			return "" if e.is_empty() else BondsText.rumour(l, e, l.c.location)
	return _pronoun(p, what)

static func _pronoun(p: Dictionary, what: String) -> String:
	var f := String(p.get("g", "male")) == "female"
	return {"he": "she" if f else "he", "him": "her" if f else "him", "his": "her" if f else "his", "He": "She" if f else "He", "His": "Her" if f else "His", "himself": "herself" if f else "himself"}.get(what, "")

static func is_so(l: Life, what: String) -> bool:
	var p := who(l)
	if p.is_empty():
		return false
	var i := People.AXES.find(what)
	if i >= 0:
		return int(p.nat[i]) >= 35
	for a in People.AXES.size():
		if People.OPPOSITE[People.AXES[a]] == what:
			return int(p.nat[a]) <= -35
	match what:
		"friend": return Bonds.opinion(l, p) >= 40.0
		"sworn": return String(p.get("ties", {}).get("me", "")) == "sworn"
		"stronger": return int(p.realm) > l.c.realm
		"weaker": return int(p.realm) < l.c.realm
		"same_sect": return p.sect != "" and p.sect == l.c.sect
		"feud": return Bonds.grudge(p, "me", l.c.day) == 3
		"old": return Souls.age(p, l.c.day) > Souls.lifespan(p) * 0.75
		"first": return float(p.met) < 0.0
		"lover", "spouse": return Love.bond(p) == what
		"loved": return Love.bond(p) != ""
		"open": return Love.open(l, p)
		"alone": return Love.alone(p)
		"shares": return Love.shares(p)
		"girl": return p.g == "female"
		"close": return float(p.get("care", 50.0)) >= 55.0
		"mother": return l.c.gender == "female"
		"hurt": return float(p.get("inj", 0.0)) > 30.0
		"both": return not other(l).is_empty() and not other(l).has("died")   # the other parent is alive
		"son": return String((l.world.get("heir", {}) as Dictionary).get("how", "")) != "stranger" and Legacy._role(l, String((l.world.get("heir", {}) as Dictionary).get("how", "")), Kin.me(l)) != "disciple"
		"stranger": return String((l.world.get("heir", {}) as Dictionary).get("how", "")) == "stranger"
		"mine", "against":   # the new head and the side you once took
			var ns: Dictionary = l.world.get("new_seat", {})
			return String(ns.get("voice", "")) != "" and (ns.voice == ns.way) == (what == "mine")
	return false

static func can(l: Life, what: String) -> bool:
	match what:
		"adult":   # nights: the switch is on, and both are grown up and free to choose
			GameSettings.load_once()
			var p := who(l)
			return GameSettings.adult and not p.is_empty() and Love.open(l, p) and Love.bond(p) != ""
		"pill": return int(l.c.items.get("healing_pill", 0)) > 0
		"pay": return l.c.spirit_stones >= int((l.world.get("soul_ev", {}) as Dictionary).get("n", 0))
	return false

const SAID := {"favour": "You stood by {him} when it counted.", "respect": "You treated {him} with respect.", "rescue": "You saved {his} life.", "insult": "You insulted {him}.", "betrayal": "You betrayed {his} trust.",
	"harm": "You hurt {him} in earnest.", "peace": "You buried the old quarrel."}

const LOVE := ["warm", "warmer", "cool", "cold", "lover", "spouse", "part", "part_friends", "refused", "told", "wish_yes", "wish_no", "night"]

## Everything here asks Kin again, through Love: a wrong word in a text can do no harm.
static func _love(l: Life, p: Dictionary, what: String) -> void:
	match what:
		"warm": Love.warm(l, p, "me", 7.0)
		"warmer": Love.warm(l, p, "me", 14.0)
		"cool": Love.warm(l, p, "me", -9.0)
		"cold": Love.warm(l, p, "me", -20.0)
		"lover":
			if Love.join(l, p, "me", "lover", l.c.day):
				Souls._note(p, l.c.day, "fell in love with %s" % l.c.name)
		"spouse":
			if Love.join(l, p, "me", "spouse", l.c.day):
				Souls._note(p, l.c.day, "became the Dao companion of %s" % l.c.name)
				Souls._push(l, l.c.day, 70.0, "%s and %s have bowed three times before Heaven. They are Dao companions now." % [l.c.name, p.name], p.id)
				Love.warm(l, p, "me", 10.0)
				if p.rank != "elder" or p.sect == l.c.sect:   # a shared home
					var homes := l.c.caves.keys().filter(func(x): return String(l.c.caves[x].kind) == "own")
					p.home = homes[0] if not homes.is_empty() else l.c.location
		"part": Love.part(l, p)
		"part_friends": Love.part(l, p, 0.0)
		"refused": Love.refused(l, p)
		"told": p.erase("asks")
		"wish_yes":
			p["wish"] = "yes"
			l.world["wants_child"] = true
		"wish_no": p["wish"] = "no"
		"night":
			if can(l, "adult"):
				Love.warm(l, p, "me", 8.0)
				p["night_day"] = l.c.day

static func act(l: Life, what: String) -> void:
	var ev: Dictionary = l.world.get("soul_ev", {})
	var p := who(l)
	if what.begins_with("other_"):
		p = other(l)
		what = what.trim_prefix("other_")
	if p.is_empty():
		return
	if what.begins_with("kid_"):
		Children.shape(p, what.trim_prefix("kid_"))
		if Children.all(l).has(p.id) and String(ev.ev) in Children.SCENES and not (p.ups as Array).any(func(u): return u[0] == ev.ev):
			p.ups.append([ev.ev, what.trim_prefix("kid_")])
		return
	if what == "rival_foe":   # love_rival: the fight is against the other one
		l.world["soul_foe"] = String(ev.get("other", ""))
		return
	if what.begins_with("name") and Children.all(l).has(p.id):
		p.name = word(l, what)
		Kin.tree(l)[p.id].name = p.name
		l.c.add_log("A %s is born: %s." % ["daughter" if p.g == "female" else "son", p.name], true)
		return
	p.met = maxf(float(p.met), l.c.day)
	if LOVE.has(what):
		_love(l, p, what)
		return
	var n := int(ev.get("n", 0))
	if SAID.has(what):
		var t := String(SAID[what]).replace("{him}", _pronoun(p, "him")).replace("{his}", _pronoun(p, "his"))
		if not p.has("died"):
			Bonds.remember(l, p, what, "me", t)
		if what in ["rescue"]:
			Deeds.add(l, "rescue", "me", p.id, 14.0, 2.0)
		return
	match what:
		"kill": Bonds.killed(l, p)
		"heal":
			if can(l, "pill"):
				l.c.items.healing_pill = int(l.c.items.healing_pill) - 1
				p.inj = 0.0
				Bonds.remember(l, p, "rescue", "me", "You gave a Meridian Healing Pill to heal a deep wound.")
				Deeds.add(l, "rescue", "me", p.id, 14.0, 2.0)
		"pay":
			n = mini(n, l.c.spirit_stones)
			l.c.spirit_stones -= n
			p.stones = int(p.stones) + n
			if String(ev.get("ev", "")) == "soul_loan":
				p["loan"] = [n, l.c.day]
		"get":
			l.c.spirit_stones += n
			p.stones = maxi(0, int(p.stones) - n)
			if String(ev.get("ev", "")) == "soul_debt":
				p.erase("loan")
		"sworn", "disciple", "rival":
			Bonds.ready(p)
			p.ties["me"] = what
			Souls._note(p, l.c.day, {"sworn": "swore siblinghood with %s", "disciple": "became a disciple of %s", "rival": "became a rival of %s"}[what] % l.c.name)
			if what == "rival":
				p["bet"] = l.c.day + 90.0
		"voice_old", "voice_new":
			if not l.world.has("voice"):
				l.world["voice"] = {}
			l.world.voice[l.c.sect] = what.trim_prefix("voice_")
		"calm_sect":
			Sects.state(l)[l.c.sect].quarrel = -1.0
			Sects.praise(l, l.c.sect, 5.0)
		"seat_gift":
			l.c.contribution += 200
			l.c.spirit_stones += 120
			l.news.append("The new head of the sect does not forget: 200 contribution and 120 spirit stones.")
			Bonds.remember(l, p, "favour", "me", "You sat beside me when it was still dangerous.")
		"insight": p.prog = minf(1.0, float(p.prog) + 0.4)
		"luck": p["luck"] = 0.25
		"die": Souls._die(l, p, l.c.day, "old age")
		"leave":
			p.loc = p.home
			p.goal = {"id": "train", "why": "", "to": "", "left": 3}
		"duel":
			var q := other(l)
			if not q.is_empty():
				var win := Bonds.duel(l, p, q, l.c.day, Souls.dice(l, "quarrel|%d" % floori(l.c.day)))
				ev["winner"] = win.name
		"clear":   # the false story is corrected here, and the truth travels on
			var e := false_story(l)
			if not e.is_empty():
				e.known[l.c.location][0] = "true"
				e["cleared"] = true
	if String(ev.get("ev", "")) == "soul_rival_day":
		p.erase("bet")
