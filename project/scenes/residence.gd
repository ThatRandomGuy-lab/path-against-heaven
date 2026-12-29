extends Control
## The place hub (M1a cave residence, M1b any place on the map): character panel · the place + life log ·
## the actions this place offers (seclude, hunt, market, sect store, rooms, tavern, rest, travel...).
## Seclusion plays as a skippable time-lapse; events play in the event panel.

var life: Life
var c: Cultivator
var top_label: Label
var work_lbl: Label
var dialog: PanelContainer
var dim: ColorRect
var dialog_box: VBoxContainer
var act_box: VBoxContainer    # what this place offers
var wild_page: Control        # V1: the page of a place without a town picture
var air_view: PlaceView
var card: Button
var card_text: Label
var card_name: Label
var card_bar: ProgressBar
var nav: HBoxContainer
var cult := []                # [text, Callable]: the cultivation actions of today
var here_all := []            # and everything the place offers
var people_panel: PeoplePanel
var auction_panel: AuctionPanel
var craft_panel: CraftPanel
var sect_panel: SectPanel
var place_title: Label
var place_desc: Label
var portrait: PersonPortrait
var town_card: Button         # your portrait in the corner of the town picture
var town_face: PersonPortrait
var side_face: PersonPortrait   # whoever you are talking to in the town
var events: EventPanel
var char_panel: CharacterPanel
var age_page: ComingOfAge
var settings: SettingsPanel
# time-lapse
var lapse_days_left := 0.0
var lapse_rate := 0.0          # days per second
var lapse_on := false
var lapse_fast := false        # "Skip to the end" is running
var lapse_count := {}          # Souls.count() at the start
var lapse_label: Label
var lapse_events: RichTextLabel
var lapse_total := 0.0
var lapse_gain := 0.0
var lapse_start_age := 0.0

const DURATIONS := [["7 days", 7.0], ["1 month", 30.0], ["6 months", 180.0], ["1 year", 360.0], ["5 years", 1800.0],
	["10 years", 3600.0], ["30 years", 10800.0], ["100 years", 36000.0]]

func _ready() -> void:
	Controls.ensure()
	life = Life.current
	if life == null:
		var lives := Life.list_lives().filter(func(x): return x.alive and not x.incompatible)
		if lives.is_empty():
			get_tree().change_scene_to_file.call_deferred("res://scenes/create.tscn")
			return
		life = Life.load_life(lives[0].slot)
	c = life.c
	_build()
	Ui.fit_stage(self)
	var tree_root := get_tree().root
	if tree_root.has_meta("combat_result"):
		var r: Dictionary = tree_root.get_meta("combat_result")
		tree_root.remove_meta("combat_result")
		if life.world.has("pending_event"):
			_refresh()
			events.resume.call_deferred(life, r, _after_event)
			return
		var lines := life.apply_fight(r)
		_refresh()
		if String(r.get("fight", "")) == "tribulation":
			Sound.outcome(String(r.get("result", "")) == "victory")
		if not c.alive:
			_death_screen()
		else:
			_message("Return from battle", lines)
			var ct := Contest.data(life)   # DESIGN/37: the next round is waiting
			if not ct.is_empty() and ct.me and not ct.done and c.location == Contest.at(ct):
				_btn("Back to the ring", _open_contest)
	else:
		_refresh()
		if not c.alive:
			_death_screen()
		elif life.world.has("soul_escape"):
			_message("The Soul Lamp burns", [])
		elif tree_root.has_meta("arrived"):
			tree_root.remove_meta("arrived")
			_news()
			var arr := Director.arrival(life)   # hidden spot, deliveries, bounty target, else "enter"
			var hs := String(arr.hidden)
			if hs != "":
				_message("A hidden spot", [hs])
			elif life.world.has("spoils"):
				_open_spoils.call_deferred()   # spoils from a fight on the road
			if String(arr.letter) != "" and hs == "" and not life.world.has("spoils"):   # else the journal tells it
				_message("The letter is delivered", [arr.letter])
			if not (arr.lines as Array).is_empty() and hs == "" and not life.world.has("spoils"):
				_message("Mission complete", arr.lines)
			if String(arr.event) != "":
				_play_event.call_deferred(String(arr.event))
			else:
				_trigger.call_deferred(String(arr.trigger))

# ---------------------------------------------------------------- layout
func _build() -> void:
	var bg: ColorRect = Ui.fill(ColorRect.new())
	bg.color = Color(0.12, 0.11, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	# your note 2: on wide screens the place's painting fills the sides, dimmed behind the panels
	back_art = Ui.fill(TextureRect.new())
	back_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(back_art)
	air_view = Ui.fill(PlaceView.new())   # its mist, leaves, embers (data/air.json)
	add_child(air_view)
	add_child(Ui.fill(PlaceView.edge_shade()))
	_build_wild()
	town = TownView.new()   # L1.7: a town is one picture you click; the page of a wild place stays behind it
	town.visible = false
	add_child(town)
	town.chosen.connect(_town_spot)
	town.pressed.connect(_town_action)
	town_card = Button.new()   # DESIGN/25: you, in the top left corner; a click opens your character page
	town_card.flat = true
	town_card.focus_mode = Control.FOCUS_NONE
	town_card.tooltip_text = "Your character (C)"
	town_card.position = Vector2(16, 90)
	town_card.size = Vector2(134, 150)
	town_card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	town_card.pressed.connect(func(): _open_character())
	town.add_child(town_card)
	town_face = PersonPortrait.new()
	var card := PersonPortrait.framed(town_face, Vector2(128, 144))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	town_card.add_child(card)
	# (your note 8: no Maximize/Minimize/Quit row here; display mode lives in Settings, Quit in the menus)
	# modal dialog over a dimmed screen
	dim = Ui.fill(ColorRect.new())
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.visible = false
	add_child(dim)
	dialog = PanelContainer.new()
	dialog.add_theme_stylebox_override("panel", Ui.parchment())
	dialog.position = Vector2(260, 70)
	dialog.custom_minimum_size = Vector2(DIALOG_W + 100, 0)
	dialog.visible = false
	add_child(dialog)
	side = PanelContainer.new()   # L1.8: whoever runs the place, beside its menu
	side.add_theme_stylebox_override("panel", Ui.parchment())
	side.visible = false
	add_child(side)
	var ssc2 := ScrollContainer.new()
	ssc2.custom_minimum_size = Vector2(SIDE_W, 780)
	ssc2.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side.add_child(ssc2)
	side_box = VBoxContainer.new()
	side_box.custom_minimum_size = Vector2(SIDE_W - 14, 0)
	side_box.add_theme_constant_override("separation", 8)
	ssc2.add_child(side_box)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(DIALOG_W + 20, 500)
	dialog_scroll = sc
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED   # wide content widens the dialog, never cut
	dialog.add_child(sc)
	dialog_box = VBoxContainer.new()
	dialog_box.add_theme_constant_override("separation", 12)
	dialog_box.custom_minimum_size = Vector2(DIALOG_W, 0)
	sc.add_child(dialog_box)
	dialog_box.minimum_size_changed.connect(func(): _fit_dialog.call_deferred())
	events = EventPanel.new()
	add_child(events)
	char_panel = CharacterPanel.new()
	add_child(char_panel)
	char_panel.changed.connect(_refresh)
	age_page = ComingOfAge.new()   # DESIGN/25
	add_child(age_page)
	age_page.closed.connect(_refresh)
	auction_panel = AuctionPanel.new()   # DESIGN/28 c
	add_child(auction_panel)
	auction_panel.closed.connect(func():
		if not c.alive:
			_death_screen()
			return
		_news())
	sect_panel = SectPanel.new()   # DESIGN/42
	add_child(sect_panel)
	sect_panel.closed.connect(_refresh)
	sect_panel.open_person.connect(func(p): _open_soul(p))
	craft_panel = CraftPanel.new()   # DESIGN/39
	add_child(craft_panel)
	craft_panel.closed.connect(_refresh)
	people_panel = PeoplePanel.new()   # M1b.3 E
	add_child(people_panel)
	people_panel.closed.connect(_refresh)
	people_panel.play_scene.connect(_play_event)
	people_panel.spar.connect(func(enc: String): _start_fight("event:" + enc))
	# M1b.2c 1.4b: the shared Settings panel (same as the title and pause menu)
	settings = SettingsPanel.new()
	add_child(settings)
	settings.closed.connect(_refresh)

## M1b.3: the dialog is as tall as its content (up to most of the screen) and stays centred; only a page that
## truly cannot fit scrolls.
const DIALOG_W := 1300.0
const DIALOG_MAX_H := 900.0
const SIDE_W := 310.0
var town: TownView
var at_place := ""           # the building whose menu is open ("" = none): its host's portrait stands beside it
var side: PanelContainer
var side_box: VBoxContainer

func _fit_dialog() -> void:
	if dialog_scroll == null or dialog_box == null:
		return
	dialog_scroll.custom_minimum_size.y = clampf(dialog_box.get_combined_minimum_size().y, 180.0, DIALOG_MAX_H)
	dialog.reset_size()
	dialog.position = Vector2((1920.0 - dialog.size.x) / 2.0, maxf(8.0, (1080.0 - dialog.size.y) / 2.0))
	if side.visible:
		(side.get_child(0) as Control).custom_minimum_size.y = clampf(side_box.get_combined_minimum_size().y, 180.0, DIALOG_MAX_H)
		side.reset_size()
		var x := maxf(4.0, (1920.0 - dialog.size.x - side.size.x - 8.0) / 2.0)
		side.position = Vector2(x, maxf(8.0, minf(dialog.position.y, 1072.0 - side.size.y)))
		dialog.position.x = x + side.size.x + 8.0

## V1 (DESIGN/43): the picture of the place fills the screen; you on the left, what the place offers on the right.
func _build_wild() -> void:
	wild_page = Control.new()
	wild_page.size = Ui.STAGE
	wild_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wild_page)
	place_title = Ui.over(Ui.label("", 50, Color(1.0, 0.96, 0.84)), 10)
	top_label = Ui.over(Ui.label("", 20, Color(0.97, 0.94, 0.86)))
	place_desc = Ui.label("", 17, Color(0.97, 0.94, 0.86))
	place_desc.add_theme_stylebox_override("normal", Ui.slim_panel())
	var mid := VBoxContainer.new()
	mid.position = Vector2(540, 14)
	mid.custom_minimum_size = Vector2(820, 0)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.add_theme_constant_override("separation", 0)
	wild_page.add_child(mid)
	for l: Label in [place_title, top_label, place_desc]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(820, 0)
		if l != place_desc:
			mid.add_child(l)
	place_desc.custom_minimum_size = Vector2(1000, 0)   # what the place is like: a slim strip above the bar
	place_desc.position = Vector2(460, 984)
	place_desc.resized.connect(func(): place_desc.position.y = 992.0 - place_desc.size.y)
	wild_page.add_child(place_desc)
	# you: portrait, realm, bar; a click opens your character page
	var lv := VBoxContainer.new()
	lv.position = Vector2(20, 20)
	lv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lv.add_theme_constant_override("separation", 8)
	wild_page.add_child(lv)
	card = Ui.slim(Button.new())
	card.focus_mode = Control.FOCUS_NONE
	card.custom_minimum_size = Vector2(500, 178)
	card.tooltip_text = "Your character (C)"
	card.pressed.connect(func(): _open_character())
	lv.add_child(card)
	portrait = PersonPortrait.new()
	var fr := PersonPortrait.framed(portrait, Vector2(134, 150))
	fr.position = Vector2(12, 14)
	fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(fr)
	var cv := VBoxContainer.new()
	cv.position = Vector2(162, 10)
	cv.custom_minimum_size = Vector2(326, 0)
	cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.add_theme_constant_override("separation", 2)
	card.add_child(cv)
	cv.resized.connect(func(): card.custom_minimum_size.y = maxf(178.0, cv.size.y + 22.0))
	card_name = Ui.label("", 26, Color(1.0, 0.93, 0.75))
	cv.add_child(card_name)
	card_bar = ProgressBar.new()
	card_bar.custom_minimum_size = Vector2(320, 20)
	card_bar.max_value = 1.0
	card_bar.show_percentage = false
	card_text = Ui.label("", 17, Color(0.95, 0.91, 0.82))
	card_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_text.custom_minimum_size = Vector2(326, 0)
	cv.add_child(card_text)
	cv.add_child(card_bar)
	work_lbl = Ui.label("", 17, Color(0.97, 0.94, 0.86))   # M1b.3 D: your tasks and a waiting allowance
	work_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	work_lbl.custom_minimum_size = Vector2(470, 0)
	work_lbl.add_theme_stylebox_override("normal", Ui.slim_panel())
	lv.add_child(work_lbl)
	var sc := ScrollContainer.new()
	sc.position = Vector2(1384, 20)
	sc.size = Vector2(520, 960)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	wild_page.add_child(sc)
	act_box = VBoxContainer.new()
	act_box.add_theme_constant_override("separation", 8)
	act_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(act_box)
	nav = HBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	nav.position = Vector2(16, 1004)
	nav.custom_minimum_size = Vector2(1888, 62)
	wild_page.add_child(nav)
	for e in TownView.BAR:
		var nb := _action_button(e[0], func(): _town_action(e[1]), 0)
		nb.name = "bar_" + String(e[1])
		nb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nb.autowrap_mode = TextServer.AUTOWRAP_OFF
		Ui.slim(nb, e[1] == "hub")
		nav.add_child(nb)

func _build_actions() -> void:
	for ch in act_box.get_children():
		act_box.remove_child(ch)
		ch.queue_free()
	var S: Dictionary = life.here().get("services", {})
	var cave := life.cave_here()
	var sec := "Seclude in the open (Qi %.1f, risky)" % life.density
	if not cave.is_empty():
		sec = ("Seclude in your %s (Qi %.1f)" % [life.dwelling(c.location), life.density]) if String(cave.kind) == "own" else "Seclude in your Quiet Room (Qi %.1f)" % life.density
	cult = [["修", sec, _open_seclusion], ["破", "Breakthrough ★ ready" if c.bar_full() and not GoldenCore.at_end(c) else "Breakthrough", _open_breakthrough]]
	cult.append(["练", "Train (body, sense, Dao, Qi)", _open_training])
	cult.append(["锻", "Forge body (stage %d / 9)" % Forging.stage(c), _open_forging])
	var burned := World.burned(life, c.location)
	if (S.has("inn") and not burned) or not cave.is_empty():
		cult.append(["歇", "Rest", _open_rest])
	var here := []
	var g := WorldMap.ground_at(c.location)
	if g != "":
		here.append(["猎", "Hunt · %s" % CombatWorld.GROUNDS[g].name, func(): _open_ground(g)])
	var gd := GreatDays.here(life)   # DESIGN/41 §2: the great day of this region
	if gd != "" and GreatDays.scene(life, gd) != "":
		here.append(["节", "Today: %s" % GreatDays.LIST[gd].name, func(): _play_event(GreatDays.take_part(life, gd))])
	if Nature.grows(c.location) and not burned:   # DESIGN/39 D
		here.append(["草", "Search for herbs and ore  (%s)" % Nature.words(life, c.location), _open_search])
	if Craft.any_place(life):   # DESIGN/39 B, C
		here.append(["丹", "Workshop: pills, forging, talismans", func(): craft_panel.open(life)])
	var shown_in_town := 0
	var wild := here.duplicate()   # these belong to the extras of a town too
	if S.has("market") and not burned:
		shown_in_town += 1
		here.append(["市", String(WorldMap.MARKETS[S.market].name), func(): _open_store(String(S.market))])
	if life.sect_store_here():
		here.append(["宗", "Treasure Pavilion · %s" % c.sect, func(): _open_store("sect")])
	if BountyHall.hall_here(life):   # M1b.2c 2.4: Wanbao's Bounty Hall 悬赏堂
		here.append(["赏", "Bounty Hall%s" % ("  (you are on the board)" if BountyHall.wanted(life) else ""), func(): _open_bounties()])
	var gt := SectExam.gate_text(life, c.location)   # M1b.2c 2.6: the entrance examination 收徒大典 for Wanderers
	if gt != "":
		var exam_go := func(): _play_event(SectExam.begin(life, c.location))
		here.append(["考", gt, exam_go if SectExam.blocked(life, c.location) == "" else Callable()])
	var letter := SectExam.letter_text(life)   # M1b.3: the recruiter's Recommendation Letter
	if letter != "":
		here.append(["帖", letter, _to_map])
	if SectExam.guest_open(life, c.location):
		here.append(["客", "Ask for a guest seat 客卿", func(): _play_event("guest_elder")])
	if not People.here(life).is_empty():   # M1b.3 E: the people of the sect
		var calls := People.callers(life)
		here.append(["人", "People%s" % ("  (%d wish to speak)" % calls if calls > 1 else ("  (1 wishes to speak)" if calls == 1 else "")), func(): people_panel.open(life)])
	var around := Souls.here(life)   # DESIGN/34: the cultivators who are here today
	if not around.is_empty():
		here.append(["修", "Cultivators here  (%d)" % around.size(), _open_souls])
	var ct := Contest.data(life)   # DESIGN/37: contests, the sect today, the rankings
	if not ct.is_empty() and not ct.done and c.location == Contest.at(ct):
		here.append(["武", "%s  (%d days)" % [Contest._cap(Contest.NAMES[ct.kind]), maxi(0, ceili(float(ct.until) - c.day))], _open_contest])
	if c.location in Souls.SECTS.values():
		here.append(["门", "The sect today", _open_sect])
	if OwnSect.at_seat(life):   # DESIGN/42
		here.append(["主", "Your seat: rule the %s" % OwnSect.lead(life), func(): sect_panel.open(life)])
	elif c.realm >= 3 and OwnSect.SEATS.has(c.location) and OwnSect.lead(life) == "":
		here.append(["宗", "Found a sect here", _open_found])
	if c.location in Souls.SECTS.values() or c.location == "wanbao_city":
		here.append(["榜", "Heavenly Rankings", _open_rankings])
	if MissionHall.hall_here(life):   # M1b.2c 2.3: the Mission Hall 任务堂 and the Contribution Exchange
		here.append(["任", "Mission Hall · %d contribution" % c.contribution, func(): _open_missions()])
	elif MissionHall.gate_sect(life) != "":   # M1b.3 D: past 20 without a sect, tasks for pay at its gate
		here.append(["任", "Tasks for outsiders", func(): _open_missions()])
	if MissionHall.late_open(life):
		here.append(["袍", "The steward has something for you", func(): _play_event("late_join")])
	var trip := MissionHall.current_trip(life)
	if not trip.is_empty():
		here.append(["事", "Task: %s" % trip.title, func(): _play_event("task_" + String(trip.trip))])
	if life.peddler_here():
		here.append(["货", "The peddler's cart (a few days only)", func(): _open_store("peddler")])
	if S.has("rooms"):
		here.append(["房", "Quiet Rooms (rent, Qi %.1f)" % WorldMap.ROOM_QI, _open_rooms])
	if Demonic.altar_here(life) and Demonic.knows(c, "sutra_blood"):
		here.append(["血", "Blood altar (%d captive%s)" % [Demonic.captives(c).size(), "" if Demonic.captives(c).size() == 1 else "s"], _open_altar])
	if S.has("realm"):   # M1b.2c 2.2: a secret realm 秘境 (sealed for a year after you clear it)
		var rid := String(S.realm)
		here.append(["秘", SecretRealm.button_text(life, rid), (func(): _play_event(String(SecretRealm.REALMS[rid].event))) if SecretRealm.is_open(life, rid) else Callable()])
	var extra := (wild + here.slice(wild.size() + shown_in_town)).filter(func(e): return (e[2] as Callable).is_valid() and not SectMenus.behind(life, e[0])).map(func(e): return [e[1], e[2]])
	if S.has("tavern") and not burned:
		here.append(["酒", "Tavern: drink and listen", _open_tavern])
	GameSettings.load_once()
	if S.has("pleasure") and GameSettings.adult and c.age_years() >= 18.0:
		here.append(["灯", "House of Drifting Lanterns (18+)", func(): _play_event("pleasure_house")])
	here_all = here
	town.visible = Town.has(c.location)
	wild_page.visible = not town.visible
	air_view.visible = not town.visible
	if town.visible:
		town.update(life, extra)
		back_art.texture = town.pic.texture
		return
	(nav.get_node("bar_tasks") as Button).text = Tasks.label(life)
	(nav.get_node("bar_hub") as Button).text = "Cultivate  ★" if c.bar_full() and not GoldenCore.at_end(c) else "Cultivate"
	for spec in here:
		act_box.add_child(Ui.slim(_action_button(spec[1], spec[2], 500), spec[0] in ["猎", "节", "秘", "事"] and act_box.get_child_count() == 0))

## V1: your cultivation on one page: how you stand on the left, what you can do on the right.
func _open_cultivate() -> void:
	at_place = ""
	_open_dialog("Cultivate")
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 30)
	dialog_box.add_child(cols)
	var lv := VBoxContainer.new()
	lv.custom_minimum_size = Vector2(560, 0)
	lv.add_theme_constant_override("separation", 2)
	cols.add_child(lv)
	_stats(lv)
	var rv := VBoxContainer.new()
	rv.custom_minimum_size = Vector2(700, 0)
	rv.add_theme_constant_override("separation", 6)
	cols.add_child(rv)
	var groups := [["", cult]]
	if town.visible and not here_all.is_empty():   # in a town the houses hold these too
		groups.append(["Here", here_all])
	for grp in groups:
		if grp[0] != "":
			rv.add_child(Ui.label(grp[0], 24, Color(0.4, 0.12, 0.07)))
		for spec in grp[1]:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			rv.add_child(row)
			row.add_child(UiTheme.seal(spec[0], Vector2(48, 48), 24))
			row.add_child(_action_button(spec[1], spec[2], 640))
	_btn("Close", _close_dialog)

func _action_button(text: String, cb: Callable, w: float) -> Button:
	var b := Ui.button(text, cb if cb.is_valid() else func(): pass)
	b.toggle_mode = false
	b.disabled = not cb.is_valid()
	b.custom_minimum_size = Vector2(w, 56)
	b.add_theme_font_size_override("font_size", Ui.fs(17))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return b

func _refresh() -> void:
	var L := life.here()
	Sound.place(life)
	top_label.text = Life.date_text(c.day)
	var rn := WorldMap.region_name(c.location)
	place_title.text = String(L.get("name", ""))
	if rn != place_title.text:
		top_label.text = rn + "  ·  " + top_label.text
	for f: PersonPortrait in [portrait, town_face]:   # your wounds and your hopes show in your face
		f.show_hero(c, true)
		f.feel(Mood.of_hero(life), true)
	town_card.position.y = town.notes.position.y
	var cv := life.cave_here()
	var pels := WorldMap.place_elements(c.location)
	place_desc.text = "%s\nQi density %.1f%s%s." % [L.get("desc", ""), life.density,
		(" · element %s (your seclusion ×%.2f)" % [" + ".join(pels.map(func(e): return Talents.el_name(e))), life.place_mult()]) if not pels.is_empty() else "",
		(" · your %s" % life.dwelling(c.location) if String(cv.get("kind", "")) == "own" else " · your Quiet Room (until %s)" % Life.date_text(float(cv.until))) if not cv.is_empty() else " · open air"]
	var bp := WorldMap.picture(c.location)
	back_art.texture = load(bp) if ResourceLoader.exists(bp) else null
	if air_view.get_meta("of", "") != c.location:
		air_view.set_meta("of", c.location)
		air_view.show_place({"wide": true, "layers": air_of(c.location)})
	_build_actions()
	_quiet_event.call_deferred()
	var px := Ui.fs(26)   # a long name gets a smaller font and stays on one line
	var wide := UiTheme.body_font().get_string_size(c.name, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	card_name.text = c.name
	card_name.add_theme_font_size_override("font_size", floori(px * minf(1.0, 316.0 / maxf(wide, 1.0))))
	card_text.text = "%s\n%s · %d of %d years\n%d spirit stones%s" % [c.label(), c.standing(), floori(c.age_years()), roundi(c.lifespan()), c.spirit_stones,
		"\nInjured: %d days left" % ceili(c.injury_days) if c.injury_days > 0.0 else ""]
	card_bar.value = clampf(c.base / c.needed(), 0.0, 1.0)
	var pg := life.take_passive()
	if pg >= 1.0:
		c.add_log("Passive cultivation: +%d cultivation base." % roundi(pg))
	var doom := _doom_text()
	if not doom.contains("year") and not doom.contains("day"):
		doom = ""   # no deadline: it stands on the Cultivate page
	work_lbl.text = "\n".join([_work_line(), doom].filter(func(x): return x != ""))
	work_lbl.visible = work_lbl.text != ""

static var _air := {}
## The moving air of a place: PlaceView layers (tools/places/wild.py writes them).
static func air_of(id: String) -> Array:
	if _air.is_empty():
		_air = JSON.parse_string(FileAccess.get_file_as_string("res://data/air.json"))
	return _air.get(id, [])

## Everything about your cultivation in lines (it stood on the old page of a place).
func _stats(box: VBoxContainer) -> void:
	box.add_child(UiTheme.seal(c.label() + (" · %s" % GoldenCore.badge(c) if GoldenCore.badge(c) != "" else ""), Vector2(370 if c.realm >= 3 else 420, 48), 20))
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(420, 22)
	bar.max_value = 1.0
	bar.value = clampf(c.base / c.needed(), 0.0, 1.0)
	bar.show_percentage = false
	box.add_child(bar)
	var ready := c.bar_full() and not GoldenCore.at_end(c)
	var peak := Cultivation.is_peak(c.realm, c.layer)
	box.add_child(Ui.label("Base %d / %d%s" % [roundi(c.base), roundi(c.needed()), ("  · READY" if ready else ""), ], 17))
	box.add_child(Ui.label("Age %.1f · %d years left%s" % [c.age_years(), floori(c.years_left()), "  · DECLINING" if c.declining() else ""], 17,
		Color(0.6, 0.1, 0.05) if c.years_left() < 10.0 else Color(0.15, 0.1, 0.08)))
	var root_l := Ui.label("Spiritual root: " + Talents.root_name(c.root), 17)
	root_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root_l.custom_minimum_size = Vector2(420, 0)
	box.add_child(root_l)
	# M1b.2 talents (details on the Character screen, C)
	var tl := []
	for pair in c.talent_slots():
		if not (pair[1] as Dictionary).is_empty():
			tl.append(Talents.label(pair[0], pair[1]).split(" · ")[0])
	box.add_child(Ui.label("Talents: " + (", ".join(tl) if tl.size() > 0 else "none (an ordinary body)"), 17, Color(0.3, 0.18, 0.35)))
	var doom := _doom_text()
	if doom != "":
		box.add_child(Ui.label(doom, 17, Color(0.6, 0.1, 0.3)))
	box.add_child(Ui.label("Heaven-Mending Gem: ×%.2f (began at ×%.2f)" % [c.seed_mult, c.seed_base], 17, Color(0.25, 0.2, 0.3)))
	box.add_child(Ui.label("Dao Heart %d · Compr. %d" % [roundi(c.attr("dao_heart")), roundi(c.attr("comprehension"))], 17))
	if c.injury_days > 0.0:
		box.add_child(Ui.label("Injured: %d days left (gains halved)" % ceili(c.injury_days), 17, Color(0.6, 0.1, 0.05)))
	box.add_child(Ui.label("Spirit stones: %d" % c.spirit_stones, 17))
	var cn := _combat_numbers()
	box.add_child(Ui.label("Vitality %d · Attack ×%.2f" % [roundi(cn.hp), cn.power], 17, Color(0.22, 0.14, 0.32)))
	if peak:
		box.add_child(Ui.label(GoldenCore.peak_text(c), 17, Color(0.35, 0.12, 0.08)))
	for ch in box.get_children():
		if ch is Label:
			(ch as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			(ch as Label).custom_minimum_size.x = 540

# ---------------------------------------------------------------- dialogs
func _open_dialog(title: String) -> void:
	for ch in dialog_box.get_children():
		ch.queue_free()
	var head := Ui.label(title, 34)
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # a long title wraps; it must not widen the dialog
	head.custom_minimum_size = Vector2(DIALOG_W, 0)
	dialog_box.add_child(head)
	dialog.visible = true
	dim.visible = true
	_show_side({} if at_place == "" else Town.host(life, at_place), true)
	SectMenus.side(self)

func _close_dialog() -> void:
	dialog.visible = false
	side.visible = false
	at_place = ""
	dim.visible = false
	lapse_on = false
	_refresh()

func _btn(t: String, cb: Callable, parent: Node = null) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 58)
	b.add_theme_font_size_override("font_size", Ui.fs(22))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(parent if parent else dialog_box).add_child(b)
	return b

func _text(t: String, size := 22, col := Color(0.15, 0.1, 0.08)) -> Label:
	var l := Ui.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(DIALOG_W, 0)
	dialog_box.add_child(l)
	return l

## M1b.3: two columns for long lists (stores, the Contribution Exchange), so they scroll as little as possible.
func _grid() -> GridContainer:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 10)
	g.custom_minimum_size = Vector2(DIALOG_W, 0)
	dialog_box.add_child(g)
	return g

## A picture across the dialog: a slice of a place (data/places.json).
func _art(place: String, h := 230) -> void:
	dialog_box.add_child(PlaceView.named(place, Vector2(DIALOG_W, h)))

func _message(title: String, lines: Array) -> void:
	_open_dialog(title)
	if life.world.has("soul_escape"):   # M1b.2b: woke in a captive's body
		_art("ev_soul_lamp", 300)
		_text(String(life.world.soul_escape), 22, Color(0.3, 0.08, 0.05))
		life.world.erase("soul_escape")
	for ln in lines:
		_text(String(ln))
	_btn("Continue", func():
		_close_dialog()
		if life.world.has("spoils") and c.alive:   # M1b.2b: spoils come after the battle report
			_open_spoils())

# --- seclusion
var sec_days := 360.0
var back_art: TextureRect
var dialog_scroll: ScrollContainer
var sec_slider: HSlider
var sec_num: SpinBox
var sec_unit: OptionButton
var sec_info: Label
const UNIT_DAYS := [1.0, 30.0, 360.0]

func _open_seclusion() -> void:
	if not c.alive:
		return
	_open_dialog("Seclusion")
	var where := "Seal your cave and cultivate." if not life.open_air() else "Sit down in the open and cultivate. There is no cave to seal here: beasts, thieves and curious cultivators will interrupt you far more often."
	_text("%s Seclusion is efficient but spends your lifespan (%d years left). Here: Qi %.1f, %.2f cultivation base/day%s." % [
		where, floori(c.years_left()), life.density, life.speed_here(), " (injured: halved)" if c.injury_days > 0 else ""])
	if c.bar_full():
		_text("Your cultivation bar is already full: break through first (Breakthrough).", 22, Color(0.5, 0.1, 0.05))
	# slider: 1 day .. 100 years on a log scale
	sec_slider = HSlider.new()
	sec_slider.min_value = 0.0
	sec_slider.max_value = 1.0
	sec_slider.step = 0.001
	sec_slider.custom_minimum_size = Vector2(DIALOG_W, 40)
	sec_slider.value = log(sec_days) / log(36000.0)
	dialog_box.add_child(sec_slider)
	# tick labels under the log-scale slider (your bug 6: easier to read)
	var ticks := Control.new()
	ticks.custom_minimum_size = Vector2(DIALOG_W, 44)
	dialog_box.add_child(ticks)
	for tk in [[1.0, "1 day"], [30.0, "1 month"], [360.0, "1 year"], [3600.0, "10 years"], [36000.0, "100 years"]]:
		var tl := Ui.label(tk[1], 18, Color(0.28, 0.16, 0.08))
		tl.position = Vector2(clampf(DIALOG_W * log(float(tk[0])) / log(36000.0) - 50.0, 0.0, DIALOG_W - 160.0), 0)
		ticks.add_child(tl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	dialog_box.add_child(row)
	row.add_child(Ui.label("Or type:", 22))
	sec_num = SpinBox.new()
	sec_num.min_value = 1
	sec_num.max_value = 36000
	sec_num.step = 1
	sec_num.custom_minimum_size = Vector2(240, 44)
	sec_num.get_line_edit().add_theme_font_size_override("font_size", Ui.fs(20))
	row.add_child(sec_num)
	sec_unit = Ui.dropdown(["days", "months", "years"], 2, func(_i): _sec_from_typed(), 200)
	row.add_child(sec_unit)
	sec_info = _text("", 24)
	_sec_sync_typed()
	sec_slider.value_changed.connect(func(v):
		sec_days = clampf(round(pow(36000.0, v)), 1.0, 36000.0)
		_sec_sync_typed())
	sec_num.value_changed.connect(func(_v): _sec_from_typed())
	var go := _btn("Seal the cave" if not life.open_air() else "Begin seclusion in the open", func(): _start_lapse(sec_days))
	go.custom_minimum_size = Vector2(0, 66)
	_btn("Cancel", _close_dialog)

func _sec_from_typed() -> void:
	if sec_num == null:
		return
	sec_days = clampf(float(sec_num.value) * UNIT_DAYS[sec_unit.selected], 1.0, 36000.0)
	sec_slider.set_value_no_signal(log(sec_days) / log(36000.0))
	_sec_info()

func _sec_sync_typed() -> void:
	var u := 0 if sec_days < 60.0 else (1 if sec_days < 720.0 else 2)
	sec_unit.select(u)
	sec_num.set_value_no_signal(maxf(1.0, round(sec_days / UNIT_DAYS[u])))
	_sec_info()

func _sec_info() -> void:
	var est := life.speed_here() * sec_days
	var age_after := c.age_years() + sec_days / Cultivation.DAYS_PER_YEAR
	sec_info.text = "%s  →  ≈ +%d cultivation base   ·   age %.1f → %.1f%s" % [_dur_text(sec_days), roundi(est), c.age_years(), age_after,
		"   ·   beyond your lifespan!" if age_after >= c.death_age() else ""]
	sec_info.add_theme_color_override("font_color", Color(0.55, 0.08, 0.05) if age_after >= c.death_age() else Color(0.15, 0.1, 0.08))

func _start_lapse(days: float) -> void:
	_open_dialog("Secluded…")
	lapse_label = _text("", 26)
	lapse_events = RichTextLabel.new()
	lapse_events.custom_minimum_size = Vector2(DIALOG_W, 380)
	lapse_events.add_theme_font_size_override("normal_font_size", Ui.fs(20))
	lapse_events.add_theme_color_override("default_color", Color(0.15, 0.1, 0.08))
	lapse_events.scroll_following = true
	dialog_box.add_child(lapse_events)
	_btn("Skip to the end", func(): _lapse_skip())
	_btn("Break the seclusion now", func(): _lapse_end("You open the cave early."))
	lapse_days_left = days
	lapse_total = 0.0
	lapse_gain = 0.0
	lapse_start_age = c.age_years()
	lapse_count = Souls.count(life)
	var secs := clampf(4.0 + 3.0 * log(days / 7.0) / log(10.0), 4.0, 16.0)
	lapse_rate = days / secs
	lapse_on = true
	Sound.music("seclusion")
	Sound.ambience("wind" if life.open_air() else "")
	c.add_log("Entered seclusion (%s planned)." % _dur_text(days))

func _process(delta: float) -> void:
	if not lapse_on or lapse_fast:
		return
	_lapse_advance(minf(lapse_days_left, lapse_rate * delta))

func _lapse_advance(days: float) -> void:
	var r := life.seclude_step(days)
	lapse_days_left -= float(r.days)
	lapse_total += float(r.days)
	lapse_gain += float(r.gained)
	for e in r.events:
		lapse_events.append_text("· %s — %s\n" % [Life.date_text(c.day), e])
	for n in life.take_news():
		lapse_events.append_text("· %s — %s\n" % [Life.date_text(c.day), n])
		c.add_log(String(n))
	lapse_label.text = "%s\nAge %.1f   ·   %s   ·   %d / %d cultivation base   ·   %s secluded" % [Life.date_text(c.day), c.age_years(), c.label(),
		roundi(c.base), roundi(c.needed()), _dur_text(lapse_total)]
	match String(r.stop):
		"death":
			lapse_on = false
			_death_screen()
			return
		"ready":
			lapse_on = false
			_lapse_prompt_breakthrough()
			return
		"peak":
			_lapse_end("Your bar is full. " + GoldenCore.peak_text(c))
			return
		"event":
			_lapse_end("Your seclusion is interrupted.", String(r.event_id) in ["beast", "visitor"])
			return
		"recruit":
			_lapse_end("Someone is asking for you outside. You leave your seclusion.")
			return
	if lapse_days_left <= 0.0001:
		_lapse_end("You complete your seclusion.")

## DESIGN/38 §4: the years run by, and the picture stays alive.
func _lapse_skip() -> void:
	var still := DisplayServer.get_name() == "headless"
	if lapse_fast:
		return
	lapse_fast = true
	var t := Time.get_ticks_msec()
	while lapse_on and lapse_days_left > 0.0001:
		_lapse_advance(minf(lapse_days_left, 90.0))
		if not still and Time.get_ticks_msec() - t > 30:
			await get_tree().process_frame
			t = Time.get_ticks_msec()
	lapse_fast = false

func _lapse_prompt_breakthrough() -> void:
	lapse_events.append_text("· Your cultivation bar is full: you can attempt to break through (%d%%).\n" % roundi(Cultivation.minor_chance(c, life.density) * 100))
	for ch in dialog_box.get_children():
		if ch is Button:
			ch.queue_free()
	_btn("Break through now (%d%%)" % roundi(Cultivation.minor_chance(c, life.density) * 100), func():
		var res := life.minor_breakthrough()
		Sound.outcome(res.ok)
		lapse_events.append_text("· %s\n" % res.text)
		_lapse_resume_buttons(), dialog_box)
	_btn("Keep sealing (extra cultivation base is stored, up to 150%)", func(): _lapse_resume_buttons(true))
	_btn("Leave seclusion", func(): _lapse_end("You leave seclusion."))

func _lapse_resume_buttons(skip_check := false) -> void:
	for ch in dialog_box.get_children():
		if ch is Button:
			ch.queue_free()
	if lapse_days_left <= 0.0001:
		_lapse_end("You complete your seclusion.")
		return
	_btn("Skip to the end", func(): _lapse_skip())
	_btn("Break the seclusion now", func(): _lapse_end("You open the cave early."))
	lapse_on = true

func _lapse_end(why: String, beast := false) -> void:
	lapse_on = false
	c.add_log("Left seclusion after %s: +%d cultivation base." % [_dur_text(lapse_total), roundi(lapse_gain)])
	life.autosave()
	for ch in dialog_box.get_children():
		if ch is Button:
			ch.queue_free()
	lapse_events.append_text("\n%s\n%s secluded · +%d cultivation base · aged %.1f → %.1f\n" % [why, _dur_text(lapse_total), roundi(lapse_gain), lapse_start_age, c.age_years()])
	var since := c.day - lapse_total
	var told := Souls.recap(life, since)
	if lapse_total >= 60.0 and not told.is_empty():
		lapse_events.append_text("\n[color=#6b2a18]While you were away[/color]\n")
		for n in told.slice(0, 5):
			lapse_events.append_text("· %s\n" % n[2])
		var sum := Souls.sum_text(life, lapse_count)
		if sum != "":
			lapse_events.append_text("%s\n" % sum)
		if told.size() > 5 and not beast:
			_btn("Everything that happened (%d)" % told.size(), func(): _open_recap(since))
	if beast:
		var ev := Director.pick(life, "seclusion")
		if ev != "":
			_btn("See what disturbs you", func():
				_close_dialog()
				_play_event(ev))
			return
		_btn("Fight the beast", func(): _start_fight("event:curious_beast"))
	_btn("Return", _close_dialog)

func _dur_text(days: float) -> String:
	if days >= 360.0:
		return "%.1f years" % (days / 360.0)
	if days >= 30.0:
		return "%d months" % roundi(days / 30.0)
	return "%d days" % roundi(days)

# --- hunt (M1a.1: beasts only; cultivators appear in events, ruins and world events)
const POP_NAMES := {"wolf": "spirit wolves", "boar": "iron-hide boars", "ape": "stone-arm spirit apes", "serpent": "venom serpents", "hawk": "thunder hawks"}

func _band_text(band: Array) -> String:
	return Cultivation.band_text(band)

func _open_ground(g: String) -> void:
	var gd: Dictionary = CombatWorld.GROUNDS[g]
	var band: Array = gd.band
	_open_dialog("%s · %s" % [gd.name, _band_text(band)])
	if not life.ground_open(g):
		_text("Only %s disciples may hunt here." % Life.members_sect(String(gd.members)), 22, Color(0.5, 0.1, 0.05))
		_btn("Close", _close_dialog)
		return
	var mix := []
	for e in gd.pop:
		mix.append("%s %d%%" % [POP_NAMES.get(e[0], e[0]), int(e[1])])
	_text("Beasts here: " + ", ".join(mix) + ".", 20)
	var herd := Nature.herd_words(life, g)   # DESIGN/39 D
	if herd != "":
		_text(herd, 20, Color(0.5, 0.25, 0.05))
	_text("Insight here: ×%.2f of normal for your realm." % life.danger_factor(g), 19, Color(0.24, 0.18, 0.13))
	if World.tide_active(life) and g in ["baishou", "hills"]:
		_text("The Beast Tide is on: hunts here yield double cores.", 20, Color(0.5, 0.25, 0.05))
	_btn("Hunt — beast packs across the ground%s" % ("" if String(gd.king) == "" else " (the king stays in its lair)"), func(): _start_fight("hunt:" + g))
	if String(gd.king) != "":
		var king: Dictionary = CombatWorld.ENEMIES[gd.king]
		if life.king_alive(g):
			_btn("Challenge the %s — very hard: the king and its packs" % king.name, func(): _challenge_king(g))
		else:
			var kb := _btn("The %s is slain — a new king rises in about %s" % [king.name, _dur_text(life.king_back_in(g))], func(): pass)
			kb.disabled = true
	_btn("Close", _close_dialog)

## DESIGN/39 D: two days in the wild.
func _open_search() -> void:
	at_place = ""
	_open_dialog("Herbs and ore at %s" % life.here().get("name", ""))
	_text("The place is %s. Here grow and lie: %s." % [Nature.words(life, c.location), ", ".join((Nature.FIELDS[c.location] as Dictionary).keys())], 22)
	_text("Your Divine Sense shows you what others walk past. A search takes two days. What is taken needs time to come back.", 20, Color(0.24, 0.18, 0.13))
	_btn("Search for two days", func():
		var got := Nature.search(life)
		life.autosave()
		_refresh()
		if not c.alive:
			_death_screen()
			return
		var found: Dictionary = got.found
		_open_dialog("Herbs and ore at %s" % life.here().get("name", ""))
		_text(got.text, 24)
		var g := _grid()
		for m in found:
			Ui.with_icon(_btn("%s ×%d" % [m, int(found[m])], func(): pass, g), m)
		_btn("Search again", _open_search)
		_btn("Go on", _close_dialog)).name = "search"
	_btn("Close", _close_dialog)

func _start_fight(id: String) -> void:
	get_tree().root.set_meta("combat_opts", life.fight_opts(id))
	life.autosave()
	get_tree().change_scene_to_file("res://scenes/combat.tscn")

# --- breakthrough
func _open_breakthrough() -> void:
	if not c.alive:
		return
	_open_dialog("Breakthrough")
	var both := life.can_minor() and life.can_major()
	if both:
		_text("From Qi Condensation, 10th Layer you may build your Foundation now, or keep climbing: each layer above 10 builds a better foundation (+6 quality, and the best grade rises from Standard at Layers 10–11 to Superior at 12–13 and Perfect at 14–15).", 20, Color(0.24, 0.13, 0.38))
	if life.can_minor():
		var ch := Cultivation.minor_chance(c, life.density)
		_text("Attempt to break through to the next %s. Chance %d%%%s." % ["layer" if c.realm <= 1 else "stage", roundi(ch * 100), " (Layer-Crossing Pill active)" if c.flags.get("layer_pill", false) else ""])
		var fails := int(c.flags.get("bt_fails", 0))
		if fails > 0:
			_text("Your %d failed attempt%s taught you: +%d%% included." % [fails, "" if fails == 1 else "s", roundi(Cultivation.PITY_STEP * 100.0 * fails)], 20, Color(0.2, 0.4, 0.2))
		if c.foundation >= 0:
			_text("Your %s Foundation: %s%% to this chance." % [Cultivation.FOUNDATION[c.foundation], Cultivation.signed(roundi(Cultivation.FOUNDATION_BT[c.foundation] * 100))], 20, Color(0.24, 0.13, 0.38))
		_text("Failure costs 10%% of the bar and injures you for 1–3 months (gains halved), but each failure adds +%d%% to the next try." % roundi(Cultivation.PITY_STEP * 100.0), 20)
		_btn("Attempt (%d%%)" % roundi(ch * 100), func():
			var res := life.minor_breakthrough()
			Sound.outcome(res.ok)
			_message("Breakthrough", [res.text]))
	_great_step()   # DESIGN/39 G
	if life.can_major() and c.realm == 1:
		var has_pill := int(c.items.get("foundation_pill", 0)) > 0
		_text("%s To build your Foundation you must swallow a Foundation Pill and face the Heavenly Tribulation: three waves of lightning, then your own heart demon." % ("You stand at the peak of Qi Condensation." if c.layer >= Cultivation.QC_LAYERS else "Your Qi is ready for Foundation (QC %d)." % c.layer))
		_text("On %s difficulty a failure %s." % [{"mortal": "Mortal", "cultivator": "Cultivator", "heaven": "Heaven-Defier"}.get(c.difficulty, c.difficulty.capitalize()), {"mortal": "injures you and costs 1–3 years", "cultivator": "severely injures you, costs 3–10 years and may crack your cultivation", "heaven": "can kill you"}[c.difficulty]], 20)
		# M1b.1: the foundation you would build now, and the heart demon you would face
		var fc := life.foundation_forecast()
		var g := int(fc.grade)
		_text("Your foundation, if built now: %s (quality %s before fate ±10; at %s the best possible is %s). %s." % [Cultivation.FOUNDATION[g], Cultivation.num(roundi(float(fc.score))), c.label(), Cultivation.FOUNDATION[int(fc.cap)], String(fc.text).capitalize()], 21, Color(0.24, 0.13, 0.38))
		_text("Better: wait until your bar overfills (up to 150%), steady your Dao heart, take a Foundation-Tempering Pill, break through somewhere with dense Qi, and never while injured.", 19, Color(0.24, 0.18, 0.13))
		var hd := life.heart_demon_mult()
		_text("Your heart demon will be ×%.2f as strong (Dao Heart %.2f%s)." % [hd, c.dao_heart, ", incense lit" if c.flags.get("incense", false) else ""], 21, Color(0.45, 0.1, 0.1) if hd > 1.0 else Color(0.2, 0.35, 0.2))
		if has_pill:
			_btn("Swallow the Foundation Pill and face the tribulation", func():
				get_tree().root.set_meta("combat_opts", life.tribulation_opts())
				life.autosave("tribulation")
				get_tree().change_scene_to_file("res://scenes/combat.tscn"))
		else:
			_text("You have no Foundation Pill. %s" % ("Your Treasure Pavilion sells it for %d spirit stones." % life.price("foundation_pill", "sect") if life.has_sect_store() else "Town markets sell it (Qinghe City %d, Wanbao Grand Market %d spirit stones)." % [life.price("foundation_pill", "qinghe"), life.price("foundation_pill", "wanbao")]), 22, Color(0.5, 0.1, 0.05))
	if not life.can_minor() and not life.can_major() and GoldenCore.page(life).is_empty():
		_text("Your cultivation bar is not full yet (%d / %d). Seclude, fight or take pills." % [roundi(c.base), roundi(c.needed())])
	if c.realm >= 3 and c.core > 0 and GoldenCore.step(c).is_empty():
		_text("Your core: %s (%s)." % [GoldenCore.title(c.core), GoldenCore.effect(c.core)], 21, Color(0.24, 0.13, 0.38))
	if c.realm == 2 and c.foundation >= 0:
		_text("Your foundation: %s." % Cultivation.FOUNDATION[c.foundation], 21, Color(0.24, 0.13, 0.38))
		if String(life.cave_here().get("kind", "")) == "own":
			_btn("Shatter your foundation and rebuild it…", _confirm_shatter)
		else:
			_text("Shattering and rebuilding a foundation can only be done in your own cave.", 19, Color(0.24, 0.18, 0.13))
	_btn("Close", _close_dialog)

## DESIGN/39 G: at the Peak of Foundation or Core: what the Golden Core or the Nascent Soul needs, and what you would get.
func _great_step() -> void:
	var missing := GoldenCore.missing(c)
	var rows := GoldenCore.page(life)
	for i in rows.size():
		var row: Array = rows[i]
		_text(row[0], {"plain": 20, "note": 21, "small": 19, "good": 21, "bad": 21}.get(row[1], 22),
			{"note": Color(0.24, 0.13, 0.38), "small": Color(0.24, 0.18, 0.13), "good": Color(0.2, 0.35, 0.2), "bad": Color(0.45, 0.1, 0.1)}.get(row[1], Color(0.15, 0.1, 0.08)))
		if i == 0:   # what you still lack stands at the top
			for m in missing:
				_text(m, 21, Color(0.5, 0.1, 0.05))
	var s := GoldenCore.step(c)
	if not s.is_empty() and missing.is_empty():
		_btn("Swallow the %s and face the tribulation" % Cultivation.HUB_ITEMS[s.pill].name, func():
			get_tree().root.set_meta("combat_opts", life.tribulation_opts())
			life.autosave("tribulation")
			get_tree().change_scene_to_file("res://scenes/combat.tscn"))

func _confirm_shatter() -> void:
	_open_dialog("Shatter your foundation?")
	_text("You will fall back to the peak of Qi Condensation with an empty bar, lose a year recovering, and your Dao Heart will weaken (−8). To rise again you need a new Foundation Pill and the Heavenly Tribulation, and the new foundation's quality is rolled again.", 22)
	_btn("Shatter it", func():
		if life.shatter_foundation():
			_message("Foundation shattered", ["With a sound like breaking ice your foundation shatters, and you lose consciousness from the pain. A year later you leave your cave. You are back at the peak of Qi Condensation, weak and empty. But now you can build it again, and better."])
		else:
			_close_dialog())
	_btn("No", _open_breakthrough)

# --- items and store
func _doom_text() -> String:
	var id := String(c.physique.get("id", ""))
	if Talents.data("physique", id).get("tier", "") != "cursed":
		return ""
	match id:
		"severed_yin": return "Curse: the yin cold kills you at %d (%.1f years left)." % [roundi(Talents.yin_deadline(c.realm)), maxf(0.0, Talents.yin_deadline(c.realm) - c.age_years())]
		"calamity_poison": return "Curse: poison erosion %d%% of max Vitality%s." % [roundi(100.0 * float(c.doom.get("erosion", 0.0))), " (sealed)" if c.day < float(c.doom.get("paused_until", -1.0)) else ""]
		"heaven_envied": return "Curse: Heaven's jealousy waits at your Foundation tribulation."
		"burning_blood": return "Curse: your blood burns your lifespan (−%d%%)." % roundi(100.0 * float(Talents.BURN_LOSS[clampi(c.realm, 0, 4)]) * (0.5 if c.doom.get("halved", false) else 1.0))
	return ""

# ---------------------------------------------------------------- M1b.2b: the demonic path
func _open_altar() -> void:
	_open_dialog("The blood altar")
	_art("ev_sacrifice")
	_text("The altar is of black stone, and red runes glow on it. Its candles never go out. Here the Blood Devouring Sutra turns an offering into cultivation: a mortal gives +%d cultivation base, a cultivator +%d. Each offering costs karma (−15 for a mortal, −10 for a cultivator), impurity +12, Heaven's attention and infamy." % [roundi(Demonic.offer_gain(c, true)), roundi(Demonic.offer_gain(c, false))], 20)
	var cap := Demonic.captives(c)
	if cap.is_empty():
		_text("You hold no captives. Capture defeated cultivators with a Binding Talisman, or buy a mortal at the Puppet Village Black Market.", 20, Color(0.45, 0.12, 0.08))
	for i in cap.size():
		var v: Dictionary = cap[i]
		var label := "Offer %s%s" % [String(v.get("name", "a captive")), (" (%s)" % Cultivation.realm_label(int(v.realm), int(v.layer))) if String(v.kind) == "cultivator" else ""]
		_btn(label, func():
			var msg := Demonic.sacrifice(life, i)
			_refresh()
			_message("The blood altar", [msg]))
	_btn("Close", _close_dialog)

func _open_spoils() -> void:
	if not life.world.has("spoils"):
		return
	var list: Array = life.world.spoils
	if list.is_empty():
		life.world.erase("spoils")
		return
	var d: Dictionary = list[0]
	_open_dialog("Spoils of battle")
	if Demonic.knows(c, "canon_graft"):
		_art("ev_graft", 140)
	elif Demonic.knows(c, "sutra_blood"):
		_art("ev_devour", 140)
	var lvl := 2 if c.attr("divine_sense") + c.tmod("inspect") >= float(d.npc.get("ds", 15.0)) + 10.0 else 1
	_text("%s (%s) lies defeated before you%s." % [d.name, d.realm_name, (" · %d more after this" % (list.size() - 1)) if list.size() > 1 else ""], 22)
	if lvl == 2:
		var have := []
		for part in Demonic.parts(d):
			have.append("%s: %s" % ["Spiritual root" if part == "root" else Talents.KIND_NAME[part], Demonic.part_name(d, part)])
		_text("Your divine sense reads them: " + " · ".join(have), 19, Color(0.24, 0.13, 0.38))
	else:
		_text("Their talents are hidden from your divine sense.", 19, Color(0.24, 0.18, 0.13))
	var done := func(msg: String):
		list.pop_front()
		if list.is_empty():
			life.world.erase("spoils")
		life.autosave()
		_refresh()
		_message("Spoils of battle", [msg])
	_btn("Spare them (karma +3)", func(): done.call(Demonic.spare(life, d)))
	_btn("Kill them", func(): done.call(Demonic.kill(life, d)))
	var bc := _btn("Capture them (a Binding Talisman; you have %d)" % int(c.combat_items.get("tal_bind", 0)), func(): done.call(Demonic.capture(life, d)))
	bc.disabled = not Demonic.can_capture(life)
	if Demonic.knows(c, "sutra_blood"):
		_btn("Devour their cultivation (+%d cultivation base; impurity, karma −5, infamy)" % roundi(Demonic.devour_gain(c, d)), func(): done.call(Demonic.devour(life, d)))
	if Demonic.knows(c, "canon_graft"):
		var ch := Demonic.graft_chance(life, d)
		for part in Demonic.parts(d):
			var nm := Demonic.part_name(d, part) if lvl == 2 else "their %s (unseen)" % ("root" if part == "root" else Talents.KIND_NAME[part].to_lower())
			_btn("Plunder and graft %s (%d%%; karma −20, injury on failure)" % [nm, roundi(ch * 100)], func(): done.call(Demonic.plunder(life, d, part)))

func _open_forging() -> void:
	_open_dialog("Body forging")
	var s := Forging.stage(c)
	_text("Forge your body like an artifact: nine stages of baths and pain. Each stage needs beast materials, Tempering Bath Herbs and the right bath; then Body + Dao Heart + Life Force must outlast the pain (your root's elements help in matching baths). A month per attempt; failure costs the materials and weeks of injury. Forged so far: %d / 9%s." % [s,
		(" (" + ", ".join(Forging.STAGES.slice(0, s).map(func(x): return String(x.name))) + ")") if s > 0 else ""], 20)
	var st := Forging.next_stage(c)
	if st.is_empty():
		_text("Your body is fully forged.", 22, Color(0.15, 0.25, 0.12))
	else:
		var need := Forging.cost(c, st)
		var parts := []
		for m in need:
			var have := int(c.items.get("tempering_herbs", 0)) if m == "Tempering Bath Herbs" else int(c.materials.get(m, 0))
			parts.append("%s %d/%d" % [m, have, int(need[m])])
		_text("Next: the %s stage (needs %s%s). Materials: %s. Bath: a %s at %s." % [st.name, Cultivation.REALMS[int(st.realm)], " ✓" if c.realm >= int(st.realm) else ", not yet reached", ", ".join(parts),
			Forging.BATHS[st.bath].name, Forging.BATHS[st.bath].where], 20)
		var gains := []
		for k in st.attrs:
			gains.append("%s +%d" % [Attributes.NAME[k], int(st.attrs[k])])
		_text("It gives: %s%s%s%s." % [", ".join(gains), (", Vitality +%d%%" % roundi(float(st.hp) * 100)) if st.has("hp") else "", (", damage taken −%d%%" % roundi(float(st.dr) * 100)) if st.has("dr") else "",
			{"golden_skeleton": ", a Golden Skeleton", "golden_blood": ", Golden Blood (masters the Burning Blood curse)", "meridians": ", forged meridians (master Severed Yin)", "divine_body": ", a Forged Divine Body"}.get(String(st.get("special", "")), "")], 20, Color(0.15, 0.25, 0.12))
		var why := Forging.blocker(life)
		if why != "":
			_text(why, 21, Color(0.5, 0.1, 0.05))
		else:
			_btn("Forge the %s stage (%d%% to endure it)" % [st.name, roundi(Forging.chance(c, st) * 100)], func():
				var msg := Forging.attempt(life)
				_refresh()
				_message("Body forging", [msg]))
	_btn("Close", _close_dialog)

func _open_training() -> void:
	_open_dialog("Training")
	_text("Spend months training instead of secluding. Passive cultivation continues at the road rate (20%%). Training and pills stop at your realm's cap (%d); events and talents can go beyond it." % roundi(Attributes.soft_cap(c.realm)), 18)
	for kind in Life.TRAINING:
		var t: Dictionary = Life.TRAINING[kind]
		var cur := []
		for k in t.attrs:
			cur.append("%s %d" % [Attributes.NAME[k], roundi(c.attr(k))])
		# M1b.3: what it does on the left, the three lengths on its right, so all four fit on one page
		var cols := HBoxContainer.new()
		cols.add_theme_constant_override("separation", 16)
		dialog_box.add_child(cols)
		var about := Ui.label("%s — %s  (now: %s%s)" % [t.name, t.desc, ", ".join(cur), (", Tempering Bath Herbs ×%d" % int(c.items.get("tempering_herbs", 0))) if kind == "body" else ""], 17)
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		about.custom_minimum_size = Vector2(760, 0)
		about.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cols.add_child(about)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		cols.add_child(row)
		for m in [1, 3, 6]:
			var b := Ui.button("%d month%s" % [m, "" if m == 1 else "s"], func():
				var r := life.train(kind, m)
				_refresh()
				_message("Training", [r.text]))
			b.custom_minimum_size = Vector2(166, 52)
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(b)
	_btn("Close", _close_dialog)

func _quick_name(id: String) -> String:
	for it in Arts.ITEMS:
		if it.id == id:
			return it.name
	return id

## M1b.3 D: the hub's lines about tasks and the allowance ("" with neither).
func _work_line() -> String:
	var parts := []
	for m in life.world.get("missions", {}).get("active", []):
		# a trip's title names its place already; say more only for the way back, or a count
		var more := "" if not MissionHall.ready_to_hand_in(life, m) and String(m.kind) in ["trip", "escort", "raid", "deliver"] else " · " + MissionHall.where_text(life, m)
		parts.append("%s%s · %d days left" % [String(m.title), more, MissionHall.days_left(life, m)])
	var n := Allowance.waiting(life)
	if n > 0:
		parts.append("Allowance: %d month%s wait at the hall" % [n, "" if n == 1 else "s"])
	return "\n".join(parts)

## The Mission Hall 任务堂: your tasks and their hand-ins, the allowance, the promotion, the month's notices and the
## Contribution Exchange. As an outsider at a gate: the tasks and notices only.
func _open_missions(msg := "") -> void:
	var member := c.sect != ""
	_open_dialog("%s Mission Hall · %d contribution" % [c.sect, c.contribution] if member else "%s gate · tasks for outsiders" % MissionHall.gate_sect(life))
	_art("board_mission", 90)   # M1b.2c 2.9
	if msg != "":
		_text(msg, 21, Color(0.3, 0.16, 0.05))
	if c.shown_root > 0:   # M1b.3: the truth can be told at any time
		_btn("Show your true root", func():
			_close_dialog()
			_play_event("root_reveal"))
	var act: Array = MissionHall.data(life).active
	_text("Your tasks (%d / %d)" % [act.size(), MissionHall.MAX_ACTIVE], 24)
	if act.is_empty():
		_text("None taken.", 20, Color(0.24, 0.18, 0.13))
	for ln in MissionHall.journal(life):
		_text("· " + String(ln), 19)
	for m in act:
		if MissionHall.ready_to_hand_in(life, m) and MissionHall.at_hand_in(life, m):
			_btn("Hand in: %s" % m.title, func():
				var r := MissionHall.hand_in(life, int(m.id))
				if MissionHall.late_open(life):
					_close_dialog()
					_play_event("late_join")
				else:
					_open_missions(r))
	if member:
		var n := Allowance.waiting(life)
		_text("Allowance 月例: %s" % ("nothing waits yet (%s each month)" % Allowance.describe(life) if n == 0 else "%d month%s: %s" % [n, "" if n == 1 else "s", Allowance.describe(life, n)]), 20)
		if n > 0:
			_btn("Collect your allowance", func():
				var got := Allowance.collect(life)
				if got.bully:
					_close_dialog()
					_play_event("allowance_bully")
				else:
					_open_missions(String(got.text)))
		var up := MissionHall.next_promotion(life)
		if not up.is_empty():
			var eb := _btn("Promotion: %s" % up.name, func():
				_close_dialog()
				_play_event(String(up.event)))
			eb.disabled = not MissionHall.can_take_exam(life)
			if eb.disabled:
				eb.text += "   (needs %s)" % MissionHall.exam_needs(life)
	_text("The board (new notices each month)", 24)
	var bd := MissionHall.board(life)
	if bd.is_empty():
		_text("The board is bare until next month.", 20, Color(0.24, 0.18, 0.13))
	for m in bd:
		var why := MissionHall.accept_block(life, m)
		var pay := "+%d spirit stones" % int(m.stones)
		if int(m.cp) > 0:
			pay = "+%d contribution, %s" % [int(m.cp), pay]
		var b := _btn("%s · %d days · %s%s" % [m.title, int(m.days), pay, "" if why == "" else "   (%s)" % why], func():
			MissionHall.accept(life, int(m.id))
			_open_missions())
		b.disabled = why != ""
	if not member:
		_btn("Close", _close_dialog)
		return
	_arts_for_sale(ArtBook.taught(life), "Arts of the %s 宗门绝学" % c.sect, func(): _open_missions())
	_text("Contribution Exchange (贡献兑换)", 24)
	var saving := MissionHall.saving_text(life)
	if saving != "":
		_text(saving, 19, Color(0.45, 0.2, 0.05))
	var shelf := _grid()
	for e in MissionHall.exchange(life):
		var why := MissionHall.exchange_block(life, e)
		var xb := _btn("%s — %d contribution%s" % [MissionHall.exchange_name(life, e), int(e.cp), "" if why == "" else "   (%s)" % why], func():
			_open_missions(MissionHall.buy(life, String(e.id))), shelf)
		xb.disabled = why != ""
	_btn("Close", _close_dialog)

## DESIGN/44: arts you can learn here, each with its picture and what it does.
func _arts_for_sale(rows: Array, head: String, again: Callable) -> void:
	if rows.is_empty():
		return
	_text(head, 24)
	var g := _grid()
	for row in rows:
		var d: Dictionary = Arts.TECH[row.id]
		var b := _btn("%s — %d %s%s\n%s" % [d.name, int(row.cost), "contribution" if row.unit == "cp" else "spirit stones", "" if row.why == "" else "  (%s)" % row.why, Arts.DESC[row.id]], func():
			var said := ArtBook.buy(life, row)
			life.autosave()
			again.call()
			if said != "":
				_text(said, 21, Color(0.1, 0.35, 0.22)), g)
		b.name = "learn_" + String(row.id)
		b.add_theme_font_size_override("font_size", Ui.fs(18))
		b.disabled = row.why != ""
		Ui.with_icon(b, row.id)

## M1b.2c 2.7: a beast king may yield to the True Dragon Bone: take its core and leave, or fight it anyway.
func _challenge_king(g: String) -> void:
	if not life.dragon_yields(g):
		_start_fight("king:" + g)
		return
	var kn := String(CombatWorld.ENEMIES[CombatWorld.GROUNDS[g].king].name)
	_open_dialog("真龙骨 · The %s yields" % kn)
	_text("The %s storms out of its lair with a roar. Then it scents the dragon in your bones, and it stops. The king of the beasts trembles, and slowly it lowers its head before you." % kn, 22)
	_btn("Take its core and leave (no fight, no battle insight, half the spoils)", func():
		var msg := life.dragon_accept(g)
		life.autosave()
		_close_dialog()
		_message("The beast king yields", [msg]))
	_btn("Fight it anyway, for the full spoils", func(): _close_dialog(); _start_fight("king:" + g))

## M1b.2c 2.4: Wanbao's Bounty Hall 悬赏堂: the named targets, and your own notice once you are wanted.
func _open_bounties(msg := "") -> void:
	_open_dialog("Wanbao Bounty Hall 悬赏堂 · %d spirit stones" % c.spirit_stones)
	_art("board_bounty", 90)
	if msg != "":
		_text(msg, 21, Color(0.3, 0.16, 0.05))
	_text("The hall pays everybody who brings the head. It does not ask how.", 19, Color(0.24, 0.18, 0.13))
	var tk := BountyHall.taken(life)
	if tk != "":
		_text("Your bounty: %s, last seen at %s. Go there." % [BountyHall.TARGETS[tk].name, WorldMap.loc(String(BountyHall.data(life).where)).get("name", "")], 21)
	var open := BountyHall.open_targets(life)
	if open.is_empty():
		_text("Every notice you could take is collected.", 20, Color(0.24, 0.18, 0.13))
	for id in open:
		var t: Dictionary = BountyHall.TARGETS[id]
		_text("%s %s — %d spirit stones" % [t.name, t.zh, int(t.reward)], 24)
		_text(String(t.blurb), 19)
		if tk == id:
			continue
		var b := _btn("Take the bounty on %s" % t.name, func(): _open_bounties(BountyHall.accept(life, String(id))))
		b.disabled = tk != ""
	if BountyHall.wanted(life):
		_text("WANTED: %s — %d spirit stones" % [c.name, BountyHall.notice_price(life)], 26, Color(0.55, 0.08, 0.05))
		_text("Your own notice hangs among the others (infamy %d)." % roundi(c.infamy), 19)
		var wc := BountyHall.withdraw_cost(life)
		var wb := _btn("Pay %d spirit stones to have it quietly withdrawn (infamy −%d)" % [wc, int(BountyHall.WITHDRAW_POINTS)], func(): _open_bounties(BountyHall.withdraw(life)))
		wb.disabled = c.spirit_stones < wc
		var why := BountyHall.can_forge(life)
		var fb := _btn("Buy a burned corpse (%d spirit stones) and claim the bounty on yourself%s" % [BountyHall.FORGE_COST, "" if why == "" else "   (%s)" % why], func(): _open_bounties(BountyHall.forge(life)))
		fb.disabled = why != ""
		_text("A forged claim passes for sure with Charm or Divine Sense %d; otherwise it is a gamble, and a failure doubles your infamy." % int(BountyHall.FORGE_STAT), 18, Color(0.24, 0.18, 0.13))
	_btn("Close", _close_dialog)

## `only` = one shop of a city (DESIGN/28): "goods", "gear", "pills" or "mats"; "" = everything this market has.
func _open_store(store := "market", only := "") -> void:
	var all := only == ""
	var title := "Treasure Pavilion · %s (disciple prices)" % c.sect if store == "sect" else (String(WorldMap.MARKETS.get(store, {}).get("name", "Market")) if all else Town.place_name(c.location, at_place))
	_open_dialog("%s · %d spirit stones" % [title, c.spirit_stones])
	if only == "mats":
		_price_board()
	if store != "sect" and not c.materials.is_empty() and (all or only == "mats"):
		var moving := store in Prices.STORES
		var mult := float(WorldMap.MARKETS.get(store, {}).get("sell", 1.0))
		_text("Sell beast materials%s:" % ("" if is_equal_approx(mult, 1.0) else " (they pay ×%.2f here)" % mult), 20)
		for m in c.materials.keys():
			var n := int(c.materials[m])
			for k in ([Prices.FREE, n] if moving and n > Prices.FREE else [n]):   # where prices move, you can also sell a few
				var line := "Sell %s ×%d — %d spirit stones" % [m, k, life.material_value(m, k, store)]
				Ui.with_icon(_btn(line + Prices.tag(life, m, store, true), func():
					life.sell_material(m, k, store)
					_refresh()
					_open_store(store, only)), m)
	_sell_own(store, only)
	if only in ["", "goods"]:
		_arts_for_sale(ArtBook.slips(life, String(life.here().get("services", {}).get("market", "")) if store == "market" else store), "Jade slips with arts 玉简", func(): _open_store(store, only))
	var shelf := _grid()
	for m in (CombatWorld.COMMON_MATS if all or only == "mats" else []):   # M1b.3: hide and bone for body forging, in every market
		var mp := life.material_price(m, store)
		if mp <= 0:
			continue
		var mb := _btn("Buy %s — %d spirit stones%s: for body forging (you have %d)" % [m, mp, Prices.tag(life, m, store), int(c.materials.get(m, 0))], func():
			if life.buy_material(m, store):
				_refresh()
				_open_store(store, only), shelf)
		Ui.with_icon(mb, m)
		mb.disabled = c.spirit_stones < mp
	for m in (Goods.STALLS.get(store, []) if all or only == "mats" else []):   # DESIGN/39: herbs, ores and paper
		var gp := Goods.stall_price(m, store)
		var ob := _btn("Buy %s — %d spirit stones (you have %d)" % [m, gp, int(c.materials.get(m, 0))], func():
			if Goods.buy(life, m, store):
				_refresh()
				_open_store(store, only), shelf)
		Ui.with_icon(ob, m)
		ob.disabled = c.spirit_stones < gp
	for id in Cultivation.HUB_ITEMS:
		var it: Dictionary = Cultivation.HUB_ITEMS[id]
		var p := life.price(id, store)
		if p <= 0 or not (all or only == Town.shelf(id)):
			continue
		var b := _btn("Buy %s — %d spirit stones%s: %s" % [it.name, p, Prices.tag(life, id, store), it.desc], func():
			if life.buy(id, store):
				_refresh()
				_open_store(store, only), shelf)
		Ui.with_icon(b, id)
		b.disabled = c.spirit_stones < p
	for q in Cultivation.QUICK_PRICES:
		var p2 := life.price(q, store)
		if p2 <= 0 or not (all or only == Town.shelf(q)):
			continue
		var b2 := _btn("Buy %s — %d spirit stones%s: pouch item" % [_quick_name(q), p2, Prices.tag(life, q, store)], func():
			if life.buy(q, store):
				_refresh()
				_open_store(store, only), shelf)
		Ui.with_icon(b2, q)
		b2.disabled = c.spirit_stones < p2
	# M1b.2b: the dark market sells mortal captives to those who know the Blood Devouring Sutra
	if store == "puppet" and Demonic.knows(c, "sutra_blood"):
		var cp := 120
		var cb := _btn("Buy a mortal captive — %d spirit stones (for the blood altar; you hold %d)" % [cp, Demonic.captives(c).size()], func():
			if c.spirit_stones >= cp:
				c.spirit_stones -= cp
				c.flags["captives"] = Demonic.captives(c) + [{"kind": "mortal", "name": "a mortal captive", "realm": 0, "layer": 0}]
				Demonic.karma(life, -3.0)
				c.add_log("Bought a mortal captive at the Puppet Village Black Market.")
				_refresh()
				_open_store(store, only))
		cb.disabled = c.spirit_stones < cp
	var gear_list: Array = WorldMap.MARKETS.get(store, {}).get("gear", []) if store != "sect" else []
	if not gear_list.is_empty() and (all or only == "gear"):
		_text("Equipment:", 22)
		var rack := _grid()
		for gid in gear_list:
			var gp := life.gear_price(gid, store)
			var own := int(c.gear.get(gid, 0))
			var gb := _btn("Buy %s — %d spirit stones%s: %s%s" % [Gear.item_name(gid, c.form), gp, Prices.tag(life, gid, store), Gear.describe(gid), "  (you own %d)" % own if own > 0 else ""], func():
				if life.buy_gear(gid, store):
					life.autosave()
					_refresh()
					_open_store(store, only), rack)
			Ui.with_icon(gb, gid)
			gb.disabled = c.spirit_stones < gp
	if store != "sect" and store != "peddler" and (all or only == "gear"):
		for gid in c.gear.keys():
			var spare := int(c.gear[gid]) - c.equipped.values().count(gid)
			if spare <= 0:
				continue
			_btn("Sell spare %s — %d spirit stones%s" % [Gear.item_name(gid, c.form), life.gear_value(gid, store), Prices.tag(life, gid, store, true)], func():
				life.sell_gear(gid, store)
				life.autosave()
				_refresh()
				_open_store(store, only))
	if store == "peddler":
		_text("The peddler has carried his goods all the way out here, so everything is dearer than in the city, and he pays less for your materials.", 19, Color(0.24, 0.18, 0.13))
	elif store != "sect" and life.has_sect_store() and only in ["", "pills"]:
		_text("The Treasure Pavilion sells most of this cheaper, plus the sect-only Layer-Crossing Pill.", 19, Color(0.24, 0.18, 0.13))
	_btn("Close", _close_dialog)

## DESIGN/39 F: pills and talismans you made yourself.
func _sell_own(store: String, only: String) -> void:
	if store == "sect" or store == "peddler" or not Craft.CRAFTS.any(func(x): return Craft.knows_craft(c, x)):
		return
	var mine := []
	for bag in [c.items, c.combat_items]:
		for id in bag:
			if int(bag[id]) > 0 and Goods.offer(life, id) > 0 and (only == "" or only == Town.shelf(id)):
				mine.append([id, int(bag[id])])
	if mine.is_empty():
		return
	_text("Sell pills and talismans:", 20)
	var g := _grid()
	for x in mine:
		var id: String = x[0]
		var halo := Craft.fine(c, id) > 0
		var nm := Craft.thing_name(id)
		Ui.with_icon(_btn("Sell %s%s — %d spirit stones (you have %d)" % [nm, " with a halo" if halo else "", Goods.offer(life, id, halo), int(x[1])], func():
			Goods.sell(life, id)
			life.autosave()
			_refresh()
			_open_store(store, only), g), id)

## DESIGN/28 b: the Merchants' Guild writes up everything that does not cost what it always costs.
func _price_board() -> void:
	_text("Price board of the guild:", 22)
	var bd := Prices.board(life)
	if bd.is_empty():
		_text("Everything costs what it always costs.", 20, Color(0.24, 0.18, 0.13))
	for b in bd:
		_text("%s\n%s." % [b[0], " · ".join(b[1])], 20, Color(0.24, 0.18, 0.13))

# --- M1b: rooms, tavern, rest, journal, settings, travel, events
func _open_rooms() -> void:
	_open_dialog("Quiet Rooms · Wanbao City")
	_text("A sealed room above the Grand Market with a small spirit-gathering formation: Qi %.1f, and nobody disturbs you. %d spirit stones a month." % [WorldMap.ROOM_QI, WorldMap.ROOM_RENT], 21)
	var cv: Dictionary = c.caves.get("wanbao_city", {})
	if String(cv.get("kind", "")) == "rent" and c.day < float(cv.until):
		_text("Your room is paid until %s." % Life.date_text(float(cv.until)), 20, Color(0.2, 0.35, 0.2))
	for m in [1, 3, 6, 12]:
		var cost: int = WorldMap.ROOM_RENT * m
		var b := _btn("Rent %d month%s — %d spirit stones" % [m, "" if m == 1 else "s", cost], func():
			if life.rent_room(m):
				life.autosave()
				_close_dialog())
		b.disabled = c.spirit_stones < cost
	_btn("Close", _close_dialog)

# --- L1.7–L1.10: the town picture and its menus (looking around and talking cost no time)
func _town_action(what: String) -> void:
	match what:
		"hub": _open_cultivate()
		"people":
			if Town.has(c.location):
				_open_folk()
			else:
				_open_souls()
		"character": _open_character()
		"journal": _open_journal()
		"techniques": _open_character("Techniques")
		"tasks": _open_tasks()
		"settings": _open_settings()
		"map": _to_map()
		"menu": _to_menu()

func _town_spot(id: String) -> void:
	if town.wild:
		if id == "back":
			_walk(false)
		elif id == "boars":
			_open_boars()
		return
	at_place = id
	town.district = Town.district_of(c.location, id)   # a click in a list can lead to another district
	if Town.closed(life, id):
		_open_dialog(Town.place_name(c.location, id))
		_text("Only black beams and wet ash are left. A board is nailed over the door. The people hope to open again within the year.")
		_btn("Leave", _close_dialog)
		return
	if FrontierMenus.open(self, id):   # DESIGN/41: Hunters' Camp, Cloudmist Town, Puppet Village
		return
	if SectMenus.open(self, id):   # DESIGN/41: the three sects
		return
	match id:
		"shop": _open_store(String(life.here().services.market))
		"store": _open_store("qinghe", "goods")
		"smith": _open_store("qinghe", "gear")
		"pills": _open_store("qinghe", "pills")
		"guild": _open_store("qinghe", "mats")
		"tavern": _town_tavern()
		"clinic": _town_clinic()
		"home", "homes", "huts": _town_home(id)
		"gate", "ferry", "quay": _town_road(id)
		"inn": _town_inn()
		"moon": _town_moon()
		"auction", "lord": _town_hall(id)

func _walk(wild: bool) -> void:
	at_place = ""
	town.wild = wild
	_close_dialog()

## The host large, everybody else at this place as a small portrait with a name. Click = talk.
func _show_side(p: Dictionary, others: bool) -> void:
	for ch in side_box.get_children():
		side_box.remove_child(ch)
		ch.queue_free()
	side.visible = not p.is_empty()
	if p.is_empty():
		return
	var pic := PersonPortrait.new()
	pic.custom_minimum_size = Vector2(SIDE_W - 14, 400)
	pic.show_person(p.look, Town.age(life, p), Town.LIFESPAN, Town.robe(p))
	pic.feel(_town_mood(p), true)
	side_face = pic
	side_box.add_child(pic)
	var nm := Ui.label(p.name, 28)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side_box.add_child(nm)
	var jb := Ui.label("%s, %d" % [Town.job(p), floori(Town.age(life, p))], 18, Color(0.3, 0.24, 0.18))
	jb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	side_box.add_child(jb)
	if not others:
		return
	var marks := Wishes.marks(life)
	var tb := _btn({"wish": "Talk (has a small wish)", "mine": "Talk (waits for you)"}.get(marks.get(p.role, ""), "Talk"), func(): _open_talk(p), side_box)
	tb.name = "talk_" + String(p.role)
	var rest := Town.at(life, at_place).filter(func(q): return q.role != p.role)
	if at_place == "home" or rest.is_empty():   # the homes' menu lists everybody itself
		return
	side_box.add_child(Ui.label("Also here", 22, Color(0.4, 0.12, 0.07)))
	for q in rest:
		_person_row(q, side_box, q.name, marks.get(q.role, ""))

## What a face in the town says before a word is spoken: danger first, then your name, then their nature.
func _town_mood(p: Dictionary) -> String:
	if CityLaw.cold(life, p):
		return "fear" if p.trait in ["kind", "shy", "merry"] else "cold"
	if World.burned(life, c.location):
		return "sad"
	if World.tide_active(life) or World.raid_active(life):
		return "fear" if p.trait != "gruff" else "resolve"
	if Wishes.friend(life, p) > 0:
		return "warm"
	return Mood.OF_TRAIT.get(p.trait, "calm")

## One person of a list: small portrait and name.
func _person_row(p: Dictionary, parent: Control, text: String, mark := "") -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row)
	var pic := PersonPortrait.new()
	pic.custom_minimum_size = Vector2(70, 100)
	pic.show_person(p.look, Town.age(life, p), Town.LIFESPAN, Town.robe(p), true)
	pic.feel(_town_mood(p), true)
	var frame := PanelContainer.new()
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color(0.72, 0.76, 0.7)
	fs.border_color = Color(0.3, 0.16, 0.1)
	fs.set_border_width_all(3)
	fs.set_content_margin_all(3)
	frame.add_theme_stylebox_override("panel", fs)
	frame.add_child(pic)
	row.add_child(frame)
	if mark != "":
		frame.add_child(_wish_mark(mark))
	var b := _btn(text, func(): _open_talk(p), row)
	b.name = "talk_" + String(p.role)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER

## The small mark of somebody with a wish: red "!" = has one, gold "!" = waits for you.
func _wish_mark(kind: String) -> Label:
	var m := Ui.label("!", 17, Color(1, 0.96, 0.86) if kind == "wish" else Color(0.2, 0.08, 0.03))
	m.name = "mark"
	var d := Ui.fs(17) * 1.4
	m.custom_minimum_size = Vector2(d, d)
	m.size_flags_horizontal = Control.SIZE_SHRINK_END
	m.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	m.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.72, 0.13, 0.08) if kind == "wish" else Color(0.95, 0.75, 0.25)
	s.border_color = Color(0.2, 0.08, 0.05)
	s.set_border_width_all(2)
	s.set_corner_radius_all(int(d))
	m.add_theme_stylebox_override("normal", s)
	return m

func _folk_grid(people: Array, with_place: bool) -> void:
	var g := _grid()
	var marks := Wishes.marks(life)
	for p in people:
		var line := "%s, %d · %s" % [p.name, floori(Town.age(life, p)), Town.job(p)]
		if with_place:
			line = "%s, %d\n%s · %s" % [p.name, floori(Town.age(life, p)), Town.job(p), Town.place_name(c.location, Town.place_of(life, p)).get_slice(" (", 0)]
		_person_row(p, g, line, marks.get(p.role, ""))

func _open_folk() -> void:
	if Town.roles(c.location).is_empty():   # a sect: the twelve and the living souls
		SectMenus.people(self)
		return
	at_place = ""
	_open_dialog("People of %s: where they are today" % life.here().get("name", ""))
	var name_here := BondsText.known_as(life, c.location)
	if name_here != "":
		_text(name_here, 21, Color(0.24, 0.13, 0.38))
	var marks := Wishes.marks(life)
	if not marks.is_empty():
		_text("Small wishes this month", 26, Color(0.4, 0.12, 0.07))
		_folk_grid(Town.folk(life, c.location).filter(func(p): return marks.has(p.role)), true)
	var ds := Town.districts(c.location)
	for id in (ds if not ds.is_empty() else [""]):   # a city's list goes by where people are today
		if id != "":
			_text(Town.view(c.location, id).name, 26, Color(0.4, 0.12, 0.07))
		_folk_grid(Town.folk(life, c.location).filter(func(p): return not marks.has(p.role) and Town.district_of(c.location, Town.place_of(life, p)) == id), true)
	if not Souls.here(life).is_empty():
		_btn("Cultivators in town today (%d)" % Souls.here(life).size(), _open_souls)
	_btn("Close", _close_dialog)

# --- DESIGN/34: the cultivators of the world
func _open_souls() -> void:
	at_place = ""
	_open_dialog("Cultivators at %s today" % life.here().get("name", ""))
	var name_here := BondsText.known_as(life, c.location)
	if name_here != "":
		_text(name_here, 21, Color(0.24, 0.13, 0.38))
	var many := Crowd.words(life, c.location)
	if many != "":
		_text(many, 21, Color(0.24, 0.18, 0.13))
	var g := _grid()
	for p in Souls.here(life):
		_soul_row(p, g, "%s, %d\n%s" % [p.name if float(p.met) >= 0.0 else "A stranger", floori(Souls.age(p, c.day)), Souls.shown(p)])
	if not Afar.known(life).is_empty():
		_btn("Everybody you know: letters, couriers, prices on heads", _open_known)
	if Crowd.can_speak(life):   # DESIGN/38 §3
		var w := ceili(Crowd.waits(life))
		var b := _btn("Speak to somebody in the crowd%s" % ("" if w <= 0 else "  (again in %d day%s)" % [w, "" if w == 1 else "s"]), func():
			var p := Crowd.stranger(life)
			if not p.is_empty():
				_open_soul(p))
		b.name = "crowd"
		b.disabled = w > 0
	_btn("Close", _close_dialog)

func _soul_row(p: Dictionary, parent: Control, text: String, go := Callable()) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(row)
	var pic := PersonPortrait.new()
	pic.show_layers(Souls.layers(life, p), true)
	pic.feel(SoulsText.face(life, p), true)
	var fr := PersonPortrait.framed(pic, Vector2(94, 138))
	fr.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # every picture has the same size, however long the text beside it
	row.add_child(fr)
	var b := _btn(text, go if go.is_valid() else func(): _open_soul(p), row)
	b.add_theme_font_size_override("font_size", Ui.fs(20))
	b.name = "soul_" + String(p.id)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER

func _show_soul_side(p: Dictionary, moods: Array) -> void:
	for ch in side_box.get_children():
		side_box.remove_child(ch)
		ch.queue_free()
	side.visible = true
	var pic := PersonPortrait.new()
	pic.custom_minimum_size = Vector2(SIDE_W - 14, 400)
	pic.show_layers(Souls.layers(life, p))
	pic.feel_all(moods)
	side_box.add_child(pic)
	for row in [[p.name, 28, Color(0.15, 0.1, 0.08)], [Souls.title(p), 18, Color(0.3, 0.24, 0.18)], ["%s · age %d" % [Souls.shown(p), floori(Souls.age(p, c.day))], 18, Color(0.3, 0.24, 0.18)],
			["Nature: %s" % String(People.WORD[Souls.leaning(p)]).to_lower(), 18, Color(0.24, 0.13, 0.38)]] + ([] if Craft.craft_of(p) == "" else [[Craft.grade_name(Craft.craft_of(p), Craft.level_of(p, c.day)), 18, Color(0.3, 0.24, 0.18)]]):
		var lb := Ui.label(row[0], row[1], row[2])
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lb.custom_minimum_size = Vector2(SIDE_W - 14, 0)
		side_box.add_child(lb)

func _open_soul(p: Dictionary) -> void:
	var said := Souls.meet(life, p)
	_open_dialog(p.name)
	_show_soul_side(p, [SoulsText.face(life, p)] + said.map(func(t): return Mood.of_words(String(t), SoulsText.face(life, p))) + [SoulsText.face(life, p)])
	for t in said:
		_text(String(t), 24)
	var th := Bonds.opinion(life, p)
	_text("What %s thinks of you: %s (%s)%s" % [p.name, People.attitude(th).to_lower(), Cultivation.signed(roundi(th)), "" if Bonds.grudge(p, "me", c.day) == 0 else " · %s" % Bonds.LEVEL[Bonds.grudge(p, "me", c.day)]], 21, Color(0.24, 0.13, 0.38))
	var hw: String = {"spark": "Something is in the air between you.", "court": "%s looks up whenever you come in." % p.name, "lover": "You are lovers.", "spouse": "You are Dao companions."}.get(Love.stage(life, p), "")
	var kw := Kin.word(life, p.id, "me")
	if kw != "":
		hw = "%s is your %s." % [p.name, kw]
	if hw != "":
		_text(hw, 22, Color(0.45, 0.1, 0.18))
	_soul_actions(p)
	var mem: Array = p.get("mem", []).filter(func(m): return m[2] == "me")
	for m in mem.slice(-4):
		_text("%s: %s" % [Life.date_text(float(m[0])).get_slice(", day", 0), m[4]], 19, Color(0.24, 0.18, 0.13))
	var ties := []
	for who in (p.get("ties", {}) as Dictionary):
		if who != "me" and not Souls.get_soul(life, who).is_empty():
			ties.append("%s (%s)" % [Bonds.name_of(life, who), Bonds.TIE[p.ties[who]]])
	if not ties.is_empty():
		_text("Ties: %s" % ", ".join(ties), 19, Color(0.24, 0.18, 0.13))
	var story := SoulsText.life(p, c.day)
	if not story.is_empty():
		_text("What people tell about %s" % p.name, 24, Color(0.4, 0.12, 0.07))
		for t in story.slice(-7):
			_text(String(t), 20)
	life.autosave()
	_btn("Back", _open_souls)

# --- DESIGN/40 §6: people who are far away
func _open_known() -> void:
	at_place = ""
	_open_dialog("Everybody you know")
	var g := _grid()
	for p in Afar.known(life).slice(0, 60):
		_soul_row(p, g, "%s\n%s · at %s" % [p.name, People.attitude(Bonds.opinion(life, p)), WorldMap.loc(p.loc).get("name", "")], func(): _open_afar(p))
	_btn("Back", _open_souls)
	_btn("Close", _close_dialog)

func _open_afar(p: Dictionary, said := "") -> void:
	if p.loc == c.location and not Souls.hidden(life, p):
		_open_soul(p)
		return
	_open_dialog(p.name)
	_show_soul_side(p, [SoulsText.face(life, p)])
	_text("%s is at %s, %d days from here. %s" % [p.name, WorldMap.loc(p.loc).get("name", ""), Afar.days(life, p), SoulsText.GOAL_TEXT[p.goal.id]], 22)
	if said != "":
		_text(said, 23, Color(0.24, 0.13, 0.38))
	var g := _grid()
	var act := func(label: String, cb: Callable, block := "") -> void:
		var b := _btn(label + ("  (%s)" % block if block != "" else ""), func():
			var t: Variant = cb.call()
			life.autosave()
			_refresh()
			_open_afar(p, t if t is String else ""), g)
		b.disabled = block != ""
	act.call("Write a letter", func(): return Afar.letter(life, p), Afar.letter_block(life, p))
	var n := Bonds.gift_size(p) * 2 + 5
	act.call("Send a gift by courier (%d spirit stones)" % n, func(): return Afar.send(life, p), "" if c.spirit_stones >= n else "not enough")
	if Afar.sponsored(life, p):
		act.call("Stop the monthly sum", func():
			Afar.sponsor(life, p, false)
			return "The steward crosses out a line.")
	elif int(p.realm) <= 2 and Bonds.opinion(life, p) >= 10.0:
		act.call("Pay for the cultivation (%d spirit stones a month)" % Afar.sponsor_size(p), func():
			Afar.sponsor(life, p, true)
			return "From now on a small bag will arrive on the first day of every month.")
	var hp := Afar.head_price(p)
	act.call("Put a price on this head (%d spirit stones)" % hp, func():
		return "The clerk in Wanbao does not even look up. He writes down the name, blows on the ink and says, \"It may take some time.\"" if Afar.put_price(life, p) else "", "already done" if Afar.has_price(life, p) else "not enough" if c.spirit_stones < hp else "")
	_btn("Back", _open_known)

## DESIGN/35 §6: what you can do. Everything is remembered, by them and by those who see it.
func _soul_actions(p: Dictionary) -> void:
	var g := _grid()
	var again := func(said: String) -> void:
		var how := Bonds.opinion(life, p)
		_open_dialog(p.name)
		_show_soul_side(p, [Mood.of_words(said, "smile" if how >= 0.0 else "angry"), SoulsText.face(life, p)])
		_text(said, 24)
		life.autosave()
		_btn("Go on", func(): _open_soul(p))
		_btn("Leave", _close_dialog)
	var act := func(label: String, cb: Callable, block := "") -> void:
		var b := _btn(label + ("  (%s)" % block if block != "" else ""), cb, g)
		b.disabled = block != ""
	var n := Bonds.gift_size(p)
	act.call("Give %d spirit stones" % n, func(): again.call(Bonds.give(life, p)), "" if c.spirit_stones >= n else "not enough")
	if float(p.inj) > 0.0:
		act.call("Heal the wound (Meridian Healing Pill)", func(): again.call(Bonds.heal(life, p)), "" if int(c.items.get("healing_pill", 0)) > 0 else "you have none")
	var wait := ceili(30.0 - (c.day - float(p.get("spar_day", -1000.0))))
	act.call("Cross swords as friends", func():
		life.world["soul_foe"] = p.id
		_start_fight("event:soul_spar"), "you are injured" if c.injury_days > 0.0 else "wounded" if float(p.inj) > 0.0 else "in %d days" % wait if wait > 0 else "")
	act.call("Ask for news", func(): again.call(_soul_news(p)))
	_love_actions(p, act, again)
	if OwnSect.at_seat(life) and p.sect == OwnSect.lead(life):   # DESIGN/42 §3: one of your own disciples
		act.call("Teach for a month", func():
			var said := OwnSect.teach(life, p)
			_refresh()
			again.call(said), OwnSect.teach_block(life, p))
		for tk in OwnSect.TASKS:
			act.call("Send: %s (%d months)" % [OwnSect.TASKS[tk][0].to_lower(), OwnSect.TASKS[tk][1]], func(): again.call(OwnSect.send(life, p, tk)), "wounded" if float(p.inj) > 0.0 else "")
		act.call("Praise before everybody", func(): again.call(OwnSect.judge(life, p, true)), "" if c.day - float(p.get("judged", -1000.0)) >= 60.0 else "not so soon")
		act.call("Punish before everybody", func(): again.call(OwnSect.judge(life, p, false)))
		if p.rank != "elder":
			act.call("Raise in rank", func(): again.call(OwnSect.promote(life, p)), "a Golden Core or years of service" if p.rank == "inner" and int(p.realm) < 3 and Souls.age(p, c.day) < 60.0 else "")
		act.call("Drive out of the sect", func(): again.call(OwnSect.expel(life, p)))
	# DESIGN/39: beside you, needs, recipes
	if Party.has(life, p.id):
		act.call("Send home", func():
			Party.leave(life, p.id)
			again.call("\"Until next time, then.\" %s lifts a hand and walks away without turning around." % p.name))
	elif Bonds.opinion(life, p) >= 25.0 or String((p.get("ties", {}) as Dictionary).get("me", "")) in ["sworn", "disciple"]:
		act.call("Travel and fight beside me", func(): again.call(Party.join(life, p)), Party.blocked(life, p))
	var need := Craft.need_of(life, p)
	if not need.is_empty():
		act.call("Sell a %s for %d spirit stones" % [Cultivation.HUB_ITEMS[need.id].name, int(need.pay)], func(): again.call(Craft.sell_to(life, p)), "" if int(c.items.get(need.id, 0)) > 0 else "you have none")
	var tr := Craft.can_teach(life, p)
	if tr != "":
		var tn := Craft.teach_price(life, p, tr)
		var tname := Craft.out_name(tr, c.form)
		act.call("Learn a recipe: %s%s" % [tname, "" if tn == 0 else " (%d spirit stones)" % tn], func(): again.call(Craft.ask(life, p, tr)), "you are not close enough" if Bonds.opinion(life, p) < 35.0 else "not enough" if c.spirit_stones < tn else "")
		act.call("Steal the recipe: %s (%d%%)" % [tname, roundi(Craft.steal_chance(life, p, tr) * 100.0)], func(): again.call(Craft.steal(life, p, tr)), "the door is watched" if c.day - float(p.get("watch", -1000.0)) < 180.0 else "")
	if Bonds.grudge(p, "me", c.day) > 0:
		act.call("Make peace (%d spirit stones)" % Bonds.peace_cost(p), func(): again.call(Bonds.make_peace(life, p)), "" if c.spirit_stones >= Bonds.peace_cost(p) else "not enough")
	act.call("Mock", func(): again.call(Bonds.mock(life, p)))

## DESIGN/40 §2: only for two adults who are not related and not bound in another way (Love.open asks Kin.can_love).
func _love_actions(p: Dictionary, act: Callable, again: Callable) -> void:
	if not Love.open(life, p):
		return
	var play := func(ev: String, other := "") -> void:
		_close_dialog()
		_play_event(Arcs.start(life, ev, p.id, other))
	var st := Love.stage(life, p)
	if st != "" or Bonds.opinion(life, p) >= 25.0:
		act.call("Spend a day together", func():
			var w := Love.walk(life, p)
			_refresh()
			if not c.alive:
				_death_screen()
			elif w.ev != "" and Director.index().has(w.ev):
				play.call(w.ev)
			else:
				again.call(w.text), Love.walk_block(life, p))
	if st == "":
		return
	var pc := Love.present_cost(p)
	act.call("Give a piece of jade (%d spirit stones)" % pc, func(): again.call(Love.present(life, p)), "" if c.spirit_stones >= pc else "not enough")
	if st in ["spark", "court"]:
		act.call("Say what you feel", func():
			play.call({"yes": "love_word", "wait": "love_wait", "no": "love_no"}[Love.answer(life, p)]), Love.speak_block(life, p))
		return
	act.call("Cultivate together (30 days)", func():
		var got := Love.together(life, p)
		_refresh()
		if not c.alive:
			_death_screen()
			return
		again.call("%s\n\n+%d cultivation base (%d%% more than alone)." % [got.text, roundi(got.gain), roundi(float(got.bonus) * 100.0)]))
	GameSettings.load_once()
	if GameSettings.adult:
		var nw := ceili(float(p.get("night_day", -1000.0)) + 15.0 - c.day)
		act.call("Spend the night together (18+)", func(): play.call("love_night" if not p.has("night_day") else "love_night_2"), "in %d days" % nw if nw > 0 else "")
	if st == "lover":
		act.call("Ask for the vow of Dao companions", func(): play.call("love_wedding"), Love.vow_block(life, p))
	elif String(p.get("wish", "")) == "yes":
		act.call("Children: %s" % ("we hope for one" if life.world.get("wants_child", false) else "not now"), func():
			life.world["wants_child"] = not life.world.get("wants_child", false)
			_open_soul(p))
	act.call("Part ways", func(): play.call("love_part"))

## A rumour that is known here, or something from the world, told by this person.
func _soul_news(p: Dictionary) -> String:
	if Bonds.opinion(life, p) < -25.0:
		return "\"From me you will hear nothing,\" says %s, and turns away." % p.name
	var all := Deeds.heard(life, c.location, 8)
	if all.is_empty():
		return "\"Nothing happens here,\" says %s, and shrugs. \"Be glad about it.\"" % p.name
	var e: Dictionary = all[absi(hash("%s|%d" % [p.id, floori(c.day / 4.0)])) % all.size()]
	var way := Deeds.way(e, c.location)
	return "%s lowers the voice. \"Have you heard? %s\"%s" % [p.name, BondsText.rumour(life, e, c.location), "\n\nThe story has come here by way of %s." % ", ".join(way.slice(0, -1)) if way.size() > 1 else ""]


# --- DESIGN/37: contests, sects, rankings
func _open_contest() -> void:
	var d := Contest.data(life)
	at_place = ""
	_open_dialog(Contest._cap(Contest.title(d)))
	if d.is_empty():
		_btn("Close", _close_dialog)
		return
	var log: Array = d.log
	if d.done:
		_text("The last fight is over. The winner is %s." % ("you! The whole mountain calls your name" if d.winner == "me" else Bonds.name_of(life, d.winner)), 24, Color(0.4, 0.12, 0.07))
	elif not d.me:
		_text("%d fighters have written their names on the board. The crowd presses against the ropes, and the elders have already taken their seats." % (d.field as Array).size(), 22)
		_text("Four rounds, and only one remains. The fights are friendly, but everybody will see who wins." if d.kind == "grand" else "The best under sixty from the whole continent stand in one ring. Whoever wins here is known in every town.", 22)
	elif String(d.foe) != "":
		var p := Souls.get_soul(life, d.foe)
		_text("Round %d. The lot has given you %s, %s, %d years old." % [int(d.round) + 1, p.name, Souls.shown(p), floori(Souls.age(p, c.day))], 24, Color(0.4, 0.12, 0.07))
		_text(SoulsText.challenge(p, life), 22)
		_show_soul_side(p, [SoulsText.face(life, p), "resolve" if int(p.realm) <= c.realm else "proud"])
	for i in range(maxi(0, log.size() - 8), log.size()):
		_text("Round %d: %s against %s. %s won." % [int(log[i][3]) + 1, _cname(log[i][0]), _cname(log[i][1]), Contest._cap(_cname(log[i][2]))], 18, Color(0.24, 0.18, 0.13))
	var g := _grid()
	for id in (d.field if (d.left as Array).is_empty() else d.left):
		if id != "me":
			var q := Souls.get_soul(life, id)
			if not q.is_empty():
				_soul_row(q, g, "%s\n%s" % [q.name, Cultivation.realm_label(int(q.realm), int(q.layer))])
	var why := Contest.blocked(life)
	if not d.done:
		if not d.me:
			var b := _btn("Write your name on the board%s" % ("" if why == "" else "  (%s)" % why), func():
				Contest.enter(life)
				life.autosave()
				_open_contest())
			b.disabled = why != ""
		elif String(d.foe) != "":
			var b := _btn("Step into the ring%s" % ("" if why == "" else "  (%s)" % why), func():
				life.world["soul_foe"] = d.foe
				_start_fight("event:soul_spar"))
			b.disabled = why != ""
	_btn("Close", _close_dialog)

func _cname(id: String) -> String:
	return "you" if id == "me" else Bonds.name_of(life, id)

func _open_sect() -> void:
	at_place = ""
	var sect: String = Souls.SECTS.find_key(c.location)
	var s: Dictionary = Sects.state(life)[sect]
	_open_dialog("The %s today" % sect)
	_text("Head of the sect: %s." % Sects.head_name(life, sect), 24, Color(0.4, 0.12, 0.07))
	_text({"rich": "The treasury is full. The allowance is a quarter higher, and the gates stand wide open for new disciples.", "poor": "The treasury is nearly empty. Everybody receives only half of the allowance, and some have already packed their things.",
		"steady": "The treasury holds enough for the months to come."}[Sects.mood(life, sect)], 21)
	var nm := float(s.name)
	_text("Its name in the world: %s." % ("shining" if nm > 45.0 else "good" if nm > 12.0 else "modest" if nm > -12.0 else "dark" if nm > -45.0 else "feared and hated"), 21)
	var f := Sects.factions(life, sect)
	if float(s.quarrel) > c.day:
		_text("The elders are quarrelling, and the whole mountain feels it.", 21, Color(0.5, 0.1, 0.05))
	for k in ["old", "new"]:
		var lead: Dictionary = f[k].lead
		if not lead.is_empty():
			_text("%s: led by %s, with %d elder%s and inner disciples behind %s%s." % [Contest._cap(Sects.WAY[k]), lead.name, int(f[k].n), "s" if int(f[k].n) != 1 else "", "her" if lead.g == "female" else "him", ". It rules the sect" if s.way == k else ""], 21, Color(0.24, 0.13, 0.38))
	if sect == c.sect and OwnSect.may_run(life):   # DESIGN/42 §1
		var on: bool = life.world.get("wants_seat", false)
		_btn("When the seat becomes free, my name shall be on the list: %s" % ("yes" if on else "no"), func():
			life.world["wants_seat"] = not on
			_open_sect())
		var no := OwnSect.challenge_block(life)
		var cb := _btn("Challenge the head of the sect before everybody%s" % ("" if no == "" else "  (%s)" % no), func():
			life.world["seat_fight"] = true
			life.world["soul_foe"] = String(s.head)
			_start_fight("event:soul_duel"))
		cb.disabled = no != ""
	_text("Its people", 26, Color(0.4, 0.12, 0.07))
	var g := _grid()
	var them := Sects.members(life, sect)
	them.sort_custom(func(a, b): return Souls.power(a) > Souls.power(b))
	for p in them:
		_soul_row(p, g, "%s\n%s, %s" % [p.name, String(Cultivation.RANKS.get(p.rank, "elder")), Souls.shown(p)])
	_btn("Close", _close_dialog)

## DESIGN/42 §1: a name, a motto, and the first people who follow you.
func _open_found() -> void:
	at_place = ""
	_open_dialog("Found a sect 开宗立派")
	_text("You stand on %s. Behind you are those who would follow you, and before you there is nothing yet but wind." % OwnSect.SEATS[c.location], 24)
	var them := OwnSect.followers(life)
	_text("They would come: %s." % (", ".join(them.map(func(p): return p.name)) if not them.is_empty() else "nobody yet"), 21, Color(0.24, 0.13, 0.38))
	var no := OwnSect.found_block(life)
	if no != "":
		_text("Not yet: %s. A founder needs a Golden Core, %d spirit stones, and at least two people who follow (disciples, sworn siblings, loves, grown children, close friends)." % [no, OwnSect.COST], 21, Color(0.5, 0.1, 0.05))
		_btn("Close", _close_dialog)
		return
	var ed := LineEdit.new()
	ed.max_length = 24
	ed.placeholder_text = "The name, for example: Azure Cloud"
	ed.custom_minimum_size = Vector2(DIALOG_W, 58)
	ed.add_theme_font_size_override("font_size", Ui.fs(24))
	ed.name = "sect_name"
	dialog_box.add_child(ed)
	_text("The words over the gate:", 21)
	var pick := [0]
	var g := _grid()
	for i in OwnSect.MOTTOS.size():
		var mb := _btn("\"%s\"" % OwnSect.MOTTOS[i], func():
			pick[0] = i
			for ch in g.get_children():
				ch.modulate = Color(1, 1, 1) if ch.get_index() == i else Color(0.72, 0.72, 0.72), g)
		mb.modulate = Color(1, 1, 1) if i == 0 else Color(0.72, 0.72, 0.72)
	_btn("Speak the name aloud (%d spirit stones)" % OwnSect.COST, func():
		var bad := OwnSect.name_block(life, ed.text)
		if bad != "":
			ed.text = ""
			ed.placeholder_text = bad
			return
		if OwnSect.found(life, ed.text, OwnSect.MOTTOS[pick[0]]):
			life.autosave()
			_refresh()
			_message("The %s" % OwnSect.lead(life), ["You speak the name against the wind, and for a moment it seems that nobody has heard it. Then somebody behind you kneels down in the snow, and then the next one. \"We greet the founder!\" It is only a handful of voices. In a hundred years people will claim that it was thousands."])).name = "found"
	_btn("Close", _close_dialog)

func _open_rankings() -> void:
	at_place = ""
	_open_dialog("The Heavenly Rankings 天榜")
	_text("The strongest under sixty", 26, Color(0.4, 0.12, 0.07))
	for x in Sects.geniuses(life):
		_text("%d.  %s, %d · %s · %s" % [x.place, "You" if x.me else x.name, x.age, x.realm, x.sect if x.sect != "" else "no sect"], 20, Color(0.45, 0.1, 0.05) if x.me else Color(0.15, 0.1, 0.08))
	_text("The three sects", 26, Color(0.4, 0.12, 0.07))
	var ss := Sects.BASE.keys()
	ss.sort_custom(func(a, b): return Sects.strength(life, a) > Sects.strength(life, b))
	for i in ss.size():
		_text("%d.  %s · %d people of its own · head: %s" % [i + 1, ss[i], Sects.members(life, ss[i]).size(), Sects.head_name(life, ss[i])], 20)
	_btn("Close", _close_dialog)

## What the world did while you sat behind a closed door: the five weightiest things, the rest on request.
func _open_recap(since: float) -> void:
	at_place = ""
	_open_dialog("What happened in the world")
	for n in Souls.recap(life, since, 5.0).slice(0, 40):
		_text("%s: %s" % [Life.date_text(float(n[0])).get_slice(", day", 0), n[2]], 20)
	_btn("Close", _close_dialog)

## F9: everybody, with goal and reason (for testing, and nice to read).
func _open_world_page() -> void:
	at_place = ""
	_open_dialog("Everybody in the world")
	var all := Souls.living(life)
	all.sort_custom(func(a, b): return Souls.power(a) > Souls.power(b))
	var count := {}
	for p in all:
		count[int(p.realm)] = int(count.get(int(p.realm), 0)) + 1
	_text("%d cultivators live (%s). Deaths since your story began: %d." % [all.size(), ", ".join(count.keys().map(func(k): return "%s %d" % [Cultivation.REALMS[k], count[k]])), int(Souls.state(life).dead)], 22, Color(0.4, 0.12, 0.07))
	for p in all:
		_text("%s, %d · %s · %s · at %s · %s %s" % [p.name, floori(Souls.age(p, c.day)), Souls.shown(p), Souls.title(p), WorldMap.loc(p.loc).get("name", ""),
			SoulsText.GOAL_TEXT[p.goal.id], ("(%s)" % p.goal.why) if p.goal.why != "" else ""], 17)
	_btn("Write a snapshot of this life", func():
		_message("Snapshot", ["Written to %s" % life.snapshot()]))
	_btn("Close", _close_dialog)

func _open_talk(p: Dictionary) -> void:
	var from := at_place
	_open_dialog("%s · %s" % [p.name, Town.job(p)])
	_show_side(p, false)
	var base := _town_mood(p)
	var faces := []
	for ln in Town.talk(life, p):
		_text(String(ln), 24)
		faces.append(Mood.of_words(String(ln), base))
	if side_face:
		side_face.feel_all(faces + [base])
	_wish_talk(p, from)
	life.autosave()
	_btn("Back", func():
		if from == "":
			_open_folk()
		else:
			_town_spot(from))

## DESIGN/28 e: what somebody would like from you, or what you promised them.
func _wish_talk(p: Dictionary, from: String) -> void:
	var mark := String(Wishes.marks(life).get(p.role, ""))
	if mark == "":
		return
	var again := func():
		at_place = from
		_open_talk(p)
	if mark == "wish":
		var w := Wishes.offer_of(life, p.role)
		_text(Wishes.words(w), 24, Color(0.4, 0.12, 0.07))
		var b := _btn("Promise to %s" % Wishes.task(w), func():
			var ev := Wishes.take(life, p.role)
			life.autosave()
			if ev != "":
				_close_dialog()
				_play_event(ev)
			else:
				again.call())
		b.name = "promise"
		var m := Wishes.mine(life)
		if not m.is_empty():
			b.disabled = true
			_text("You have already given your word to %s. First keep that promise." % Wishes.person(life, m.role).name, 20, Color(0.24, 0.18, 0.13))
		return
	var mine := Wishes.mine(life)
	_text("You promised to %s. %s waits %d more days." % [Wishes.task(mine), p.name, ceili(float(mine.until) - life.c.day)], 22, Color(0.4, 0.12, 0.07))
	var g := _btn(Wishes.give_text(life), func():
		var ev := Wishes.event_of(mine)
		if ev != "":
			_close_dialog()
			_play_event(ev)
			return
		var got := Wishes.finish(life)
		life.autosave()
		_refresh()
		_message("%s · %s" % [p.name, Town.job(p)], [Wishes.THANKS[p.trait], got]))
	g.name = "keep"
	g.disabled = not Wishes.ready(life)
	_btn("Say that you cannot do it", func():
		Wishes.data(life).mine = {}
		again.call())

func _town_tavern() -> void:
	_open_dialog(Town.place_name(c.location, "tavern"))
	var city := c.location == "qinghe_city"
	_text(TownVoices.room(c.location, "tavern", "The largest tavern of Qinghe has two floors, and both are full. Merchants, boatmen and rogue cultivators drink here side by side. Whoever wants to hear news comes to this place first." if city else "The room is low and warm, and it smells of river fish and cheap wine. The boatmen look up when you enter. When they see that you are a cultivator, they quickly make room for you."), 21, Color(0.24, 0.18, 0.13))
	var b := _btn("Buy a jar of wine and listen — 3 spirit stones", _open_tavern)
	b.disabled = c.spirit_stones < 3
	if not "inn" in Town.places(c.location):   # in the city the inn has the beds
		_btn("Take a bed and rest", _open_rest)
	_btn("Leave", _close_dialog)

# --- DESIGN/28: Qinghe City
func _town_inn() -> void:
	_open_dialog(Town.place_name(c.location, "inn"))
	_text(TownVoices.room(c.location, "inn", "The inn is simple and clean. There are straw mats and a warm tiled stove, and all night long one can hear the river under the window."), 21, Color(0.24, 0.18, 0.13))
	_btn("Take a bed and rest", _open_rest)
	_btn("Leave", _close_dialog)

## The pleasure house: music, wine and gossip. Adults only; adult scenes come with romance (L6).
func _town_moon() -> void:
	_open_dialog(Town.place_name(c.location, "moon"))
	if c.age_years() < Town.MOON_AGE:
		_show_side({}, false)
		_text("Soft music comes from behind a silk curtain. The doorkeeper looks at your young face, shakes his head and does not move aside.")
		_text("\"Not before you are eighteen, young one. The moon will still be there.\"")
		_btn("Leave", _close_dialog)
		return
	_text("Lamps burn behind rose-coloured silk, and somebody is playing the zither. When you enter, the guests fall silent for a moment. Then the low voices go on.", 21, Color(0.24, 0.18, 0.13))
	var b := _btn("Wine, music and gossip (%d pieces of news) — %d spirit stones" % [Town.MOON_NEWS, Town.MOON_FEE], func(): _open_tavern(Town.MOON_FEE))
	b.disabled = c.spirit_stones < Town.MOON_FEE
	_btn("Leave", _close_dialog)

## The auction house and the city lord's hall.
func _town_hall(id: String) -> void:
	_open_dialog(Town.place_name(c.location, id))
	if id == "auction":
		_auction_hall()
		return
	else:
		_text("Red pillars carry the high roof of the hall, and guards stand on both sides of the door. On a long bench the petitioners wait in silence for their turn.", 21, Color(0.24, 0.18, 0.13))
		_text(CityLaw.standing(life), 22, Color(0.45, 0.12, 0.06) if CityLaw.level(life) > 0 else Color(0.15, 0.1, 0.08))
		_text("Work for the city:", 24)
		for j in CityLaw.JOBS:
			var wait := CityLaw.job_wait(life, j)
			var b := _btn(CityLaw.job_text(life, j) + ("" if wait == 0 else " (again in %d day%s)" % [wait, "" if wait == 1 else "s"]), func():
				var ev := CityLaw.job_start(life, j)
				_close_dialog()
				_play_event(ev))
			b.disabled = wait > 0
	_btn("Leave", _close_dialog)

## DESIGN/28 c: the auction house between two sales, and the door to the hall when the list hangs out.
func _auction_hall() -> void:
	var kept := Auction.collect(life)
	var days := Auction.days_left(life)
	var ph := Auction.phase(life)
	_text("Rows of chairs stand before a small stage, and all of them are empty. On a silk cushion lies a hammer of green jade. When it falls, a treasure changes its owner." if ph != "today" else "Only one chair is still free, and it is yours. Rich merchants and masked cultivators whisper to each other. On a silk cushion lies a hammer of green jade.", 21, Color(0.24, 0.18, 0.13))
	if kept > 0:
		_text("\"Your things found a buyer while you were away.\" The clerk counts out %d spirit stones." % kept, 21, Color(0.12, 0.33, 0.16))
		life.autosave()
	if ph == "":
		var wait := days - int(Auction.LIST_DAYS)
		_text("The next sale is in %d days. The list of goods hangs out ten days before, and until then nobody in this house will say a word about it." % days)
		_btn("Stay at the inn until the list hangs out (%d day%s)" % [wait, "" if wait == 1 else "s"], func():
			var ok := life.pass_time(float(wait))
			life.autosave()
			if not ok:
				_close_dialog()
				_death_screen()
				return
			_news()
			_town_hall("auction"))
	else:
		_text("The sale is today." if ph == "today" else "The next sale is in %d day%s, and the list of goods hangs by the door." % [days, "" if days == 1 else "s"])
		_btn("Go in: goods, bidders and your own finds", func():
			_close_dialog()
			auction_panel.open(life))
	_btn("Leave", _close_dialog)

func _town_clinic() -> void:
	_open_dialog("%s · %d spirit stones" % [Town.place_name(c.location, "clinic"), c.spirit_stones])
	var shelf := String(Town.data(c.location).clinic)
	_text(TownVoices.room(c.location, "clinic", "The room smells of bitter herbs, and bundles of roots hang from every beam. In the corner stands a clean, hard bed for the wounded."), 21, Color(0.24, 0.18, 0.13))
	if c.injury_days > 0.0:
		_text("You are injured: %d days left on your own." % ceili(c.injury_days), 22, Color(0.5, 0.1, 0.05))
		var stay := ceili(minf(Town.STAY, c.injury_days))
		var b := _btn("Be treated — %d spirit stones, %d day%s in bed, and you are healed" % [Town.fee(life), stay, "" if stay == 1 else "s"], func():
			if Town.heal(life):
				life.autosave()
				_close_dialog()
				if not c.alive:
					_death_screen()
					return
				_news())
		b.disabled = c.spirit_stones < Town.fee(life)
	else:
		_text("You are in good health.", 22)
	for id in ["healing_pill", "pill_vitality"]:
		var p := life.price(id, shelf)
		var nm: String = Cultivation.HUB_ITEMS[id].name if Cultivation.HUB_ITEMS.has(id) else _quick_name(id)
		var ib := _btn("Buy %s — %d spirit stones%s" % [nm, p, Prices.tag(life, id, shelf)], func():
			if life.buy(id, shelf):
				life.autosave()
				_refresh()
				_town_spot("clinic"))
		Ui.with_icon(ib, id)
		ib.disabled = c.spirit_stones < p
	_btn("Leave", _close_dialog)

func _town_home(id := "home") -> void:
	_open_dialog(Town.place_name(c.location, id))
	var cave := life.cave_here()
	if not cave.is_empty() and id == String(Town.data(c.location).own):
		_text("Your %s is here: small, dry, and yours." % life.dwelling(c.location), 21, Color(0.24, 0.18, 0.13))
		_btn("Seclude in your %s (Qi %.1f)" % [life.dwelling(c.location), life.density], func():
			at_place = ""
			_open_seclusion())
		_btn("Rest in your %s" % life.dwelling(c.location), _open_rest)
	var there := Town.at(life, id)
	_text("At home today:" if not there.is_empty() else TownVoices.room(c.location, "nobody", "Everybody is out today. A chicken watches you."), 22)
	_folk_grid(there, false)
	_btn("Leave", _close_dialog)

func _town_road(id: String) -> void:
	_open_dialog(Town.place_name(c.location, id))
	var seen := TownVoices.room(c.location, id)
	if seen != "":
		_text(seen, 21, Color(0.24, 0.18, 0.13))
		if id == "gate" and Town.data(c.location).has("wild"):
			_btn("Walk along %s" % String(Town.data(c.location).wild.name).to_lower(), func(): _walk(true))
	elif c.location == "qinghe_city":
		_text("The guards stop every cart, but they let people pass. The road goes to Willow Ferry, the Iron Tusk Hills and up to the Qingxu Sect." if id == "gate"
			else "The harbour smells of tar and fish. Great junks for Wanbao City lie beside small fishing boats, and porters run back and forth with heavy sacks.", 21, Color(0.24, 0.18, 0.13))
	elif id == "gate":
		_text("The road goes on to Qinghe City, two days away. A footpath leaves it for the woods.", 21, Color(0.24, 0.18, 0.13))
		_btn("Walk into the %s" % String(Town.data(c.location).wild.name).to_lower(), func(): _walk(true))
	else:
		_text("The ferry is waiting at its rope. On the other bank begins the road to Wanbao City.", 21, Color(0.24, 0.18, 0.13))
	_btn("Travel (world map)", _to_map)
	_btn("Stay here", _close_dialog)

func _open_boars() -> void:
	at_place = ""
	var hunt := Town.hunt(life)
	_open_dialog(hunt.title)
	if Town.boars_ready(life):
		_text(hunt.fresh)
		_btn("Follow the tracks and fight", func(): _start_fight(Town.hunt_boars(life)))
	else:
		_text(hunt.old)
	_btn("Leave them", _close_dialog)

func _open_tavern(fee := 3) -> void:
	_open_dialog("Tavern · %s" % life.here().get("name", "") if fee == 3 else Town.place_name(c.location, "moon"))
	if c.spirit_stones < fee:
		_text("You cannot even pay for a cup of the cheapest wine. The tavern keeper turns his back on you, and your face grows hot with shame.", 21)
		_btn("Leave", _close_dialog)
		return
	c.spirit_stones -= fee
	Sound.music("evening")
	Sound.ambience("crowd")
	_text("You buy a jar of wine (%d spirit stones) and listen." % fee, 21, Color(0.24, 0.18, 0.13))
	var heard := life.tavern_rumours(0 if fee == 3 else Town.MOON_NEWS)
	if heard.is_empty():
		_text("Nothing you haven't heard already.", 21)
	for h in heard:
		_text("· " + String(h), 21)
	for e in Deeds.heard(life, c.location, 2 if fee == 3 else 4):   # DESIGN/35: what is known here, true or not
		_text("· " + BondsText.rumour(life, e, c.location), 21)
	if World.tide_active(life):
		_text("Everyone talks about the Beast Tide on the Qinghe border.", 20, Color(0.5, 0.25, 0.05))
	var ev := Director.pick(life, "tavern")
	if ev != "":
		_btn("Something catches your attention…", func():
			_close_dialog()
			_play_event(ev))
	_btn("Leave", _close_dialog)
	life.autosave()

func _open_rest() -> void:
	_open_dialog("Rest")
	_text("Rest heals injuries; your cultivation keeps turning slowly (%d%% at a cave or room you hold, %d%% elsewhere)." % [roundi(Cultivation.PASSIVE_RATE * 100), roundi(Cultivation.ROAD_RATE * 100)], 21)
	if c.injury_days > 0.0:
		_text("Injured: %d days left." % ceili(c.injury_days), 21, Color(0.5, 0.1, 0.05))
	var opts := [["Rest 3 days", 3.0], ["Rest a month", 30.0]]
	if c.injury_days > 0.0:
		opts.append(["Rest until healed (%d days)" % ceili(c.injury_days), ceilf(c.injury_days)])
	for o in opts:
		var days: float = o[1]
		_btn(o[0], func():
			_close_dialog()
			var alive_after := life.pass_time(days)
			c.add_log("Rested %s." % _dur_text(days))
			life.autosave()
			_refresh()
			if not alive_after:
				_death_screen()
				return
			_news()
			_trigger("rest"))
	_btn("Cancel", _close_dialog)

func _open_journal() -> void:
	_open_dialog("Journal")
	_text("Rumours", 28)
	var rs: Array = life.world.get("rumours", [])
	if rs.is_empty():
		_text("You have not heard any news yet. People talk most freely in the taverns.", 20)
	for i in range(rs.size() - 1, maxi(-1, rs.size() - 13), -1):
		_text("· %s — %s" % [Life.date_text(float(rs[i][0])), rs[i][1]], 20)
	if World.tide_active(life):
		_text("Now: the Baishou Beast Tide floods the Qinghe border.", 21, Color(0.5, 0.25, 0.05))
	for ln in Auction.journal(life):
		_text("· " + String(ln), 20)
	if BountyHall.wanted(life):
		_text("· " + String(BountyHall.journal(life)[-1]), 20, Color(0.45, 0.12, 0.06))
	_btn(Tasks.label(life), _open_tasks)
	_text("Your Chronicle is in the character screen (C).", 19, Color(0.24, 0.18, 0.13))
	_btn("Your life so far, day by day", _open_log)
	_btn("The annals of the world", _open_annals)
	_btn("Close", _close_dialog)

func _open_log() -> void:
	_open_dialog("Your life so far")
	var box := RichTextLabel.new()
	box.custom_minimum_size = Vector2(DIALOG_W, 700)
	box.add_theme_font_size_override("normal_font_size", Ui.fs(19))
	box.add_theme_color_override("default_color", Color(0.15, 0.1, 0.08))
	box.scroll_following = true
	for e in c.log:
		box.append_text("[color=#4a3a28]%s[/color]\n  %s\n" % [Life.date_text(float(e[0])), e[1]])
	dialog_box.add_child(box)
	_btn("Back", _open_journal)

## Playtest 7, note 4: everything you have taken on, where it leads and how long you have.
func _open_tasks() -> void:
	at_place = ""
	_open_dialog("Tasks")
	var all := Tasks.list(life)
	if all.is_empty():
		_text("You have promised nothing to anybody. Tasks wait at the Mission Hall of a sect or at its gate, at the Bounty Hall in Wanbao City, and with the people of Qinghe City.", 20, Color(0.24, 0.18, 0.13))
	for t in all:
		_text(("✓ " if t.ready else "") + String(t.title), 25, Color(0.1, 0.35, 0.22) if t.ready else Color(0.4, 0.12, 0.07))
		_text(String(t.step), 21)
		var foot: Array = [t.who]
		if String(t.pay) != "":
			foot.append(t.pay)
		if int(t.days) >= 0:
			foot.append("%d day%s left" % [int(t.days), "" if int(t.days) == 1 else "s"])
		_text(" · ".join(foot), 19, Color(0.55, 0.12, 0.05) if int(t.days) >= 0 and int(t.days) <= 10 else Color(0.24, 0.18, 0.13))
		if String(t.place) != "" and String(t.place) != c.location:
			_btn("Show on the world map: %s" % WorldMap.loc(t.place).name, func():
				get_tree().root.set_meta("map_show", t.place)
				_to_map())
		elif String(t.place) == c.location:
			_text("It is here.", 19, Color(0.1, 0.35, 0.22))
	_text("Your own way", 28)
	for w in Tasks.way(life):
		_text("%s: %s" % [w[0], w[1]], 20)
	if c.sect != "":
		_text("Contribution: %d points (%s)" % [c.contribution, c.sect], 20, Color(0.24, 0.18, 0.13))
	_btn("Close", _close_dialog)

## DESIGN/36 (c.7): the world year by year, with a name for each year and a search.
func _open_annals(word := "") -> void:
	at_place = ""
	_open_dialog("The Annals of the World")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	dialog_box.add_child(row)
	var ed := LineEdit.new()
	ed.text = word
	ed.placeholder_text = "A name, a sect, a place"
	ed.custom_minimum_size = Vector2(520, 54)
	ed.add_theme_font_size_override("font_size", Ui.fs(20))
	ed.name = "search"
	ed.text_submitted.connect(func(t): _open_annals(t))
	row.add_child(ed)
	_btn("Search", func(): _open_annals(ed.text), row)
	if word != "":
		_btn("All", func(): _open_annals(), row)
	var years := Annals.years(life, word)
	if years.is_empty():
		_text("Nothing is written about that." if word != "" else "The pages are still empty. Great things take their time.", 22, Color(0.24, 0.18, 0.13))
	for y in years.slice(0, 40):
		_text("Liufang Year %d: %s" % [int(y.year), y.name], 25, Color(0.4, 0.12, 0.07))
		for t in y.lines:
			_text(String(t), 20)
	_btn("Back", _open_journal)
	_btn("Close", _close_dialog)

## Your life as a short chronicle: the log's milestones, grouped by year of age.
func _chronicle() -> String:
	var keys := ["Broke through", "Survived", "Foundation", "Killed", "Held", "Fought for", "Won a cave", "Ate", "Took", "Woke",
		"Passed", "Dreamed", "Spent a night", "Shared", "Cut through", "Broke a puppet", "slain", "Rented", "Arrived at"]
	var out := []
	var last_age := -1
	for e in c.log:
		var t: String = e[1]
		var hit := false
		for k in keys:
			if t.contains(k):
				hit = true
				break
		if not hit:
			continue
		var age := floori((float(e[0]) - c.birth_day) / Cultivation.DAYS_PER_YEAR)
		if age != last_age:
			out.append("In your %d%s year: %s" % [age, _ordinal(age), t])
			last_age = age
		else:
			out.append("    %s" % t)
	if out.size() > 40:
		out = out.slice(out.size() - 40)
	return "\n".join(out) if not out.is_empty() else "Your story has only begun."

func _ordinal(n: int) -> String:
	if n % 100 in [11, 12, 13]:
		return "th"
	return {1: "st", 2: "nd", 3: "rd"}.get(n % 10, "th")

func _open_settings() -> void:
	settings.open()

func _open_character(start := "Overview") -> void:
	if not c.alive:
		return
	char_panel.open(life, start)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode >= KEY_1 and e.keycode <= KEY_9 and town.visible and not town.wild and not dialog.visible \
			and not char_panel.visible and not people_panel.visible and not auction_panel.visible and not craft_panel.visible and not sect_panel.visible and not events.visible and not settings.visible and not age_page.visible:
		town.step(e.keycode - KEY_1)   # the districts of a city
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F9 and not dialog.visible and not events.visible and not char_panel.visible:
		_open_world_page()
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_C and not char_panel.visible and not people_panel.visible and not auction_panel.visible and not craft_panel.visible and not sect_panel.visible and not events.visible and not dialog.visible and not settings.visible and not age_page.visible:
		_open_character()
		get_viewport().set_input_as_handled()
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_J, KEY_K] and c.alive and not char_panel.visible and not people_panel.visible and not auction_panel.visible and not craft_panel.visible and not sect_panel.visible and not events.visible and not dialog.visible and not settings.visible and not age_page.visible:
		if e.keycode == KEY_J: _open_tasks()
		else: _open_character("Techniques")
		get_viewport().set_input_as_handled()

func _to_map() -> void:
	life.autosave()
	get_tree().change_scene_to_file("res://scenes/world_map.tscn")

func _play_event(id: String) -> void:
	events.play(life, id, _after_event, "res://scenes/residence.tscn")

func _after_event() -> void:
	if life.world.has("spoils") and c.alive:
		_open_spoils.call_deferred()
	_refresh()
	if not c.alive:
		_death_screen()

## M1b.3: the recruiting elder, or the sect asking about your root, at the first quiet moment (nothing else open).
func _quiet_event() -> void:   # anything the arrival or a button opens goes first
	# connected, not awaited: when the page closes within this frame, the call simply goes with it
	if is_inside_tree() and not get_tree().process_frame.is_connected(_quiet_now):
		get_tree().process_frame.connect(_quiet_now, CONNECT_ONE_SHOT)

func _quiet_now() -> void:
	if not is_inside_tree() or life == null or events.visible or dialog.visible or lapse_on or settings.visible or char_panel.visible or people_panel.visible or auction_panel.visible or craft_panel.visible or sect_panel.visible or age_page.visible or life.world.has("spoils"):
		return
	if life.coming_of_age():
		age_page.open(life)
		return
	var ev := SectExam.take_quiet(life)
	if ev == "":
		ev = Story.take(life)   # DESIGN/32: the main story, at a quiet moment at home
	if ev == "" and c.alive:
		ev = People.take_visit(life)   # M1b.3 E: somebody comes to see you
	if ev == "":
		ev = Arcs.take(life)   # DESIGN/36: somebody of the world has something to settle with you
	if ev != "":
		_play_event(ev)

## Ask the director for an event at this place (entering, resting).
func _trigger(trigger: String) -> void:
	var ev := Director.pick(life, trigger)
	if ev != "":
		_play_event(ev)

## World news since the last look (rumours, the peddler, world events) goes to the log.
func _news() -> void:
	for n in life.take_news():
		c.add_log(String(n))
	_refresh()

## Combat stats: what your realm, root and condition mean in a fight.
func _combat_numbers() -> Dictionary:
	var fo := life.fight_opts("hunt")
	var hs: Dictionary = fo.hero_stats
	var spec := Arts.basic_spec(c.form, c.element(), {"affixes": [], "mastery": 5}, float(hs.power))
	return {"hp": float(hs.hp), "power": float(hs.power), "tier": float(hs.tier), "spec": spec}

func _death_screen() -> void:
	Sound.place(life)
	_open_dialog("Your life has ended")
	_text("%s died at %d of %s." % [c.name, floori(c.age_years()), c.cause_of_death], 26, Color(0.45, 0.08, 0.05))
	_text("Reached %s · %d fights (%d won) · %.0f years in seclusion · %d breakthroughs." % [c.label(), c.stats.fights, c.stats.wins,
		float(c.stats.seclusion_days) / 360.0, c.stats.breakthroughs])
	var mode := c.death_mode
	if mode != "restart":   # DESIGN/40 §5: the world goes on
		_text("But the river does not stop because one drop has reached the sea. Who carries on?", 24)
		for h in Legacy.heirs(life).slice(0, 8):
			_btn(Legacy.words(life, h), func():
				if Legacy.go_on(life, h.how, h.id):
					get_tree().change_scene_to_file("res://scenes/residence.tscn"))
		_btn("A stranger who finds your grave twenty years later", func():
			get_tree().root.set_meta("legacy", life)
			get_tree().change_scene_to_file("res://scenes/create.tscn"))
	_btn("Begin a new life in a new world", func(): get_tree().change_scene_to_file("res://scenes/create.tscn"))
	_btn("Main menu", _to_menu)

func _to_menu() -> void:
	if c and c.alive:
		life.autosave()
	Life.current = null
	get_tree().change_scene_to_file("res://scenes/boot.tscn")
