extends SceneTree
## Pictures of Willow Ferry and its menus into OS env OUT (a folder). HOME = the start home.
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	GameSettings.load_once()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var c := Cultivator.create("Lin Mo", "male", "willow_ferry", Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var l := Life.start_new(c, 11, "shot_town")
	c.location = "willow_ferry"
	c.spirit_stones = 240
	c.injury_days = 30.0
	c.materials["Iron Tusk"] = 3
	root.size = Vector2i(1920, 1080)
	var h: Control = load("res://scenes/residence.tscn").instantiate()
	root.add_child(h)
	await _shot("town")
	h.town.hits.get_node("spot_shop").mouse_entered.emit()
	await _shot("hover")
	for s in ["shop", "tavern", "clinic", "home", "gate"]:
		h._town_spot(s)
		await _shot(s)
	h._open_talk(Town.host(l, "gate"))
	await _shot("talk")
	h._open_folk()
	await _shot("folk")
	h._walk(true)
	h.town.hits.get_node("spot_boars").mouse_entered.emit()
	await _shot("woods")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/shot_town.json"))
	quit()
func _shot(n: String) -> void:
	for i in 5:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("OUT") + "/%s.png" % n)
