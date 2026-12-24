class_name Auction
extends RefCounted
## DESIGN/28 c: the sales of the Jade Hammer Auction House 玉槌拍卖行 in Qinghe City. One day every four months, four to six
## goods, three to five bidders who are the same people from sale to sale. The list hangs out ten days before.
## Everything rolls on dice of its own, so a sale never changes the rest of a life.
## State: world.auction = {n, lots, crowd, at, bid, mine, done, news} · world.bidders = [people] · world.held = stones the
## house keeps for you · world.grudge = {who, item, price, until}.

const PLACE := "qinghe_city"
const EVERY := 120.0
const FIRST := 75.0            # day of the year of the first sale
const LIST_DAYS := 10.0        # the list hangs out this long before
const HOUSE := 0.1             # the house keeps this of what your own finds bring
const MINE := 2                # finds you may hand in for one sale
const START := 0.5             # the first price, of what a thing is worth
const LITTLE := 0.05           # one step
const LOT_STEPS := 5           # "raise a lot" is this many steps
const USED := 0.72             # what bidders give at most for second-hand things (below any shop's asking price)
const GRUDGE := 1.0 / 3.0      # how often a proud loser waits for you
const GRUDGE_DAYS := 40.0
const MANUAL_WORTH := {"mortal": 40, "spirit": 220, "earth": 650, "heaven": 2000}
const MAT_GRADES := ["Iron Tusk", "Spirit Ape Hide", "Venom Sac", "Thunder Feather"]

## Goods and how often they come: [id, weight].
const GEAR := [["weapon_spirit", 9], ["robe_spirit", 9], ["head_spirit", 8], ["belt_spirit", 8], ["boots_spirit", 8], ["acc_jade", 6], ["ring_charm", 6],
	["ring_fortune", 6], ["acc_tiger", 6], ["acc_wind", 6], ["art_bell", 4], ["art_mirror", 4], ["art_seal", 4], ["art_needles", 4], ["fly_wind", 4],
	["weapon_earth", 2], ["robe_earth", 2], ["head_earth", 2], ["belt_earth", 2], ["boots_earth", 2], ["acc_jade_e", 2], ["acc_tiger_e", 2], ["acc_wind_e", 2],
	["art_gourd", 1], ["art_pagoda", 1], ["fly_cloud", 1]]
const PILLS := [["incense", 6], ["purification_pill", 5], ["pure_heart_pill", 7], ["enlightenment_tea", 8], ["soul_jade", 8], ["qi_thread_pill", 8],
	["jade_face_pill", 5], ["tempering_pill", 6], ["longevity_fruit", 3], ["mending_pill", 1]]
## DESIGN/39 G: the two great pills are never in a shop. [id, once in so many sales, how far the day wanders]: a
## Core-Condensing Pill every 4 to 8 years, a Soul-Birth Pill every 20 to 40.
const GREAT := [["core_pill", 18, 6], ["soul_pill", 90, 30]]

## The regular bidders: what they are, their temper, their purse in stones, what they come for.
const REGULARS := [
	["Cloth merchant", "careful", [400, 900], "gear"], ["Heir of a rich house", "proud", [900, 2600], "gear"], ["Rogue cultivator", "proud", [300, 900], "manual"],
	["Broker", "sly", [600, 1600], "pill"], ["Salt merchant", "greedy", [700, 1800], "pill"], ["Alchemist", "careful", [500, 1200], "pill"],
	["Collector", "greedy", [600, 2000], "manual"], ["Captain of a river fleet", "proud", [500, 1500], "gear"], ["Agent of a small sect", "sly", [600, 1500], "manual"]]
## How far each temper goes, of what a thing is worth.
const REACH := {"careful": 0.8, "greedy": 1.0, "proud": 0.92, "sly": 0.7}
const TEMPER := {
	"careful": "Careful. Counts every spirit stone twice.",
	"greedy": "Greedy. Wants to own every single thing.",
	"proud": "Proud. Cannot bear to be outbid.",
	"sly": "Sly. Likes to drive up the price for others.",
}
const BIDS := {
	"careful": ["{n} hesitates, and then slowly lifts one hand.", "{n} counts the spirit stones once more, and nods."],
	"greedy": ["{n} jumps up and shouts the price.", "{n} leans forward with burning eyes."],
	"proud": ["{n} names the price coldly and looks at nobody.", "{n} flicks a sleeve, as if the sum were nothing."],
	"sly": ["{n} smiles at you and nods to the stage.", "{n} bids, and watches your face closely."],
}
const LEAVES := {
	"careful": ["{n} sighs with relief and closes the purse.", "{n} shakes the head. \"That is too much for me.\""],
	"greedy": ["{n} groans aloud and falls back into the chair.", "{n} strikes the arm of the chair in anger and falls silent."],
	"proud": ["{n} gives a cold snort and looks away.", "{n} turns pale with anger, but bids no more."],
	"sly": ["{n} spreads both hands and smiles. \"It is yours, friend.\"", "{n} is no longer smiling, and no longer bidding."],
}

# ---------------------------------------------------------------- the calendar
static func day_of(n: int) -> float:
	return n * EVERY + FIRST

## The next sale you can still go to.
static func next(l: Life) -> int:
	var n := ceili((floorf(l.c.day) - FIRST) / EVERY)
	var d: Dictionary = l.world.get("auction", {})
	return n + 1 if int(d.get("n", -1)) == n and bool(d.get("done", false)) else maxi(n, 0)

static func days_left(l: Life) -> int:
	return int(day_of(next(l)) - floorf(l.c.day))

## "" = nothing yet, "list" = the list hangs out, "today" = the hall is open.
static func phase(l: Life) -> String:
	var d := days_left(l)
	return "today" if d <= 0 else ("list" if d <= LIST_DAYS else "")

static func _dice(l: Life, salt: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash("auction|%s|%d|%s" % [l.c.name, roundi(l.c.birth_day), salt])
	r.randf()
	return r

static func _pick(r: RandomNumberGenerator, rows: Array) -> String:
	var sum := 0.0
	for x in rows:
		sum += float(x[1])
	var at := r.randf() * sum
	for x in rows:
		at -= float(x[1])
		if at <= 0.0:
			return String(x[0])
	return String(rows[-1][0])

# ---------------------------------------------------------------- goods
static func worth(lot: Dictionary) -> int:
	match String(lot.kind):
		"gear": return int(Gear.item(lot.id).price)
		"pill": return maxi(int(Cultivation.HUB_ITEMS[lot.id].market), int(Cultivation.HUB_ITEMS[lot.id].get("worth", 0)))
		"manual": return int(MANUAL_WORTH[lot.art.grade])
	return roundi(int(Cultivation.MATERIAL_PRICES[lot.id]) * int(lot.n) * 1.5)

static func lot_name(l: Life, lot: Dictionary) -> String:
	match String(lot.kind):
		"gear": return Gear.item_name(String(lot.id), l.c.form)
		"pill": return String(Cultivation.HUB_ITEMS[lot.id].name)
		"manual": return String(lot.art.name)
	return "%s ×%d" % [lot.id, int(lot.n)]

static func lot_text(lot: Dictionary) -> String:
	match String(lot.kind):
		"gear": return Gear.describe(String(lot.id))
		"pill": return String(Cultivation.HUB_ITEMS[lot.id].desc)
		"manual":
			var a := Affixes.describe(lot.art.affixes, int(lot.art.mastery))
			return "A combat manual." + ("" if a == "" else " " + a)
	return "Beast materials in one bundle."

static func icon(lot: Dictionary) -> String:
	return String(lot.get("id", "manual"))

## The great pills of sale n.
static func great(l: Life, n: int) -> Array:
	return GREAT.filter(func(g): return n % int(g[1]) == 3 + _dice(l, "great|%s|%d" % [g[0], n / int(g[1])]).randi_range(0, int(g[2]))).map(func(g): return g[0])

static func _lots(l: Life, r: RandomNumberGenerator, n_sale: int) -> Array:
	var gear := GEAR.duplicate(true)
	if l.c.realm >= 2:   # word of a Foundation cultivator brings better goods to the city
		for g in gear:
			g[1] *= 4 if String(Gear.item(g[0]).grade) == "earth" else 1
	var out := []
	var had := {}
	var add := func(kind: String, rows: Array) -> void:
		var id := _pick(r, rows)
		while had.has(id):
			id = _pick(r, rows)
		had[id] = true
		out.append({"kind": kind, "id": id})
	for id in great(l, n_sale):
		add.call("pill", [[id, 1]])
	add.call("gear", gear)
	add.call("gear", gear)
	add.call("pill", PILLS)
	var n := r.randi_range(4, 6)
	while out.size() < n:
		var k := r.randf()
		if k < 0.3 and not had.has("manual"):
			had["manual"] = true
			var grade := "earth" if r.randf() < (0.35 if l.c.realm >= 2 else 0.12) else "spirit"
			var form := String(Arts.FORMS.keys()[r.randi_range(0, Arts.FORMS.size() - 1)])
			var art := {"form": form, "grade": grade, "affixes": Affixes.roll(grade, r), "mastery": 5}
			art["name"] = Arts.manual_name(form, grade, l.c.element())
			out.append({"kind": "manual", "art": art})
		elif k < 0.45 and not had.has("mats"):
			had["mats"] = true
			out.append({"kind": "mats", "id": MAT_GRADES[r.randi_range(0, 3)], "n": r.randi_range(8, 15)})
		elif k < 0.75:
			add.call("pill", PILLS)
		else:
			add.call("gear", gear)
	out.sort_custom(func(a, b): return worth(a) < worth(b))   # the best comes last
	return out

# ---------------------------------------------------------------- the people
## The nine regulars, all grown up. Somebody who has died is followed by a new face in the same trade.
static func bidders(l: Life) -> Array:
	if not l.world.has("bidders"):
		l.world["bidders"] = []
	var all: Array = l.world.bidders
	for i in REGULARS.size():
		var gen := 0
		if i < all.size():
			if l.c.day - float(all[i].born) < float(all[i].dies) * Cultivation.DAYS_PER_YEAR:
				continue
			gen = int(all[i].gen) + 1
		var r := _dice(l, "bidder|%d|%d" % [i, gen])
		var g := "female" if r.randf() < 0.5 else "male"
		var taken := all.map(func(p): return p.name)
		var nm := CharNames.random(g, r, l.c.name)
		while taken.has("%s %s" % [nm.surname, nm.given]):
			nm = CharNames.random(g, r, l.c.name)
		var look := PersonLook.make(r, g, "village")
		look.robe.id = ["elder", "inner", "merchant", "wanderer"][i % 4]
		var p := {"role": "bidder", "i": i, "gen": gen, "name": "%s %s" % [nm.surname, nm.given], "g": g, "title": REGULARS[i][0], "temper": REGULARS[i][1],
			"born": snappedf(l.c.day - r.randf_range(24.0, 58.0) * Cultivation.DAYS_PER_YEAR, 0.1), "dies": snappedf(r.randf_range(68.0, 90.0), 0.1),
			"look": look, "dress": [snappedf(r.randf(), 0.01), snappedf(r.randf_range(0.5, 1.0), 0.01), snappedf(r.randf_range(0.55, 0.9), 0.01)]}
		if i < all.size():
			all[i] = p
		else:
			all.append(p)
	return all

# ---------------------------------------------------------------- the sale
## The sale that is being prepared or held; made when you first look at the list.
static func sale(l: Life) -> Dictionary:
	var d: Dictionary = l.world.get("auction", {})
	var n := next(l)
	if d.is_empty() or int(d.n) != n:
		if not d.is_empty() and not bool(d.done):
			_without_you(l, d)
		var r := _dice(l, "sale|%d" % n)
		var who := range(REGULARS.size())
		var crowd := []
		for k in r.randi_range(3, 5):
			var i: int = who.pop_at(r.randi_range(0, who.size() - 1))
			var purse: Array = REGULARS[i][2]
			crowd.append({"i": i, "purse": roundi(r.randf_range(purse[0], purse[1]) * (1.6 if l.c.realm >= 2 else 1.0) / 10.0) * 10})
		for id in great(l, n):   # word of such a pill fills the hall with full purses
			var rich := _dice(l, "rich|%s|%d" % [id, n])
			for m in crowd:
				m.purse = maxi(int(m.purse), roundi(int(Cultivation.HUB_ITEMS[id].worth) * rich.randf_range(0.6, 1.25) / 10.0) * 10)
		d = {"n": n, "lots": _lots(l, r, n), "crowd": crowd, "at": -1, "bid": {}, "mine": 0, "done": false}
		l.world["auction"] = d
	elif not (d.bid as Dictionary).is_empty():
		d.bid["in"] = (d.bid["in"] as Array).map(func(k): return int(k))   # a loaded save has 1.0 for 1
	return d

static func lot(l: Life) -> Dictionary:
	var d := sale(l)
	return d.lots[int(d.at)] if int(d.at) >= 0 and int(d.at) < (d.lots as Array).size() else {}

# ---- your own finds
## What you could hand in: spare gear above mortal grade, and manuals you do not use as your basic art.
static func finds(l: Life) -> Array:
	var out := []
	for id in l.c.gear:
		if not Gear.item(id).is_empty() and Gear.item(id).grade != "mortal" and int(l.c.gear[id]) - l.c.equipped.values().count(id) > 0:
			out.append({"kind": "gear", "id": id})
	for i in range(1, l.c.manuals.size()):
		if i != l.c.basic_art():
			out.append({"kind": "manual", "art": l.c.manuals[i]})
	return out

static func hand_in(l: Life, f: Dictionary) -> bool:
	var d := sale(l)
	if int(d.mine) >= MINE or int(d.at) >= 0 or bool(d.done) or phase(l) == "":
		return false
	if f.kind == "gear":
		if int(l.c.gear.get(f.id, 0)) - l.c.equipped.values().count(f.id) <= 0:
			return false
		l.c.gear[f.id] = int(l.c.gear[f.id]) - 1
		if int(l.c.gear[f.id]) <= 0:
			l.c.gear.erase(f.id)
	else:
		var i := l.c.manuals.find(f.art)
		if i < 1 or i == l.c.basic_art():
			return false
		if i < l.c.art_now:
			l.c.art_now -= 1
		l.c.manuals.remove_at(i)
	var one := f.duplicate(true)
	one["yours"] = true
	d.lots.insert(int(d.mine), one)   # your things open the sale
	d.mine = int(d.mine) + 1
	return true

## You stayed away: the house sells what you handed in and keeps the money for you.
static func _without_you(l: Life, d: Dictionary) -> void:
	for i in range(maxi(0, int(d.at)), (d.lots as Array).size()):
		if (d.lots[i] as Dictionary).has("yours") and not d.lots[i].has("sold"):
			var got := roundi(worth(d.lots[i]) * _dice(l, "away|%d|%d" % [int(d.n), i]).randf_range(START, USED) * (1.0 - HOUSE))
			l.world["held"] = int(l.world.get("held", 0)) + got

## The house pays out what it kept for you.
static func collect(l: Life) -> int:
	var got := int(l.world.get("held", 0))
	l.world.erase("held")
	l.c.spirit_stones += got
	return got

# ---- bidding
static func step(lot_worth: int) -> int:
	var s := lot_worth * LITTLE
	return maxi(1, roundi(s) if s < 10.0 else roundi(s / 5.0) * 5)

## The next good comes on the stage. False when there is none left (the sale is over).
static func next_lot(l: Life) -> bool:
	var d := sale(l)
	d.at = int(d.at) + 1
	d.bid = {}
	if int(d.at) >= (d.lots as Array).size():
		d.done = true
		return false
	var it := lot(l)
	var w := worth(it)
	var r := _dice(l, "lot|%d|%d" % [int(d.n), int(d.at)])
	var limits := []
	for m in d.crowd:
		var row: Array = REGULARS[int(m.i)]
		var p: Dictionary = bidders(l)[int(m.i)]
		var k := float(REACH[p.temper]) * r.randf_range(0.82, 1.15) * (1.12 if String(row[3]) == String(it.kind) else 0.92)
		if it.has("yours"):
			k = minf(k * 0.75, USED)
		limits.append(minf(w * k, float(m.purse)))
	d.bid = {"price": roundi(w * START), "holder": "", "in": range(d.crowd.size()), "limit": limits, "crossed": {}, "turn": 0, "log": [], "over": false, "stop": false}
	_turn(l)
	if it.has("yours"):   # you may not bid on your own things
		stop(l)
	return true

static func _name(l: Life, k: int) -> String:
	return String(bidders(l)[int(sale(l).crowd[k].i)].name)

static func temper(l: Life, k: int) -> String:
	return String(bidders(l)[int(sale(l).crowd[k].i)].temper)

static func _say(b: Dictionary, t: String) -> void:
	b.log.append(t)
	if b.log.size() > 12:
		b.log.pop_front()

## How far one bidder would go now. A sly one drives you up well beyond what they would pay themselves.
static func _reach(l: Life, k: int) -> float:
	var d := sale(l)
	var lim := float(d.bid.limit[k])
	if temper(l, k) == "sly" and String(d.bid.holder) == "me":
		lim = minf(float(d.crowd[k].purse), maxf(lim, worth(lot(l)) * 0.9))
	return lim

static func price_next(l: Life, big := false) -> int:
	var b: Dictionary = sale(l).bid
	var s := step(worth(lot(l)))
	return int(b.price) + s * ((LOT_STEPS if big else 1) if String(b.holder) != "" else (LOT_STEPS - 1 if big else 0))

## The hall answers: whoever is beaten leaves, one of the others bids. False when nobody does.
static func _turn(l: Life) -> bool:
	var d := sale(l)
	var b: Dictionary = d.bid
	b.turn = int(b.turn) + 1
	var r := _dice(l, "turn|%d|%d|%d" % [int(d.n), int(d.at), int(b.turn)])
	var ask := price_next(l)
	var can := []
	for k in (b.in as Array).duplicate():
		if str(k) == String(b.holder):
			continue
		if _reach(l, int(k)) < ask:
			b.in.erase(k)
			_say(b, String(LEAVES[temper(l, int(k))][r.randi_range(0, 1)]).format({"n": _name(l, int(k))}))
		else:
			can.append([str(k), 3.0 if b.crossed.has(str(k)) else (2.0 if temper(l, int(k)) == "greedy" else 1.0)])
	if can.is_empty():
		return false
	var who := _pick(r, can)
	var t := temper(l, int(who))
	b.price = ask
	b.holder = who
	_say(b, "%s %d." % [String(BIDS[t][r.randi_range(0, 1)]).format({"n": _name(l, int(who))}), ask])
	return true

static func can_bid(l: Life, big := false) -> bool:
	var b: Dictionary = sale(l).bid
	return not b.is_empty() and not bool(b.over) and String(b.holder) != "me" and not lot(l).has("yours") and l.c.spirit_stones >= price_next(l, big)

## You raise. A lot at once shakes the careful, and stings the proud.
static func bid(l: Life, big := false) -> void:
	if not can_bid(l, big):
		return
	var d := sale(l)
	var b: Dictionary = d.bid
	var before := String(b.holder)
	var r := _dice(l, "bid|%d|%d|%d" % [int(d.n), int(d.at), int(b.turn)])
	b.price = price_next(l, big)
	b.holder = "me"
	_say(b, "You %s: %d." % ["raise by a lot" if big else "raise", int(b.price)])
	if big:
		for k in (b.in as Array).duplicate():
			if temper(l, int(k)) == "careful" and r.randf() < 0.6:
				b.in.erase(k)
				_say(b, "%s turns pale and gives up." % _name(l, int(k)))
		if before != "" and temper(l, int(before)) == "proud":
			b.crossed[before] = int(b.crossed.get(before, 0)) + 1
			b.limit[int(before)] = minf(minf(float(b.limit[int(before)]) + worth(lot(l)) * 0.12, worth(lot(l)) * 1.4), float(d.crowd[int(before)].purse))
			_say(b, "%s turns white with anger." % _name(l, int(before)))
	if not _turn(l):
		_hammer(l)

## You sit back; the others settle it.
static func stop(l: Life) -> void:
	var b: Dictionary = sale(l).bid
	if b.is_empty() or bool(b.over):
		return
	b.stop = true
	while _turn(l):
		pass
	_hammer(l)

static func _hammer(l: Life) -> void:
	var d := sale(l)
	var b: Dictionary = d.bid
	var it := lot(l)
	b.over = true
	var nm := lot_name(l, it)
	it["sold"] = {"to": b.holder, "price": int(b.price)}
	if String(b.holder) == "":
		_say(b, "Nobody lifts a hand, and the %s is put back into its box." % nm)
		if it.has("yours"):
			_give(l, it)
			_say(b, "You get it back.")
		return
	_say(b, "\"Once! Twice! Sold!\" The jade hammer falls.")
	if String(b.holder) == "me":
		l.c.spirit_stones -= int(b.price)
		_give(l, it)
		l.c.add_log("Won the %s at the Jade Hammer Auction House for %d spirit stones." % [nm, int(b.price)])
		for k in b.crossed:
			if _dice(l, "grudge|%d|%d|%s" % [int(d.n), int(d.at), k]).randf() < GRUDGE:
				_say(b, "%s leaves the hall without a word. From the door one last look falls on you, and it is full of hatred." % _name(l, int(k)))
				l.world["grudge"] = {"who": int(d.crowd[int(k)].i), "item": nm, "price": int(b.price), "until": l.c.day + GRUDGE_DAYS}
		return
	d.crowd[int(b.holder)].purse = int(d.crowd[int(b.holder)].purse) - int(b.price)
	if it.has("yours"):
		var got := roundi(int(b.price) * (1.0 - HOUSE))
		l.c.spirit_stones += got
		_say(b, "%s takes it. After the house's tenth, %d spirit stones are yours." % [_name(l, int(b.holder)), got])
		l.c.add_log("Sold the %s at the Jade Hammer Auction House for %d spirit stones." % [nm, got])

static func _give(l: Life, it: Dictionary) -> void:
	match String(it.kind):
		"gear": l.c.gear[it.id] = int(l.c.gear.get(it.id, 0)) + 1
		"pill": l.c.items[it.id] = int(l.c.items.get(it.id, 0)) + 1
		"manual": l.c.manuals.append((it.art as Dictionary).duplicate(true))
		_: l.c.materials[it.id] = int(l.c.materials.get(it.id, 0)) + int(it.n)

## What a good eye sees in a bidder: a Truth-Seeing Eye reads the end of the purse, a strong Divine Sense only the last steps.
static func read(l: Life, k: int) -> String:
	var b: Dictionary = sale(l).bid
	if b.is_empty() or bool(b.over) or not (b.in as Array).has(k):
		return ""
	if String(l.c.eye.get("id", "")) in ["truth_eye", "heaven_eye"]:
		return "Would go to about %d" % (roundi(_reach(l, k) / 10.0) * 10)
	if l.c.attr("divine_sense") >= 20.0 and _reach(l, k) < int(b.price) + 3 * step(worth(lot(l))):
		return "Close to the end"
	return ""

## The sale is over, or you leave: the hall closes until the next one.
static func close(l: Life) -> void:
	var d := sale(l)
	if int(d.at) >= 0 and int(d.at) < (d.lots as Array).size() and not (d.bid as Dictionary).is_empty() and not bool(d.bid.over):
		stop(l)
	d.at = int(d.at) + (0 if int(d.at) < 0 else 1)
	_without_you(l, d)
	d.done = true

static func journal(l: Life) -> Array:
	var out := []
	var d := days_left(l)
	var when := "today" if d <= 0 else "in %d day%s" % [d, "" if d == 1 else "s"]
	if phase(l) != "":
		out.append("A sale at the Jade Hammer Auction House in Qinghe City %s. The list of goods hangs by the door." % when)
	for id in great(l, next(l)):
		out.append("The Jade Hammer Auction House has sent word to all the great families: a %s will be sold %s. Every cultivator who hears of it draws a cold breath." % [Cultivation.HUB_ITEMS[id].name, when])
	if int(l.world.get("held", 0)) > 0:
		out.append("The Jade Hammer Auction House keeps %d spirit stones for you." % int(l.world.held))
	return out

# ---------------------------------------------------------------- a proud loser on the road
static func grudge(l: Life) -> Dictionary:
	var g: Dictionary = l.world.get("grudge", {})
	return g if not g.is_empty() and l.c.day <= float(g.until) else {}

## On the road: the event, once, if somebody waits for you.
static func road(l: Life) -> String:
	return "auction_grudge" if not grudge(l).is_empty() else ""

static func rival(l: Life) -> Dictionary:
	return bidders(l)[int(l.world.get("grudge", {}).get("who", l.world.get("shamed", 1)))]   # the last one, once it is settled

static func demand(l: Life) -> int:
	return maxi(20, roundi(int(l.world.grudge.price) * 0.4 / 5.0) * 5) if l.world.has("grudge") else 0

## How it ended: "won" (they bid carefully from now on), "lost", "paid", "talked".
static func grudge_end(l: Life, how: String) -> void:
	if not l.world.has("grudge"):
		return
	var p := rival(l)
	if how == "won":
		p.temper = "careful"
	elif how == "paid" or how == "lost":
		l.c.spirit_stones -= mini(l.c.spirit_stones, demand(l))
	l.world["shamed"] = int(l.world.grudge.who)
	l.world.erase("grudge")
