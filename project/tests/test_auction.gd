extends SceneTree
## DESIGN/28 c: the Jade Hammer Auction House. Run: godot --headless -s res://tests/test_auction.gd

var passes := 0
var fails := 0

func check(ok: bool, what: String) -> void:
	if ok:
		passes += 1
	else:
		fails += 1
		print("FAIL ", what)

func _initialize() -> void:
	_run.call_deferred()

func new_life(sd: int) -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	var c := Cultivator.create("Lin %d" % sd, "male", "qinghe_city", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var l := Life.start_new(c, sd, "test_auction")
	c.location = "qinghe_city"
	c.day = Auction.day_of(0)
	c.spirit_stones = 5000
	return l

func _run() -> void:
	GameSettings.load_once()
	_calendar()
	_goods()
	_people()
	_bidding()
	_finds()
	_saves()
	await _road()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_auction.json"))
	print("PASS %d checks" % passes)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _calendar() -> void:
	var l := new_life(1)
	var days := 0
	for d in 360:
		l.c.day = d + 0.6
		days += int(Auction.phase(l) == "today")
		check(Auction.phase(l) != "list" or Auction.days_left(l) <= 10, "the list hangs out ten days before")
	check(days == 3, "three sales a year")
	l.c.day = Auction.day_of(2) - 40.0
	check(Auction.phase(l) == "" and Auction.days_left(l) == 40, "forty days before there is no list")
	l.c.day = Auction.day_of(2)
	Auction.close(l)
	check(Auction.phase(l) == "" and Auction.next(l) == 3, "after a sale the next one is four months away")

func _goods() -> void:
	var state := {}
	for sd in 40:
		var l := new_life(sd)
		var dice := l.rng.state
		for realm in [1, 2]:
			l.c.realm = realm
			for n in 5:
				l.c.day = Auction.day_of(n + (0 if realm == 1 else 5))
				var d := Auction.sale(l)
				check(d.lots.size() >= 4 and d.lots.size() <= 6 and d.crowd.size() >= 3 and d.crowd.size() <= 5, "4 to 6 goods, 3 to 5 bidders")
				var names := {}
				for it in d.lots:
					names[Auction.lot_name(l, it)] = true
					state[it.kind] = int(state.get(it.kind, 0)) + 1
					check(Auction.worth(it) > 0 and Auction.lot_text(it) != "", Auction.lot_name(l, it) + " has a worth and a description")
					check(it.kind != "gear" or not Gear.ITEMS[it.id].get("demonic", false), "nothing demonic in the open")
					check(it.get("id", "") != "foundation_pill", "no Foundation Pills: those have their own price")
				check(names.size() == d.lots.size(), "no two the same")
				check(Auction.worth(d.lots[-1]) >= Auction.worth(d.lots[0]), "the best comes last")
		check(l.rng.state == dice, "a sale uses no dice of the life")
	check(state.size() == 4, "gear, pills, manuals and materials all come up (%s)" % str(state))
	for row in Auction.GEAR + Auction.PILLS:
		check(Gear.ITEMS.has(row[0]) or Cultivation.HUB_ITEMS.has(row[0]), String(row[0]) + " exists")

func _people() -> void:
	var l := new_life(3)
	var all := Auction.bidders(l)
	check(all.size() == 9, "nine regulars")
	var names := {}
	for p in all:
		names[p.name] = true
		check(Town.age(l, p) >= 20.0 and not PersonLook.portrait(p.look, Town.age(l, p), Town.LIFESPAN, p.dress).is_empty(), "%s is grown up and has a face" % p.name)
		for t in [Auction.REACH, Auction.TEMPER, Auction.BIDS, Auction.LEAVES]:
			check(t.has(p.temper), "temper " + p.temper)
	check(names.size() == 9, "nine names")
	var before := all.map(func(p): return p.name)
	l.c.day += 80.0 * 360.0
	for p in Auction.bidders(l):
		check(Town.age(l, p) < float(p.dies) and Town.age(l, p) >= 20.0 and not before.has(p.name), "80 years later others sit there")

## Every sale of 40 lives in three ways.
func _bidding() -> void:
	var tot := {"watch": [0, 0.0], "little": [0, 0.0], "big": [0, 0.0]}
	var shamed := 0
	var stung := 0
	for sd in 40:
		var l := new_life(sd + 100)
		for n in 6:
			l.c.day = Auction.day_of(n)
			l.c.spirit_stones = 20000
			while Auction.next_lot(l):
				var it := Auction.lot(l)
				var how: String = ["watch", "little", "big"][(sd + n + int(l.world.auction.at)) % 3]
				var had := l.c.spirit_stones
				var guard := 0
				while not l.world.auction.bid.over and guard < 200:
					guard += 1
					if how == "watch":
						Auction.stop(l)
					else:
						Auction.bid(l, how == "big")
				check(guard < 100 and it.has("sold"), "every lot ends")
				if how == "watch":
					check(l.c.spirit_stones == had, "watching costs nothing")
				else:
					check(it.sold.to == "me" and l.c.spirit_stones == had - int(it.sold.price), "whoever never stops gets it, and pays the last price")
				check(float(it.sold.price) >= Auction.worth(it) * 0.49 and float(it.sold.price) <= Auction.worth(it) * 1.8, "a sane price (%s: %d of %d)" % [Auction.lot_name(l, it), int(it.sold.price), Auction.worth(it)])
				tot[how][0] += 1
				tot[how][1] += float(it.sold.price) / Auction.worth(it)
				if how == "big" and not (l.world.auction.bid.crossed as Dictionary).is_empty():
					stung += 1
					shamed += int(l.world.has("grudge"))
				else:
					check(how == "big" or not l.world.has("grudge"), "small steps never make an enemy")
				l.world.erase("grudge")
			for m in l.world.auction.crowd:
				check(int(m.purse) >= 0, "nobody pays more than they have")
	var avg := func(k: String) -> float: return tot[k][1] / tot[k][0]
	check(avg.call("watch") > 0.7 and avg.call("watch") < 0.95, "without you things go for %.2f of their worth" % avg.call("watch"))
	check(avg.call("little") > 0.9 and avg.call("little") < 1.1, "step by step you pay %.2f" % avg.call("little"))
	check(avg.call("big") > avg.call("little") and avg.call("big") < 1.3, "a lot at once costs %.2f" % avg.call("big"))
	check(stung > 40 and absf(float(shamed) / stung - 1.0 / 3.0) < 0.13, "about one stung bidder in three waits for you (%d of %d)" % [shamed, stung])
	var p := new_life(7)
	p.c.spirit_stones = 10
	Auction.next_lot(p)
	check(not Auction.can_bid(p) and not Auction.can_bid(p, true), "an empty purse cannot bid")
	Auction.bid(p, true)
	check(p.c.spirit_stones == 10 and String(p.world.auction.bid.holder) != "me", "and pressing the button does nothing")
	p.c.eye = {"id": "truth_eye", "stage": 0, "hidden": false}
	var seen := (p.world.auction.bid["in"] as Array).map(func(k): return Auction.read(p, k))
	check(seen.all(func(t): return String(t).begins_with("Would go to")), "a Truth-Seeing Eye reads their limits")

func _finds() -> void:
	var l := new_life(8)
	l.c.day = Auction.day_of(0) - 30.0
	l.c.gear = {"weapon_mortal": 1, "robe_earth": 2, "acc_tiger": 1, "fly_wind": 1}
	l.c.equipped["robe"] = "robe_earth"
	check(Auction.finds(l).size() == 3, "spare gear above mortal grade; what you wear once stays on you")
	check(not Auction.hand_in(l, {"kind": "gear", "id": "acc_tiger"}), "nothing is taken before the list hangs out")
	l.c.day += 25.0
	check(Auction.hand_in(l, {"kind": "gear", "id": "robe_earth"}) and int(l.c.gear.robe_earth) == 1, "one robe handed in, one still worn")
	check(not Auction.hand_in(l, {"kind": "gear", "id": "robe_earth"}), "not the one you wear")
	check(Auction.hand_in(l, {"kind": "gear", "id": "fly_wind"}) and not Auction.hand_in(l, {"kind": "gear", "id": "acc_tiger"}), "two finds at most")
	l.c.day += 5.0
	var st := l.c.spirit_stones
	Auction.next_lot(l)
	var it := Auction.lot(l)
	check(it.has("yours") and bool(l.world.auction.bid.over) and l.c.spirit_stones == st + roundi(int(it.sold.price) * 0.9), "yours is sold first, and the house keeps a tenth")
	var best := 0.0
	for sd in 60:
		var x := new_life(sd + 300)
		x.c.gear = {"fly_cloud": 1, "acc_wind": 1}
		for id in x.c.gear.keys():
			Auction.hand_in(x, {"kind": "gear", "id": id})
		for i in 2:
			var had := x.c.spirit_stones
			Auction.next_lot(x)
			best = maxf(best, float(x.c.spirit_stones - had) / Auction.worth(Auction.lot(x)))
	check(best > 0.55 and best < 0.95 * 0.8, "the best sale brings %.2f of the worth: less than the cheapest shop asks" % best)
	var m := new_life(9)
	m.c.manuals.append({"form": "palm", "grade": "spirit", "affixes": [], "mastery": 5, "name": "Spirit Palm Manual (Fire)"})
	var had_m := m.c.manuals.size()
	check(Auction.finds(m).size() == had_m - 1, "manuals too, but never your first one")
	Auction.hand_in(m, Auction.finds(m)[-1])
	check(m.c.manuals.size() == had_m - 1, "the manual is handed in")
	m.c.day += 3.0   # the sale is missed
	Auction.sale(m)
	var got := int(m.world.get("held", 0))
	var stones := m.c.spirit_stones
	check(got > 0 and Auction.journal(m).size() == 1 and Auction.collect(m) == got and m.c.spirit_stones == stones + got and Auction.collect(m) == 0, "whoever stays away gets the money later, once")
	var q := new_life(10)
	q.c.gear = {"acc_wind": 1, "acc_tiger": 1}
	Auction.hand_in(q, {"kind": "gear", "id": "acc_wind"})
	Auction.hand_in(q, {"kind": "gear", "id": "acc_tiger"})
	Auction.next_lot(q)
	Auction.close(q)   # leaving after the first of two
	check(int(q.world.get("held", 0)) > 0 and bool(q.world.auction.done), "leaving early: the second find is sold without you")

func _saves() -> void:
	var l := new_life(12)
	Auction.next_lot(l)
	Auction.bid(l)
	var l2 := Life.from_dict(JSON.parse_string(JSON.stringify(l.to_dict())), "test_auction")
	for x in [l, l2]:
		for i in 50:
			Auction.bid(x, i % 3 == 0)
	check(str(Auction.lot(l).sold.price).to_float() == str(Auction.lot(l2).sold.price).to_float() and l.c.spirit_stones == l2.c.spirit_stones, "a sale that was saved in the middle goes on the same way")
	check(not Auction.next_lot(l2) or not Auction.lot(l2).is_empty(), "and the next lot comes")

func _labels(p: EventPanel) -> Array:
	return p.choices_box.get_children().filter(func(b): return b is Button and not b.is_queued_for_deletion()).map(func(b): return b.text)

func _press(p: EventPanel, starts: String) -> void:
	for b in p.choices_box.get_children():
		if b is Button and not b.is_queued_for_deletion() and String(b.text).contains(starts):
			b.pressed.emit()
			return
	check(false, "no choice '%s' in %s" % [starts, str(_labels(p))])

func _road() -> void:
	var p := EventPanel.new()
	p.auto = true
	root.add_child(p)
	await process_frame
	for how in ["pay", "golden", "won", "lost"]:
		var l := new_life(20)
		check(Auction.road(l) == "", "nobody waits for an honest buyer")
		l.world["grudge"] = {"who": 1, "item": "Jade Crown Pin", "price": 400, "until": l.c.day + 40.0}
		Auction.bidders(l)
		check(Auction.road(l) == "auction_grudge" and Auction.demand(l) == 160, "somebody waits, and wants 160")
		l.c.spirit_stones = 1000
		l.c.attrs.charm = 40.0 if how == "golden" else 5.0
		p.auto_win = 1.0 if how == "won" else 0.0
		p.play(l, "auction_grudge", func(): pass)
		_press(p, {"pay": "Pay for the insult", "golden": "Give them their face back"}.get(how, "Fight"))
		_press(p, "Continue")
		check(not l.world.has("grudge"), how + ": it is settled")
		check(l.c.spirit_stones == 1000 - (160 if how in ["pay", "lost"] else 0) or (how == "won" and l.c.spirit_stones >= 1000), "%s: the purse is right (%d)" % [how, l.c.spirit_stones])
		check(String(Auction.bidders(l)[1].temper) == ("careful" if how == "won" else "proud"), how + ": what they learn from it")
	var old := new_life(21)
	old.world["grudge"] = {"who": 1, "item": "x", "price": 400, "until": old.c.day - 1.0}
	check(Auction.road(old) == "", "after forty days it is forgotten")
	p.queue_free()
