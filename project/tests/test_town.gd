extends SceneTree
## L1.7–L1.10 (DESIGN/21): the town picture, its menus and the ten villagers.
var fails := 0
var passes := 0
func check(ok: bool, m: String) -> void:
	if ok: passes += 1
	else: fails += 1; print("FAIL ", m)

func new_life(seed_val := 11, home := "qinghe_city") -> Life:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	var c := Cultivator.create("Lin Mo", "male", home, Talents.roll_root(rng), "fate", "cultivator", "choose", rng)
	var l := Life.start_new(c, seed_val, "test_town")
	c.location = "willow_ferry"
	c.spirit_stones = 1000
	return l

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	GameSettings.load_once()
	_people()
	_years()
	_menus()
	_pictures()
	await _screen()
	_city()
	await _city_screen()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://saves/test_town.json"))
	print("PASS %d checks" % passes)
	print("RESULT: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)

func _people() -> void:
	var l := new_life()
	var before := l.rng.state
	var folk := Town.folk(l, "willow_ferry")
	check(folk.size() == 10 and l.rng.state == before, "ten people, and the life's own dice are untouched")
	var names := {}
	for p in folk:
		names[p.name] = true
		check(Town.age(l, p) >= Town.MIN_AGE and Town.age(l, p) < float(p.dies), "%s is a living adult (%.0f)" % [p.name, Town.age(l, p)])
		check(not PersonLook.portrait(p.look, Town.age(l, p), Town.LIFESPAN).is_empty(), p.name + " has a portrait")
	check(names.size() == 10, "ten different names")
	check(new_life(11).c.name == l.c.name and str(Town.folk(new_life(11), "willow_ferry")) == str(folk), "the same life always meets the same people")
	# every place has its host on most days, everybody is somewhere, and people move
	var places: Array = Town.TOWNS.willow_ferry.spots.map(func(s): return s[0])
	var moved := {}
	var gate_days := 0
	for d in 30:
		for p in folk:
			var w := Town.place_of(l, p)
			check(w in places and w == Town.place_of(l, p), "%s is at a real place (%s)" % [p.name, w])
			if w != Town.ROLES[p.role][1]:
				moved[p.role] = true
		for pair in [["shop", "shopkeeper"], ["tavern", "keeper"], ["clinic", "doctor"]]:
			check(Town.host(l, pair[0]).role == pair[1], "%s runs the %s every day" % [pair[1], pair[0]])
		gate_days += int(Town.host(l, "gate").get("role", "") == "guard")
		l.c.day += 1.0
	check(moved.size() == 7 and gate_days > 15, "the other seven change places (%d), the guard is mostly at the gate (%d of 30 days)" % [moved.size(), gate_days])
	# talk: everybody, every kind of day
	for world_state in ["quiet", "burned", "again"]:
		if world_state == "burned":
			l.world.flags["burned_willow_ferry"] = l.c.day + 100.0
		for p in folk:
			var day := l.c.day
			var t := Town.talk(l, p)
			check(t.size() >= 2 and t.all(func(x): return String(x).length() > 4) and l.c.day == day, "%s talks (%s), and it costs no time" % [p.name, world_state])
	check(Town.closed(l, "shop") and Town.closed(l, "tavern") and not Town.closed(l, "clinic"), "after a raid the shop and the tavern are shut, the clinic is not")
	check(folk.all(func(p): return not Town.closed(l, Town.place_of(l, p)) or Town.ROLES[p.role][1] in ["shop", "tavern"]), "nobody visits a burned house")
	# a save brings back the same people
	l.autosave()
	var back := Life.load_life("test_town")
	check(str(Town.folk(back, "willow_ferry").map(func(p): return [p.name, p.look.face, p.met])) == str(folk.map(func(p): return [p.name, p.look.face, p.met])), "the people come back from a save")

func _years() -> void:
	var l := new_life(12)
	var first := Town.folk(l, "willow_ferry").duplicate()
	Town.talk(l, first[0])
	for y in 60:
		l.c.day += 5.0 * Cultivation.DAYS_PER_YEAR
		var names := {}
		for p in Town.folk(l, "willow_ferry"):
			names[p.name] = true
			check(Town.age(l, p) >= Town.MIN_AGE and Town.age(l, p) < float(p.dies), "year %d: %s is a living adult (%.1f)" % [y * 5, p.name, Town.age(l, p)])
		check(names.size() == 10, "ten different names after %d years" % (y * 5))
	var l2 := new_life(12)
	var keeper: Dictionary = Town.folk(l2, "willow_ferry")[0]
	Town.talk(l2, keeper)
	l2.c.day = float(keeper.born) + float(keeper.dies) * Cultivation.DAYS_PER_YEAR + 1.0
	var heir: Dictionary = Town.folk(l2, "willow_ferry")[0]
	check(heir.name != keeper.name and heir.role == "shopkeeper" and heir.before == keeper.name, "somebody you knew is followed by a new shopkeeper")
	check(Town.talk(l2, heir).any(func(x): return String(x).contains(keeper.name)), "who tells you so")
	check(Town.folk(l2, "cloudmist_town").is_empty() and not Town.has("cloudmist_town"), "no such list in a place without a picture yet")

func _menus() -> void:
	var l := new_life()
	check(not Town.heal(l), "nothing to heal")
	l.c.injury_days = 60.0
	var cost := Town.fee(l)
	var day := l.c.day
	check(cost == 28 and Town.heal(l) and l.c.injury_days == 0.0 and l.c.spirit_stones == 972 and l.c.day == day + 3.0, "the doctor heals 60 days of injury for 28 stones in 3 days")
	l.c.injury_days = 500.0
	check(Town.fee(l) == Town.FEE_MAX and Town.FEE_MAX < l.price("healing_pill", "willow_clinic"), "the fee stays below the price of the pill (%d < %d)" % [Town.fee(l), l.price("healing_pill", "willow_clinic")])
	l.c.spirit_stones = 3
	check(not Town.heal(l) and l.c.injury_days == 500.0 and l.c.spirit_stones == 3, "no money, no treatment")
	check(Town.boars_ready(l) and l.split_fight(Town.hunt_boars(l))[0] == "event" and not Town.boars_ready(l), "the boars can be hunted once")
	l.c.day += Town.BOARS_DAYS
	check(Town.boars_ready(l), "and come back after two months")
	check(CombatWorld.ENCOUNTERS.has("village_boars"), "the boar fight exists")
	var o := l.fight_opts(Town.hunt_boars(l))
	check(not o.is_empty() and str(o).contains("village_boars"), "the arena gets the boar fight")
	var base := l.c.base
	var lines := l.apply_fight({"fight": "event:village_boars", "result": "victory", "kills": {"boar": 2}, "materials": {"Iron Tusk": 2}, "hp_frac": 0.8, "manuals": l.c.manuals, "combat_items": l.c.combat_items})
	check(l.c.base > base and int(l.c.materials.get("Iron Tusk", 0)) == 2 and String(lines[0]).begins_with("Victory"), "and it pays insight and tusks")
	check(l.price("qi_gathering", "willow") > l.price("qi_gathering", "qinghe"), "the village shop is dearer than the city")
	for m in ["willow", "willow_clinic"]:
		for id in WorldMap.MARKETS[m].stock:
			check(l.price(id, m) > 0, "%s sells %s" % [m, id])

func _press(h: Node, n: String) -> bool:
	var b: Button = h.find_child(n, true, false)
	if b == null or b.disabled or not b.is_visible_in_tree():
		return false
	b.pressed.emit()
	return true

func _say(h: Node, start: String) -> Button:
	for b in h.find_children("*", "Button", true, false):
		if (b as Button).is_visible_in_tree() and not b.is_queued_for_deletion() and String(b.text).begins_with(start):
			return b
	return null

func _screen() -> void:
	var l := new_life()
	l.c.injury_days = 30.0
	var h: Control = load("res://scenes/residence.tscn").instantiate()
	root.add_child(h)
	await process_frame
	check(h.town.visible, "Willow Ferry opens as a picture")
	for s in Town.TOWNS.willow_ferry.spots:
		var spot: Control = h.town.hits.get_node("spot_" + s[0])
		check(Rect2(0, 0, 1920, 1000).intersects(Rect2(spot.position, spot.size)) and spot.size.x > 150.0, s[0] + " can be clicked")
		check(_press(h, "spot_" + s[0]) and h.dialog.visible and h.side.visible == not Town.host(l, s[0]).is_empty(), s[0] + " opens its menu, the host beside it")
		await process_frame
		await process_frame
		var who := Town.host(l, s[0])
		if not who.is_empty():
			check(not h.side.get_rect().intersects(h.dialog.get_rect()), s[0] + ": portrait and menu do not overlap")
			check(_press(h, "talk_" + who.role), "talk to " + who.name)
			await process_frame
			var back := _say(h, "Back")
			check(back != null and h.dialog.visible, "and go back")
			back.pressed.emit()
			await process_frame
			check(h.at_place == s[0], "back at the " + s[0])
		h._close_dialog()
		check(not h.side.visible and not h.dialog.visible, s[0] + " closes")
	# the shop sells and buys; the clinic heals; the tavern pours
	_press(h, "spot_shop")
	await process_frame
	var buy := _say(h, "Buy Qi Gathering Pill")
	var had := l.c.spirit_stones
	buy.pressed.emit()
	check(l.c.spirit_stones < had and int(l.c.items.get("qi_gathering", 0)) >= 1 and h.side.visible, "buy a pill in the shop")
	l.c.materials["Iron Tusk"] = 2
	h._town_spot("shop")
	await process_frame
	_say(h, "Sell Iron Tusk").pressed.emit()
	check(not l.c.materials.has("Iron Tusk"), "and sell tusks there")
	h._town_spot("clinic")
	await process_frame
	_say(h, "Be treated").pressed.emit()
	check(l.c.injury_days == 0.0 and not h.dialog.visible, "the clinic heals")
	h._town_spot("tavern")
	await process_frame
	had = l.c.spirit_stones
	_say(h, "Buy a jar").pressed.emit()
	check(l.c.spirit_stones == had - 3, "the tavern pours for 3 stones")
	h._close_dialog()
	# into the woods and back; the cultivation page and back; everybody in one list
	h._town_spot("gate")
	await process_frame
	_say(h, "Walk into").pressed.emit()
	check(h.town.wild and _press(h, "spot_boars") and _say(h, "Follow the tracks") != null, "the woods have boar tracks")
	h._close_dialog()
	check(_press(h, "spot_back") and not h.town.wild, "and a way back")
	h._town_action("hub")
	await process_frame
	check(h.dialog.visible and _say(h, "Seclude") != null and _say(h, "Breakthrough") != null, "the cultivation page")
	h._close_dialog()
	check(h.town.visible, "and back to the village")
	h._town_action("people")
	await process_frame
	check(h.dialog_box.find_children("talk_*", "Button", true, false).filter(func(b): return not b.is_queued_for_deletion()).size() == 10, "the list shows ten people")
	h._close_dialog()
	l.world.flags["burned_willow_ferry"] = l.c.day + 100.0
	h._refresh()
	_press(h, "spot_shop")
	await process_frame
	check(_say(h, "Buy") == null and _say(h, "Leave") != null, "a burned shop sells nothing")
	h._close_dialog()
	l.c.location = "cloudmist_town"
	h._refresh()
	check(not h.town.visible and h.wild_page.visible, "a place without a town has its picture and its page")
	h.queue_free()
	await process_frame

## DESIGN/28: Qinghe City, three districts and thirty people.
## L3.2: every place on the map has a picture of its own; no two are the same.
func _pictures() -> void:
	var seen := {}
	for id in WorldMap.LOCATIONS:
		var p := WorldMap.picture(id)
		check(ResourceLoader.exists(p), id + " has its own picture")
		if ResourceLoader.exists(p):
			var t: Texture2D = load(p)
			var h := t.get_image().get_data().size() * 7 + hash(t.get_image().get_data())
			check(t.get_width() * 9 == t.get_height() * 16 and not seen.has(h), "%s: wide and like no other place" % id)
			seen[h] = id
	var l := new_life(5)
	for id in ["hunters_camp", "xuesha_sect"]:
		l.c.location = id
		check(Cast.place(l, "no_such_event", "").path == WorldMap.picture(id), "an event without its own scene plays at " + id)

func _city() -> void:
	var loc := "qinghe_city"
	var l := new_life(21)
	l.c.location = loc
	check(Town.districts(loc) == ["market", "upper", "harbour"] and Town.districts("willow_ferry").is_empty(), "three districts; a village has none")
	var folk := Town.folk(l, loc)
	check(folk.size() == 30 and Town.folk(l, "willow_ferry").size() == 10, "thirty people here, still ten in the village")
	check(folk.all(func(p): return p.role in Town.CITY) and Town.folk(l, "willow_ferry").all(func(p): return not p.role in Town.CITY), "each place has its own work")
	var places := Town.places(loc)
	check(places.size() == 14 and places.all(func(x): return Town.data(loc).names.has(x) and Town.district_of(loc, x) != ""), "14 places, each with a name and a district")
	for role in Town.CITY:
		check(Town.WORK.get(role, []).size() >= 3, role + " has three things to say about the work")
		check(Town.ROLES[role][1] in places and (Town.ROLES[role][3] as Array).all(func(x): return x in places), role + " only goes to places that exist")
	for x in places:
		check(Town.HOSTS.has(x), x + " has a host")
	for role in Town.DRESS.keys().filter(func(x): return x in Town.CITY):
		var p: Dictionary = folk.filter(func(q): return q.role == role)[0]
		check(p.look.robe.id == Town.DRESS[role][0] and Town.robe(p).size() == 3, role + " wears the better robe")
	for y in 60:
		l.c.day += 5.0 * Cultivation.DAYS_PER_YEAR
		var names := {}
		for p in Town.folk(l, loc):
			names[p.name] = true
			check(Town.age(l, p) >= Town.MIN_AGE and Town.age(l, p) < float(p.dies) and Town.place_of(l, p) in places, "year %d: %s is a living adult somewhere in the city" % [y * 5, p.name])
			check(Town.talk(l, p).size() >= 2, p.name + " talks")
		check(names.size() == 30, "thirty different names after %d years" % (y * 5))
	# the shops share the old market list: nothing lost, nothing twice
	var shelves := {}
	for id in WorldMap.MARKETS.qinghe.stock:
		shelves[id] = Town.shelf(id)
	check(shelves.values().has("goods") and shelves.values().has("pills") and shelves.values().all(func(x): return x in ["goods", "pills"]), "every good of the market is on one shelf (%s)" % str(shelves))
	check(shelves.foundation_pill == "pills" and shelves.pill_qi == "pills" and shelves.qi_gathering == "pills" and shelves.tal_edge == "goods" and shelves.tempering_herbs == "goods", "pills in the Pill Hall, talismans and herbs in the store")

func _buys(h: Node) -> Array:
	return h.dialog_box.find_children("*", "Button", true, false).filter(func(b): return not b.is_queued_for_deletion() and String(b.text).begins_with("Buy ")).map(func(b): return String(b.text).get_slice(" — ", 0))

func _city_screen() -> void:
	var loc := "qinghe_city"
	var l := new_life(22)
	l.c.location = loc
	l.c.materials["Iron Tusk"] = 2
	check(l.c.age_years() < 18.0, "the hero is a youth")
	var h: Control = load("res://scenes/residence.tscn").instantiate()
	root.add_child(h)
	await process_frame
	check(h.town.visible and h.town.tabs.visible and h.town.tabs.get_child_count() == 3, "the city opens as a picture with three district buttons")
	check(not h.town_card.get_rect().intersects(h.town.tabs.get_rect()), "your portrait does not cover them")
	for d in Town.districts(loc):
		var day := l.c.day
		check(_press(h, "district_" + d) and h.town.district == d and l.c.day == day, "walk to %s, no time passes" % d)
		await process_frame
		for s in Town.view(loc, d).spots:
			var spot: Control = h.town.hits.get_node("spot_" + s[0])
			check(Rect2(0, 0, 1920, 1000).encloses(Rect2(spot.position, spot.size).grow(-40.0)) and spot.size.x > 150.0, s[0] + " can be clicked")
			for o in Town.view(loc, d).spots:   # nothing in front may hide a place: most of every door stays free
				var os: Control = h.town.hits.get_node("spot_" + o[0])
				if o[0] != s[0] and os.get_index() > spot.get_index():
					var cut := Rect2(os.position, os.size).intersection(Rect2(spot.position, spot.size)).get_area()
					check(cut < 0.35 * spot.size.x * spot.size.y, "%s is not hidden by %s" % [s[0], o[0]])
			check(_press(h, "spot_" + s[0]) and h.dialog.visible and h.town.district == d, s[0] + " opens its menu")
			await process_frame
			check(_say(h, "Leave") != null or _say(h, "Close") != null or _say(h, "Stay here") != null, s[0] + " can be left")
			h._close_dialog()
	# keys 1 to 3
	for i in 3:
		var e := InputEventKey.new()
		e.keycode = KEY_1 + i
		e.pressed = true
		h._unhandled_input(e)
		check(h.town.district == Town.districts(loc)[i], "key %d" % (i + 1))
	# together the four shops sell what the market page sells
	h._open_store("qinghe")
	await process_frame
	var all := _buys(h)
	var parts := []
	for s in ["store", "smith", "pills", "guild"]:
		h._town_spot(s)
		await process_frame
		var some := _buys(h)
		check(not some.is_empty(), s + " sells something")
		parts.append_array(some)
	all.sort()
	parts.sort()
	check(all == parts and all.size() > 15, "the shops together sell exactly the market's %d goods (%d)" % [all.size(), parts.size()])
	_say(h, "Sell Iron Tusk").pressed.emit()
	check(not l.c.materials.has("Iron Tusk"), "the guild buys tusks")
	await process_frame
	check(h.at_place == "guild" and _say(h, "Buy Beast Bone") != null and _say(h, "Buy Qi") == null, "and stays the guild afterwards")
	# the pavilion
	h._town_spot("moon")
	await process_frame
	check(_say(h, "Wine") == null and not h.side.visible and _say(h, "Leave") != null, "under 18 the pavilion stays shut")
	h._close_dialog()
	l.c.day += (18.01 - l.c.age_years()) * Cultivation.DAYS_PER_YEAR
	h._refresh()
	h._town_spot("moon")
	await process_frame
	var had := l.c.spirit_stones
	check(_say(h, "Wine") != null and h.side.visible, "from 18 it opens")
	_say(h, "Wine").pressed.emit()
	check(l.world.rumours.size() == Town.MOON_NEWS, "three pieces of news in one evening")
	check(l.c.spirit_stones == had - Town.MOON_FEE, "wine and gossip cost %d stones" % Town.MOON_FEE)
	h._close_dialog()
	h._town_action("people")
	await process_frame
	check(h.dialog_box.find_children("talk_*", "Button", true, false).filter(func(b): return not b.is_queued_for_deletion()).size() == 30, "the list shows thirty people")
	h._close_dialog()
	l.c.location = "willow_ferry"
	h._refresh()
	check(h.town.visible and h.town.district == "" and not h.town.tabs.visible, "the village has no district buttons")
	h.queue_free()
	await process_frame
