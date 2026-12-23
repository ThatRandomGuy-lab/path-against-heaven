class_name OwnSect
extends RefCounted
## DESIGN/42 (P1): a sect that you lead: founded by you, or an old one whose seat you have taken. It is a sect like the others
## (Sects.state), with some more fields: gate, pay, focus, build {id: level}, work {id, until}, offices {id: soul}, loyal 0..100.
## State: life.world.lead = the name of the sect you lead ("" = none); life.world.own = {name: {seat, motto, day, by}} founded
## sects, which outlive you.

const COST := 5000
const FOLLOWERS := 2
const SEATS := {"hermits_peak": "a peak above the clouds, where the wind never sleeps", "spirit_spring": "a valley around a spring that breathes Qi", "thundercloud_cliffs": "cliffs that the lightning visits every night", "deep_forest": "a clearing among trees that are older than any sect",
	"forest_edge": "the last hill before the great forest", "iron_tusk_hills": "red hills full of iron", "rockfall_ravine": "a gorge with a hundred caves", "mistvenom_marsh": "an island of black rock in the marsh"}
const MOTTOS := ["The mountain does not ask who climbs it.", "One bowl, one roof, one sword.", "Heaven has closed the door. We build a window.", "Nobody is too small.", "First the hand, then the sword, then the heart."]
const GATE := {"few": ["Few and gifted", 1, 3], "balanced": ["Balanced", 2, 4], "all": ["Everybody who can walk up the stairs", 5, 5]}   # [name, newcomers in a spring, worst root]
const PAY := {"thin": ["Thin", 0.6, -0.55], "normal": ["Normal", 1.0, 0.0], "generous": ["Generous", 1.5, 0.4]}                              # [name, stones, loyalty a month]
const FOCUS := {"training": "Training", "crafts": "Crafts", "trade": "Trade", "guard": "Guarding the land"}
const BUILD := {
	"dorm": ["Dormitories", "Room for twelve more disciples at each level."],
	"pills": ["Pill Hall", "Once a year it pays the great pill of your best disciple (level 2: two of them)."],
	"forge": ["Forge", "Sixty spirit stones a month at each level."],
	"library": ["Library", "Everybody learns 6 % faster at each level, and you find more in it, too."],
	"array": ["Gathering Array", "The Qi of your seat rises by 0.15 at each level."],
	"walls": ["Walls and Watchtowers", "Raids and wars take less from you."],
}
const PRICE := [1200, 3500, 9000]
const MONTHS := [3, 7, 12]
const OFFICES := {"elder": "Grand Elder", "pills": "Hall Master of Pills", "swords": "Hall Master of Swords", "gate": "Hall Master of the Gate"}
const CHALLENGE_YEARS := 10.0
const TASKS := {"hunt": ["Hunt beasts", 2, "Pelts, bones and stones for the treasury."], "escort": ["Guard a caravan", 3, "Good pay, and some danger."], "talent": ["Look for a gifted child of the world", 5, "Somebody with a good root may come in spring."], "listen": ["Listen on the roads", 2, "What people say in far places."]}

# ---------------------------------------------------------------- reading
static func lead(l: Life) -> String:
	return String(l.world.get("lead", ""))

static func leads(l: Life, sect: String) -> bool:
	return sect != "" and lead(l) == sect

static func seat(l: Life) -> String:
	return String(Souls.SECTS.get(lead(l), ""))

static func at_seat(l: Life) -> bool:
	return lead(l) != "" and l.c.location == seat(l)

static func data(l: Life) -> Dictionary:
	return _full(Sects.state(l)[lead(l)]) if lead(l) != "" else {}

static func _full(s: Dictionary) -> Dictionary:
	for k in {"gate": "balanced", "pay": "normal", "focus": "training", "build": {}, "work": {}, "offices": {}, "loyal": 60.0}:
		if not s.has(k):
			s[k] = {"gate": "balanced", "pay": "normal", "focus": "training", "build": {}, "work": {}, "offices": {}, "loyal": 60.0}[k]
	return s

static func level(l: Life, sect: String, b: String) -> int:
	return int((Sects.state(l).get(sect, {}).get("build", {}) as Dictionary).get(b, 0))

static func officer(l: Life, id: String) -> Dictionary:
	var p := Souls.get_soul(l, String(data(l).offices.get(id, "")))
	return p if not p.is_empty() and not p.has("died") and p.sect == lead(l) else {}

static func room(l: Life, sect: String) -> int:
	return 12 + 12 * level(l, sect, "dorm")

# ---------------------------------------------------------------- the lists of sects know yours
static var _for := ""

## The three old sects, and those founded in this life. Called whenever another life is looked at, and after founding.
static func sync(l: Life, force := false) -> void:
	var key := "%d|%d" % [l.get_instance_id(), (l.world.get("own", {}) as Dictionary).size()]
	if key == _for and not force:
		return
	_for = key
	Souls.SECTS = Souls.OLD_SECTS.duplicate()
	Sects.BASE = Sects.OLD_BASE.duplicate()
	Crowd.START = Crowd.OLD_START.duplicate(true)
	for nm in l.world.get("own", {}):
		var o: Dictionary = l.world.own[nm]
		Souls.SECTS[nm] = o.seat
		Sects.BASE[nm] = 60.0
		var d := level(l, nm, "dorm") if l.world.has("sects") else 0
		Crowd.START[o.seat] = [80 + 160 * d, 10 + 60 * d, 1 + 5 * d]

# ---------------------------------------------------------------- founding
## Who would come with you: [soul, ...], the closest first.
static func followers(l: Life) -> Array:
	var out := Souls.living(l).filter(func(p): return String((p.get("ties", {}) as Dictionary).get("me", "")) in ["disciple", "sworn"] or Love.bond(p) != "" or Bonds.opinion(l, p) >= (50.0 if p.sect == "" else 65.0) or Kin.word(l, p.id, "me") in ["son", "daughter"])
	out = out.filter(func(p): return not p.id in Sects.state(l).values().map(func(x): return x.head) and not p.has("fix"))
	out.sort_custom(func(a, b): return Bonds.opinion(l, a) > Bonds.opinion(l, b))
	return out.slice(0, 8)

static func found_block(l: Life) -> String:
	if lead(l) != "":
		return "you already lead a sect"
	if l.c.realm < 3:
		return "a founder needs a Golden Core"
	if followers(l).size() < FOLLOWERS:
		return "at least two people must follow you"
	if not SEATS.has(l.c.location) or Souls.SECTS.values().has(l.c.location):
		return "not a seat for a sect"
	return "" if l.c.spirit_stones >= COST else "%d spirit stones" % COST

static func name_block(l: Life, nm: String) -> String:
	var t := nm.strip_edges()
	if t.length() < 3 or t.length() > 24:
		return "3 to 24 letters"
	return "this name is taken" if Souls.SECTS.has(full_name(t)) else ""

static func full_name(nm: String) -> String:
	var t := nm.strip_edges()
	return t if t.ends_with("Sect") or t.ends_with("Palace") or t.ends_with("Pavilion") or t.ends_with("Hall") else t + " Sect"

static func found(l: Life, nm: String, motto: String) -> bool:
	if found_block(l) != "" or name_block(l, nm) != "":
		return false
	var c := l.c
	var name := full_name(nm)
	var them := followers(l)
	Sects.state(l)
	c.spirit_stones -= COST
	if not l.world.has("own"):
		l.world["own"] = {}
	l.world.own[name] = {"seat": c.location, "motto": motto, "day": c.day, "by": c.name}
	l.world.sects[name] = _full({"stones": 2500.0, "name": 5.0, "head": "me", "way": "old", "quarrel": -1.0})
	sync(l, true)
	Crowd.state(l)[c.location] = (Crowd.START[c.location] as Array).duplicate()
	if c.sect != "":
		_leave_old(l)
	l.world["lead"] = name
	c.sect = name
	c.rank = "master"
	c.contribution = 0
	c.caves[c.location] = {"qi": float(WorldMap.loc(c.location).qi) + 0.2, "kind": "own", "until": -1.0}
	for p in them:
		_join(l, p, name)
	c.add_log("Founded the %s. \"%s\"" % [name, motto], true)
	Souls._push(l, c.day, 120.0, "%s has founded a sect: the %s, at %s. %d people were standing in the wind when the name was spoken for the first time." % [c.name, name, WorldMap.loc(c.location).name, them.size() + 1], "")
	Deeds.add(l, "found", "me", "", 6.0, 45.0)["whom"] = name
	return true

static func _join(l: Life, p: Dictionary, sect: String) -> void:
	p.sect = sect
	p.home = Souls.SECTS[sect]
	p.loc = p.home
	p.rank = Souls.rank_for(sect, int(p.realm), int(p.layer))
	Souls._note(p, l.c.day, "followed %s into the %s" % [l.c.name, sect])

static func _leave_old(l: Life) -> void:
	var old := l.c.sect
	for p in Sects.members(l, old):
		if p.rank == "elder":
			Bonds.remember(l, p, "insult", "me", "You left the %s to found your own." % old, 0.8)
	Sects.praise(l, old, -4.0)

# ---------------------------------------------------------------- the seat of an old sect
static func may_run(l: Life) -> bool:
	return l.c.realm >= 3 and l.c.sect != "" and l.c.rank in ["core", "guest", "elder"] and Sects.BASE.has(l.c.sect)

static func challenge_block(l: Life) -> String:
	if not may_run(l):
		return "core disciple with a Golden Core"
	var h := String(Sects.state(l)[l.c.sect].head)
	if h == "me":
		return "you lead it"
	if h.begins_with("p:"):
		return "nobody challenges a Patriarch and lives"
	var w := ceili(float(l.world.get("seat_day", -100000.0)) + CHALLENGE_YEARS * 360.0 - l.c.day)
	return "again in %d years" % ceili(w / 360.0) if w > 0 else "you are injured" if l.c.injury_days > 0.0 else ""

## The duel for the seat has been fought (Life.apply_fight).
static func after_challenge(l: Life, won: bool) -> Array:
	if not l.world.has("seat_fight"):
		return []
	l.world.erase("seat_fight")
	l.world["seat_day"] = l.c.day
	if not won:
		Sects.state(l)[l.c.sect]["loyal"] = 60.0
		return ["You kneel before the old head of the sect, as the law demands. For ten years nobody will hear you on this matter."]
	take_seat(l, l.c.sect)
	return ["The sword of the old head lies in the dust. One after the other the elders kneel down. You lead the %s now." % l.c.sect]

static func take_seat(l: Life, sect: String) -> void:
	l.world["lead"] = sect
	var s := _full(Sects.state(l)[sect])
	s.head = "me"
	s.loyal = 55.0
	l.c.rank = "master"
	l.c.add_log("Took the seat of the %s." % sect, true)
	Souls._push(l, l.c.day, 130.0, "The %s has a new head: %s, %s." % [sect, l.c.name, l.c.label()], "")
	Deeds.add(l, "found", "me", "", 2.0, 45.0)["whom"] = sect

static func lose_seat(l: Life, why: String, to := "") -> void:
	var sect := lead(l)
	if sect == "":
		return
	Sects.state(l)[sect].head = to if to != "" else "gone"
	l.world.erase("lead")
	if l.c.sect == sect:
		l.c.rank = "guest"
	l.news.append(why)
	Souls._push(l, l.c.day, 100.0, why, to)

# ---------------------------------------------------------------- decisions
static func set_choice(l: Life, what: String, v: String) -> void:
	data(l)[what] = v

static func build_block(l: Life, id: String) -> String:
	var s := data(l)
	var n := level(l, lead(l), id)
	if n >= 3:
		return "finished"
	if not (s.work as Dictionary).is_empty():
		return "the builders are busy"
	return "" if float(s.stones) + l.c.spirit_stones >= PRICE[n] else "%d spirit stones" % PRICE[n]

## Paid from the treasury first, the rest from your own purse.
static func build(l: Life, id: String) -> bool:
	if build_block(l, id) != "":
		return false
	var s := data(l)
	var cost: float = PRICE[level(l, lead(l), id)]
	var from_sect := minf(float(s.stones), cost)
	s.stones = snappedf(float(s.stones) - from_sect, 0.1)
	l.c.spirit_stones -= roundi(cost - from_sect)
	s.work = {"id": id, "until": l.c.day + MONTHS[level(l, lead(l), id)] * 30.0}
	return true

static func give(l: Life, n: int) -> void:
	n = mini(n, l.c.spirit_stones)
	l.c.spirit_stones -= n
	data(l).stones = float(data(l).stones) + n
	data(l).loyal = minf(100.0, float(data(l).loyal) + n / 400.0)

static func appoint(l: Life, office: String, id: String) -> void:
	var o: Dictionary = data(l).offices
	for k in o.keys():
		if o[k] == id:
			o.erase(k)
	o[office] = id
	var p := Souls.get_soul(l, id)
	Bonds.remember(l, p, "favour", "me", "You made %s %s." % ["her" if p.g == "female" else "him", OFFICES[office]], 1.2)

# ---------------------------------------------------------------- your disciples
static func teach_block(l: Life, p: Dictionary) -> String:
	if int(p.realm) >= l.c.realm:
		return "too strong to learn from you"
	var w := ceili(float(p.get("taught", -1000.0)) + 180.0 - l.c.day)
	return "in %d days" % w if w > 0 else ""

static func teach(l: Life, p: Dictionary) -> String:
	p["taught"] = l.c.day
	p.prog = minf(1.0, float(p.prog) + 6.0 / Souls.months_for(p))
	Bonds.remember(l, p, "favour", "me", "You gave a whole month to teach.", 1.4)
	if not String((p.ties as Dictionary).get("me", "")) in ["sworn", "disciple", "friend"] and Bonds.opinion(l, p) >= 30.0:
		p.ties["me"] = "disciple"
	l.pass_time(30.0)
	return "For thirty days you get up before the sun and correct one single movement. On the last evening it is right. %s does it once more, and once more, and does not want to go to bed." % p.name

static func send(l: Life, p: Dictionary, task: String) -> String:
	p.goal = {"id": "task", "why": TASKS[task][0].to_lower(), "to": task, "left": int(TASKS[task][1])}
	return "%s bows, and is through the gate before the ink on the order is dry." % p.name

static func judge(l: Life, p: Dictionary, good: bool) -> String:
	p["judged"] = l.c.day
	if good:
		Bonds.remember(l, p, "favour", "me", "You praised %s before everybody." % ("her" if p.g == "female" else "him"), 0.8)
		data(l).loyal = minf(100.0, float(data(l).loyal) + 0.5)
		return "You speak the name before the whole court. %s turns red up to the ears, and stands two fingers taller." % p.name
	Bonds.remember(l, p, "insult", "me", "You punished %s before everybody." % ("her" if p.g == "female" else "him"), 0.8)
	data(l).loyal = clampf(float(data(l).loyal) + (0.8 if Bonds.opinion(l, p) > -20.0 else -1.0), 0.0, 100.0)
	return "Three days before the wall, without food. %s bows without a word. Nobody in the court dares to cough." % p.name

static func promote(l: Life, p: Dictionary) -> String:
	var up: String = {"servant": "outer", "outer": "inner", "inner": "elder"}.get(String(p.rank), "")
	if up == "":
		return ""
	p.rank = up
	p["raised"] = up
	Bonds.remember(l, p, "favour", "me", "You raised %s in rank." % ("her" if p.g == "female" else "him"), 1.2)
	Souls._note(p, l.c.day, "was made %s by %s" % ["an elder" if up == "elder" else Cultivation.rank_with_article(up), l.c.name])
	return "A new robe lies over your arm. %s looks at it, and does not dare to take it. You put it on those shoulders yourself." % p.name

static func expel(l: Life, p: Dictionary) -> String:
	p.sect = ""
	p.rank = "none"
	p.home = "wanbao_city"
	Bonds.remember(l, p, "insult", "me", "You drove %s out of the sect." % ("her" if p.g == "female" else "him"), 2.4)
	data(l).loyal = maxf(0.0, float(data(l).loyal) - 1.5)
	Souls._note(p, l.c.day, "was driven out of the %s" % lead(l))
	return "The robe stays on the stairs. %s walks down to the gate without it, in the rain, and does not look back." % p.name

## Once a month for somebody on a task (Souls._live).
static func work(l: Life, p: Dictionary, r: RandomNumberGenerator) -> void:
	if int(p.goal.left) > 0:
		return
	var s: Dictionary = Sects.state(l).get(p.sect, {})
	if s.is_empty():
		return
	var k := pow(int(p.realm), 1.6)
	match String(p.goal.to):
		"hunt":
			s.stones = float(s.stones) + r.randf_range(60, 130) * k
			_risk(l, p, r, 0.05)
		"escort":
			s.stones = float(s.stones) + r.randf_range(120, 220) * k
			_risk(l, p, r, 0.08)
		"talent":
			if r.randf() < 0.6:
				s["promise"] = int(s.get("promise", 0)) + 1
				l.news.append("%s has found somebody with a rare root in a village that is on no map. In spring there will be a knock at your gate." % p.name)
			else:
				l.news.append("%s comes back with sore feet, and with nobody." % p.name)
		"listen":
			var h := Deeds.heard(l, ["wanbao_city", "qinghe_city", "cloudmist_town", "puppet_village"][r.randi() % 4], 4)
			for e in h.slice(0, 2):
				l.news.append("%s reports: \"%s\"" % [p.name, BondsText.rumour(l, e, (e.known as Dictionary).keys()[-1])])
	p.prog = minf(1.0, float(p.prog) + 0.6 / Souls.months_for(p))

static func _risk(l: Life, p: Dictionary, r: RandomNumberGenerator, k: float) -> void:
	if r.randf() < k:
		p.inj = snappedf(r.randf_range(60.0, 160.0), 0.1)
		l.news.append("%s comes home on a cart. The order is fulfilled, but it was dear." % p.name)

# ---------------------------------------------------------------- what the sect does to its people and its treasury
static func income(l: Life, sect: String) -> float:
	var s: Dictionary = Sects.state(l)[sect]
	if not s.has("build"):
		return 1.0
	return {"trade": 1.3, "crafts": 1.15, "training": 0.95, "guard": 0.95}.get(String(s.get("focus", "")), 1.0)

static func more(l: Life, sect: String) -> float:
	return 60.0 * level(l, sect, "forge") + (30.0 if not _off(l, sect, "swords").is_empty() else 0.0)

static func pay(l: Life, sect: String) -> float:
	return float(PAY[String(Sects.state(l)[sect].get("pay", "normal"))][1])

static func learn(l: Life, sect: String) -> float:   # months are divided by this
	var s: Dictionary = Sects.state(l).get(sect, {})
	if not s.has("build"):
		return 1.0
	return (1.12 if s.get("focus", "") == "training" else 1.0) * (1.0 + 0.06 * level(l, sect, "library")) * (0.94 if s.pay == "thin" else 1.05 if s.pay == "generous" else 1.0)

static func _off(l: Life, sect: String, id: String) -> Dictionary:
	var p := Souls.get_soul(l, String((Sects.state(l)[sect].get("offices", {}) as Dictionary).get(id, "")))
	return p if not p.is_empty() and not p.has("died") and p.sect == sect else {}

## Newcomers in spring for a sect that is run by decisions: [how many, worst root].
static func spring(l: Life, sect: String, n: int, r: RandomNumberGenerator) -> Array:
	var s := _full(Sects.state(l)[sect])
	var g: Array = GATE[s.gate]
	var want := roundi(int(g[1]) * clampf(1.0 + float(s.name) / 60.0, 0.4, 2.2) + r.randf_range(-0.6, 0.8)) + (1 if not _off(l, sect, "gate").is_empty() else 0)
	var gifted := int(s.get("promise", 0))
	s["promise"] = 0
	return [clampi(mini(want + gifted, room(l, sect) - n), 0, 8), int(g[2]), gifted]

# ---------------------------------------------------------------- a month
static func month(l: Life, day: float, r: RandomNumberGenerator) -> void:
	if lead(l) == "":
		return
	var sect := lead(l)
	var s := data(l)
	var work: Dictionary = s.work
	if not work.is_empty() and day >= float(work.until):
		s.build[work.id] = level(l, sect, work.id) + 1
		s.work = {}
		l.news.append("The scaffolding is coming down: %s, level %d." % [BUILD[work.id][0], int(s.build[work.id])])
		if work.id == "array" and l.c.caves.has(seat(l)):
			l.c.caves[seat(l)].qi = snappedf(float(l.c.caves[seat(l)].qi) + 0.15, 0.01)
		sync(l, true)
	var here := l.c.location == seat(l)
	var ge := officer(l, "elder")
	var x: float = PAY[s.pay][2] + (0.25 if here else -0.05 if not ge.is_empty() else -0.35) + (float(s.name) / 200.0)
	x += {"rich": 0.15, "steady": 0.0, "poor": -1.1}[Sects.mood(l, sect)]
	s.loyal = snappedf(clampf(lerpf(float(s.loyal), 55.0, 0.01) + x, 0.0, 100.0), 0.01)
	if float(s.stones) <= 0.0:
		s["empty"] = int(s.get("empty", 0)) + 1
	else:
		s["empty"] = 0
	var them := Sects.members(l, sect)
	if (int(s.empty) >= 12 or float(s.loyal) < 25.0) and r.randf() < 0.25 and not them.is_empty():
		var p: Dictionary = them[r.randi() % them.size()]
		if not p.id in (s.offices as Dictionary).values() and Bonds.opinion(l, p) < 40.0:
			p.sect = ""
			p.rank = "none"
			p.home = "wanbao_city"
			l.news.append("%s has left your sect. On the pillow lies the folded robe, and beside it a short letter." % p.name)
	if float(s.loyal) < 12.0 and not here and not ge.is_empty() and Bonds.opinion(l, ge) < 30.0 and r.randf() < 0.2:
		lose_seat(l, "While you were away the elders of the %s have voted. %s sits on your seat now, and the guards at the gate have new orders." % [sect, ge.name], ge.id)
		return
	if not here and int(l.world.souls.m) % 7 == 3:
		_away(l, s, ge, day, r)
	if int(l.world.souls.m) % 12 == 6 and level(l, sect, "pills") > 0:
		var best := them.filter(func(p): return Souls.is_great(p) and float(p.prog) >= 0.7 and not p.get("pill", false))
		best.sort_custom(func(a, b): return Souls.power(a) > Souls.power(b))
		for p in best.slice(0, 1 if level(l, sect, "pills") < 2 else 2):
			p["pill"] = true
			Souls._note(p, day, "received the great pill from the Pill Hall of the %s" % sect)

## Without you: the Grand Elder decides, by his or her own nature.
static func _away(l: Life, s: Dictionary, ge: Dictionary, day: float, r: RandomNumberGenerator) -> void:
	if ge.is_empty():
		s.loyal = maxf(0.0, float(s.loyal) - 1.0)
		if r.randf() < 0.3:
			l.news.append("Nobody decides anything in your sect. Three letters with questions have been waiting for you for months.")
		return
	var line := ""
	match Souls.leaning(ge):
		"cunning":
			s.stones = float(s.stones) * 1.05 + 120.0
			s.name = float(s.name) - 1.0
			line = "%s has filled the treasury. When you ask how, you get a smile."
		"hot", "ruthless", "proud":
			s.name = float(s.name) + r.randf_range(-3.0, 2.0)
			s.loyal = float(s.loyal) - 1.0
			line = "%s has quarrelled with a neighbour in your name, and has won. Now the neighbour is waiting for his chance."
		"calm", "honest", "righteous":
			s.name = float(s.name) + 1.0
			s.loyal = minf(100.0, float(s.loyal) + 1.0)
			line = "%s has settled a dispute between two halls, and both sides think that they have won."
		"loyal", "humble":
			s.loyal = minf(100.0, float(s.loyal) + 1.5)
			line = "%s has decided nothing important, and has kept every letter for you, in order, with a ribbon around them."
		_:
			s.stones = float(s.stones) - 60.0
			s.loyal = minf(100.0, float(s.loyal) + 2.0)
			line = "%s has given everybody three days off, and wine from the cellar. It was not cheap. They are still talking about it."
	Souls._push(l, day, 40.0, line % ge.name, ge.id)
	if r.randf() < 0.5:
		l.news.append(line % ge.name)
