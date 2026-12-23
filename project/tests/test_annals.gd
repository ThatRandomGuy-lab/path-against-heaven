extends SceneTree
## DESIGN/36 c.7 and 37 §2: the annals of a hundred years, and the two events of a quarrelling sect.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func _initialize() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var c := Cultivator.create("Hero", "female", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_annals"
	c.birth_day = c.day - 24.0 * Cultivation.DAYS_PER_YEAR
	c.sect = "Qingxu Sect"
	c.rank = "outer"
	c.realm = 2
	c.location = "qingxu_sect"
	Souls.state(l)
	var asked := 0
	var seats := 0
	for m in 100 * 12:
		c.day += 30.0
		Souls.month(l)
		if not Arcs.candidates(l, "soul_factions").is_empty():
			asked += 1
			l.world["voice"] = {"Qingxu Sect": "old"}
		var ns: Dictionary = l.world.get("new_seat", {})
		if not ns.is_empty() and not ns.has("seen"):
			ns["seen"] = true
			seats += 1
			var h := Arcs.candidates(l, "soul_seat")
			check(h.size() == 1 and h[0].id == ns.id, "the new head calls you (%s, %s)" % [h[0].name if not h.is_empty() else "nobody", ns.way])
			l.world["soul_ev"] = {"ev": "soul_seat", "id": ns.id, "other": "", "n": 0}
			if String(ns.voice) != "":
				check(Arcs.is_so(l, "mine") != Arcs.is_so(l, "against"), "and knows where you sat")
	print("   in 100 years: %d months with a quarrel, %d new heads" % [asked, seats])
	check(asked > 0, "the elders of your sect quarrel at some time")
	var y := Annals.years(l)
	print("   %d entries, %d years with a name" % [(l.world.annals as Array).size(), y.size()])
	for k in y.slice(0, 4):
		print("   Year %d: %s · %s" % [k.year, k.name, k.lines[0]])
	check(y.size() >= 25 and (l.world.annals as Array).size() <= Annals.MOST, "a hundred years can be read year by year")
	var names := {}
	for k in y:
		names[k.name] = true
	check(names.size() >= 5, "%d different names of years" % names.size())
	var word := String(y[0].lines[0]).get_slice(" ", 0)
	check(not Annals.years(l, word).is_empty() and Annals.years(l, "xyzzy").is_empty(), "and searched (%s: %d years)" % [word, Annals.years(l, word).size()])
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
