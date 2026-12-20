extends Control
## M1a cave residence (greybox): character panel · calendar + life log · actions (seclude, train, breakthrough,
## pills, store, basic art, save). Seclusion plays as a skippable time-lapse.

var life: Life
var c: Cultivator
var stat_box: VBoxContainer
var bar: ProgressBar
var bar_label: Label
var top_label: Label
var log_box: RichTextLabel
var dialog: PanelContainer
var dim: ColorRect
var dialog_box: VBoxContainer
var bt_btn: Button
# time-lapse
var lapse_days_left := 0.0
var lapse_rate := 0.0          # days per second
var lapse_on := false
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
		var lives := Life.list_lives().filter(func(x): return x.alive)
		if lives.is_empty():
			get_tree().change_scene_to_file.call_deferred("res://scenes/create.tscn")
			return
		life = Life.load_life(lives[0].slot)
	c = life.c
	_build()
	var tree_root := get_tree().root
	if tree_root.has_meta("combat_result"):
		var r: Dictionary = tree_root.get_meta("combat_result")
		tree_root.remove_meta("combat_result")
		var lines := life.apply_fight(r)
		_refresh()
		if not c.alive:
			_death_screen()
		else:
			_message("Return from battle", lines)
	else:
		_refresh()
		if not c.alive:
			_death_screen()

# ---------------------------------------------------------------- layout
func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.11, 0.1)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	top_label = Ui.label("", 28, Color(0.95, 0.92, 0.85))
	top_label.position = Vector2(60, 26)
	add_child(top_label)
	# left: the cultivator
	var left := _panel(Vector2(60, 90), Vector2(560, 900))
	stat_box = VBoxContainer.new()
	stat_box.add_theme_constant_override("separation", 8)
	left.add_child(stat_box)
	# centre: life log
	var mid := _panel(Vector2(650, 90), Vector2(760, 900))
	var mv := VBoxContainer.new()
	mid.add_child(mv)
	mv.add_child(Ui.label("Your cave residence · Life log", 28))
	log_box = RichTextLabel.new()
	log_box.custom_minimum_size = Vector2(700, 800)
	log_box.add_theme_font_size_override("normal_font_size", 20)
	log_box.add_theme_color_override("default_color", Color(0.15, 0.1, 0.08))
	log_box.scroll_following = true
	mv.add_child(log_box)
	# right: actions
	var right := _panel(Vector2(1440, 90), Vector2(420, 900))
	right.clip_contents = true
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 14)
	right.add_child(rv)
	rv.add_child(Ui.label("Actions", 30))
	var acts := [["Seclude (cultivate)", _open_seclusion], ["Hunt (beasts)", _open_train], ["Breakthrough", _open_breakthrough],
			["Pills & items", _open_items], ["Town market", func(): _open_store("market")]]
	if life.has_sect_store():
		acts.append(["Sect store · %s" % Cultivation.SECT_OF[c.origin], func(): _open_store("sect")])
	acts.append_array([["Combat stats", _open_stats], ["Basic art", _open_art], ["Save & return to menu", _to_menu]])
	for spec in acts:
		var b := Ui.button(spec[0], spec[1])
		b.toggle_mode = false
		b.custom_minimum_size = Vector2(370, 64)
		b.add_theme_font_size_override("font_size", 23)
		rv.add_child(b)
		if spec[0] == "Breakthrough":
			bt_btn = b
	var wr := Ui.window_row(get_tree(), Color(0.85, 0.82, 0.75))
	wr.position = Vector2(1180, 22)
	add_child(wr)
	# modal dialog over a dimmed screen
	dim = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.visible = false
	add_child(dim)
	dialog = PanelContainer.new()
	dialog.add_theme_stylebox_override("panel", Ui.parchment())
	dialog.position = Vector2(460, 170)
	dialog.custom_minimum_size = Vector2(1000, 700)
	dialog.visible = false
	add_child(dialog)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(950, 650)
	dialog.add_child(sc)
	dialog_box = VBoxContainer.new()
	dialog_box.add_theme_constant_override("separation", 12)
	dialog_box.custom_minimum_size = Vector2(930, 0)
	sc.add_child(dialog_box)

func _panel(pos: Vector2, size: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Ui.parchment())
	p.position = pos
	p.custom_minimum_size = size
	p.size = size
	add_child(p)
	return p

func _refresh() -> void:
	top_label.text = "%s   ·   Age %d / lifespan %d   ·   %s" % [Life.date_text(c.day), floori(c.age_years()), roundi(c.lifespan()), c.name]
	for ch in stat_box.get_children():
		ch.queue_free()
	var o: Dictionary = Cultivation.ORIGINS[c.origin]
	stat_box.add_child(Ui.label(c.name, 34))
	stat_box.add_child(Ui.label("%s · %s" % [o.name, "male" if c.gender == "male" else "female"], 22))
	stat_box.add_child(Ui.label(c.label(), 30, Color(0.35, 0.12, 0.08)))
	bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(500, 34)
	bar.max_value = 1.0
	bar.value = clampf(c.base / c.needed(), 0.0, 1.0)
	bar.show_percentage = false
	stat_box.add_child(bar)
	var ready := c.bar_full()
	var peak := Cultivation.is_peak(c.realm, c.layer)
	stat_box.add_child(Ui.label("Cultivation %d / %d%s" % [roundi(c.base), roundi(c.needed()), ("  · READY" if ready else ""), ], 22))
	stat_box.add_child(Ui.label("Age %.1f · %d years left%s" % [c.age_years(), floori(c.years_left()), "  · DECLINING" if c.declining() else ""], 22,
		Color(0.6, 0.1, 0.05) if c.years_left() < 10.0 else Color(0.15, 0.1, 0.08)))
	var root_l := Ui.label("Root: " + Cultivation.root_name(c.root), 20)
	root_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root_l.custom_minimum_size = Vector2(500, 0)
	stat_box.add_child(root_l)
	stat_box.add_child(Ui.label("Seclusion speed: %.2f base/day" % Cultivation.gain_per_day(c, life.density), 20))
	if o.get("seed", false):
		stat_box.add_child(Ui.label("The black seed: ×%.2f" % c.seed_mult, 20, Color(0.25, 0.2, 0.3)))
	stat_box.add_child(Ui.label("Dao heart: %s" % ("steady" if c.dao_heart >= 1.0 else "unsettled"), 20))
	if c.injury_days > 0.0:
		stat_box.add_child(Ui.label("Injured: %d days left (gains halved)" % ceili(c.injury_days), 20, Color(0.6, 0.1, 0.05)))
	stat_box.add_child(Ui.label("Spirit stones: %d" % c.spirit_stones, 22))
	var cn := _combat_numbers()
	stat_box.add_child(Ui.label("Combat: HP %d · Power ×%.2f · %d dmg/hit (Combat stats)" % [roundi(cn.hp), cn.power, roundi(float(cn.spec.dmg))], 20, Color(0.25, 0.2, 0.35)))
	var pg := life.take_passive()
	if pg >= 1.0:
		c.add_log("Living at the cave: +%d base (passive cultivation)." % roundi(pg))
	stat_box.add_child(Ui.label("Basic art: %s · element %s" % [Arts.FORMS[c.form].name, Arts.ELEMENTS[c.element()].name], 20))
	stat_box.add_child(Ui.label("Difficulty: %s" % {"mortal": "Mortal", "cultivator": "Cultivator", "heaven": "Heaven-Defier"}[c.difficulty], 20))
	if peak and c.realm == 1:
		stat_box.add_child(Ui.label("Peak of Qi Condensation: Foundation needs a\nFoundation Pill and the Heavenly Tribulation.", 19, Color(0.35, 0.12, 0.08)))
	bt_btn.text = "Breakthrough" + (" ★" if ready else "")
	log_box.clear()
	for e in c.log:
		log_box.append_text("[color=#6b5a44]%s[/color]\n  %s\n" % [Life.date_text(float(e[0])), e[1]])

# ---------------------------------------------------------------- dialogs
func _open_dialog(title: String) -> void:
	for ch in dialog_box.get_children():
		ch.queue_free()
	dialog_box.add_child(Ui.label(title, 34))
	dialog.visible = true
	dim.visible = true

func _close_dialog() -> void:
	dialog.visible = false
	dim.visible = false
	lapse_on = false
	_refresh()

func _btn(t: String, cb: Callable, parent: Node = null) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 58)
	b.add_theme_font_size_override("font_size", 22)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	(parent if parent else dialog_box).add_child(b)
	return b

func _text(t: String, size := 22, col := Color(0.15, 0.1, 0.08)) -> Label:
	var l := Ui.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(900, 0)
	dialog_box.add_child(l)
	return l

func _message(title: String, lines: Array) -> void:
	_open_dialog(title)
	for ln in lines:
		_text(String(ln))
	_btn("Continue", _close_dialog)

# --- seclusion
var sec_days := 360.0
var sec_slider: HSlider
var sec_num: SpinBox
var sec_unit: OptionButton
var sec_info: Label
const UNIT_DAYS := [1.0, 30.0, 360.0]

func _open_seclusion() -> void:
	if not c.alive:
		return
	_open_dialog("Seclusion")
	_text("Seal your cave and cultivate. Seclusion is efficient but spends your lifespan (%d years left). Sealed: %.2f base/day (living at the cave without sealing: %d%%)%s." % [
		floori(c.years_left()), Cultivation.gain_per_day(c, life.density), roundi(Cultivation.PASSIVE_RATE * 100), " (injured: halved)" if c.injury_days > 0 else ""])
	if c.bar_full():
		_text("Your cultivation bar is already full: break through first (Breakthrough).", 22, Color(0.5, 0.1, 0.05))
	# slider: 1 day .. 100 years on a log scale
	sec_slider = HSlider.new()
	sec_slider.min_value = 0.0
	sec_slider.max_value = 1.0
	sec_slider.step = 0.001
	sec_slider.custom_minimum_size = Vector2(900, 40)
	sec_slider.value = log(sec_days) / log(36000.0)
	dialog_box.add_child(sec_slider)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	dialog_box.add_child(row)
	row.add_child(Ui.label("Or type:", 22))
	sec_num = SpinBox.new()
	sec_num.min_value = 1
	sec_num.max_value = 36000
	sec_num.step = 1
	sec_num.custom_minimum_size = Vector2(180, 44)
	row.add_child(sec_num)
	sec_unit = Ui.dropdown(["days", "months", "years"], 2, func(_i): _sec_from_typed(), 200)
	row.add_child(sec_unit)
	sec_info = _text("", 24)
	_sec_sync_typed()
	sec_slider.value_changed.connect(func(v):
		sec_days = clampf(round(pow(36000.0, v)), 1.0, 36000.0)
		_sec_sync_typed())
	sec_num.value_changed.connect(func(_v): _sec_from_typed())
	var go := _btn("Seal the cave", func(): _start_lapse(sec_days))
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
	var est := Cultivation.gain_per_day(c, life.density) * sec_days
	var age_after := c.age_years() + sec_days / Cultivation.DAYS_PER_YEAR
	sec_info.text = "%s  →  ≈ +%d base   ·   age %.1f → %.1f%s" % [_dur_text(sec_days), roundi(est), c.age_years(), age_after,
		"   ·   beyond your lifespan!" if age_after >= c.death_age() else ""]
	sec_info.add_theme_color_override("font_color", Color(0.55, 0.08, 0.05) if age_after >= c.death_age() else Color(0.15, 0.1, 0.08))

func _start_lapse(days: float) -> void:
	_open_dialog("Secluded…")
	lapse_label = _text("", 26)
	lapse_events = RichTextLabel.new()
	lapse_events.custom_minimum_size = Vector2(900, 380)
	lapse_events.add_theme_font_size_override("normal_font_size", 20)
	lapse_events.add_theme_color_override("default_color", Color(0.15, 0.1, 0.08))
	lapse_events.scroll_following = true
	dialog_box.add_child(lapse_events)
	_btn("Skip to the end", func(): _lapse_skip())
	_btn("Break the seclusion now", func(): _lapse_end("You open the cave early."))
	lapse_days_left = days
	lapse_total = 0.0
	lapse_gain = 0.0
	lapse_start_age = c.age_years()
	var secs := clampf(4.0 + 3.0 * log(days / 7.0) / log(10.0), 4.0, 16.0)
	lapse_rate = days / secs
	lapse_on = true
	c.add_log("Entered seclusion (%s planned)." % _dur_text(days))

func _process(delta: float) -> void:
	if not lapse_on:
		return
	_lapse_advance(minf(lapse_days_left, lapse_rate * delta))

func _lapse_advance(days: float) -> void:
	var r := life.seclude_step(days)
	lapse_days_left -= float(r.days)
	lapse_total += float(r.days)
	lapse_gain += float(r.gained)
	for e in r.events:
		lapse_events.append_text("· %s — %s\n" % [Life.date_text(c.day), e])
	lapse_label.text = "%s\nAge %.1f   ·   %s   ·   %d / %d base   ·   %s secluded" % [Life.date_text(c.day), c.age_years(), c.label(),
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
			_lapse_end("Your cultivation reaches the peak of %s. Foundation needs a Foundation Pill and the Heavenly Tribulation." % Cultivation.REALMS[c.realm])
			return
		"event":
			_lapse_end("Your seclusion is interrupted.", String(r.event_id) == "beast")
			return
	if lapse_days_left <= 0.0001:
		_lapse_end("You complete your seclusion.")

func _lapse_skip() -> void:
	while lapse_on and lapse_days_left > 0.0001:
		_lapse_advance(minf(lapse_days_left, 360.0))

func _lapse_prompt_breakthrough() -> void:
	lapse_events.append_text("· Your cultivation bar is full: you can attempt to break through (%d%%).\n" % roundi(Cultivation.minor_chance(c, life.density) * 100))
	for ch in dialog_box.get_children():
		if ch is Button:
			ch.queue_free()
	_btn("Break through now (%d%%)" % roundi(Cultivation.minor_chance(c, life.density) * 100), func():
		var res := life.minor_breakthrough()
		lapse_events.append_text("· %s\n" % res.text)
		_lapse_resume_buttons(), dialog_box)
	_btn("Keep sealing (extra base is stored, up to 150%)", func(): _lapse_resume_buttons(true))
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
	c.add_log("Left seclusion after %s: +%d base." % [_dur_text(lapse_total), roundi(lapse_gain)])
	life.autosave()
	for ch in dialog_box.get_children():
		if ch is Button:
			ch.queue_free()
	lapse_events.append_text("\n%s\n%s secluded · +%d base · aged %.1f → %.1f\n" % [why, _dur_text(lapse_total), roundi(lapse_gain), lapse_start_age, c.age_years()])
	if beast:
		_btn("Fight the beast", func(): _start_fight("hunt:" + life.home_ground()))
	_btn("Return to the cave", _close_dialog)

func _dur_text(days: float) -> String:
	if days >= 360.0:
		return "%.1f years" % (days / 360.0)
	if days >= 30.0:
		return "%d months" % roundi(days / 30.0)
	return "%d days" % roundi(days)

# --- hunt (M1a.1: beasts only; cultivators appear in events, ruins and world events)
const POP_NAMES := {"wolf": "spirit wolves", "boar": "iron-hide boars", "ape": "stone-arm apes", "serpent": "venom serpents", "hawk": "thunder hawks"}

func _band_text(band: Array) -> String:
	var hi := int(band[1])
	return "Qi Condensation %d–%s" % [int(band[0]), ("%d" % hi) if hi <= 15 else "Foundation"]

func _open_train() -> void:
	if not c.alive:
		return
	_open_dialog("Hunt · choose a hunting ground")
	_text("Beasts keep the level of their ground: hunt anywhere, but danger is the limit. Battle brings insight (cultivation base), spirit stones, beast cores and materials. Grounds far below you teach little; fighting again within a month gives less insight.", 19)
	var you := life.ladder()
	for g in CombatWorld.GROUNDS:
		var gd: Dictionary = CombatWorld.GROUNDS[g]
		var band: Array = gd.band
		var main := []
		for e in gd.pop:
			if int(e[1]) >= 15:
				main.append(POP_NAMES.get(e[0], e[0]))
		var risk := "your level" if you >= float(band[0]) and you <= float(band[1]) else ("below you: little insight" if you > float(band[1]) else "DANGEROUS: above your realm")
		_btn("%s  (%s, %s) — %s" % [gd.name, _band_text(band), risk, ", ".join(main)], func(): _open_ground(g))
	_btn("Cancel", _close_dialog)

func _open_ground(g: String) -> void:
	var gd: Dictionary = CombatWorld.GROUNDS[g]
	var band: Array = gd.band
	_open_dialog("%s · %s" % [gd.name, _band_text(band)])
	var mix := []
	for e in gd.pop:
		mix.append("%s %d%%" % [POP_NAMES.get(e[0], e[0]), int(e[1])])
	_text("Beasts here: " + ", ".join(mix) + ".", 20)
	_text("Insight here: ×%.2f of normal for your realm." % life.danger_factor(g), 19, Color(0.35, 0.3, 0.25))
	_btn("Hunt — beast packs across the ground (the king stays in its lair)", func(): _start_fight("hunt:" + g))
	var king: Dictionary = CombatWorld.ENEMIES[gd.king]
	if life.king_alive(g):
		_btn("Challenge the %s — very hard: the king and its packs" % king.name, func(): _start_fight("king:" + g))
	else:
		var kb := _btn("The %s is slain — a new king rises in about %s" % [king.name, _dur_text(life.king_back_in(g))], func(): pass)
		kb.disabled = true
	_btn("Back", _open_train)

func _start_fight(id: String) -> void:
	get_tree().root.set_meta("combat_opts", life.fight_opts(id))
	life.autosave()
	get_tree().change_scene_to_file("res://scenes/combat.tscn")

# --- breakthrough
func _open_breakthrough() -> void:
	if not c.alive:
		return
	_open_dialog("Breakthrough")
	if life.can_minor():
		var ch := Cultivation.minor_chance(c, life.density)
		_text("Attempt to break through to the next layer. Chance %d%%%s." % [roundi(ch * 100), " (Layer-Crossing Pill active)" if c.flags.get("layer_pill", false) else ""])
		var fails := int(c.flags.get("bt_fails", 0))
		if fails > 0:
			_text("Your %d failed attempt%s taught you: +%d%% included." % [fails, "" if fails == 1 else "s", roundi(Cultivation.PITY_STEP * 100.0 * fails)], 20, Color(0.2, 0.4, 0.2))
		_text("Failure costs 10% of the layer and injures you for 1–3 months (gains halved), but each failure adds +15% to the next try.", 20)
		_btn("Attempt (%d%%)" % roundi(ch * 100), func():
			var res := life.minor_breakthrough()
			_message("Breakthrough", [res.text]))
	elif life.can_major():
		var has_pill := int(c.items.get("foundation_pill", 0)) > 0
		_text("You stand at the peak of Qi Condensation. To build your Foundation you must swallow a Foundation Pill and face the Heavenly Tribulation: three waves of lightning, then your own heart demon.")
		_text("On %s difficulty a failure %s." % [c.difficulty.capitalize(), {"mortal": "injures you and costs 1–3 years", "cultivator": "severely injures you, costs 3–10 years and may crack your cultivation", "heaven": "can kill you"}[c.difficulty]], 20)
		if has_pill:
			_btn("Swallow the Foundation Pill and face the tribulation", func():
				get_tree().root.set_meta("combat_opts", life.tribulation_opts())
				life.autosave("tribulation")
				get_tree().change_scene_to_file("res://scenes/combat.tscn"))
		else:
			var st := "sect" if life.has_sect_store() else "market"
			_text("You have no Foundation Pill (%s: %d spirit stones)." % ["Sect store" if st == "sect" else "Town market", life.price("foundation_pill", st)], 22, Color(0.5, 0.1, 0.05))
	else:
		_text("Your cultivation bar is not full yet (%d / %d). Seclude, fight or take pills." % [roundi(c.base), roundi(c.needed())])
	_btn("Close", _close_dialog)

# --- items and store
func _open_items() -> void:
	_open_dialog("Pills & items")
	var any := false
	for id in Cultivation.HUB_ITEMS:
		var n := int(c.items.get(id, 0))
		if n <= 0:
			continue
		any = true
		var it: Dictionary = Cultivation.HUB_ITEMS[id]
		if id == "foundation_pill":
			_text("%s ×%d — used at the tribulation." % [it.name, n])
			continue
		_btn("Use %s (×%d): %s" % [it.name, n, it.desc], func():
			var msg := life.use_item(id)
			_refresh()
			_message("Pills & items", [msg]))
	if not any:
		_text("You have no pills. Visit the sect store.")
	var quick := []
	for id in c.combat_items:
		if int(c.combat_items[id]) > 0:
			quick.append("%s ×%d" % [_quick_name(id), c.combat_items[id]])
	_text("Carried into battle (quick slots 1–5): " + (", ".join(quick) if quick.size() > 0 else "nothing"), 20)
	var mats := []
	for m in c.materials:
		mats.append("%s ×%d" % [m, int(c.materials[m])])
	_text("Beast materials: " + (", ".join(mats) + " (sell at the town market)" if mats.size() > 0 else "none"), 20)
	_btn("Close", _close_dialog)

func _quick_name(id: String) -> String:
	for it in Arts.ITEMS:
		if it.id == id:
			return it.name
	return id

func _open_store(store := "market") -> void:
	var title := "Town market" if store == "market" else "Sect store · %s (disciple prices)" % Cultivation.SECT_OF.get(c.origin, "")
	_open_dialog("%s · %d spirit stones" % [title, c.spirit_stones])
	if store == "market" and not c.materials.is_empty():
		_text("Sell beast materials (kept for crafting later if you hold on to them):", 20)
		for m in c.materials.keys():
			var n := int(c.materials[m])
			var each := int(Cultivation.MATERIAL_PRICES.get(m, 3))
			_btn("Sell %s ×%d — %d stones each (%d)" % [m, n, each, n * each], func():
				life.sell_material(m)
				_refresh()
				_open_store(store))
	for id in Cultivation.HUB_ITEMS:
		var it: Dictionary = Cultivation.HUB_ITEMS[id]
		var p := life.price(id, store)
		if p <= 0:
			continue
		var b := _btn("Buy %s — %d stones: %s" % [it.name, p, it.desc], func():
			if life.buy(id, store):
				_refresh()
				_open_store(store))
		b.disabled = c.spirit_stones < p
	for q in Cultivation.QUICK_PRICES:
		var p2 := life.price(q, store)
		var b2 := _btn("Buy %s — %d stones (battle quick item)" % [_quick_name(q), p2], func():
			if life.buy(q, store):
				_refresh()
				_open_store(store))
		b2.disabled = c.spirit_stones < p2
	if store == "market" and life.has_sect_store():
		_text("Your sect store sells most of this cheaper, plus the sect-only Layer-Crossing Pill.", 19, Color(0.35, 0.3, 0.25))
	elif store == "market":
		_text("As a sect servant you have no access to the Qingxu store: Foundation Pills cost far more out here.", 19, Color(0.35, 0.3, 0.25))
	_btn("Close", _close_dialog)

## Combat stats: what your realm, root and condition mean in a fight.
func _combat_numbers() -> Dictionary:
	var fo := life.fight_opts("hunt")
	var hs: Dictionary = fo.hero_stats
	var spec := Arts.basic_spec(c.form, c.element(), {"affixes": [], "mastery": 5}, float(hs.power))
	return {"hp": float(hs.hp), "power": float(hs.power), "tier": float(hs.tier), "spec": spec}

func _open_stats() -> void:
	_open_dialog("Combat stats · %s" % c.label())
	var n := _combat_numbers()
	var spec: Dictionary = n.spec
	var el: Dictionary = Arts.ELEMENTS[c.element()]
	var notes := []
	if c.injury_days > 0.0: notes.append("injured: −15% power")
	if c.declining(): notes.append("old age: −10% power and HP")
	var cond := ("  (" + ", ".join(notes) + ")") if notes.size() > 0 else ""
	_text("HP %d — how much damage you can take before you fall.%s" % [roundi(n.hp), cond])
	_text("Power ×%.2f — multiplies all your damage (basic art, techniques, flying swords)." % n.power)
	_text("Qi 100 (+7/s) — pays for techniques; Ward (Shift) drains it while held.")
	_text("Basic art: %s · %s — %d damage per hit, %.1f hits/s, range ≈ %d, %d projectile(s)." % [Arts.FORMS[c.form].name, el.name,
		roundi(float(spec.dmg)), 1.0 / float(spec.interval), roundi(float(spec.speed) * float(spec.life)), int(spec.count)])
	var fx := []
	for k in ["burn", "slow", "crit", "armor_break", "poison", "heal_on_hit", "stun_build", "chain", "chill", "lifesteal"]:
		if el.has(k): fx.append(k.replace("_", " "))
	_text("Element %s on hit: %s." % [el.name, ", ".join(fx) if fx.size() > 0 else "none (pure qi)"])
	_text("Movement 330 · Dash stamina 3 (+0.9/s) · Realm tier %.2f — your shots grow and hit harder against lower realms, and weaker against higher ones." % n.tier)
	_text("These numbers rise with every breakthrough (Qi Condensation 1 → 15 → Foundation).", 19, Color(0.35, 0.3, 0.25))
	_btn("Close", _close_dialog)

func _open_art() -> void:
	_open_dialog("Basic art")
	_text("Choose the form of your basic attack from the manuals you own. (The full arts collection and loadouts come in later blocks.)", 20)
	var forms := []
	for m in c.manuals:
		if not String(m.form) in forms:
			forms.append(String(m.form))
	for f in forms:
		var b := _btn("%s%s" % [Arts.FORMS[f].name, "  (current)" if f == c.form else ""], func():
			c.form = f
			life.autosave()
			_close_dialog())
		b.disabled = f == c.form
	_btn("Close", _close_dialog)

# --- death
func _death_screen() -> void:
	_open_dialog("Your life has ended")
	_text("%s died at %d of %s." % [c.name, floori(c.age_years()), c.cause_of_death], 26, Color(0.45, 0.08, 0.05))
	_text("Reached %s · %d fights (%d won) · %.0f years in seclusion · %d breakthroughs." % [c.label(), c.stats.fights, c.stats.wins,
		float(c.stats.seclusion_days) / 360.0, c.stats.breakthroughs])
	var mode := c.death_mode
	if mode in ["legacy", "choose"]:
		var b := _btn("Continue as an heir (legacy system arrives in a later block)", func(): pass)
		b.disabled = true
	if mode in ["restart", "choose", "legacy"]:
		_btn("Begin a new life", func(): get_tree().change_scene_to_file("res://scenes/create.tscn"))
	_btn("Main menu", _to_menu)

func _to_menu() -> void:
	if c and c.alive:
		life.autosave()
	Life.current = null
	get_tree().change_scene_to_file("res://scenes/boot.tscn")
