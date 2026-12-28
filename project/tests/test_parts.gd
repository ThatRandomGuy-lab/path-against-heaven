extends SceneTree
## L1.1 and L1.3: the people kit. Bodies keep their limits by age, stretched pieces still meet, descriptions survive a save.
var fails := 0
func check(ok: bool, m: String) -> void:
	if ok: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	# --- limits
	for g in ["male", "female"]:
		check(BodyShape.sliders(g, 17.99) == ["height", "shoulders", "weight", "muscle"], "%s: before 18 only height, shoulders, weight and muscle" % g)
		var wild := {"height": 9.0, "shoulders": -9.0, "weight": 9.0, "muscle": 1.0, "waist": 1.0, "hips": 1.0, "bust": 1.0, "stoop": 1.0}
		var y := BodyShape.clean(wild, g, 17.99)
		check(y.keys().all(func(k): return k in BodyShape.YOUTH_SLIDERS and absf(y[k]) <= BodyShape.YOUTH_LIMIT), "%s: a youth's body drops everything else" % g)
		var a := BodyShape.clean(wild, g, 18.0)
		check(a.values().all(func(v): return absf(v) <= 1.0) and a.has("hips") and a.has("bust") == (g == "female"), "%s: the adult sliders open at exactly 18" % g)
	# --- pieces still meet, at the ends of every slider and for many random bodies
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for rig in ["m_c1", "f_adult", "f_youth"]:
		var parts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/rigs/%s/rig.json" % rig)).parts
		var worst := 0.0
		var narrow := 9.0
		var wide := 0.0
		var order := true
		for n in 400:
			var b := {}
			for s in BodyShape.ADULT_SLIDERS + BodyShape.WOMAN_SLIDERS:
				b[s] = [-1.0, 0.0, 1.0][rng.randi_range(0, 2)] if n < 200 else rng.randf_range(-1, 1)
			var sh := BodyShape.solve(b, parts)
			var moved := BodyShape.shift_parts(parts, sh)
			for k in [sh.torso] + sh.limbs.values():
				for i in k.size():
					narrow = minf(narrow, k[i][1]); wide = maxf(wide, k[i][1])
					order = order and (i == 0 or k[i][0] > k[i - 1][0])
			for side in ["front", "back"]:
				var arm: String = "arm_up_" + side
				# the shoulder sits where the stretched chest ends
				worst = maxf(worst, absf(float(moved[arm].pivot[0]) - BodyShape.warp_x(sh.torso, parts[arm].pivot[0], parts[arm].pivot[1])))
				# a whole limb moves together: elbow, wrist and knee stay in their sockets
				for pair in [["arm_lo_", "arm_up_"], ["hand_", "arm_lo_"], ["shin_", "thigh_"]]:
					var d0: float = float(parts[pair[0] + side].pivot[0]) - float(parts[pair[1] + side].pivot[0])
					var d1: float = float(moved[pair[0] + side].pivot[0]) - float(moved[pair[1] + side].pivot[0])
					worst = maxf(worst, absf(d0 - d1))
		check(worst < 0.01, "%s: 400 bodies, every joint in its socket (worst %.3f px)" % [rig, worst])
		check(narrow > 0.6 and wide < 1.9 and order, "%s: widths stay between %.2f and %.2f" % [rig, narrow, wide])
	# --- the figure in the game: the painted body is untouched, a shaped one stands on the ground
	var plain := CutoutRig.new()
	plain.load_rig("m_c1", 0.17)
	check(plain._shape.is_empty() and plain.bones["chest"].get_child(0).material == null, "no sliders: exactly the painted figure")
	for k in BodyShape.PRESETS:
		var r := CutoutRig.new()
		r.load_rig("f_adult", 0.17, BodyShape.PRESETS[k])
		r.apply_look({"robe": Looks.ROBES.none, "hair": Looks.HAIR})
		for i in 30:
			r.animate({"move": "idle", "t": i / 30.0}, 1.0 / 30.0)
		var low := -INF
		for leg in r._legs:
			for pt in leg.pts:
				low = maxf(low, (r._in_rig(leg.shin) * ((leg.v2 as Vector2) + (pt as Vector2))).y)
		check(absf(low - r.ground_y) < 6.0, "%s: feet on the ground (%.1f)" % [k, low - r.ground_y])
		r.free()
	plain.free()
	# --- the list
	var ids := {}
	var bad := []
	for p in PersonLook.parts():
		var key := "%s/%s/%s" % [p.slot, p.gender, p.id]
		if ids.has(key) or not p.has("name") or (float(p.weight) <= 0.0) != bool(p.get("own", false)):
			bad.append(key)
		ids[key] = true
	check(bad.is_empty() and ids.size() >= 90, "%d parts, no doubles (%s)" % [ids.size(), str(bad)])
	for g in ["male", "female"]:
		check(PersonLook.options("hair", g).size() >= 13 and PersonLook.options("hair", g).all(func(p): return p.painted) and PersonLook.options("face", g).size() == 8 and PersonLook.options("eyes", g).size() == 8 and PersonLook.options("robe", g).size() >= 10 and PersonLook.options("robe", g).all(func(p): return p.painted), "%s: 13 or more hairstyles and 10 or more robes, all painted; 8 faces, 8 eye sets" % g)
	var layers := PersonLook.PORTRAIT.map(func(l): return l.slot)
	check(["hair", "face", "eyes", "robe", "beard", "mark", "jewel", "own"].all(func(s): return s in layers), "every slot has a place in the portrait")
	var pieces := {}
	for s in PersonLook.FIGURE:
		for b in PersonLook.FIGURE[s]:
			pieces[b] = pieces.get(b, 0) + 1
	var rig_parts: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/rigs/m_c1/rig.json")).parts
	check(pieces.size() == 16 and pieces.values().max() == 1 and rig_parts.keys().all(func(k): return pieces.has(k)), "hair and robe together cover all 16 pieces, none twice")
	# --- 2,000 people
	var seen := {}
	var wrong := 0
	var saved := true
	for n in 2000:
		var g: String = ["male", "female"][n % 2]
		var p := PersonLook.make(rng, g)
		for s in ["hair", "eyes", "robe"]:
			wrong += int(PersonLook.find(s, g, p[s].id).is_empty())
		wrong += int(PersonLook.find("face", g, p.face).is_empty())
		seen["%s%s%s%s%s" % [g, p.hair, p.face, p.eyes, p.robe]] = true
		saved = saved and str(PersonLook.figure(JSON.parse_string(JSON.stringify(p)), 40.0, 80.0, Looks.ROBES.none)) == str(PersonLook.figure(p, 40.0, 80.0, Looks.ROBES.none))
		var f := PersonLook.figure(p, 17.9, 80.0, Looks.ROBES.none)
		wrong += int(f.rig.begins_with("f_adult") or PersonLook.beard(p, 17.9) != "" or f.body.keys().any(func(k): return not k in BodyShape.YOUTH_SLIDERS) or PersonLook.face_version(17.9, 80.0) != "youth")
	check(wrong == 0, "2,000 people: every part exists, nobody under 18 has an adult body, face or beard")
	check(seen.size() > 1950, "%d of 2,000 differ in hair, face, eyes or robe" % seen.size())
	check(saved, "a description comes back unchanged from a save")
	var q := PersonLook.make(rng, "male")
	check(PersonLook.worn(40.0, 80.0) == 0.0 and PersonLook.worn(80.0, 80.0) == 1.0 and PersonLook.worn(200.0, 500.0) == 0.0, "the body ages near the end of the lifespan, not by years")
	check(PersonLook.hair_colour(q, 79.0, 80.0).is_equal_approx(PersonLook.GREY) and float(PersonLook.figure(q, 79.0, 80.0, Looks.ROBES.none).body.stoop) > 0.9, "an old mortal is grey and bent")
	# --- buildings (L1.6)
	var gone := []
	var piece := func(id: String): return ["village", id] if not id.contains("/") else [id.get_slice("/", 0), id.get_slice("/", 1)]
	for k in Building.PLANS:
		var pl: Dictionary = Building.PLANS[k]
		var need := []
		if pl.has("single"):
			need.append(piece.call(pl.single))
		else:
			for b in pl.bays: need.append([pl.walls, "bay_" + b])
			for r2 in ["end_l", "end_r"]: need.append([pl.walls, r2])
			for r2 in ["roof_l", "roof_m1", "roof_m2", "roof_m3", "roof_r"]: need.append([pl.roof, r2])
			for e in pl.get("extras", []): need.append(piece.call(e[0]))
			if pl.get("base", false):
				need.append_array([["city", "platform"], ["city", "stairs"]])
		var boards: Array = pl.get("signs", [])
		for sg in boards:
			if sg[0] != "": need.append(["village", sg[0]])
		for n in need:
			if Building.meta(n[0], n[1]).is_empty() or not ResourceLoader.exists("%s%s/%s.png" % [Building.DIR, n[0], n[1]]):
				gone.append("%s: %s" % [k, str(n)])
		var bld := Building.new()
		Building.flat = true   # the drawing from parts, which the painted houses are made from
		bld.build(pl)
		Building.flat = false
		var want: int = boards.size() + boards.filter(func(b): return b[0] != "").size() + 1   # each board has its writing
		if not pl.has("single"):
			var wide := (pl.bays as Array).size()
			want += -1 + (pl.get("extras", []) as Array).size() + (wide + 2 if pl.get("base", false) else 0)
			for f in int(pl.get("floors", 1)):   # walls, two ends, roof; two pieces for the ridge under an upper floor
				want += (wide - 2 * f) * 2 + 2 + (2 if f > 0 else 0)
		if bld.get_child_count() != want:
			gone.append("%s: %d pieces" % [k, bld.get_child_count()])
		bld.free()
	check(gone.is_empty(), "%d buildings: every part exists and is placed (%s)" % [Building.PLANS.size(), str(gone)])
	# --- fight figures: every painted hairstyle has its fighting version, in the uniform and in village clothes (L2)
	var no_hair := []
	for g4 in [["m_c1", "male"], ["f_adult", "female"], ["f_youth", "female"]]:
		for cl in ["", "_village"]:
			var rj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/rigs/%s%s/rig.json" % [g4[0], cl]))
			for hp in PersonLook.options("hair", g4[1]).filter(func(q): return q.painted and q.get("fights", q.id) != "high_tail"):   # the ponytail is the figure itself
				hp = {"id": hp.get("fights", hp.id)}
				if not rj.hair.has(hp.id):
					no_hair.append("%s%s: %s" % [g4[0], cl, hp.id])
					continue
				var hr := CutoutRig.new()
				hr.load_rig(g4[0] + cl, 0.27, BodyShape.PRESETS.heavy, hp.id)
				if hr.bones.has("hair_back") != (rj.hair[hp.id].back != null):
					no_hair.append("%s%s: %s hanging hair" % [g4[0], cl, hp.id])
				for mv in ["idle", "run", "atk_sword_0", "hurt_heavy"]:
					hr.animate({"move": mv, "t": 0.3, "prog": 0.5, "no_blend": true, "stance": ""}, 0.05)
				if hr.bones.has("hair_back") and hr.bones.hair_back.position.distance_to(hr._local_point(hr.bones.chest, hr.bones.head, hr._attach.filter(func(q): return q[0] == hr.bones.hair_back)[0][2])) > 0.5:
					no_hair.append("%s: hair left the head" % hp.id)
				hr.free()
	check(no_hair.is_empty(), "every painted hairstyle also fights, in both outfits (%s)" % str(no_hair.slice(0, 3)))
	# --- portraits (L1.4)
	var pt_bad := []
	var pt_seen := {}
	var pt_all := 0
	for g3 in ["male", "female"]:
		pt_all += ["face", "hair", "robe"].reduce(func(a, sl): return a * PersonLook.options(sl, g3).filter(func(q): return q.painted).size(), 1)
	for n in 1500:
		var pg: String = ["male", "female"][n % 2]
		var pp := PersonLook.make(rng, pg)
		if PersonLook.portrait(pp, 17.99, 80.0).any(func(l): return "/f/" in l.tex and not "_youth" in l.tex):
			pt_bad.append("a youth got an adult portrait")
		for pa in [18.0, 40.0, 79.0]:
			var pl2 := PersonLook.portrait(pp, pa, 80.0, Looks.ROBES.none)
			if pl2.size() < 4 or pl2.any(func(l): return not ResourceLoader.exists(l.tex)):
				pt_bad.append(str(pl2))
			if pl2.any(func(l): return "_old" in l.tex) != (pa == 79.0):
				pt_bad.append("wrong face at %d" % pa)
			pt_seen["|".join(pl2.map(func(l): return l.tex).filter(func(t): return not "/beard_" in t))] = true
	check(pt_bad.is_empty(), "4,500 portraits: every layer is painted, old faces only near the end of life, no adult face before 18 (%s)" % str(pt_bad.slice(0, 2)))
	check(pt_seen.size() >= minf(pt_all * 0.95, 4500 * 0.65) and pt_seen.size() <= pt_all * 3, "nearly all, or as many as 4,500 portraits can show, of %d combinations of painted face, hair and robe turn up (%d)" % [pt_all, pt_seen.size()])
	var pn := PersonPortrait.new()
	pn.show_person(PersonLook.make(rng, "female", "village"), 30.0, 80.0)
	check(pn.files().size() >= 8 and pn.stage.get_children().all(func(c): return c.texture != null and c.material != null), "a portrait stacks its layers")
	pn.show_person(PersonLook.make(rng, "male", "village"), 16.0, 80.0)
	var young := pn.files()
	check(young.any(func(t): return t.contains("_youth")) and not young.any(func(t): return t.contains("/f/") and not t.contains("_youth")), "before 18 a portrait shows a youth's face")
	pn.free()
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
