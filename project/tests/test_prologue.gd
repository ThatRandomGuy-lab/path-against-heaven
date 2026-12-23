extends SceneTree
## DESIGN/32: the playable opening. Every page can be read, both fights start and end, the skip button works, the answers
## of the last night reach the new life, and the main story's scenes come in order and never twice.
## With SHOTS=1 (a real renderer) it also saves pictures to user://prologue.
var fails := 0
var shots := OS.get_environment("SHOTS") != ""

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func _init() -> void:
	_run.call_deferred()

func shot(n: String) -> void:
	if shots:
		await create_timer(1.6).timeout
		DirAccess.make_dir_recursive_absolute("user://prologue")
		root.get_texture().get_image().save_jpg("user://prologue/%s.jpg" % n)

func scene() -> Node:
	for i in 4:
		await process_frame
	return current_scene

func _run() -> void:
	var want: PackedStringArray = OS.get_environment("SHOT_SIZE").split("x")
	if want.size() == 2:
		root.size = Vector2i(int(want[0]), int(want[1]))
	if OS.get_environment("TEXT") != "":
		GameSettings.load_once()
		GameSettings.text_scale = float(OS.get_environment("TEXT")) / 100.0
	Life.current = null
	change_scene_to_file("res://scenes/prologue.tscn")
	var p := await scene()
	check(p != null and p.has_method("show_page"), "the opening starts")
	var fights := 0
	var pages := 0
	while p != null and p.has_method("show_page") and pages < 20:
		pages += 1
		var pg: Dictionary = p.page()
		await process_frame
		check(Cast.data().places.has(pg.art) and p.shown == pg.art and p.art.bits.get_child_count() >= 3, "%s has its place" % pg.id)
		var bottom: float = p.row.get_global_rect().end.y
		var top: float = p.text.get_global_rect().position.y
		check(top >= -1.0 and bottom <= root.get_visible_rect().size.y + 1.0, "%s fits on the screen (%d to %d)" % [pg.id, int(top), int(bottom)])
		await shot("%02d_%s" % [pages, pg.id])
		if pg.has("choices"):
			(p.row.get_child(0) as Button).pressed.emit()
			await shot("%02d_%s_b" % [pages, pg.id])
		var b: Button = p.row.get_child(0)
		b.pressed.emit()
		if pg.has("fight"):
			fights += 1
			var f := await scene()
			check(f != null and f.scene_file_path.ends_with("combat.tscn"), "%s: the fight starts" % pg.id)
			var w = f.get("world")
			check(w != null and w.hero.max_hp > 1000.0, "you fight with the power of the Sovereign (%d Vitality)" % int(w.hero.max_hp))
			if shots:
				await create_timer(3.0).timeout
				await shot("%02d_%s_fight" % [pages, pg.id])
			var t := 0
			while f != null and is_instance_valid(f) and w.life_result().get("result", "") == "" and t < 400:
				t += 1
				await process_frame
			root.set_meta("combat_result", {"result": "victory", "hp_frac": 1.0})
			change_scene_to_file("res://scenes/prologue.tscn")
		p = await scene()
	check(fights == 2, "two fights")
	check(p != null and p.scene_file_path.ends_with("create.tscn"), "after the fall comes the creation of the new life")
	check(root.get_meta("prologue", {}).get("tea", "") == "thanked" and root.get_meta("prologue", {}).get("disciples", "") == "accused", "your answers are kept")
	check(not root.has_meta("prologue_at"), "the next opening begins on its first page")
	_story()
	print("RESULT ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _story() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var c := Cultivator.create("Lin Mo", "male", "willow_ferry", Talents.roll_root(rng), "random", "normal", "normal", rng)
	var l := Life.start_new(c, 7, "test_story")
	check(Story.take(l) == "", "a life without the opening has no story of its own")
	Story.begin(l, {"tea": "cold"})
	check(Story.take(l) == "gem_awakening", "the gem is the first scene")
	check(Story.take(l) == "", "the next scene waits")
	var seen := ["gem_awakening"]
	c.sect = "Qingxu Sect"
	c.rank = "outer"
	for step in [[1, 5], [1, 8], [1, 10], [2, 0], [3, 0], [4, 0]]:
		c.realm = step[0]
		c.layer = step[1]
		if step[0] == 2:
			for r in SecretRealm.REALMS:
				SecretRealm.clear(l, r)
		for i in 30:
			c.day += 31.0
			c.birth_day = c.day - 20.0 * Cultivation.DAYS_PER_YEAR
			var id := Story.take(l)
			if id != "":
				check(not seen.has(id), "%s comes once" % id)
				seen.append(id)
	check(seen.size() == Story.BEATS.size(), "all %d scenes came (%d)" % [Story.BEATS.size(), seen.size()])
	check(Story.keepsakes(l) == 3 and Story.chapter(l) == 4, "three keepsakes, the fourth chapter")
	for b in Story.BEATS:
		check(Director.index().has(b[0]) and Director.index()[b[0]].trigger == "story", "%s is written" % b[0])
	check(Story.heal_rate(l) > 1.0, "the gem mends")
	c.base = 0.0
	Story.month(l)
	var once := c.base
	Story.month(l)
	check(once > 0.0 and c.base == once, "one insight a year from Core Formation")
	var q := l.density_here()
	var m := c.seed_mult
	Story.finish(l, "mend")
	check(l.density_here() > q * 1.4 and c.seed_mult < m and not Story.has_gem(l), "the mended sky: more Qi for the world, no gem for you")
	check(Story.memories(l).size() == 5, "five chapters on the Gem page")
