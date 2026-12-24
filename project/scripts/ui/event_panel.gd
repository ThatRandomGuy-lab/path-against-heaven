class_name EventPanel
extends Control
## M1b event player (Phase 7 §1): an illustration, novel-style prose and 2–4 choices.
## Gated choices are written in Ink as "§lock:<hint>§<label>" and shown greyed out with the hint.
## Tags on a line: `# fight: <encounter>` hands off to a real fight and resumes the story afterwards
## (the Ink variable `won` tells it how the fight went); `# cg: <id>` swaps the illustration.

var life: Life
var story
var event_id := ""
var done_cb: Callable
var return_scene := "res://scenes/residence.tscn"
var dim: ColorRect
var place: PlaceView       # DESIGN/27: the place, the people of the event and you
var img: TextureRect       # its picture
var _cg := ""
var you: PersonPortrait     # DESIGN/25: your own portrait in the corner while nobody else is in the picture
var you_frame: Control
var title_l: Label
var prose: RichTextLabel
var more: Button
var choices_box: VBoxContainer
var paged := DisplayServer.get_name() != "headless"   # text comes paragraph by paragraph (click, Space or "Read on"); tests get it whole
var _queue := []         # paragraphs that are still to come: {text, mood, cg, cast, fight}
var _moods := {}         # who -> the face they make: "you", "0", "1"
var _typing: Tween
var auto := false        # tests and bots: fights resolve at once (won by chance), no scene change
var auto_win := 0.7
var auto_hp := 0.5     # health left after an automatic victory (above 0.6 is a strong showing)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	if not get_tree().root.has_node("__InkRuntime"):
		var rt = load("res://addons/inkgd/ink_runtime.gd").new()
		get_tree().root.add_child.call_deferred(rt)
	dim = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.62)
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
	var frame := PanelContainer.new()
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0.05, 0.04, 0.03)
	fsb.border_color = Color(0.85, 0.68, 0.38)
	fsb.set_border_width_all(3)
	fsb.set_content_margin_all(5)
	frame.add_theme_stylebox_override("panel", fsb)
	hb.add_child(frame)
	place = PlaceView.new()
	place.custom_minimum_size = Vector2(540, 930)
	frame.add_child(place)
	img = place.base
	you = PersonPortrait.new()
	var yf := PersonPortrait.framed(you, Vector2(150, 168))
	yf.position = Vector2(12, 744)
	yf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place.add_child(yf)
	you_frame = yf
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	vb.custom_minimum_size = Vector2(1240, 940)
	hb.add_child(vb)
	title_l = Ui.label("", 34)
	vb.add_child(title_l)
	prose = RichTextLabel.new()
	prose.bbcode_enabled = true
	prose.custom_minimum_size = Vector2(1240, 300)
	prose.size_flags_vertical = Control.SIZE_EXPAND_FILL
	prose.add_theme_font_size_override("normal_font_size", Ui.fs(26))
	prose.add_theme_font_size_override("italics_font_size", Ui.fs(26))
	var slant := FontVariation.new()
	slant.base_font = UiTheme.body_font()
	slant.variation_transform = Transform2D(Vector2(1, 0.18), Vector2(0, 1), Vector2.ZERO)
	prose.add_theme_font_override("italics_font", slant)
	prose.add_theme_color_override("default_color", Color(0.15, 0.1, 0.08))
	vb.add_child(prose)
	prose.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and waiting():
			read_on())
	more = Ui.button("Read on  ▼", read_on)   # M1b.3 E: long scenes
	more.toggle_mode = false
	more.flat = true
	more.custom_minimum_size = Vector2(1240, 40)
	more.add_theme_font_size_override("font_size", Ui.fs(16))
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		more.add_theme_color_override(st, Color(0.42, 0.17, 0.1))
	vb.add_child(more)
	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 10)
	vb.add_child(choices_box)

func _process(_dt: float) -> void:
	if visible:
		var on := waiting() or _left() > 12.0
		more.modulate.a = 1.0 if on else 0.0
		more.disabled = not on

## How much text is still below the window.
func _left() -> float:
	var sb := prose.get_v_scroll_bar()
	return maxf(0.0, sb.max_value - sb.page - sb.value)

## Is there text the player has not been shown yet?
func waiting() -> bool:
	return not _queue.is_empty()

func read_on() -> void:
	if _typing and _typing.is_running():   # first show the whole paragraph
		_typing.kill()
		prose.visible_characters = -1
		return
	if waiting():
		_next()
	else:
		var sb := prose.get_v_scroll_bar()
		sb.value = minf(sb.value + prose.size.y - Ui.fs(26) * 2.6, sb.max_value - sb.page)

func _unhandled_key_input(e: InputEvent) -> void:
	if visible and waiting() and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_PAGEDOWN]:
		read_on()
		get_viewport().set_input_as_handled()

## Show the next paragraph; after the last one the choices come.
func _next() -> void:
	var s: Dictionary = _queue.pop_front()
	_show_step(s)
	if String(s.get("text", "")).strip_edges() == "" and not s.has("fight") and not _queue.is_empty():   # only a place or a face: nothing to read
		_next()
		return
	if s.get("fight", "") != "":
		if _queue.is_empty() and not s.has("seen"):   # the words before a fight are read first
			more.text = "To battle  ▶"
			_queue.append({"fight": s.fight, "seen": true})
		else:
			_queue.clear()
			_start_fight(s.fight)
		return
	more.text = "Read on  ▼"
	Sound.play("read_on")
	if _queue.is_empty():
		_show_choices()
	_follow()

## Keep the newest lines in the window.
func _follow() -> void:
	for i in 2:
		await get_tree().process_frame
	if is_inside_tree():
		var sb := prose.get_v_scroll_bar()
		create_tween().tween_property(sb, "value", sb.max_value - sb.page, 0.2)

func _show_step(s: Dictionary) -> void:
	if s.has("cg"):
		_set_cg(s.cg)
		_show_you()
	if s.has("cast"):   # one of the twelve steps in
		_set_cast([People.layers(life, s.cast)])
	if s.has("mood"):
		_feel(s.mood)
	if String(s.get("text", "")) == "":
		return
	var from := prose.get_total_character_count()
	prose.append_text(_emph(s.text).replace("\n\n", "\n[font_size=%d] [/font_size]\n" % Ui.fs(7)) + "\n\n")   # lines that belong together stand close
	if _steps():
		var n := prose.get_total_character_count()
		prose.visible_characters = from
		_typing = create_tween()
		_typing.tween_property(prose, "visible_characters", n, clampf((n - from) / 420.0, 0.05, 0.8))
		_typing.tween_callback(func(): prose.visible_characters = -1)

## "you=fear, 0=cold": the faces from this paragraph on.
func _feel(tag: String, quick := false) -> void:
	for pair in tag.split(","):
		var kv := pair.split("=")
		if kv.size() == 2:
			_moods[kv[0].strip_edges()] = kv[1].strip_edges()
	Sound.feel(tag)
	_show_moods(quick)

func _show_moods(quick := false) -> void:
	var n := place.folk.get_child_count()
	for i in n:
		(place.folk.get_child(i) as PersonPortrait).feel(String(_moods.get("you" if i == n - 1 else str(i), "calm")), quick)
	you.feel(String(_moods.get("you", "calm")), quick)

# ---------------------------------------------------------------- playing
func play(l: Life, id: String, done: Callable, ret := "res://scenes/residence.tscn") -> void:
	life = l
	event_id = id
	done_cb = done
	return_scene = ret
	if id.begins_with("task_"):
		MissionHall.begin_trip(life, id)
	if String(Director.index().get(id, {}).get("trigger", "")) == "person":
		People.begin_scene(life, id)   # M1b.3 E
	_load_story()
	story.choose_path_string(id)
	_open()
	_continue()

## Back from a fight an event started: apply the fight, then carry on from the saved story state.
func resume(l: Life, result: Dictionary, done: Callable) -> void:
	life = l
	done_cb = done
	var pe: Dictionary = life.world.get("pending_event", {})
	life.world.erase("pending_event")
	event_id = String(pe.get("id", ""))
	return_scene = String(pe.get("return", "res://scenes/residence.tscn"))
	var lines := life.apply_fight(result)
	_load_story()
	story.state.load_json(String(pe.get("state", "")))
	story.variables_state.set_variable("won", String(result.get("result", "")) == "victory")
	story.variables_state.set_variable("hp", float(result.get("hp_frac", 0.0)))
	_open()
	prose.append_text("[color=#5a3a20][i]%s[/i][/color]\n\n" % "\n".join(lines))
	if not life.c.alive:
		_end_button()
		return
	_continue()

## The parsed story is kept on the panel (parsing the JSON takes about half a second): the first event parses and
## binds it, later ones reset its state (variables, visit counts, flow) and set the variables again.
func _load_story() -> void:
	if story == null:
		_parse_story()
	else:
		story.reset_state()
	_set_story_vars()

func _parse_story() -> void:
	story = InkStory.new(FileAccess.get_file_as_string("res://ink/events.ink.json"))
	for f in ["money", "give", "mat", "insight", "injure", "wait", "setflag", "rumour", "chance", "log", "goto",
			"gain_cave", "dao", "spring_flow", "defend_ferry", "infamy", "lose_talent",
			"show_root", "hide_mutation", "exam_silence", "exam_result", "recommend", "root_unveil", "guest_join",
			"task_done", "rank_up", "late_enter", "like", "trait", "remember", "look_set", "story_end", "soul_do"]:
		story.bind_external_function(f, self, "_x_" + f, false)
	story.bind_external_function("flag", self, "_x_flag", true)
	story.bind_external_function("persona", self, "_x_persona", true)
	story.bind_external_function("opinion", self, "_x_opinion", true)
	story.bind_external_function("hide_chance", self, "_x_hide_chance", true)
	story.bind_external_function("adult_ok", self, "_x_adult_ok", true)
	story.bind_external_function("attr", self, "_x_attr", true)
	story.bind_external_function("talent", self, "_x_talent", true)
	story.bind_external_function("realm_stage", self, "_x_realm_stage", true)
	story.bind_external_function("realm_first", self, "_x_realm_first", true)
	story.bind_external_function("captives", self, "_x_captives", true)
	story.bind_external_function("grudge", self, "_x_grudge", true)
	story.bind_external_function("grudge_end", self, "_x_grudge_end", false)
	story.bind_external_function("law", self, "_x_law", true)
	story.bind_external_function("gate_end", self, "_x_gate_end", false)
	story.bind_external_function("job_done", self, "_x_job_done", false)
	story.bind_external_function("wish", self, "_x_wish", true)
	story.bind_external_function("wish_end", self, "_x_wish_end", false)
	story.bind_external_function("look", self, "_x_look", true)
	story.bind_external_function("foe", self, "_x_foe", true)
	story.bind_external_function("night", self, "_x_night", true)
	for f3 in ["soul", "soul_is", "soul_can"]:
		story.bind_external_function(f3, self, "_x_" + f3, true)
	for f2 in ["realm_pass", "realm_clear", "manual", "promote", "escort_result", "bounty_result", "raid_defend", "raid_lead", "buy_captive", "intimidate", "cp", "give_captive"]:
		story.bind_external_function(f2, self, "_x_" + f2, false)

func _set_story_vars() -> void:
	var c := life.c
	var vs = story.variables_state
	GameSettings.load_once()
	var trip: Dictionary = MissionHall.current_trip(life, event_id) if event_id.begins_with("task_") else {}
	var sect := String(trip.get("sect", c.sect))   # an outsider's task still speaks of the sect that set it
	for kv in [["realm", c.realm], ["layer", c.layer], ["ladder", int(life.ladder())], ["start", c.start],
			["location", c.location], ["region", String(life.here().get("region", ""))], ["stones", c.spirit_stones],
			["age", int(c.age_years())], ["injured", c.injury_days > 0.0], ["tide", World.tide_active(life)],
			["toggle18", GameSettings.adult], ["name", c.name], ["surname", c.address_surname()], ["given", c.address_given()], ["male", c.gender == "male"],
			["sect", sect], ["twist", int(trip.get("twist", 1))], ["rank", c.rank], ["won", false], ["open_air", life.open_air()],
			["spring", life.spring_flowing()], ["raid", World.raid_active(life)], ["dark", GameSettings.dark],
			["xuesha", c.sect == "Xuesha Sect"], ["root_tier", Talents.tier(c.root)],
			["mut", SectExam.true_mutation(life)], ["mut_name", Talents.el_name(Talents.mutation(c.root))], ["seen_mut", SectExam.shown_mutation(life)],
			["veiled", c.shown_root > 0], ["shown", SectExam.shown_tier(life)], ["hid", ""], ["hp", 1.0], ["veil", SectExam.has_talisman(life)]]:
		vs.set_variable(kv[0], kv[1])

func _open() -> void:
	Foes.forget(life)
	var meta: Dictionary = Director.index().get(event_id, {})
	title_l.text = String(meta.get("title", "An Encounter"))
	_queue.clear()
	_moods.clear()
	Sound.event(String(meta.get("kind", "")))
	var who := String(meta.get("cg", "")).trim_prefix("p_")
	if People.LIST.has(who):   # the face they show you before a word is said
		_moods["0"] = Mood.of_opinion(People.opinion(life, who))
	_set_cg(String(meta.get("cg", "")))
	_show_you()
	prose.clear()
	for ch in choices_box.get_children():
		ch.queue_free()
	visible = true

func _show_you() -> void:
	you.show_hero(life.c, true)
	_set_cast(Cast.people(life, event_id, _cg))

func _set_cg(cg: String) -> void:
	_cg = cg
	var pic := Cast.place(life, event_id, cg)
	place.show_place(pic)
	Sound.scene(pic, cg)

func _set_cast(people: Array) -> void:
	place.show_people(people, Looks.layers(life.c.person(), life.c.age_years(), life.c.lifespan(), life.c.sect, life.c.rank))
	you_frame.visible = place.folk.get_child_count() == 0
	_show_moods(true)

func _continue() -> void:
	while story.can_continue:
		var line: String = story.continue_story()
		var s := {"text": line.strip_edges()}
		for tag in story.current_tags:
			var kv := String(tag).split(":", true, 1)
			if kv.size() > 1 and kv[0].strip_edges() in ["cg", "cast", "fight", "mood"]:
				s[kv[0].strip_edges()] = kv[1].strip_edges()
		if s.size() == 1 and s.text == "":
			continue
		if s.size() == 1 and not _queue.is_empty() and String(_queue[-1].text) != "" and not _queue[-1].has("fight"):
			_queue[-1].text += "\n\n" + String(s.text)   # a line without a tag belongs to the one before it: one click for both
			continue
		_queue.append(s)
		if s.has("fight"):
			break
	if _steps():
		if _queue.is_empty():
			_show_choices()
		else:
			_next()
		return
	var steps := _queue.duplicate()
	_queue.clear()
	for s in steps:
		_show_step(s)
		if s.has("fight"):
			_start_fight(s.fight)
			return
	_show_choices()

func _show_choices() -> void:
	for ch in choices_box.get_children():
		ch.queue_free()
	if not _notes.is_empty():   # what your choice did to people and to you
		prose.append_text("[color=#6b4a78]%s[/color]\n\n" % "  ·  ".join(_notes))
		_notes.clear()
	var chs: Array = story.current_choices
	if chs.is_empty():
		_end_button()
		return
	var seer := String(life.c.eye.get("id", "")) == "heaven_eye"
	for ch in chs:
		var t: String = ch.text
		var idx: int = ch.index
		var fate := ""
		if t.begins_with("§fate:"):   # M1b.2c 2.7: a Heavenly Eye hint, "§fate:<hint>§<label>"
			var fp := t.substr(6).split("§", true, 1)
			fate = fp[0]
			t = fp[1] if fp.size() > 1 else ""
		if t.begins_with("§lock:"):
			var parts := t.substr(6).split("§", true, 1)
			var b := _choice_button("%s   (%s)" % [parts[1] if parts.size() > 1 else "", parts[0]], func(): pass)
			b.disabled = true
		else:
			var lbl := t
			if seer and fate != "":
				lbl += "\n      天眼 · " + fate
			_choice_button(lbl, func(): _choose(idx, t))

## *Words* between asterisks are stressed or written words, «words» are your own thoughts: shown slanted.
static var _emph_re: RegEx
static func _emph(t: String) -> String:
	if _emph_re == null:
		_emph_re = RegEx.create_from_string("\\*([^*\\n]+)\\*")
	return _emph_re.sub(t, "[i]$1[/i]", true).replace("«", "[i]").replace("»", "[/i]")

func _choice_button(t: String, cb: Callable) -> Button:
	var b := Ui.button(t.replace("*", ""), cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(1240, 58)
	b.add_theme_font_size_override("font_size", Ui.fs(20))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	choices_box.add_child(b)
	return b

func _choose(idx: int, t: String) -> void:
	# M1b.3: with bigger text a long reply may not fit: show it from its start, not its end
	var at := maxi(0, prose.get_paragraph_count() - 1)
	prose.append_text("[i][color=#6b2a18]» %s[/color][/i]\n\n" % t.replace("*", ""))
	for ch in choices_box.get_children():
		ch.queue_free()
	story.choose_choice_index(idx)
	_continue()
	if not _steps():
		prose.scroll_to_paragraph.call_deferred(at)

## Paragraph by paragraph? The setting "Event text" can switch it off.
func _steps() -> bool:
	return paged and not auto and not GameSettings.whole_text

func _end_button() -> void:
	for ch in choices_box.get_children():
		ch.queue_free()
	_choice_button("Continue", _finish)

func _finish() -> void:
	visible = false
	life.autosave()
	if done_cb.is_valid():
		done_cb.call()

func _start_fight(enc: String) -> void:
	if event_id in ["outer_exam", "inner_exam"]:
		MissionHall.tried(life, event_id)   # M1b.3 D: the next try is 30 days off
	var kneel := life.emperor_surrender(enc)   # Ancient Emperor Physique: lesser ambushers may kneel
	if not kneel.is_empty():
		prose.append_text("[i]%s[/i]\n\n" % "\n".join(kneel))
		story.variables_state.set_variable("won", true)
		story.variables_state.set_variable("hp", 1.0)
		_continue()
		return
	if auto:
		var won := life.rng.randf() < auto_win
		var hp_left := auto_hp if won else 0.0
		var lines := life.apply_fight({"fight": "event:" + enc, "result": "victory" if won else "defeat", "kills": {},
			"spirit_stones": 0, "cores": 0, "hp_frac": hp_left})
		prose.append_text("[i]%s[/i]\n\n" % "\n".join(lines))
		story.variables_state.set_variable("won", won)
		story.variables_state.set_variable("hp", hp_left)
		_continue()
		return
	life.world["pending_event"] = {"id": event_id, "state": story.state.to_json(), "return": return_scene}
	life.autosave()
	var tr := get_tree().root
	tr.set_meta("combat_opts", life.fight_opts("event:" + enc))
	tr.set_meta("return_scene", return_scene)
	get_tree().change_scene_to_file("res://scenes/combat.tscn")

# ---------------------------------------------------------------- Ink externals (they change the life)
func _x_money(n):
	life.c.spirit_stones = maxi(0, life.c.spirit_stones + int(n))
	return life.c.spirit_stones

func _x_give(item, n):
	var id := String(item)
	if Cultivation.QUICK_PRICES.has(id):
		life.c.combat_items[id] = int(life.c.combat_items.get(id, 0)) + int(n)
	else:
		life.c.items[id] = int(life.c.items.get(id, 0)) + int(n)
	return true

func _x_mat(name, n):
	life.c.materials[String(name)] = int(life.c.materials.get(String(name), 0)) + int(n)
	return true

func _x_insight(frac):
	var b: float = GoldenCore.lesson_bar(life.c) * float(frac)
	life.c.base = minf(life.c.base + b, life.c.needed() * 1.5)
	return roundi(b)

func _x_injure(days):
	life.c.injury_days = maxf(life.c.injury_days, float(days))
	return true

func _x_wait(days):
	life.pass_time(float(days))
	return life.c.alive

func _x_setflag(name):
	life.world.flags[String(name)] = true
	return true

func _x_flag(name):
	return bool(life.world.flags.get(String(name), false))

func _x_rumour(text):
	life.add_rumour(String(text))
	return true

func _x_chance(p):
	return life.rng.randf() < float(p)

func _x_log(text):
	life.c.add_log(String(text), true)   # deeds from events are Chronicle milestones
	return true

func _x_goto(loc):
	if WorldMap.LOCATIONS.has(String(loc)):
		life.c.location = String(loc)
	return true

func _x_gain_cave(loc, qi):
	life.c.caves[String(loc)] = {"qi": float(qi), "kind": "own", "until": -1.0}
	life.c.add_log("You now hold a cave at %s (Qi %.1f)." % [WorldMap.loc(String(loc)).get("name", loc), float(qi)], true)
	return true

## M1b.2b: infamy changes; the bone digger takes your best rare physique or bone (it goes on the bounty board in 2c).
func _x_infamy(delta):
	Demonic.add_infamy(life, float(delta))
	return true

func _x_lose_talent():
	for k in ["bone", "physique"]:
		var t: Dictionary = life.c.get(k)
		if Talents.is_rare_plus(k, t):
			var nm := String(Talents.data(k, String(t.id)).name)
			life.world.flags["bone_thief"] = true
			life.world["stolen_talent"] = {"kind": k, "talent": t.duplicate()}
			life.c.set(k, {})
			life.c._mods_key = ""
			life.c.add_log("The bone digger cut out your %s." % nm, true)
			return nm
	return ""

func _x_dao(delta):
	People.shift(life, "righteous", signf(float(delta)) * minf(4.0, absf(float(delta)) * 100.0))   # M1b.3 E
	life.c.add_attr("dao_heart", float(delta) * 160.0)   # M1b.2: the old ±0.05 steps are ±8 Dao Heart
	return true

# M1b.3 E (DESIGN/20): people and personality
var _notes := []   # "Old Liu +4", "Calm +5": shown after the text of a choice

func _x_like(who, n):
	var ch := People.like(life, String(who), float(n))
	if absf(ch) >= 0.5:
		_notes.append("%s %s" % [People.LIST[String(who)].name, Cultivation.signed(roundi(ch))])
	return true

func _x_trait(name, n):
	People.shift(life, String(name), float(n))
	_notes.append("%s +%d" % [People.WORD[String(name)], int(n)])
	return true

func _x_remember(who, text):
	People.remember(life, String(who), String(text))
	return true

func _x_persona(name):
	return People.persona(life, String(name))

func _x_opinion(who):
	return People.opinion(life, String(who))

func _x_spring_flow(days):
	life.world.flags["spring_until"] = life.c.day + float(days)
	return true

func _x_defend_ferry():
	life.world.flags["ferry_defended_%d" % (int(life.world.tide.get("count", 0)) + 1)] = true
	return true

## M1b.2c 2.1: stat- and talent-gated options. attr returns the current value rounded down; talent(id) is true
## when your physique, bone or eyes is that talent.
func _x_attr(name):
	var n := String(name)
	return int(floor(life.c.attr(n))) if Attributes.LIST.has(n) else 0

## DESIGN/25: your look. look_set(part, value) is false when refused; look(part) reads it (PersonLook.put for the parts).
func _x_look_set(part, value):
	if not life.c.set_look(String(part), value):
		return false
	_show_you()
	return true

## DESIGN/32: what you answered in the opening ("tea": thanked, cold, silent · "disciples": accused, asked, drew), "" if skipped.
func _x_night(what):
	return String((Story.state(life).night as Dictionary).get(String(what), ""))

## DESIGN/36: the person of an event that grew out of somebody's life.
func _x_soul(what):
	return Arcs.word(life, String(what))

func _x_soul_is(what):
	return Arcs.is_so(life, String(what))

func _x_soul_can(what):
	return Arcs.can(life, String(what))

func _x_soul_do(what):
	Arcs.act(life, String(what))

func _x_story_end(how):
	Story.finish(life, String(how))

func _x_look(part):
	return PersonLook.read(life.c.person(), life.c.age_years(), String(part))

func _x_talent(id):
	for k in ["physique", "bone", "eye"]:
		if String((life.c.get(k) as Dictionary).get("id", "")) == String(id):
			return true
	return false

## The realm of the enemy who waits in this event, as the fight will have it: {foe("rogue_toll")}.
func _x_foe(enc):
	return Foes.words(life, String(enc))

## M1b.2c 2.2: secret realms. realm_stage = trials and guardians passed; realm_pass(id, n) records a passed
## step (only ever forward); realm_first = the inheritance is still waiting; realm_clear closes the realm for a year.
func _x_realm_stage(id):
	return SecretRealm.stage(life, String(id))

func _x_realm_first(id):
	return not SecretRealm.inherited(life, String(id))

func _x_realm_pass(id, n):
	SecretRealm.set_stage(life, String(id), int(n))
	return true

func _x_realm_clear(id):
	SecretRealm.clear(life, String(id))
	for t in Craft.from_realm(life, String(id)):   # DESIGN/39 E: a hidden recipe
		life.news.append(t)
	return true

## An inheritance manual of the given grade, in a weapon form you do not have yet (palm first); returns its name.
func _x_manual(grade):
	var forms := ["palm", "finger", "spear", "saber", "fist", "spell", "sword"]
	var have := life.c.manuals.map(func(m): return String(m.form))
	var form := "palm"
	for f in forms:
		if not have.has(f):
			form = f
			break
	var art := {"form": form, "grade": String(grade), "affixes": [], "mastery": 5}
	art["name"] = Arts.manual_name(form, String(grade), life.c.element())
	life.c.manuals.append(art)
	life.c.add_log("Received the inheritance manual %s." % art.name, true)
	return String(art.name)

## M1b.2c 2.3: the Mission Hall's events (the outer-disciple examination, an escort's last fight).
func _x_promote():
	MissionHall.promote(life)
	return true

func _x_escort_result(won):
	return MissionHall.escort_result(life, bool(won))

## M1b.3 part D: a task's scene ends, a promotion, an outsider's robe.
func _x_task_done(grade):
	return MissionHall.task_done(life, event_id, int(grade))

func _x_rank_up():
	return MissionHall.rank_up(life)

func _x_late_enter():
	return MissionHall.late_enter(life)

## M1b.2c 2.4: a Bounty Hall target's fight ended.
func _x_bounty_result(won):
	return BountyHall.result(life, bool(won))

## M1b.2c 2.5: the Xuesha raids. Defending a village (won) saves it; leading the raid (won, Xuesha only) burns it
## and pays a raid mission if you took one. Both return a line of text.
func _x_raid_defend(won):
	if not bool(won):
		return ""
	World.defend_village(life, life.c.location)
	life.c.add_log("Drove the Xuesha raiders out of %s." % life.here().get("name", ""), true)
	return "%s will not burn this year." % life.here().get("name", "")

func _x_raid_lead(won):
	if not bool(won):
		return ""
	World.lead_raid(life, life.c.location)
	Demonic.karma(life, -8.0)
	Demonic.add_infamy(life, 8.0)
	var cap := World.captive_offer(life)
	cap["kind"] = "mortal"
	cap["name"] = "a villager"
	life.c.flags["captives"] = (life.c.flags.get("captives", []) as Array) + [cap]
	life.c.add_log("Led a Xuesha raid on %s." % life.here().get("name", ""), true)
	return MissionHall.raid_done(life)

## M1b.2c 2.7: Tyrant Body / Fiend Eye intimidation in a human ambush. Body (Tyrant) or Divine Sense (Fiend)
## 22+ makes them back off; otherwise a coin flip, and a failure makes them angrier (the fight is harder).
func _x_intimidate(kind):
	return life.intimidate(String(kind))

## M1b.2c 2.8: contribution points from an event; your captives (count); hand one over to the sect.
func _x_cp(n):
	MissionHall.add_cp(life, int(n))
	return life.c.contribution

## DESIGN/28 c: the proud bidder on the road: "name", "item" or "fee".
func _x_grudge(what):
	match String(what):
		"fee": return Auction.demand(life)
		"item": return String(life.world.get("grudge", {}).get("item", "prize"))
	return String(Auction.rival(life).get("name", "The bidder"))

func _x_grudge_end(how):
	Auction.grudge_end(life, String(how))
	return true

## DESIGN/28 d: the fine at the gate, the arrest, the city's work.
func _x_law(what):
	return CityLaw.fine(life) * (2 if String(what) == "double" else 1)

func _x_gate_end(how):
	return CityLaw.gate_end(life, String(how))

func _x_job_done(id):
	return CityLaw.job_done(life, String(id))

## DESIGN/28 e: the small wishes of the thirty.
func _x_wish(what):
	return int(Wishes.mine(life).get("twist", 1)) if String(what) == "twist" else Wishes.word(life, String(what))

func _x_wish_end(how):
	return Wishes.finish(life, String(how))

func _x_captives():
	return (life.c.flags.get("captives", []) as Array).size()

func _x_give_captive():
	var cap: Array = life.c.flags.get("captives", [])
	if cap.is_empty():
		return false
	cap.pop_back()
	life.c.flags["captives"] = cap
	Demonic.karma(life, -6.0)
	return true

## M1b.3: the examination, the recruiter's letter, the hidden root and the guest seat (SectExam).
func _x_hide_chance(tier):   # read only: Ink may call it while looking ahead
	return SectExam.hide_chance(life, int(tier))

func _x_show_root(tier):
	return SectExam.show_root(life, int(tier))

func _x_hide_mutation():
	return SectExam.hide_mutation(life)

func _x_exam_silence():
	SectExam.exam_silence(life)
	return true

func _x_exam_result(score):
	return SectExam.exam_result(life, int(score))

func _x_recommend(loc):
	return SectExam.recommend(life, String(loc))

func _x_root_unveil(how):
	return SectExam.root_unveil(life, String(how))

func _x_guest_join():
	return SectExam.guest_join(life)

## Buy a caged captive at Puppet Village (dark path only).
func _x_buy_captive():
	if not GameSettings.dark or life.c.spirit_stones < 120:
		return false
	life.c.spirit_stones -= 120
	life.c.flags["captives"] = (life.c.flags.get("captives", []) as Array) + [World.captive_offer(life)]
	Demonic.karma(life, -4.0)
	Demonic.add_infamy(life, 3.0)
	life.c.add_log("Bought a caged captive at Puppet Village.")
	return true

## The age/consent guard (Phase 7 §8): every participant 18+, and the 18+ toggle on.
func _x_adult_ok(a, b):
	GameSettings.load_once()
	return GameSettings.adult and int(a) >= 18 and int(b) >= 18
