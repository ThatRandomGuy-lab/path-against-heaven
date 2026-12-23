class_name SectMenus
extends RefCounted
## DESIGN/41 §1 (L7): the menus behind the halls of the three sects (places "s_..."). They open what the old page opens; only
## the library and the custom of the mountain are new (SectLife). `h` is the residence.

const PALE := Color(0.24, 0.18, 0.13)
const RED := Color(0.4, 0.12, 0.07)

## Is this button of the old page (by its seal) already behind one of the buildings? Then it is no note in the corner.
static func behind(l: Life, seal: String) -> bool:
	if seal == "人" and People.callers(l) > 0:   # somebody wants to speak to you: that is news
		return false
	return (Town.data(l.c.location).get("covers", {}) as Dictionary).has(seal)

static func open(h: Control, id: String) -> bool:
	if not id.begins_with("s_"):
		return false
	match id:
		"s_hall": _hall(h)
		"s_tasks": _tasks(h)
		"s_store": _store(h)
		"s_craft": _craft(h)
		"s_library": _library(h)
		"s_ring": _ring(h)
		"s_cave": _cave(h)
		"s_gate": _gate(h)
		"s_rite": _rite(h)
	return true

static func _enter(h: Control, id: String) -> bool:
	h._open_dialog(Town.place_name(h.c.location, id))
	var inside: bool = SectLife.member(h.life) or id in ["s_hall", "s_ring", "s_gate", "s_cave"] or (id == "s_rite" and h.c.location == "qingxu_sect")
	h._text(TownVoices.room(h.c.location, id) if inside else TownVoices.room(h.c.location, "shut"), 21, PALE)
	return inside

## Leaves the menu and opens one of the big pages (workshop, people).
static func _page(h: Control, go: Callable) -> Callable:
	return func():
		h._close_dialog()
		go.call()

# ---------------------------------------------------------------- who is there
## Beside the menu: the keeper of this place, or a disciple who is there today, and who else is around.
static func side(h: Control) -> void:
	var l: Life = h.life
	if not String(h.at_place).begins_with("s_") or not Town.has(l.c.location):
		return
	var one := SectLife.one_of_twelve(l, h.at_place)
	var there := SectLife.souls_at(l, h.at_place)
	if one == "" and there.is_empty():
		return
	for ch in h.side_box.get_children():
		h.side_box.remove_child(ch)
		ch.queue_free()
	h.side.visible = true
	var pic := PersonPortrait.new()
	pic.custom_minimum_size = Vector2(h.SIDE_W - 14, 400)
	h.side_box.add_child(pic)
	var p: Dictionary = {} if one != "" else there.pop_front()
	if one != "":
		pic.show_layers(People.layers(l, one))
		pic.feel(Mood.of_person(People.state(l, one).mood, People.opinion(l, one)), true)
	else:
		pic.show_layers(Souls.layers(l, p))
		pic.feel(SoulsText.face(l, p), true)
	var who: Array = [People.LIST[one].name, People.LIST[one].title] if one != "" else [p.name if float(p.met) >= 0.0 else "A stranger", "%s, %s" % [Souls.title(p), Souls.shown(p)]]
	for row in [[who[0], 28, Color(0.15, 0.1, 0.08)], [who[1], 18, Color(0.3, 0.24, 0.18)]]:
		var lb := Ui.label(row[0], row[1], row[2])
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.custom_minimum_size = Vector2(h.SIDE_W - 14, 0)
		h.side_box.add_child(lb)
	var tb: Button = h._btn("Talk", _page(h, func(): h.people_panel.open(l, one)) if one != "" else func(): h._open_soul(p), h.side_box)
	tb.name = "talk_" + (one if one != "" else String(p.id))
	if there.is_empty():
		return
	h.side_box.add_child(Ui.label("Also here", 22, RED))
	for q in there.slice(0, 3):
		h._soul_row(q, h.side_box, q.name if float(q.met) >= 0.0 else "A stranger")

## The button "People" on a mountain: the ones with a name of their own, then all the others.
static func people(h: Control) -> void:
	var l: Life = h.life
	h.at_place = ""
	h._open_dialog("People of the %s" % SectLife.sect_of(l.c.location))
	var g: GridContainer = h._grid()
	for id in People.here(l):
		_row(h, g, id)
	_everybody(h)
	h._btn("Close", h._close_dialog)

static func _row(h: Control, parent: Control, id: String) -> void:
	var l: Life = h.life
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row)
	var pic := PersonPortrait.new()
	pic.cover = true
	pic.show_layers(People.layers(l, id), true)
	pic.feel(Mood.of_person(People.state(l, id).mood, People.opinion(l, id)), true)
	row.add_child(PersonPortrait.framed(pic, Vector2(82, 100)))
	var n := People.next_scene(l, id)
	var calls: bool = not n.is_empty() and not n.visit and n.why == ""
	var b: Button = h._btn("%s%s\n%s · %s" % [People.LIST[id].name, " wishes to speak" if calls else "", People.LIST[id].title, Town.place_name(l.c.location, SectLife.TWELVE[id])], _page(h, func(): h.people_panel.open(l, id)), row)
	b.name = "talk_" + id
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER

static func _everybody(h: Control) -> void:
	var n := Souls.here(h.life).size()
	if n > 0:
		h._btn("Cultivators here today (%d)" % n, h._open_souls).name = "souls"

# ---------------------------------------------------------------- the buildings
static func _hall(h: Control) -> void:
	_enter(h, "s_hall")
	h._btn("The sect today: head, treasury, factions", h._open_sect).name = "today"
	if not People.here(h.life).is_empty():
		var n := People.callers(h.life)
		h._btn("People of the sect%s" % ("" if n == 0 else "  (1 wishes to speak)" if n == 1 else "  (%d wish to speak)" % n), func(): people(h)).name = "people"
	_everybody(h)
	h._btn("Leave", h._close_dialog)

static func _tasks(h: Control) -> void:
	if MissionHall.hall_here(h.life) or MissionHall.gate_sect(h.life) != "":
		h._open_missions()
		return
	_enter(h, "s_tasks")
	h._btn("Leave", h._close_dialog)

static func _store(h: Control) -> void:
	if h.life.sect_store_here():
		h._open_store("sect")
		return
	if _enter(h, "s_store"):   # a servant disciple of this sect
		h._text("\"Servant disciples come here with a broom, not with a purse,\" says the steward, and he does not even look up. \"Pass the test for the outer sect first.\"", 23)
	h._btn("Leave", h._close_dialog)

static func _craft(h: Control) -> void:
	if _enter(h, "s_craft"):
		if Craft.any_place(h.life):
			h._btn("Work at the furnace, the anvil or the talisman desk", _page(h, func(): h.craft_panel.open(h.life))).name = "work"
		h._btn("Forge your body (stage %d / 9)" % Forging.stage(h.c), h._open_forging).name = "forge"
	h._btn("Leave", h._close_dialog)

static func _library(h: Control) -> void:
	var l: Life = h.life
	if _enter(h, "s_library"):
		h._text("Your contribution: %d points." % l.c.contribution, 20)
		_deed(h, "s_library", "Read for %d days — %d contribution (Comprehension)" % [int(SectLife.READ_DAYS), SectLife.READ_COST], SectLife.read_block(l), func(): return SectLife.read(l)).name = "read"
		_deed(h, "s_library", "Copy old books for %d days — you earn %d contribution (and a little Dao Heart)" % [int(SectLife.COPY_DAYS), SectLife.COPY_PAY], SectLife.copy_block(l), func(): return SectLife.copy(l)).name = "copy"
		var why := SectLife.report_block(l)
		var b: Button = h._btn("The reports of the hunting disciples — %d contribution%s" % [SectLife.REPORT_COST, "" if why == "" else "  (%s)" % why], func(): _reports(h))
		b.name = "reports"
		b.disabled = why != ""
		h._btn("The annals of the world", h._open_annals).name = "annals"
	h._btn("Leave", h._close_dialog)

static func _reports(h: Control) -> void:
	if not SectLife.buy_reports(h.life):
		return
	h.life.autosave()
	h._open_dialog("Reports of the hunting disciples")
	for r in SectLife.reports(h.life):
		h._text(r[0], 23, RED)
		h._text(r[1], 20)
	h._btn("Back", func(): h._town_spot("s_library"))

static func _deed(h: Control, id: String, text: String, why: String, act: Callable) -> Button:
	return FrontierMenus._deed(h, id, text, why, act)

static func _ring(h: Control) -> void:
	var l: Life = h.life
	_enter(h, "s_ring")
	var ct := Contest.data(l)
	if not ct.is_empty() and not ct.done and l.c.location == Contest.at(ct):
		h._btn("%s  (%d days)" % [Contest._cap(Contest.NAMES[ct.kind]), maxi(0, ceili(float(ct.until) - l.c.day))], h._open_contest).name = "contest"
	if SectLife.member(l):
		h._btn("Train (body, sense, Dao, Qi)", h._open_training).name = "train"
	h._btn("The board with the Heavenly Rankings", h._open_rankings).name = "rankings"
	var near := Souls.here(l).filter(func(p): return float(p.inj) <= 0.0)
	var me := Souls.power({"realm": l.c.realm, "layer": l.c.layer})
	near.sort_custom(func(a, b): return absf(Souls.power(a) - me) < absf(Souls.power(b) - me))
	if not near.is_empty():
		h._text("Who could cross swords with you today:", 22, RED)
		var g: GridContainer = h._grid()
		for p in near.slice(0, 4):
			h._soul_row(p, g, "%s\n%s" % [p.name if float(p.met) >= 0.0 else "A stranger", Souls.shown(p)])
	h._btn("Leave", h._close_dialog)

static func _cave(h: Control) -> void:
	var l: Life = h.life
	_enter(h, "s_cave")
	var cave := l.cave_here()
	h._text("Your %s waits for you, and the Qi in it is at %.1f." % [l.dwelling(l.c.location), l.density] if not cave.is_empty() else "None of these doors opens for you. You could only sit down on a rock outside, where everybody can disturb you.", 21)
	h._btn("Seclude in your %s (Qi %.1f)" % [l.dwelling(l.c.location), l.density] if not cave.is_empty() else "Seclude in the open (Qi %.1f, risky)" % l.density, h._open_seclusion).name = "seclude"
	h._btn("Breakthrough ★ ready" if l.c.bar_full() and not GoldenCore.at_end(l.c) else "Breakthrough", h._open_breakthrough).name = "breakthrough"
	h._btn("Train (body, sense, Dao, Qi)", h._open_training).name = "train"
	if not cave.is_empty():
		h._btn("Rest", h._open_rest).name = "rest"
	h._btn("Leave", h._close_dialog)

static func _gate(h: Control) -> void:
	var l: Life = h.life
	_enter(h, "s_gate")
	h._text("The roads from here: %s." % ", ".join(WorldMap.neighbors(l.c.location).map(func(n): return "%s, %d day%s" % [WorldMap.loc(n[0]).name, n[1], "" if int(n[1]) == 1 else "s"])), 20)
	var gt := SectExam.gate_text(l, l.c.location)
	if gt != "":
		var b: Button = h._btn(gt, _page(h, func(): h._play_event(SectExam.begin(l, l.c.location))))
		b.name = "exam"
		b.disabled = SectExam.blocked(l, l.c.location) != ""
	if SectExam.guest_open(l, l.c.location):
		h._btn("Ask for a guest seat 客卿", _page(h, func(): h._play_event("guest_elder"))).name = "guest"
	if MissionHall.late_open(l):
		h._btn("The steward has something for you", _page(h, func(): h._play_event("late_join"))).name = "late"
	elif MissionHall.gate_sect(l) != "":
		h._btn("Tasks for outsiders", h._open_missions).name = "outside"
	h._btn("Travel (world map)", h._to_map).name = "map"
	h._btn("Stay here", h._close_dialog)

static func _rite(h: Control) -> void:
	var l: Life = h.life
	if _enter(h, "s_rite"):
		_deed(h, "s_rite", TownSects.RITE[l.c.location][2], SectLife.rite_block(l), func(): return SectLife.rite(l)).name = "rite"
		if Demonic.altar_here(l) and Demonic.knows(l.c, "sutra_blood"):
			h._btn("Step before the blood altar (%d captive%s)" % [Demonic.captives(l.c).size(), "" if Demonic.captives(l.c).size() == 1 else "s"], h._open_altar).name = "altar"
	h._btn("Leave", h._close_dialog)
