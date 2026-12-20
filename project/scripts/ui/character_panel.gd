class_name CharacterPanel
extends Control
## M1b.1 character screen (C): Overview · Combat · Equipment · Arts · Items · Companions · Chronicle.
## Opens over the place hub or the map; `changed` fires when something about you changed (equip, pills, art).

signal changed

const TABS := ["Overview", "Talents", "Combat", "Equipment", "Arts", "Items", "Companions", "Chronicle"]
var life: Life
var c: Cultivator
var tab := "Overview"
var tab_row: HBoxContainer
var box: VBoxContainer
var title_l: Label
var portrait: TextureRect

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
	panel.position = Vector2(120, 60)
	panel.custom_minimum_size = Vector2(1680, 960)
	panel.size = Vector2(1680, 960)
	add_child(panel)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 26)
	panel.add_child(hb)
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(380, 0)
	left.add_theme_constant_override("separation", 10)
	hb.add_child(left)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(380, 560)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	left.add_child(portrait)
	title_l = Ui.label("", 30)
	title_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_l.custom_minimum_size = Vector2(380, 0)
	left.add_child(title_l)
	var close := Ui.button("Close (C)", close_panel)
	close.toggle_mode = false
	close.custom_minimum_size = Vector2(380, 56)
	left.add_child(close)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 12)
	right.custom_minimum_size = Vector2(1220, 0)
	hb.add_child(right)
	tab_row = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	right.add_child(tab_row)
	for t in TABS:
		var b := Ui.button(t, func(): _show(t))
		b.custom_minimum_size = Vector2(145, 52)
		tab_row.add_child(b)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(1220, 820)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(sc)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size = Vector2(1190, 0)
	sc.add_child(box)

func open(l: Life, start_tab := "Overview") -> void:
	life = l
	c = l.c
	var pp := "res://art/ui/portrait_hero.png"
	portrait.texture = load(pp) if ResourceLoader.exists(pp) else load("res://art/frames/hero_sword/idle_00.png") if ResourceLoader.exists("res://art/frames/hero_sword/idle_00.png") else null
	visible = true
	_show(start_tab)

func close_panel() -> void:
	visible = false
	changed.emit()

func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_C or e.keycode == KEY_ESCAPE):
		close_panel()
		get_viewport().set_input_as_handled()

# ---------------------------------------------------------------- helpers
func _clear() -> void:
	for ch in box.get_children():
		ch.queue_free()

func _h(t: String) -> void:
	box.add_child(Ui.label(t, 28, Color(0.35, 0.12, 0.08)))

func _t(t: String, size := 21, col := Color(0.15, 0.1, 0.08)) -> Label:
	var l := Ui.label(t, size, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(1180, 0)
	box.add_child(l)
	return l

func _b(t: String, cb: Callable, parent: Node = null) -> Button:
	var b := Ui.button(t, cb)
	b.toggle_mode = false
	b.custom_minimum_size = Vector2(0, 50)
	b.add_theme_font_size_override("font_size", Ui.fs(19))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	(parent if parent else box).add_child(b)
	return b

func _row() -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 12)
	box.add_child(r)
	return r

func _show(t: String) -> void:
	tab = t
	for b in tab_row.get_children():
		(b as Button).set_pressed_no_signal(b.text == t)
	title_l.text = "%s\n%s%s" % [c.name, c.label(), ("\n%s Foundation" % Cultivation.FOUNDATION[c.foundation]) if c.foundation >= 0 else ""]
	_clear()
	match t:
		"Overview": _overview()
		"Talents": _talents()
		"Combat": _combat()
		"Equipment": _equipment()
		"Arts": _arts()
		"Items": _items()
		"Companions": _companions()
		"Chronicle": _chronicle()

# ---------------------------------------------------------------- tabs
func _overview() -> void:
	var o: Dictionary = Cultivation.ORIGINS[c.origin]
	_h("%s · %s" % [o.name, "male" if c.gender == "male" else "female"])
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(1100, 30)
	bar.max_value = 1.0
	bar.value = clampf(c.base / c.needed(), 0.0, 1.0)
	bar.show_percentage = false
	box.add_child(bar)
	_t("%s · cultivation %d / %d%s" % [c.label(), roundi(c.base), roundi(c.needed()), "  · READY to break through" if c.bar_full() else ""])
	if c.foundation >= 0:
		var g := c.foundation
		_t("%s Foundation (quality %d): power and HP ×%.2f · cultivation ×%.2f · breakthroughs %+d%% · lifespan ×%.2f" % [
			Cultivation.FOUNDATION[g], roundi(c.foundation_score), Cultivation.FOUNDATION_POWER[g], Cultivation.FOUNDATION_SPEED[g],
			roundi(Cultivation.FOUNDATION_BT[g] * 100), Cultivation.FOUNDATION_LIFE[g]], 21, Color(0.24, 0.13, 0.38))
	elif c.realm == 1:
		var fc := life.foundation_forecast()
		_t("If you built your Foundation now: %s (quality %d before fate: %s; best possible at QC %d: %s)." % [Cultivation.FOUNDATION[int(fc.grade)], roundi(fc.score), fc.text, c.layer, Cultivation.FOUNDATION[int(fc.cap)]], 20, Color(0.24, 0.13, 0.38))
	# M1b.2b (your note 5): the basic combat numbers on the Overview
	var hs: Dictionary = life.fight_opts("hunt").hero_stats
	var gt := Gear.totals(c.equipped)
	var grid0 := GridContainer.new()
	grid0.columns = 5
	grid0.add_theme_constant_override("h_separation", 26)
	grid0.add_theme_constant_override("v_separation", 2)
	box.add_child(grid0)
	var spec := Arts.basic_spec(c.form, c.element(), {"affixes": [], "mastery": 5}, float(hs.power))
	for pair in [["Attack", "×%.2f (%d / hit)" % [float(hs.power), roundi(float(spec.dmg))]], ["HP", "%d" % roundi(float(hs.hp))],
			["Qi", "%d (+%.1f/s)" % [roundi(100.0 * float(hs.get("qi_max", 1.0))), 7.0 * (1.0 + float(hs.qi_regen))]],
			["Defence", "−%d%% damage taken" % roundi(float(hs.dr) * 100.0)], ["Crit", "%d%% · ×%.1f" % [roundi(float(hs.crit) * 100.0), 1.0 + float(hs.get("crit_dmg", 0.8))]],
			["Move", "%d" % roundi(330.0 * (1.0 + float(gt.move)))], ["Divine Sense", "×%.2f pool" % float(hs.get("ds_max", 1.0))],
			["Flying swords", "%d" % int(hs.get("swords", 3))], ["Soul attack", "×%.2f" % float(hs.get("soul", 1.0))], ["Realm tier", "%.2f" % float(hs.tier)]]:
		var cell := VBoxContainer.new()
		cell.add_child(Ui.label(pair[0], 17, Color(0.3, 0.14, 0.08)))
		cell.add_child(Ui.label(pair[1], 21))
		grid0.add_child(cell)
	_t("Root: %s" % Talents.root_name(c.root))
	_t("Age %.1f of %d (%d years left)%s" % [c.age_years(), roundi(c.lifespan()), floori(c.years_left()), " · declining with age" if c.declining() else ""])
	# M1b.2: the nine attributes
	_h("Attributes")
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 4)
	box.add_child(grid)
	for k in Attributes.LIST:
		var v := c.attr(k)
		var nm := Ui.label("%s %s" % [Attributes.NAME[k], Attributes.CN[k]], 21, Color(0.3, 0.12, 0.08))
		nm.custom_minimum_size = Vector2(260, 0)
		nm.tooltip_text = Attributes.DESC[k]
		nm.mouse_filter = Control.MOUSE_FILTER_PASS
		grid.add_child(nm)
		var base := float(c.attrs.get(k, 15.0))
		var val := Ui.label(Attributes.fortune_word(v) if k == "fortune" else "%d  %s%s" % [roundi(v), Attributes.grade(v), "  (+%d talents/gear)" % roundi(v - base) if absf(v - base) >= 1.0 else ""], 21)
		val.custom_minimum_size = Vector2(330, 0)
		grid.add_child(val)
		var ds := Ui.label(Attributes.DESC[k], 16, Color(0.25, 0.18, 0.12))
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.custom_minimum_size = Vector2(560, 0)
		grid.add_child(ds)
	_t("Training and pills stop at %d in this realm (events and talents can go beyond). Heart demon at your next major breakthrough ×%.2f." % [roundi(Attributes.soft_cap(c.realm)), life.heart_demon_mult()], 19, Color(0.24, 0.18, 0.13))
	_h("Standing")
	_t("Karma %+d · Heaven's attention %d · Impurity %d%s · Infamy %d" % [roundi(c.karma), roundi(c.heaven_attention), roundi(c.impurity),
		" (breakthroughs −%d%%)" % roundi(0.3 * c.impurity) if c.impurity >= 1.0 else "", roundi(c.infamy)])
	if c.injury_days > 0.0:
		_t("Injured: %d days left (gains halved)." % ceili(c.injury_days), 21, Color(0.55, 0.1, 0.05))
	_t("Seclusion here: qi %.1f · place ×%.2f · %.2f base/day" % [life.density, life.place_mult(), life.speed_here()])
	_t("Spirit stones: %d" % c.spirit_stones)
	_t("At %s, %s." % [WorldMap.loc(c.location).name, WorldMap.region_name(c.location)])
	var caves := []
	for id in c.caves:
		var cv: Dictionary = c.caves[id]
		if String(cv.kind) == "rent" and c.day > float(cv.until):
			continue
		caves.append("%s (qi %.1f%s)" % [WorldMap.loc(id).name, float(cv.qi), ", rented" if String(cv.kind) == "rent" else ""])
	_t("Your caves: " + ", ".join(caves))

# ---------------------------------------------------------------- M1b.2: talents
func _talents() -> void:
	_h("Spiritual root · %s" % Talents.tier_name(c.root))
	for b in Talents.root_bars(c.root):
		var n := int(b[1])
		_t("%-10s %s%s  %d" % [Talents.el_name(b[0]), "■".repeat(n / 10), "□".repeat(10 - n / 10), n], 22, Color(Arts.ELEMENTS[b[0]].col).darkened(0.6) if Arts.ELEMENTS.has(b[0]) else Color.BLACK)
	var fused: Array = c.root.get("fused", [])
	if not fused.is_empty():
		_t("Mutated from %s. It counts as its parents for matching arts, at half the bonus." % " + ".join(fused.map(func(x): return Talents.el_name(x))), 19, Color(0.24, 0.18, 0.13))
	_t("Seclusion speed from the root ×%.2f · you fight with %s · matching arts +%d%%, others −10%%." % [Talents.root_factor(c.root), Talents.el_name(c.element()),
		roundi((Talents.match_mult(c.root, c.element()) - 1.0) * 100.0)], 20)
	# M1b.2b: the five-element cycle in your root
	var combos := Talents.cycle_combos(c.root)
	for cb in combos:
		_t("Cycle combo · " + String(Talents.COMBO_TEXT[cb]) + ".", 20, Color(0.15, 0.25, 0.12))
	var nclash := Talents.clashes(c.root)
	if nclash > 0:
		_t("Clashing elements in your root (%d): techniques cost +%d%% qi." % [nclash, 5 * nclash], 20, Color(0.45, 0.12, 0.08))
	_t("You resist %s (−15%% damage); %s overcomes your %s (+15%% damage to you). Places of your elements speed seclusion: here ×%.2f." % [
		", ".join(Talents.root_set(c.root).map(func(e): return Talents.el_name(e))), Talents.el_name(life._overcomer(String(Talents.best(c.root)[0]))),
		Talents.el_name(String(Talents.best(c.root)[0])), life.place_mult()], 19, Color(0.22, 0.16, 0.12))
	var keys := {"physique": "V", "bone": "B", "eye": "N"}
	for pair in c.talent_slots():
		var kind: String = pair[0]
		var t: Dictionary = pair[1]
		_h(Talents.KIND_NAME[kind])
		if t.is_empty() or String(t.get("id", "")) == "":
			_t("None. Bloodline treasures, events, the black seed or plunder may change that.", 20, Color(0.24, 0.18, 0.13))
			continue
		if t.get("hidden", false):
			_t("??? Something sleeps in you that the sect's testers missed. It wakes at Foundation.", 20, Color(0.24, 0.13, 0.38))
			continue
		var d := Talents.data(kind, String(t.id))
		var st := int(t.get("stage", 0))
		var hr := _row()
		var ip := "res://art/icons/talents/%s.png" % String(t.id)
		if ResourceLoader.exists(ip):
			var ic := TextureRect.new()
			ic.texture = load(ip)
			ic.custom_minimum_size = Vector2(56, 56)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			hr.add_child(ic)
		var nl := Ui.label("%s %s · %s · %s" % [d.name, d.cn, String(d.tier).capitalize(), Talents.STAGES[st]], 24, Color(d.col).darkened(0.68))
		nl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hr.add_child(nl)
		_t("Passives: " + String(d.txt[0]), 20)
		if Talents.FUNCTIONS.has(String(t.id)):
			_t("Function: " + String(Talents.FUNCTIONS[String(t.id)]), 20, Color(0.15, 0.25, 0.12))
		var sk := Arts.tech(String(d.get("skill", "")))
		if not sk.is_empty():
			var how := "passive" if sk.kind == "passive" else "key %s, cooldown %ds" % [keys[kind], roundi(float(sk.cd))]
			_t("Awakened skill: %s (%s) — %s" % [sk.name, how, "unlocked, level %d" % (st + int(d.get("skill_bonus", 0))) if st >= 1 else "wakes at Foundation"], 20, Color(0.25, 0.2, 0.4) if st >= 1 else Color(0.28, 0.22, 0.17))
		if d.tier == "cursed":
			_t("The curse: " + String(d.txt[1]), 20, Color(0.55, 0.1, 0.3))
		elif d.txt.size() > 1:
			_t("Great Perfection / Ultimate: " + String(d.txt[1]), 19, Color(0.24, 0.18, 0.13))
		if kind == "bone" and String(t.id) == "supreme_bone":
			_t("Your Supreme Technique: Supreme %s." % String(t.get("variant", "palm")).capitalize(), 19)

func _combat() -> void:
	var fo := life.fight_opts("hunt")
	var hs: Dictionary = fo.hero_stats
	var spec := Arts.basic_spec(c.form, c.element(), {"affixes": [], "mastery": 5}, float(hs.power))
	var gt := Gear.totals(c.equipped)
	var el: Dictionary = Arts.ELEMENTS[c.element()]
	_h("In battle")
	_t("HP %d · Power ×%.2f · Realm tier %.2f" % [roundi(float(hs.hp)), float(hs.power), float(hs.tier)])
	var parts := []
	if c.foundation >= 0: parts.append("%s Foundation ×%.2f" % [Cultivation.FOUNDATION[c.foundation], Cultivation.FOUNDATION_POWER[c.foundation]])
	if float(gt.power) > 0.0: parts.append("weapon +%d%% power" % roundi(float(gt.power) * 100))
	if float(gt.hp) > 0.0: parts.append("robe +%d%% HP" % roundi(float(gt.hp) * 100))
	if c.injury_days > 0.0: parts.append("injured −15% power")
	if c.declining(): parts.append("old age −10%")
	if not parts.is_empty():
		_t("From: " + ", ".join(parts), 19, Color(0.24, 0.18, 0.13))
	_t("Qi %d (+%.1f/s) · damage taken −%d%% · crit %d%% (×%.1f) · movement %d" % [roundi(100.0 * float(hs.get("qi_max", 1.0))), 7.0 * (1.0 + float(hs.qi_regen)),
		roundi(float(hs.dr) * 100), roundi(float(hs.crit) * 100), 1.0 + float(hs.get("crit_dmg", 0.8)), roundi(330.0 * (1.0 + float(gt.move)))])
	_t("Technique qi cost ×%.2f · cooldowns ×%.2f · divine sense pool ×%.2f · soul attacks ×%.2f · flying swords %d%s" % [float(hs.get("qi_cost", 1.0)),
		float(hs.get("cd_mult", 1.0)), float(hs.get("ds_max", 1.0)), float(hs.get("soul", 1.0)), int(hs.get("swords", 3)),
		" · HP regeneration %.1f%%/s" % (float(hs.regen) * 100.0) if float(hs.get("regen", 0.0)) > 0.0 else ""], 20)
	var sk_names := []
	for t in hs.get("skills", []):
		if String(t[0]) != "":
			sk_names.append("%s (level %d)" % [Arts.tech(String(t[0])).name, int(t[1])])
	_t("Awakened skills on V / B / N: " + (", ".join(sk_names) if sk_names.size() > 0 else "none yet (talents wake at Foundation)"), 20, Color(0.25, 0.2, 0.4))
	_t("Basic art: %s · %s — %d damage per hit, %.1f hits/s, range ≈ %d, %d projectile(s)." % [Arts.FORMS[c.form].name, el.name,
		roundi(float(spec.dmg)), 1.0 / float(spec.interval), roundi(float(spec.speed) * float(spec.life)), int(spec.count)])
	var fx := []
	for k in ["burn", "slow", "crit", "armor_break", "poison", "heal_on_hit", "stun_build", "chain", "chill", "lifesteal",
			"poison_stack", "ground_burn", "pull", "confuse", "blind", "vs_impure", "cleanse", "pierce_def", "time_slow", "chaos"]:
		if el.has(k): fx.append(k.replace("_", " "))
	_t("Element %s on hit: %s." % [el.name, ", ".join(fx) if fx.size() > 0 else "none (pure qi)"])
	_t("Dash stamina 3 (+0.9/s). Your shots hit harder against lower realms and weaker against higher ones.", 19, Color(0.24, 0.18, 0.13))

func _equipment() -> void:
	_h("Equipped")
	for slot in Gear.SLOTS:
		var id := String(c.equipped.get(slot, ""))
		var r := _row()
		var l := Ui.label("%s: %s" % [Gear.SLOT_NAME[slot], ("%s — %s" % [Gear.item_name(id, c.form), Gear.describe(id)]) if id != "" else "(empty)"], 21)
		l.custom_minimum_size = Vector2(940, 0)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.add_child(l)
		if id != "":
			var b := _b("Unequip", func():
				life.unequip(slot)
				life.autosave()
				_show("Equipment"), r)
			b.custom_minimum_size = Vector2(200, 46)
	if float(Gear.totals(c.equipped).travel) < 1.0:
		_t("Flying: travel takes ×%.2f the days." % float(Gear.totals(c.equipped).travel), 20, Color(0.2, 0.35, 0.5))
	_h("Your gear")
	if c.gear.is_empty():
		_t("You own no equipment yet. Town markets sell mortal and spirit gear; cultivators and beast kings drop it.", 20)
	for id in c.gear:
		var n := int(c.gear[id])
		var worn: bool = c.equipped.values().has(id)
		var it: Dictionary = Gear.ITEMS[id]
		var b2 := _b("%s%s — %s · %s grade · %s%s" % [Gear.item_name(id, c.form), " ×%d" % n if n > 1 else "", Gear.SLOT_NAME[it.slot], String(it.grade).capitalize(),
			Gear.describe(id), "   (worn)" if worn else "   → equip"], func():
			life.equip(id)
			life.autosave()
			_show("Equipment"))
		Ui.with_icon(b2, id)
		b2.disabled = worn

func _arts() -> void:
	_h("Manuals")
	for m in c.manuals:
		var aff := Affixes.describe(m.get("affixes", []), int(m.get("mastery", 5))) if m.has("affixes") else ""
		_t("%s — %s form, %s grade%s" % [m.get("name", "Manual"), Arts.FORMS[m.form].name, String(m.get("grade", "mortal")).capitalize(),
			("\n    " + aff) if aff != "" else ""], 20)
	_h("Basic art (your normal attack)")
	var forms := []
	for m in c.manuals:
		if not String(m.form) in forms:
			forms.append(String(m.form))
	for f in forms:
		var b := _b("%s%s" % [Arts.FORMS[f].name, "  (current)" if f == c.form else ""], func():
			c.form = f
			life.autosave()
			_show("Arts"))
		b.disabled = f == c.form
	_t("The full arts collection, mastery and loadouts arrive in a later block.", 19, Color(0.24, 0.18, 0.13))

func _items() -> void:
	_h("Pills and items")
	var any := false
	for id in Cultivation.HUB_ITEMS:
		var n := int(c.items.get(id, 0))
		if n <= 0:
			continue
		any = true
		var it: Dictionary = Cultivation.HUB_ITEMS[id]
		if id == "foundation_pill":
			_t("%s ×%d — swallowed at the tribulation." % [it.name, n])
			continue
		Ui.with_icon(_b("Use %s (×%d): %s" % [it.name, n, it.desc], func():
			var msg := life.use_item(id)
			life.autosave()
			_show("Items")
			_t(msg, 21, Color(0.2, 0.35, 0.2))), id)
	if not any:
		_t("No pills. Markets in towns sell them.", 20)
	var active := []
	if c.flags.get("layer_pill", false): active.append("Layer-Crossing Pill (+15% next breakthrough)")
	if c.flags.get("tempering", false): active.append("Foundation-Tempering Pill (+15 foundation quality)")
	if c.flags.get("incense", false): active.append("Heart-Calming Incense (heart demon −15%)")
	if not active.is_empty():
		_t("Active: " + ", ".join(active), 20, Color(0.2, 0.35, 0.2))
	_h("Carried into battle (quick slots 1–5)")
	var quick := []
	for id in c.combat_items:
		if int(c.combat_items[id]) > 0:
			var nm := String(id)
			for it in Arts.ITEMS:
				if it.id == id:
					nm = it.name
			quick.append("%s ×%d" % [nm, int(c.combat_items[id])])
	_t(", ".join(quick) if not quick.is_empty() else "Nothing.")
	_h("Beast materials")
	var mats := []
	for m in c.materials:
		mats.append("%s ×%d" % [m, int(c.materials[m])])
	_t(", ".join(mats) + " (sell at a market)" if not mats.is_empty() else "None.")

func _companions() -> void:
	_h("Companions")
	_t("You travel alone. Companions will join you through events, bonds and sect life in a later block; they will appear here with their realm, mood and gear.", 21)

func _chronicle() -> void:
	_h("Chronicle")
	if c.chronicle.is_empty():
		_t("Your story has only begun.")
		return
	var last := -1
	for e in c.chronicle:
		var age := floori((float(e[0]) - c.birth_day) / Cultivation.DAYS_PER_YEAR)
		if age != last:
			_t("In your %d%s year" % [age, _ord(age)], 22, Color(0.35, 0.12, 0.08))
			last = age
		_t("    %s" % e[1], 20)

func _ord(n: int) -> String:
	if n % 100 in [11, 12, 13]:
		return "th"
	return {1: "st", 2: "nd", 3: "rd"}.get(n % 10, "th")
