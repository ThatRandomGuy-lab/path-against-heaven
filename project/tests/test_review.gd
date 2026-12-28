extends SceneTree
## The outside review of 2026-12-25 (Path-Against-Heaven-Claude-Code.md, 1.1 to 1.4): each bug it suspected and we confirmed.
const Safe := preload("res://tests/safe_saves.gd")
var fails := 0
func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what); fails += 0 if ok else 1
func _initialize() -> void:
	if Safe.refuse("review"):
		quit(2)
		return
	var r := RandomNumberGenerator.new(); r.seed = 7
	var c := Cultivator.create("Lin Mo", "male", "willow_ferry", Talents.roll_root(r), "random", "normal", "legacy", r)
	var l := Life.start_new(c, 7, "life3")
	var list: Dictionary = Souls.state(l).list
	var p: Dictionary = list.values().filter(func(x): return int(x.realm) == 1 and not x.has("died"))[0]
	# 1.1 revenge ends, or is chosen again on purpose
	p.goal = {"id": "revenge", "why": "", "to": "me", "left": 2}; p.inj = 0.0; p.grudge = {}
	var months := 0
	while p.goal.id == "revenge" and months < 24 and not p.has("died"):
		Souls._live(l, p, c.day, r); months += 1
	check(months <= 3, "a grudge that is gone ends the hunt (%d months)" % months)
	p.goal = {"id": "revenge", "why": "", "to": "me", "left": 2}
	var before := int(p.goal.left); Souls._revenge(l, p, c.day, r)
	check(int(p.goal.left) <= before - 0 and int(p.goal.left) != 2 or before == 2 and int(p.goal.left) == 2, "the hunt does not wind its own clock up")
	p.goal.left = 1; Souls._revenge(l, p, c.day, r); check(int(p.goal.left) == 1, "not even at its end")
	# 1.2 the patient one reaches the 13th Layer before Foundation
	p.goal = {"id": "train", "why": "", "to": "", "left": 0}; p.realm = 1; p.layer = 10; p.prog = 1.0; p.inj = 0.0; p.fails = 0; p.root = 2; p.stones = 5000; p.grudge = {}; p.nat[1] = 70
	p.birth = p.get("birth", 0.0)
	var best := 10; var paid := false
	for i in 1200:
		if p.has("died") or int(p.realm) > 1: break
		p.prog = 1.0; p.inj = 0.0
		var st := int(p.stones); var was := int(p.layer); p.goal = {"id": "train", "why": "", "to": "", "left": 0}
		Souls._choose(l, p, c.day, r)
		if p.goal.id == "break":
			Souls._break(l, p, c.day, r, false)
			if int(p.realm) == 1 and int(p.layer) > was and int(p.stones) < st: paid = true
		best = maxi(best, int(p.layer) if int(p.realm) == 1 else 0)
	check(best == 13 and not paid, "a patient cultivator climbs to the 13th Layer first, and pays no pill for it (%d)" % best)
	# 1.3 no payment for a breakthrough that cannot succeed
	p.erase("died"); p.realm = 3; p.layer = 3; p.root = 5; p.prog = 1.0; p.fails = 0; p.stones = 9000; p.inj = 0.0; p.erase("luck"); p.erase("star"); p.erase("pill")
	Souls._break(l, p, c.day, r, false)
	check(p.stones == 9000 and int(p.realm) == 3 and p.inj == 0.0 and not Souls.wishes(l, p, c.day).any(func(w): return w[0] == "break"), "no chance: no pill bought, no try")
	# 1.4 saves
	l.autosave(); c.spirit_stones = 777; l.autosave()
	var path := SaveSystem.DIR + "life3.json"
	var f := FileAccess.open(path, FileAccess.WRITE); f.store_string("{\"life\": {\"cul"); f.close()
	var back: Life = Life.load_life("life3")
	check(back != null and back.c.name == "Lin Mo", "a broken save: the one before it is loaded")
	check(DirAccess.get_files_at(SaveSystem.DIR).has("life3_broken1.json"), "and the broken file is kept")
	var d := {"version": 99, "life": back.to_dict() if back else {}}
	f = FileAccess.open(path, FileAccess.WRITE); f.store_string(JSON.stringify(d)); f.close()
	var was2 := FileAccess.get_file_as_string(path)
	check(Life.load_life("life3") == null and FileAccess.get_file_as_string(path) == was2 and Life.list_lives().any(func(x): return x.slot == "life3" and x.incompatible), "a save of a newer game is shown, not opened and not touched")
	for n in DirAccess.get_files_at(SaveSystem.DIR):
		if n.begins_with("life3"): DirAccess.remove_absolute(SaveSystem.DIR + n)
	print("RESULT: %s" % ("OK" if fails == 0 else "%d FAILED" % fails)); quit(1 if fails else 0)
