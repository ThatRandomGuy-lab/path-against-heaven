extends SceneTree
## DESIGN/26: looks change with age. Whole lives without a jump, a youth face before 18 and never after, younger after a
## breakthrough but never below a young adult, growing from 15 to 18, the same on the fighter.
var fails := 0
func check(ok: bool, m: String) -> void:
	print("PASS " if ok else "FAIL ", m)
	fails += int(not ok)

## How much of each face picture is seen: {file: share}.
func seen(g: String, id: String, age: float, life: float) -> Dictionary:
	var out := {}
	for f in PersonLook.faces(g, id, age, life):
		for k in out: out[k] *= 1.0 - f[1]
		out[f[0]] = f[1]
	return out

func far(a: Dictionary, b: Dictionary) -> float:
	var d := 0.0
	for k in a: d = maxf(d, absf(a[k] - float(b.get(k, 0.0))))
	for k in b: d = maxf(d, absf(b[k] - float(a.get(k, 0.0))))
	return d

func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for g in ["male", "female"]:
		var ids: Array = PersonLook.choices("face", g, 30.0).map(func(o): return o.id)
		var missing := []
		for id in ids:
			for st in (["_youth"] if PersonLook.youth_face(g, id) else []) + ["", "_mature", "_middle", "_old"]:   # DESIGN/62: a face without a youth of its own grows up from another one
				for l in PersonLook.FACE_PARTS:   # DESIGN/33: a face is a set of parts
					if not ResourceLoader.exists(PersonLook.ART % [g, "f/%s%s_%s" % [id, st, l]]) or not (PersonLook.face_data(g, id + st).get("rects", {}) as Dictionary).has(l):
						missing.append(id + st + "_" + l)
		check(ids.size() >= 7 and ids.filter(func(id): return PersonLook.youth_face(g, id)).size() >= 4 and missing.is_empty(), "%s: %d faces, each painted for four adult looks, 4 or more for a youth (%s)" % [g, ids.size(), str(missing)])
		check(PersonLook.choices("face", g, 16.0).size() == 4, g + ": creation offers all four faces")
		var bad := []
		var jump := 0.0
		var step := 0.0
		for id in ids:
			for life in [80.0, 120.0, 250.0, 500.0, 1000.0]:
				var last := {}
				var p := PersonLook.make(rng, g, "village")
				p.face = id
				var hair := Color.BLACK
				var age := 15.0
				while age < life:
					var now := seen(g, id, age, life)
					if now.keys().any(func(k): return k.ends_with("_youth") != (age < 18.0)) or now.is_empty() or absf(now.values().reduce(func(a, b): return a + b) - 1.0) > 0.001:
						bad.append("%s %.2f/%d %s" % [id, age, life, str(now)])
					var col := PersonLook.hair_colour(p, age, life)
					if age >= 18.0 and not last.keys().any(func(k): return k.ends_with("_youth")):
						jump = maxf(jump, far(last, now))
						step = maxf(step, maxf(absf(col.r - hair.r), maxf(absf(col.g - hair.g), absf(col.b - hair.b))))
					last = now
					hair = col
					age += life / 2000.0
				if last.keys() != [id + "_old"] or not hair.is_equal_approx(PersonLook.GREY if Color.html(p.hair.col).v < PersonLook.GREY.v else Color.html(p.hair.col)):
					bad.append("%s ends as %s" % [id, str(last)])
		check(bad.is_empty(), "%s: a youth face before 18 and never after, an own old face at the end (%s)" % [g, str(bad.slice(0, 2))])
		check(jump < 0.06 and step < 0.06, "%s: no jump in any life: face %.3f, hair %.3f at most" % [g, jump, step])
	# --- the table of the design
	check(PersonLook.face_version(24.0, 120.0) == "adult" and PersonLook.face_version(46.0, 120.0) == "mature" and PersonLook.face_version(65.0, 120.0) == "middle" and PersonLook.face_version(94.0, 120.0) == "old", "Qi Condensation: young at 24, mature at 46, middle-aged at 65, old at 94")
	check(PersonLook.face_version(60.0, 120.0) == "middle" and PersonLook.face_version(60.0, 500.0) == "adult", "60 looks middle-aged in Qi Condensation and young in Core Formation")
	# --- a breakthrough makes you younger, never below 18
	var c := Cultivator.create("Test Person", "male", "willow_ferry", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	c.realm = 1
	c.birth_day = c.day - 95.0 * Cultivation.DAYS_PER_YEAR
	var before: Array = PersonLook.stage(c.age_years(), c.lifespan())
	var grey := PersonLook.hair_colour(c.person(), c.age_years(), c.lifespan())
	c.realm = 3
	var after: Array = PersonLook.stage(c.age_years(), c.lifespan())
	check(before[0] >= 2 and after[0] == 0 and PersonLook.hair_colour(c.person(), c.age_years(), c.lifespan()) != grey, "95 years old: a breakthrough takes the wrinkles and grey hair away (%s to %s)" % [str(before), str(after)])
	check(not Looks.layers(c.person(), 18.0, 1000.0, "", "none").any(func(l): return "_youth" in l.tex), "however long the lifespan, an adult never gets a youth's face again")
	# --- growing up
	for g2 in ["male", "female"]:
		for n in 40:
			var q := PersonLook.make_hero(rng, g2, 16.0)
			var prev := {}
			var worst := 0.0
			var shrinks := false
			for i in 301:
				var b: Dictionary = PersonLook.figure(q, 15.0 + i * 0.00999, 120.0, []).body
				for s in PersonLook.GROWTH:
					if not prev.is_empty():
						worst = maxf(worst, absf(float(b[s]) - float(prev[s])))
						shrinks = shrinks or (s in ["height", "shoulders"] and float(b[s]) < float(prev[s]) - 0.0001)
				prev = b
			var grown: Dictionary = PersonLook.figure(q, 18.0, 120.0, []).body
			var gap := 0.0
			for s in PersonLook.GROWTH: gap = maxf(gap, absf(float(grown.get(s, 0.0)) - float(prev[s])))
			if worst > 0.01 or gap > 0.01 or shrinks or prev.keys().any(func(k): return not k in BodyShape.YOUTH_SLIDERS):
				check(false, "%s: grows in tiny steps up to 18 (%.3f, %.3f, %s)" % [g2, worst, gap, str(prev)])
				break
			if n == 39:
				check(true, g2 + ": 40 youths grow in tiny steps, taller and broader, and are fully grown at 18")
	# --- the fighter wears the same hair and clothes
	var wrong := []
	for g3 in ["male", "female"]:
		for o in PersonLook.choices("hair", g3, 16.0):
			for age3 in [16.0, 30.0, 110.0]:
				for sect in [["", "none"], ["Qingxu Sect", "outer"]]:
					var pp := PersonLook.make_hero(rng, g3, age3)
					pp.hair.id = o.id
					var f := Looks.fighter(pp, age3, 120.0, sect[0], sect[1])
					var rig := CutoutRig.new()
					rig.load_rig(f.rig, 0.17, f.body, f.style)
					rig.apply_look(f)
					rig.animate({"move": "run", "t": 0.2}, 0.03)
					var tex: String = (rig.bones.head.get_child(0) as Sprite2D).texture.resource_path
					var st := PersonLook.fights(g3, o.id)
					if (st != "high_tail") != tex.contains("/hair/" + (st if st != "high_tail" else "nothing")) or f.rig.ends_with("_village") != (sect[0] == "") or f.rig.begins_with("f_adult") and age3 < 18.0:
						wrong.append("%s %s %s" % [f.rig, o.id, tex])
					rig.free()
	check(wrong.is_empty(), "the fighter has the chosen hairstyle, in village clothes or the sect's robe (%s)" % str(wrong.slice(0, 2)))
	for gender in ["male", "female"]:
		for age in [16.0, 30.0]:
			var model := PersonLook.make_hero(rng, gender, age)
			var combinations := {}
			for outfit in PersonLook.HERO_CUTS:
				model.robe.id = outfit
				var look := Looks.fighter(model, age, 120.0, "", "none")
				var dressed_rig := CutoutRig.new()
				dressed_rig.load_rig(look.rig, 0.17, look.body, look.style, look.outfit)
				var torso: String = (dressed_rig.bones.chest.get_child(0) as Sprite2D).texture.resource_path
				var sleeve: String = (dressed_rig.bones.arm_lo_front.get_child(0) as Sprite2D).texture.resource_path
				combinations[Vector2i(int(torso.contains("_village/")), int(sleeve.contains("_village/")))] = outfit
				dressed_rig.free()
			check(combinations.size() == PersonLook.HERO_CUTS.size(), "%s %.0f: all four outfits use distinct torso and sleeve combinations" % [gender, age])
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
