extends SceneTree
## M1b.2b screenshots: the paper doll (female figure), body forging, Spoils with demonic arts, the blood altar,
## the Soul Lamp awakening, and combat with the five-slot talent / artifact bar.
func _shot(n: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://shot_%s_%s.png" % [OS.get_environment("SHOT_TAG") if OS.get_environment("SHOT_TAG") != "" else "m1b2b", n])
	print("shot ", n)

func _hub(life: Life) -> Node:
	var hub: Node = load("res://scenes/residence.tscn").instantiate()
	root.add_child(hub)
	await process_frame
	return hub

func _initialize() -> void:
	var sz := OS.get_environment("SHOT_SIZE")
	root.size = Vector2i(int(sz.split("x")[0]), int(sz.split("x")[1])) if sz != "" else Vector2i(1920, 1080)
	Controls.ensure()
	GameSettings.load_once()
	GameSettings.adult_asked = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var cv := Cultivator.create("Su Qing", "female", "demonic", {"elements": {"fire": 62, "metal": 48}, "fused": []}, "fate", "cultivator", "choose", rng,
		{"physique": {"id": "burning_blood", "stage": 1, "hidden": false}, "bone": {}, "eye": {"id": "hawk_eye", "stage": 1, "hidden": false}})
	var life := Life.start_new(cv, 8, "shot_tmp_b")
	var c := life.c
	c.realm = 2
	c.layer = 2
	c.foundation = 2
	c.spirit_stones = 900
	c.location = "qingxu_sect"
	for id in ["weapon_spirit", "robe_spirit", "head_spirit", "belt_mortal", "boots_spirit", "pendant_mortal", "ring_charm", "ring_fortune", "art_bell", "art_mirror", "fly_cloud", "acc_tiger", "art_needles", "head_mortal"]:
		c.gear[id] = int(c.gear.get(id, 0)) + 1
	for id in ["weapon_spirit", "robe_spirit", "head_spirit", "belt_mortal", "boots_spirit", "pendant_mortal", "ring_charm", "ring_fortune", "art_bell", "fly_cloud"]:
		life.equip(id)
	c.attrs["divine_sense"] = 45.0
	c.attrs["body"] = 48.0
	c.attrs["dao_heart"] = 30.0
	c.attrs["vitality"] = 30.0
	life.equip("art_mirror", "artifact2")
	c.flags["forge_stage"] = 5
	c.materials["Thunder Feather"] = 4
	c.materials["Venom Sac"] = 1
	c.items = {"tempering_herbs": 4, "soul_lamp": 1}
	c.flags["sutra_blood"] = true
	c.flags["canon_graft"] = true
	c.flags["lamp_art"] = true
	c.combat_items["tal_bind"] = 2
	c.karma = -35.0
	c.impurity = 28.0
	c.infamy = 34.0
	var hub: Node = await _hub(life)
	await _shot("hub")
	hub._open_character("Equipment")
	await _shot("paper_doll")
	hub.char_panel._show("Talents")
	await _shot("char_talents")
	hub.queue_free()
	await process_frame
	hub = await _hub(life)
	hub._open_forging()
	await _shot("forging")
	hub._close_dialog()
	life.world["spoils"] = [{"type": "rogue", "name": "Rogue Disciple", "realm": 2, "layer": 1, "realm_name": Cultivation.realm_label(2, 1),
		"npc": {"root": {"elements": {"water": 88}, "fused": []}, "physique": {"id": "nine_yin", "stage": 0}, "bone": {"id": "jade_marrow", "stage": 0}, "eye": {}, "ds": 20.0}}]
	hub._open_spoils()
	await _shot("spoils")
	hub._close_dialog()
	life.world.erase("spoils")
	hub.queue_free()
	await process_frame
	c.location = "xuesha_sect"
	c.flags["captives"] = [{"kind": "mortal", "name": "a mortal captive", "realm": 0, "layer": 0}, {"kind": "cultivator", "name": "Rogue Disciple", "realm": 1, "layer": 7, "npc": {}}]
	hub = await _hub(life)
	hub._open_altar()
	await _shot("altar")
	hub._close_dialog()
	c.attrs["soul"] = 60.0
	life.die("a bounty hunter's blade")
	hub._message("The Soul Lamp burns", [])
	await _shot("soul_lamp")
	hub.queue_free()
	await process_frame
	var o := life.fight_opts("event:bandits")
	root.set_meta("combat_opts", o)
	var cb: Node = load("res://scenes/combat.tscn").instantiate()
	root.add_child(cb)
	await process_frame
	var w = cb.world
	w.set_physics_process(false)
	w.player_auto = true
	for i in 200:
		w.step(1.0 / 60.0)
		await process_frame
	await _shot("combat")
	quit()
