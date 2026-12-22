class_name Contest
extends RefCounted
## DESIGN/37 §3 (L4d): the Grand Competition of a sect (every third year, sixteen disciples) and the Gathering of Geniuses in
## Wanbao (every tenth year, the best eight under sixty). Others fight by strength and luck; you fight for real.
## State: life.world.contest = {kind, sect, until, field: [ids], left: [ids], round, log: [[a, b, winner]], me, out, foe, done}

const DAYS := 60.0
const PRIZE := {"grand": {"cp": 240, "stones": 260}, "genius": {"cp": 0, "stones": 1500}}
const NAMES := {"grand": "the Grand Competition", "genius": "the Gathering of Geniuses"}
const PLACE := {"genius": "wanbao_city"}

static func data(l: Life) -> Dictionary:
	return l.world.get("contest", {})

static func title(d: Dictionary) -> String:
	return "%s of the %s" % [NAMES.grand, d.sect] if d.kind == "grand" else "%s in Wanbao City" % NAMES.genius

static func at(d: Dictionary) -> String:
	return Souls.SECTS.get(d.sect, "") if d.kind == "grand" else "wanbao_city"

## Once a month: open, or let it end without you.
static func month(l: Life, day: float, r: RandomNumberGenerator) -> void:
	var m := int(l.world.souls.m)
	var d := data(l)
	if not d.is_empty() and not d.done and day > float(d.until):
		while not d.done:
			_round(l, d, r, day)
	if m % 36 == 5:
		for sect in Sects.BASE:
			if sect != l.c.sect:
				_alone(l, sect, day, r)
		if l.c.sect != "" and Sects.BASE.has(l.c.sect):
			_open(l, "grand", l.c.sect, day, r)
	elif m % 120 == 80:
		_open(l, "genius", "", day, r)

static func _field(l: Life, kind: String, sect: String) -> Array:
	var all := Souls.living(l).filter(func(p): return float(p.inj) <= 30.0 and (p.sect == sect and int(p.realm) <= 2 and Souls.age(p, l.c.day) < 90.0 if kind == "grand" else Souls.age(p, l.c.day) < 60.0))
	all.sort_custom(func(a, b): return Souls.power(a) > Souls.power(b))
	return all.slice(0, 15 if kind == "grand" else 7).map(func(p): return p.id)

static func _open(l: Life, kind: String, sect: String, day: float, r: RandomNumberGenerator) -> void:
	var f := _field(l, kind, sect)
	if f.size() < 3:
		return
	l.world["contest"] = {"kind": kind, "sect": sect, "until": day + DAYS, "field": f, "left": [], "round": 0, "log": [], "me": false, "out": false, "foe": "", "done": false}
	Souls._push(l, day, 60.0, "%s begins! Whoever wants to fight has two months to come." % _cap(title(l.world.contest)), "")
	l.news.append("%s begins. You can take part at %s within two months." % [_cap(title(l.world.contest)), WorldMap.loc(at(l.world.contest)).get("name", "")])

static func _cap(t: String) -> String:
	return t.left(1).to_upper() + t.substr(1)

static func _alone(l: Life, sect: String, day: float, r: RandomNumberGenerator) -> void:
	var d := {"kind": "grand", "sect": sect, "until": day, "field": _field(l, "grand", sect), "left": [], "round": 0, "log": [], "me": false, "out": true, "foe": "", "done": false}
	if d.field.size() < 3:
		return
	while not d.done:
		_round(l, d, r, day)

## May you enter here and now? "" or the reason why not.
static func blocked(l: Life) -> String:
	var d := data(l)
	if d.is_empty() or d.done or l.c.location != at(d):
		return "closed"
	if d.kind == "genius" and l.c.age_years() >= 60.0:
		return "only for those under sixty"
	if l.c.injury_days > 0.0:
		return "you are injured"
	return "" if not d.out else "you are out"

static func enter(l: Life) -> void:
	var d := data(l)
	d.me = true
	_draw(l, d, Souls.dice(l, "draw|%d|%d" % [int(l.world.souls.m), int(d.round)]))

## Pair those who are left. Your opponent waits in d.foe.
static func _draw(l: Life, d: Dictionary, r: RandomNumberGenerator) -> void:
	if (d.left as Array).is_empty():
		d.left = (d.field as Array).duplicate()
		if d.me:
			d.left.append("me")
	var pool: Array = (d.left as Array).duplicate()
	for i in range(pool.size() - 1, 0, -1):
		var j := r.randi() % (i + 1)
		var x = pool[i]
		pool[i] = pool[j]
		pool[j] = x
	d["pairs"] = []
	while pool.size() >= 2:
		d.pairs.append([pool.pop_back(), pool.pop_back()])
	d["bye"] = pool[0] if not pool.is_empty() else ""
	d.foe = ""
	for p in d.pairs:
		if p.has("me"):
			d.foe = p[1] if p[0] == "me" else p[0]

static func _power(l: Life, id: String) -> float:
	return Souls.power({"realm": l.c.realm, "layer": l.c.layer}) if id == "me" else Souls.power(Souls.get_soul(l, id))

## One round of the others; with `won` your own fight is counted.
static func _round(l: Life, d: Dictionary, r: RandomNumberGenerator, day: float, won := -1) -> void:
	if not d.has("pairs") or (d.pairs as Array).is_empty():
		_draw(l, d, r)
	var on := []
	if String(d.bye) != "":
		on.append(d.bye)
	for p in d.pairs:
		var w: String
		if p.has("me"):
			w = "me" if won == 1 else (p[0] if p[1] == "me" else p[1])
		else:
			w = p[0] if _power(l, p[0]) + r.randf_range(-3.5, 3.5) >= _power(l, p[1]) + r.randf_range(-3.5, 3.5) else p[1]
		on.append(w)
		d.log.append([p[0], p[1], w, int(d.round)])
	d.pairs = []
	d.left = on
	d.round = int(d.round) + 1
	d.foe = ""
	if on.size() <= 1:
		_end(l, d, on[0], day)
	elif d.me and on.has("me"):
		if on.size() > 1:
			_draw(l, d, r)
	elif d.me:
		d.out = true

## After your own fight (Life.apply_fight).
static func after(l: Life, won: bool) -> Array:
	var d := data(l)
	if d.is_empty() or d.done or String(d.foe) == "" or String(l.world.get("soul_foe", "")) != String(d.foe):
		return []
	var r := Souls.dice(l, "round|%d|%d" % [int(l.world.souls.m), int(d.round)])
	var foe := Bonds.name_of(l, d.foe)
	_round(l, d, r, l.c.day, 1 if won else 0)
	if not won:
		d.out = true
		while not d.done:
			_round(l, d, r, l.c.day)
		return ["You bow to %s and leave the ring. The crowd is already calling the next names." % foe]
	if d.done:
		return ["The crowd roars your name! You have won %s." % title(d)]
	return ["%s bows to you, and the crowd roars. You are among the last %d." % [foe, (d.left as Array).size()]]

static func _end(l: Life, d: Dictionary, winner: String, day: float) -> void:
	d.done = true
	d["winner"] = winner
	var t := title(d)
	var pr: Dictionary = PRIZE[d.kind]
	if winner == "me":
		l.c.spirit_stones += int(pr.stones)
		l.c.contribution += int(pr.cp) if l.c.sect != "" else 0
		l.c.items["foundation_pill" if l.c.realm <= 1 else "tempering_pill"] = int(l.c.items.get("foundation_pill" if l.c.realm <= 1 else "tempering_pill", 0)) + 1
		l.c.add_log("Won %s." % t, true)
		l.news.append("You have won %s: %d spirit stones%s and a pill." % [t, int(pr.stones), ", %d contribution" % int(pr.cp) if int(pr.cp) > 0 and l.c.sect != "" else ""])
		Deeds.add(l, "contest", "me", "", 2.0, 26.0 if d.kind == "grand" else 60.0, at(d), day)["whom"] = t
		Sects.praise(l, l.c.sect, 6.0)
		return
	var p := Souls.get_soul(l, winner)
	if p.is_empty():
		return
	p.stones = int(p.stones) + int(pr.stones)
	p.prog = minf(1.0, float(p.prog) + 0.3)
	Souls._note(p, day, "won %s" % t)
	Deeds.add(l, "contest", winner, "", 1.0, 18.0 if d.kind == "grand" else 45.0, at(d), day)["whom"] = t
	Souls._tell(l, p, day, 20.0 if d.kind == "grand" else 55.0, "%s has won %s." % [p.name, t])
	if d.kind == "genius":
		Sects.praise(l, p.sect, 8.0)
