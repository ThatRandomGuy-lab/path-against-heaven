extends SceneTree
## Phase 1, section 1.0: the fixtures give the same world twice, two slots stay apart, a save goes on exactly where it stopped.
## Lines with TRACE are the records; two runs of this suite must print the same ones.
const Fix := preload("res://tests/baseline_fixture.gd")
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func trace(what: String, list: Array) -> void:
	for x in list:
		print("TRACE %s %s" % [what, JSON.stringify(x)])

func _initialize() -> void:
	Fix.clean()
	_slots()
	_rival()
	_patient()
	_successor()
	Fix.clean()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _slots() -> void:
	var a := Fix.world()
	var b := Fix.world(Fix.SLOT_B, "Bai Base", 4202)
	a.pass_time(30.0)
	b.pass_time(60.0)
	a.autosave()
	b.autosave()
	var a2 := Life.load_life(Fix.SLOT_A)
	var b2 := Life.load_life(Fix.SLOT_B)
	check(a2 != null and b2 != null, "both slots can be read")
	if a2 == null or b2 == null:
		return
	check(a2.c.name == "Lin Base" and b2.c.name == "Bai Base" and a2.c.day == 30.0 and b2.c.day == 60.0 and a2.c.spirit_stones == a.c.spirit_stones and b2.c.spirit_stones == b.c.spirit_stones, "each slot keeps its own name, day and money")
	check(JSON.stringify(a2.world.souls.list) != JSON.stringify(b2.world.souls.list), "and its own people")
	var same := true
	for pair in [[a, a2], [b, b2]]:
		for i in 5:
			same = same and (pair[0] as Life).rng.randi() == (pair[1] as Life).rng.randi()
	check(same, "the dice go on where the save stopped")

func _rival() -> void:
	var runs := []
	for i in 2:
		var l := Fix.world()
		var p := Fix.rival(l)
		if i == 0:
			check(String(Bonds.wants_revenge(l, p, l.c.day).get("who", "")) == "me", "%s wants revenge on you" % p.name)
		runs.append(Fix.follow(l, p.id, 24))
	trace("rival", runs[0])
	check(JSON.stringify(runs[0]) == JSON.stringify(runs[1]), "rival: the same months twice")
	check(runs[0].any(func(x): return x.goal == "revenge" and x.target == "me"), "the rival comes for you")

func _patient() -> void:
	var runs := []
	for i in 2:
		var l := Fix.world()
		var p := Fix.patient(l)
		if i == 0:
			check(Souls.lifespan(p) - Souls.age(p, l.c.day) > 30.0, "the patient one has more than thirty years left")
		runs.append(Fix.follow(l, p.id, 36))
	trace("patient", runs[0])
	check(JSON.stringify(runs[0]) == JSON.stringify(runs[1]), "patient: the same months twice")
	var up: Array = runs[0].filter(func(x): return x.goal == "break")
	check(not up.is_empty() and up[0].target == "layer" and int(up[0].realm) == 1, "the first try is for a deeper layer, not for Foundation")

func _successor() -> void:
	var runs := []
	for i in 2:
		var l := Fix.world()
		var p := Fix.successor(l)
		var id := String(p.id)
		var who := String(p.name)
		l.c.alive = false
		l.c.cause_of_death = "a duel"
		var out := [Fix.hero_record(l, "cause_of_death", l.c.cause_of_death), Fix.record(p, l.c.day)]
		var listed := Legacy.heirs(l).any(func(h): return h.how == "pupil" and h.id == id)
		var went := Legacy.go_on(l, "pupil", id)
		out.append(Fix.hero_record(l, "world.heir", JSON.stringify(l.world.get("heir", {}))))
		runs.append(out)
		if i > 0:
			continue
		check(listed and went and l.c.name == who and l.c.alive and l.c.age_years() >= 18.0, "the adult disciple %s carries on" % who)
		var back := Life.load_life(Fix.SLOT_A)
		check(back != null and back.c.name == who and back.c.alive and Legacy.heroes(back).size() == 1 and Souls.get_soul(back, id).is_empty(), "and is still the hero after loading")
	trace("successor", runs[0])
	check(JSON.stringify(runs[0]) == JSON.stringify(runs[1]), "successor: the same change twice")
