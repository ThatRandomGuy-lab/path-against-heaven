class_name PeoplePanel
extends Control
## M1b.3 E (DESIGN/20): the people of the sect you are in. Left: who is here today. Right: one of them, what they
## think of you, and what you can do. `play_scene` and `spar` hand over to the hub; `closed` refreshes it.

signal closed
signal play_scene(id: String)
signal spar(encounter: String)

const DARK := Color(0.15, 0.1, 0.08)
const RED := Color(0.4, 0.12, 0.07)
const PURPLE := Color(0.24, 0.13, 0.38)
var life: Life
var who := ""
var list: VBoxContainer
var portrait: PersonPortrait
var _changed := 0.0   # what your last word or gift did
var box: VBoxContainer
var said := ""          # what they just answered
var asking := ""        # "talk" | "gift" | "enemy": the open choice row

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
	hb.add_theme_constant_override("separation", 24)
	panel.add_child(hb)
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(430, 0)
	left.add_theme_constant_override("separation", 10)
	hb.add_child(left)
	list = VBoxContainer.new()
	list.add_theme_constant_override("separation", 10)
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(list)
	left.add_child(_btn("Close", close_panel, null, 430))
	portrait = PersonPortrait.new()
	var pf := PersonPortrait.framed(portrait, Vector2(424, 620))
	pf.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	hb.add_child(pf)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(930, 940)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hb.add_child(sc)
	box = VBoxContainer.new()
	box.custom_minimum_size = Vector2(910, 0)
	box.add_theme_constant_override("separation", 9)
	sc.add_child(box)

func open(l: Life, id := "") -> void:
	life = l
	var here := People.here(l)
	if here.is_empty():
		return
	who = id if here.has(id) else (who if here.has(who) else String(here[0]))
	said = ""
	asking = ""
	visible = true
	_refresh()

func close_panel() -> void:
	visible = false
	life.autosave()
	closed.emit()

func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close_panel()

func _btn(t: String, cb: Callable, parent: Node, w := 0.0) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(w, 56)
	b.add_theme_font_size_override("font_size", Ui.fs(18))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if parent:
		parent.add_child(b)
	return b

func _t(t: String, size := 20, col := DARK) -> Label:
	var l := Ui.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(900, 0)
	box.add_child(l)
	return l

func _clear(n: Node) -> void:
	for ch in n.get_children():
		n.remove_child(ch)
		ch.queue_free()

func _refresh() -> void:
	_clear(list)
	list.add_child(Ui.label("People here", 28, RED))
	for id in People.here(life):
		_card(id)
	if not People.member_here(life):
		var l := Ui.label("You are not one of the sect. Only the person at the gate has time for you.", 18, DARK)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(430, 0)
		list.add_child(l)
	portrait.show_layers(People.layers(life, who))
	var st := People.state(life, who)
	var base := Mood.of_person(st.mood, float(st.op))
	portrait.feel_all([base] if said == "" else [Mood.of_change(_changed, base), Mood.of_words(said, base), base])
	_person()

func _card(id: String) -> void:
	var b := Ui.button("", func():
		who = id
		said = ""
		asking = ""
		_refresh(), id == who)
	b.custom_minimum_size = Vector2(430, 150)
	b.clip_contents = true
	list.add_child(b)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var face := PersonPortrait.new()
	face.cover = true
	face.show_layers(People.layers(life, id), true)
	face.feel(Mood.of_person(People.state(life, id).mood, People.opinion(life, id)), true)
	row.add_child(PersonPortrait.framed(face, Vector2(108, 126), 2))
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(v)
	var s := People.state(life, id)
	var n := People.next_scene(life, id)
	var lines := [[String(People.LIST[id].name), 19, Color(0.98, 0.9, 0.72)], ["%s · %s" % [People.attitude(float(s.op)), s.mood], 15, Color(0.92, 0.84, 0.74)]]
	if not n.is_empty() and not n.visit and n.why == "":
		lines.append(["Wants to speak to you", 15, Color(1.0, 0.8, 0.35)])
	for ln in lines:
		var l := Ui.label(ln[0], ln[1], ln[2])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)

func _person() -> void:
	_clear(box)
	var d: Dictionary = People.LIST[who]
	var s := People.state(life, who)
	var op := float(s.op)
	_t("%s %s" % [d.name, d.zh], 32)
	var r := People.realm_of(life, who)
	_t("%s · %s · age %d" % [d.title, "a mortal, it seems" if who == "old_liu" else Cultivation.realm_label(r[0], r[1]), People.age_of(life, who)], 20, RED)
	_t(String(d.about), 20)
	_t("%s (%s) · mood: %s" % [People.attitude(op), Cultivation.signed(roundi(op)) if roundi(op) != 0 else "0", s.mood], 21, PURPLE)
	if bool(s.met):
		var nature := []
		for i in People.AXES.size():
			if absf(float(d.p[i])) >= 40.0:
				nature.append(People.WORD[People.AXES[i] if float(d.p[i]) > 0.0 else People.OPPOSITE[People.AXES[i]]])
		var f := People.fit(life, who)
		_t("Nature: %s. %s" % [", ".join(nature), "You get on easily." if f >= 1.1 else ("You rub each other the wrong way." if f <= 0.9 else "They don't know what to make of you yet.")], 18)
	if said != "":
		_t(said, 21, Color(0.12, 0.08, 0.2))
	var n := People.next_scene(life, who)
	if not n.is_empty():
		if n.why == "" and not n.visit:
			_btn("They have something to say: %s" % n.title, func():
				visible = false
				play_scene.emit(String(n.id)), box, 900)
		else:
			_t("Your story with them: %d of 5. %s" % [int(s.scene), "They will come to you." if n.why == "" else n.why], 18)
	else:
		_t("Your story with them has come as far as it can, for now.", 18)
	if asking == "":
		_actions()
	else:
		_ask()
	if not (s.mem as Array).is_empty():
		_t("Between you", 24, RED)
		var m: Array = (s.mem as Array).duplicate()
		m.reverse()
		for e in m.slice(0, 5):
			_t("%s: %s" % [Life.date_text(float(e[0])), e[1]], 17)

func _row() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 8)
	g.custom_minimum_size = Vector2(900, 0)
	box.add_child(g)
	return g

func _action(g: Node, t: String, action: String, cb: Callable, block := "") -> void:
	var w := People.waiting(life, action, who) if action != "" else 0
	var b := _btn(t + ("  (%s)" % block if block != "" else ("  (in %d days)" % w if w > 0 else "")), cb, g)
	b.disabled = w > 0 or block != ""

func _actions() -> void:
	var g := _row()
	var enemy := People.is_enemy(life, who)
	if enemy:
		_action(g, "Make peace (%d spirit stones)" % People.PEACE_STONES, "gift", func():
			said = People.make_peace(life, who)
			_refresh(), "" if life.c.spirit_stones >= People.PEACE_STONES else "not enough")
		return
	_action(g, "Talk", "talk", func(): _set_ask("talk"))
	_action(g, "Give a gift", "gift", func(): _set_ask("gift"))
	if bool(People.LIST[who].spar):
		_action(g, "Spar", "spar", func():
			visible = false
			spar.emit(People.spar_encounter(who)), "you are injured" if life.c.injury_days > 0.0 else "")
	_action(g, "Ask for help", "help", func():
		said = People.ask_help(life, who)
		_refresh(), "" if People.opinion(life, who) >= People.HELP_AT else "from Trusted")
	_action(g, "Turn on them", "", func(): _set_ask("enemy"))

func _set_ask(what: String) -> void:
	asking = what
	said = ""
	_refresh()

func _done(r: Dictionary) -> void:
	asking = ""
	said = String(r.text)
	var ch := roundi(float(r.change))
	_changed = float(r.change)
	if ch != 0:
		said += "\n\n(%s %s)" % [People.LIST[who].name, Cultivation.signed(ch)]
	_refresh()

func _ask() -> void:
	match asking:
		"talk":
			_t("How do you talk to them?", 21, RED)
			var g := _row()
			for tone in People.TONES:
				_btn("%s (%s)" % [People.TONES[tone][0], People.WORD[People.TONES[tone][1]]], func(): _done(People.talk(life, who, tone)), g)
		"gift":
			_t("What do you give?", 21, RED)
			var g := _row()
			var any := People.gifts(life)
			for it in any:
				_btn(String(it[2]), func(): _done(People.give(life, who, it[0], it[1])), g)
			if any.is_empty():
				_t("You have nothing to give. People like pills, bath herbs, beast trophies and spirit stones.", 19)
		"enemy":
			_t("Turn on %s? They will be your enemy, and enemies find ways to cost you something. Peace can be bought later." % People.LIST[who].name, 21, RED)
			var g := _row()
			_btn("Yes, make an enemy of them", func(): _done({"text": People.turn_on(life, who), "change": 0.0}), g)
	_btn("Back", func(): _set_ask(""), box, 900)
