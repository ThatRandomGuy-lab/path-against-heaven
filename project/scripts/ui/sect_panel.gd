class_name SectPanel
extends Control
## DESIGN/42 §2, §3 (P1): the page of a sect that you lead. Left: how it stands. Middle: the few decisions. Right: buildings,
## offices and your disciples.

signal closed
signal open_person(p: Dictionary)

const DARK := Color(0.15, 0.1, 0.08)
const RED := Color(0.4, 0.12, 0.07)
const PALE := Color(0.33, 0.27, 0.21)
const GREEN := Color(0.12, 0.33, 0.16)

var life: Life
var cols: Array = []
var picking := ""       # the office you are filling

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var dim: ColorRect = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Ui.parchment())
	panel.position = Vector2(24, 36)
	panel.custom_minimum_size = Vector2(1872, 1008)
	panel.size = Vector2(1872, 1008)
	add_child(panel)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 26)
	panel.add_child(hb)
	for w in [470.0, 560.0, 720.0]:
		var s := ScrollContainer.new()
		s.custom_minimum_size = Vector2(w + 12, 950)
		s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		hb.add_child(s)
		var v := VBoxContainer.new()
		v.custom_minimum_size = Vector2(w, 0)
		v.add_theme_constant_override("separation", 8)
		s.add_child(v)
		cols.append(v)

func open(l: Life) -> void:
	life = l
	picking = ""
	visible = true
	refresh()

func close_panel() -> void:
	visible = false
	life.autosave()
	closed.emit()

func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close_panel()

func _btn(t: String, cb: Callable, parent: Node, off := false, on := false) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 52)
	b.add_theme_font_size_override("font_size", Ui.fs(18))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = off
	if on:
		b.add_theme_color_override("font_color", Color(1.0, 0.85, 0.45))
		b.text = "✓  " + b.text
	parent.add_child(b)
	return b

func _t(t: String, parent: Node, size := 20, col := DARK) -> Label:
	var l := Ui.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l

func refresh() -> void:
	for v in cols:
		for ch in v.get_children():
			v.remove_child(ch)
			ch.queue_free()
	var sect := OwnSect.lead(life)
	if sect == "":
		close_panel()
		return
	var s := OwnSect.data(life)
	_state(cols[0], sect, s)
	_choices(cols[1], sect, s)
	_people(cols[2], sect, s)

func _state(v: VBoxContainer, sect: String, s: Dictionary) -> void:
	_t(sect, v, 32, RED)
	var o: Dictionary = (life.world.get("own", {}) as Dictionary).get(sect, {})
	if not o.is_empty():
		_t("\"%s\"" % o.motto, v, 20, PALE)
	var them := Sects.members(life, sect)
	_t("Treasury: %d spirit stones (%s)" % [roundi(float(s.stones)), Sects.mood(life, sect)], v, 22)
	_t("Loyalty: %s" % _word(float(s.loyal), ["the seat is shaking", "low", "fair", "high", "they would die for you"]), v, 22)
	_t("Name in the world: %s" % _word((float(s.name) + 100.0) / 2.0, ["feared and hated", "dark", "modest", "good", "shining"]), v, 22)
	_t("%d disciples with a name%s, and about %d others." % [them.size(), " (room for %d)" % OwnSect.room(life, sect) if life.world.get("own", {}).has(sect) else "", Crowd.of_sect(life, sect)], v, 20)
	var ranks := {}
	for p in them:
		ranks[p.rank] = int(ranks.get(p.rank, 0)) + 1
	_t(", ".join(["elder", "inner", "outer", "servant"].filter(func(r): return ranks.has(r)).map(func(r): return "%d %s%s" % [ranks[r], r, "s" if r != "inner" and r != "outer" and ranks[r] != 1 else ""])), v, 18, PALE)
	if float(s.quarrel) > life.c.day:
		_t("The elders are quarrelling.", v, 20, Color(0.5, 0.1, 0.05))
	for n in [200, 1000]:
		_btn("Give %d spirit stones to the treasury" % n, func():
			OwnSect.give(life, n)
			refresh(), v, life.c.spirit_stones < n)
	_btn("Give up the seat", func():
		var ge := OwnSect.officer(life, "elder")
		OwnSect.lose_seat(life, "You have laid the seal of the %s on the table and gone down the mountain." % sect, ge.get("id", ""))
		close_panel(), v)
	_btn("Close", close_panel, v).name = "close"

func _word(x: float, w: Array) -> String:
	return w[clampi(floori(x / 100.0 * w.size()), 0, w.size() - 1)]

func _choices(v: VBoxContainer, sect: String, s: Dictionary) -> void:
	_t("What kind of sect is this?", v, 27, RED)
	for row in [["way", "The way", {"old": "The old way: a better name", "new": "The new way: more stones"}], ["gate", "Who may enter in spring", _names(OwnSect.GATE)], ["pay", "The allowance", _names(OwnSect.PAY)], ["focus", "This year we care for", OwnSect.FOCUS]]:
		_t(row[1], v, 21)
		var g := GridContainer.new()
		g.columns = 2 if (row[2] as Dictionary).size() != 3 else 3
		g.add_theme_constant_override("h_separation", 8)
		v.add_child(g)
		for k in row[2]:
			_btn(row[2][k], func():
				OwnSect.set_choice(life, row[0], k)
				refresh(), g, false, s[row[0]] == k).name = "%s_%s" % [row[0], k]
	_t("Buildings", v, 27, RED)
	var work: Dictionary = s.work
	if not work.is_empty():
		_t("Being built: %s, ready in %d days." % [OwnSect.BUILD[work.id][0], maxi(0, ceili(float(work.until) - life.c.day))], v, 19, GREEN)
	for id in OwnSect.BUILD:
		var n := OwnSect.level(life, sect, id)
		var no := OwnSect.build_block(life, id)
		_btn("%s, level %d%s\n%s" % [OwnSect.BUILD[id][0], n, "" if n >= 3 else ": build for %d stones, %d months%s" % [OwnSect.PRICE[n], OwnSect.MONTHS[n], "" if no == "" else "  (%s)" % no], OwnSect.BUILD[id][1]], func():
			OwnSect.build(life, id)
			refresh(), v, no != "").name = "build_" + id

func _names(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d:
		out[k] = d[k][0]
	return out

func _people(v: VBoxContainer, sect: String, s: Dictionary) -> void:
	_t("Offices", v, 27, RED)
	for id in OwnSect.OFFICES:
		var p := OwnSect.officer(life, id)
		_btn("%s: %s" % [OwnSect.OFFICES[id], "nobody" if p.is_empty() else "%s, %s, %s" % [p.name, String(People.WORD[Souls.leaning(p)]).to_lower(), Souls.shown(p)]], func():
			picking = "" if picking == id else id
			refresh(), v, false, picking == id).name = "office_" + id
	var them := Sects.members(life, sect)
	them.sort_custom(func(a, b): return Souls.power(a) > Souls.power(b))
	_t("Your disciples" if picking == "" else "Who shall be %s?" % OwnSect.OFFICES[picking], v, 27, RED)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 6)
	v.add_child(g)
	for p in them.slice(0, 40):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(row)
		var pic := PersonPortrait.new()
		pic.cover = true
		pic.show_layers(Souls.layers(life, p), true)
		pic.feel(Mood.of_opinion(Bonds.opinion(life, p)), true)
		row.add_child(PersonPortrait.framed(pic, Vector2(70, 84)))
		var b := _btn("%s\n%s · %s" % [p.name, Souls.shown(p), People.attitude(Bonds.opinion(life, p)).to_lower()], func():
			if picking != "":
				OwnSect.appoint(life, picking, p.id)
				picking = ""
				refresh()
			else:
				close_panel()
				open_person.emit(p), row)
		b.name = "person_" + String(p.id)
		b.custom_minimum_size = Vector2(250, 84)
