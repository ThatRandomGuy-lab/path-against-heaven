extends SceneTree
## DESIGN/17 P.1: the xianxia proofread of UI, HUD and data text (your decisions 2026-12-22): realm labels in
## one format, HP → Vitality, the attribute → Life Force, Treasure Pavilion, Technique Set, Qilin, Spoils.
var fails := 0

func check(c: bool, m: String) -> void:
	if c: print("PASS ", m)
	else: fails += 1; print("FAIL ", m)

func _initialize() -> void:
	check(Cultivation.realm_label(1, 1) == "Qi Condensation, 1st Layer" and Cultivation.realm_label(1, 2) == "Qi Condensation, 2nd Layer" and Cultivation.realm_label(1, 3) == "Qi Condensation, 3rd Layer" and Cultivation.realm_label(1, 11) == "Qi Condensation, 11th Layer" and Cultivation.realm_label(1, 12) == "Qi Condensation, 12th Layer", "Qi Condensation layers: 1st, 2nd, 3rd, 11th, 12th")
	check(Cultivation.realm_label(2, 0) == "Foundation Establishment, Early Stage" and Cultivation.realm_label(2, 3) == "Foundation Establishment, Peak Stage", "Foundation Establishment, Early … Peak Stage")
	check(Cultivation.layer_of("Qi Condensation, 6th Layer") == 6 and Cultivation.layer_of("Qi Condensation, 13th Layer · Beast King") == 13, "the layer reads back out of a label (enemy realm parser)")
	check(Cultivation.short_realm("Qi Condensation, 6th Layer") == "QC 6" and Cultivation.short_realm("Foundation Establishment, Middle Stage") == "FE Middle" and Cultivation.short_realm("Foundation Establishment, Peak Stage · Beast King") == "FE Peak · Beast King", "the combat HUD short form: QC 6, FE Middle")
	check(Cultivation.band_text([4, 9]) == "Qi Condensation, Layers 4–9" and Cultivation.band_text([14, 17]) == "Qi Condensation, Layer 14 – Foundation Establishment", "hunting-ground bands")
	check(Attributes.NAME.vitality == "Life Force" and Attributes.DESC.body.contains("Max Vitality"), "the attribute is Life Force; health is Vitality")
	check(String(Talents.data("bone", "kirin").name) == "Qilin Bone" and String(Talents.data("physique", "emperor").cn) == "古帝体", "Qilin Bone; 古帝体")
	# no banned words left in player text (GDScript strings; comments and code ids excluded)
	var banned := ["HP ", " HP", "\"HP\"", "Loadout", "Kirin", "sect store", "Sect store", "dark market", "Golden Disciple", "Loot", "(2c", "phase)"]
	var hits := []
	for dir in ["res://scripts/core", "res://scripts/ui", "res://scripts/combat", "res://scenes"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"):
				continue
			var ln := 0
			for line in FileAccess.get_file_as_string(dir + "/" + f).split("\n"):
				ln += 1
				var code := line.strip_edges()
				if code.begins_with("#"):
					continue
				var hash := code.find(" #")
				if hash >= 0 and code.count("\"", 0, hash) % 2 == 0:
					code = code.substr(0, hash)
				for b in banned:
					var at := code.find(b)
					if at >= 0 and code.count("\"", 0, at) % 2 == 1:
						hits.append("%s:%d %s" % [f, ln, b])
	check(hits.is_empty(), "no HP / Loadout / Kirin / sect store / dark market / Golden Disciple / Loot / dev markers in GDScript text %s" % str(hits.slice(0, 8)))
	# Ink events (P.2): the story text follows the same names
	var ink_banned := ["chess", "Golden Disciple", "dark market", "wolf alpha", "Truth Eye", "sect store", "slave cart", "tea-house", "customer", "gentleman", "wandering cultivator", "§lock:You do not", "§lock:You have fewer"]
	var ink_hits := []
	for f in DirAccess.get_files_at("res://ink/events"):
		if f.ends_with(".ink"):
			var txt := FileAccess.get_file_as_string("res://ink/events/" + f).replace("hermit_chess", "")   # the event id stays (saves, director)
			for b in ink_banned:
				if txt.contains(b):
					ink_hits.append("%s: %s" % [f, b])
	check(ink_hits.is_empty(), "no chess / Golden Disciple / wolf alpha / Truth Eye / modern words / old lock wording in the Ink events %s" % str(ink_hits))
	var raids := FileAccess.get_file_as_string("res://ink/events/raids.ink")
	check(raids.contains("+ {xuesha and dark} [Lead the raid]"), "leading a raid needs the dark-path toggle")
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(fails)
