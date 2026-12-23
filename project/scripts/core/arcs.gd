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
	"soul_thanks": [28, 1100, 100000], "soul_drink": [26, 400, 1800],
}

static func state(l: Life) -> Dictionary:
	if not l.world.has("arcs"):
		l.world["arcs"] = {"last": l.c.day, "seen": {}, "with": {}}
	return l.world.arcs

## The event that comes now: {ev, id, other, n}, or {}.
static func due(l: Life) -> Dictionary:
	var s := state(l)
	if l.c.day - float(s.last) < EVERY and not l.world.has("mercy"):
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
	if d.ev == "soul_seat":
		l.world.new_seat["done"] = true
	return d.ev

static func candidates(l: Life, ev: String) -> Array:
	var c := l.c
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
		"soul_funeral":
			return (l.world.souls.list as Dictionary).values().filter(func(p): return p.has("died") and day - float(p.died) < 200.0 and String(p.get("how", "")) != "your hand" and Bonds.opinion(l, p) >= 35.0)
	return []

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
	return Souls.get_soul(l, String((l.world.get("soul_ev", {}) as Dictionary).get("id", "")))

static func other(l: Life) -> Dictionary:
	return Souls.get_soul(l, String((l.world.get("soul_ev", {}) as Dictionary).get("other", "")))

static func word(l: Life, what: String) -> String:
	var ev: Dictionary = l.world.get("soul_ev", {})
	var p := who(l)
	if what.begins_with("other"):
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
		"realm": return Cultivation.realm_label(int(p.realm), int(p.layer))
		"age": return str(floori(Souls.age(p, l.c.day)))
		"sect": return p.sect
		"place": return String(l.here().get("name", ""))
		"n": return str(int(ev.get("n", 0)))
		"why":   # in a quarrel: what the other one has done
			var whom := String(ev.get("other", "")) if String(ev.get("ev", "")) == "soul_quarrel" else "me"
			return String((p.get("grudge", {}).get(whom, {}) as Dictionary).get("why", "It is an old story."))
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
		"mine", "against":   # the new head and the side you once took
			var ns: Dictionary = l.world.get("new_seat", {})
			return String(ns.get("voice", "")) != "" and (ns.voice == ns.way) == (what == "mine")
	return false

static func can(l: Life, what: String) -> bool:
	match what:
		"pill": return int(l.c.items.get("healing_pill", 0)) > 0
		"pay": return l.c.spirit_stones >= int((l.world.get("soul_ev", {}) as Dictionary).get("n", 0))
	return false

const SAID := {"favour": "You stood by {him} when it counted.", "respect": "You treated {him} with respect.", "rescue": "You saved {his} life.", "insult": "You insulted {him}.", "betrayal": "You betrayed {his} trust.",
	"harm": "You hurt {him} in earnest.", "peace": "You buried the old quarrel."}

static func act(l: Life, what: String) -> void:
	var ev: Dictionary = l.world.get("soul_ev", {})
	var p := who(l)
	if what.begins_with("other_"):
		p = other(l)
		what = what.trim_prefix("other_")
	if p.is_empty():
		return
	p.met = maxf(float(p.met), l.c.day)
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
