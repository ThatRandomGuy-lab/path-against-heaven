extends SceneTree
## DESIGN/40 §3, §8 (L6): 120 years of the world's own loves: couples, weddings, children, partings; nobody under 18, nobody
## related, and the numbers of the world stay steady.
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func _initialize() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	var c := Cultivator.create("Hero", "male", "willow_ferry", Talents.roll_root(r), "random", "normal", "normal", r)
	var l := Life.new()
	l.c = c
	l.slot = "test_families"
	Souls.state(l)
	var bad := []
	var seen := {}
	var wed := 0
	var kids := 0
	var most := 0
	var born_souls := 0
	var t0 := Time.get_ticks_usec()
	for m in 60 * 12:
		c.day += 30.0
		Souls.month(l)
		most = maxi(most, Children.all(l).size())
		for k in Children.all(l):
			seen[k] = true
			if Children.all(l)[k].has("heart") or Children.all(l)[k].has("love"):
				bad.append("a child with a heart for love")
		if m % 6 != 0:
			continue
		for p in Souls.living(l):
			for d in ["heart", "love"]:
				for w in (p.get(d, {}) as Dictionary):
					if Souls.age(p, c.day) < 18.0:
						bad.append("under 18")
					if w != "me" and float(p[d].get(w, 1.0) if d == "heart" else 1.0) > 0.0 and Kin.related(l, p.id, w):
						bad.append("%s and %s are related" % [p.id, w])
					if w == "me":
						bad.append("a heart for the player, who did nothing")
	var ms := (Time.get_ticks_usec() - t0) / 1000.0 / 720.0
	var pairs := {"lover": 0, "spouse": 0}
	for p in Souls.living(l):
		for w in (p.get("love", {}) as Dictionary):
			pairs[p.love[w].k] += 1
		if String(p.id).begins_with("k"):
			born_souls += 1
	for x in Annals.years(l, "Dao companions"):
		wed += x.lines.size()
	print("   60 years: %d couples in all, now %d lovers and %d companions; %d children born, %d grown ones alive now, at most %d small ones at a time; %d people; %.1f ms a month" % [
		_couples(l), pairs.lover / 2, pairs.spouse / 2, seen.size(), born_souls, most, Souls.living(l).size(), ms])
	check(bad.is_empty(), "nobody under 18, nobody related, nobody asked you %s" % str(bad.slice(0, 5)))
	check(_couples(l) >= 30 and pairs.spouse / 2 >= 8 and pairs.spouse / 2 <= 70, "people love and marry")
	check(seen.size() >= 12 and born_souls >= 3, "families go on")
	check(Souls.living(l).size() >= 215 and Souls.living(l).size() <= 335, "the world stays as large as it was")
	check(ms < 32.0, "a month costs %.1f ms (limit and target 32)" % ms)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _couples(l: Life) -> int:
	return (l.world.get("mates", {}) as Dictionary).values().reduce(func(a, x): return a + x.size(), 0) / 2
