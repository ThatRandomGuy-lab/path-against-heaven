class_name CharacterPanel
extends Control
## M1b.1 character screen (C): Overview · Combat · Equipment · Arts · Items · Companions · Chronicle.
## Opens over the place hub or the map; `changed` fires when something about you changed (equip, pills, art).

signal changed

const TABS := ["Overview", "Talents", "Combat", "Equipment", "Techniques", "Items", "Gem", "Bonds", "Chronicle"]
var life: Life
var c: Cultivator
var tab := "Overview"
var tab_row: HBoxContainer
var box: VBoxContainer
var title_l: Label
var portrait: PersonPortrait

## DESIGN/17: readable words for the element on-hit keys (Combat tab).
const FX_WORDS := {"burn": "burn", "slow": "slow", "crit": "critical hits", "armor_break": "armour break", "poison": "poison",
	"heal_on_hit": "heal on hit", "stun_build": "stun buildup", "chain": "chain lightning", "chill": "chill", "lifesteal": "lifesteal",
	"poison_stack": "poison stacks", "ground_burn": "burning ground", "pull": "pull", "confuse": "confusion", "blind": "blind",
	"vs_impure": "+30% vs impure", "cleanse": "cleanse", "pierce_def": "defence-piercing", "time_slow": "slows time", "chaos": "chaos"}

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
	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(340, 0)
	left.add_theme_constant_override("separation", 10)
	hb.add_child(left)
	portrait = PersonPortrait.new()
	left.add_child(PersonPortrait.framed(portrait, Vector2(334, 490)))
	title_l = Ui.label("", 24)
	title_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_l.custom_minimum_size = Vector2(340, 0)
	left.add_child(title_l)
	var close := Ui.button("Close (C)", close_panel)
	close.toggle_mode = false
	close.custom_minimum_size = Vector2(340, 60)
	left.add_child(close)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 12)
	right.custom_minimum_size = Vector2(1430, 0)
	hb.add_child(right)
	tab_row = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 4)
	right.add_child(tab_row)
	for t in TABS:
		var b := Ui.button(t, func(): _show(t))
		b.custom_minimum_size = Vector2(0, 56)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", Ui.fs(16))
		tab_row.add_child(b)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(1430, 870)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(sc)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.custom_minimum_size = Vector2(1400, 0)
	sc.add_child(box)

func open(l: Life, start_tab := "Overview") -> void:
	life = l
	c = l.c
	portrait.show_hero(c)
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
	l.custom_minimum_size = Vector2(1390, 0)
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
	title_l.text = "%s\n%s%s" % [c.name, c.label().replace(", ", ",\n"), "\n" + GoldenCore.badge(c, true).replace(", ", ",\n") if GoldenCore.badge(c) != "" else ""]
	_clear()
	match t:
		"Overview": _overview()
		"Talents": _talents()
		"Combat": _combat()
		"Equipment": _equipment()
		"Techniques": _arts()
		"Items": _items()
		"Gem": _gem()
		"Bonds": _bonds()
		"Chronicle": _chronicle()

# ---------------------------------------------------------------- tabs
## DESIGN/32: the Heaven-Mending Gem and the memories it has given back (the journal of the main story).
func _gem() -> void:
	var row := _row()
	row.add_theme_constant_override("separation", 26)
	var pic := PlaceView.named("sc_gem_found", Vector2(364, 300), 0.72)
	pic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(pic)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	row.add_child(col)
	var add := func(t: String, size: float, ink: Color) -> void:
		var l := Ui.label(t, size, ink)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(990, 0)
		col.add_child(l)
	add.call("The Heaven-Mending Gem 补天玉", 28, Color(0.1, 0.3, 0.2))
	if not Story.saw(life, "gem_awakening"):
		add.call("The gem has not called you yet.", 21, Color(0.24, 0.18, 0.13))
		return
	if Story.has_gem(life):
		add.call("It beats beside your heart, and nobody may know of it. Seclusion ×%.2f from the gem (it began at ×%.2f and can reach ×%.2f)." % [c.seed_mult, c.seed_base, c.seed_base * Cultivation.SEED_CAP_MULT], 21, Color(0.15, 0.1, 0.08))
	else:
		add.call("It is no longer with you. What it changed in you has stayed: seclusion ×%.2f." % c.seed_mult, 21, Color(0.15, 0.1, 0.08))
	add.call(Story.pull(life), 21, Color(0.24, 0.13, 0.38))
	var st := Story.stage(life)
	for i in Story.STAGES.size():
		var open := i < st and i < 3
		var realm_n: String = ["Qi Condensation", "Foundation Establishment", "Core Formation", "Nascent Soul"][i]
		_t(("%s: %s" % [Story.STAGES[i][0], Story.STAGES[i][1]]) if open else "%s: from %s." % [String(Story.STAGES[i][0]), realm_n], 20,
			Color(0.1, 0.3, 0.2) if open else Color(0.36, 0.3, 0.24))
	var keeps := Story.KEEPSAKES.keys().filter(func(k): return Story.saw(life, k))
	if not keeps.is_empty():
		_h("Keepsakes of your disciples")
		_t(" · ".join(keeps.map(func(k): return Story.KEEPSAKES[k])), 21)
	for ch in Story.memories(life):
		_h(ch[0])
		for m in ch[1]:
			_t(m, 21)

func _overview() -> void:
	_h("%s · %s" % [c.standing(), "Male" if c.gender == "male" else "Female"])
	if c.shown_root > 0:
		_t("The sect's book says your root has %s. It does not know the truth." % ("one plain element" if c.shown_root == 1 else "%d plain elements" % c.shown_root), 20, Color(0.24, 0.13, 0.38))
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(1390, 30)
	bar.max_value = 1.0
	bar.value = clampf(c.base / c.needed(), 0.0, 1.0)
	bar.show_percentage = false
	box.add_child(bar)
	_t("%s · cultivation base %d / %d%s" % [c.label(), roundi(c.base), roundi(c.needed()), "  · READY to break through" if c.bar_full() and not GoldenCore.at_end(c) else ""])
	if c.realm >= 3 and c.core > 0:   # DESIGN/39 G
		_t("%s: %s" % [GoldenCore.title(c.core), GoldenCore.effect(c.core)], 21, Color(0.24, 0.13, 0.38))
	if c.foundation >= 0:
		var g := c.foundation
		_t("%s Foundation (quality %s): power and Vitality ×%.2f · cultivation speed ×%.2f · breakthroughs %s%% · lifespan ×%.2f" % [
			Cultivation.FOUNDATION[g], Cultivation.num(roundi(c.foundation_score)), Cultivation.FOUNDATION_POWER[g], Cultivation.FOUNDATION_SPEED[g],
			Cultivation.signed(roundi(Cultivation.FOUNDATION_BT[g] * 100)), Cultivation.FOUNDATION_LIFE[g]], 21, Color(0.24, 0.13, 0.38))
	elif c.realm == 1:
		var fc := life.foundation_forecast()
		_t("If you built your Foundation now: %s (quality %s before fate: %s; best possible at %s: %s)." % [Cultivation.FOUNDATION[int(fc.grade)], Cultivation.num(roundi(fc.score)), fc.text, c.label(), Cultivation.FOUNDATION[int(fc.cap)]], 20, Color(0.24, 0.13, 0.38))
	# M1b.2b (your note 5): the basic combat numbers on the Overview
	var hs: Dictionary = life.fight_opts("hunt").hero_stats
	var gt := Gear.totals(c.equipped)
	var grid0 := GridContainer.new()
	grid0.columns = 5
	grid0.add_theme_constant_override("h_separation", 26)
	grid0.add_theme_constant_override("v_separation", 2)
	box.add_child(grid0)
	var spec := Arts.basic_spec(c.form, c.element(), {"affixes": [], "mastery": 5}, float(hs.power))
	for pair in [["Attack", "×%.2f (%d / hit)" % [float(hs.power), roundi(float(spec.dmg))]], ["Vitality", "%d" % roundi(float(hs.hp))],
			["Qi", "%d (+%.1f/s)" % [roundi(100.0 * float(hs.get("qi_max", 1.0))), 7.0 * (1.0 + float(hs.qi_regen))]],
			["Defence", "%s damage taken" % Cultivation.damage_taken(float(hs.dr))], ["Crit", "%d%% · ×%.1f" % [roundi(float(hs.crit) * 100.0), 1.0 + float(hs.get("crit_dmg", 0.8))]],
			["Move", "%d" % roundi(330.0 * (1.0 + float(gt.move)))], ["Divine Sense", "×%.2f pool" % float(hs.get("ds_max", 1.0))],
			["Flying swords", "%d" % int(hs.get("swords", 3))], ["Soul attack", "×%.2f" % float(hs.get("soul", 1.0))], ["Realm tier", "%.2f" % float(hs.tier)]]:
		var cell := VBoxContainer.new()
		cell.add_child(Ui.label(pair[0], 17, Color(0.3, 0.14, 0.08)))
		cell.add_child(Ui.label(pair[1], 21))
		grid0.add_child(cell)
	_t("Spiritual root: %s" % Talents.root_name(c.root))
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
		nm.custom_minimum_size = Vector2(300, 0)
		nm.tooltip_text = Attributes.DESC[k]
		nm.mouse_filter = Control.MOUSE_FILTER_PASS
		grid.add_child(nm)
		var base := float(c.attrs.get(k, 15.0))
		var val := Ui.label(Attributes.fortune_word(v) if k == "fortune" else "%d  %s%s" % [roundi(v), Attributes.grade(v), "  (+%d gifts)" % roundi(v - base) if absf(v - base) >= 1.0 else ""], 21)
		val.custom_minimum_size = Vector2(360, 0)
		val.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		grid.add_child(val)
		var ds := Ui.label(Attributes.DESC[k], 16, Color(0.25, 0.18, 0.12))
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ds.custom_minimum_size = Vector2(690, 0)
		grid.add_child(ds)
	_t("Training and pills stop at %d in this realm (events and talents can go beyond). Heart demon at your next major breakthrough ×%.2f." % [roundi(Attributes.soft_cap(c.realm)), life.heart_demon_mult()], 19, Color(0.24, 0.18, 0.13))
	_h("Personality 性情")
	var known := People.known_traits(life)
	_t("You are known as %s." % ", ".join(known.map(func(k): return People.WORD[k])) if not known.is_empty() else "Nobody can say yet what kind of person you are. Your choices and the way you talk will settle it; a strong trait (25 or more) opens choices of its own.", 20)
	var pg := GridContainer.new()
	pg.columns = 3
	pg.add_theme_constant_override("h_separation", 16)
	pg.add_theme_constant_override("v_separation", 4)
	box.add_child(pg)
	for ax in People.AXES:
		var v := People.persona(life, ax)
		var opp: String = People.OPPOSITE[ax]
		var a := Ui.label("%s %s" % [People.WORD[opp], People.CN[opp]], 20, Color(0.55, 0.1, 0.05) if v <= -People.KNOWN else Color(0.25, 0.18, 0.12))
		a.custom_minimum_size = Vector2(330, 0)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pg.add_child(a)
		var bar2 := ProgressBar.new()
		bar2.custom_minimum_size = Vector2(620, 24)
		bar2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar2.min_value = -100.0
		bar2.max_value = 100.0
		bar2.value = v
		bar2.show_percentage = false
		pg.add_child(bar2)
		pg.add_child(Ui.label("%s %s" % [People.WORD[ax], People.CN[ax]], 20, Color(0.55, 0.1, 0.05) if v >= People.KNOWN else Color(0.25, 0.18, 0.12)))
	_h("Standing")
	_t("Karma %s · Heaven's attention %d · Impurity %d%s · Infamy %d" % [Cultivation.signed(roundi(c.karma)), roundi(c.heaven_attention), roundi(c.impurity),
		" (breakthroughs −%d%%)" % roundi(0.3 * c.impurity) if c.impurity >= 1.0 else "", roundi(c.infamy)])
	if c.injury_days > 0.0:
		_t("Injured: %d days left (gains halved)." % ceili(c.injury_days), 21, Color(0.55, 0.1, 0.05))
	_t("Seclusion here: Qi %.1f · place ×%.2f · %.2f cultivation base/day" % [life.density, life.place_mult(), life.speed_here()])
	_t("Spirit stones: %d" % c.spirit_stones)
	_t("At %s." % WorldMap.place_text(c.location))
	var caves := []
	for id in c.caves:
		var cv: Dictionary = c.caves[id]
		if String(cv.kind) == "rent" and c.day > float(cv.until):
			continue
		caves.append("%s (Qi %.1f%s)" % [WorldMap.loc(id).name, float(cv.qi), ", rented" if String(cv.kind) == "rent" else ""])
	_t("Your caves: " + ", ".join(caves))

# ---------------------------------------------------------------- M1b.2: talents
func _talents() -> void:
	_h("Spiritual root · %s" % Talents.tier_name(c.root))
	for b in Talents.root_bars(c.root):
		var n := int(b[1])
		var col := Color(Arts.ELEMENTS[b[0]].col).darkened(0.6) if Arts.ELEMENTS.has(b[0]) else Color.BLACK
		var row := HBoxContainer.new()   # the names in one column, so the bars start in line
		row.add_theme_constant_override("separation", 10)
		var nm := Ui.label(Talents.el_name(b[0]), 22, col)
		nm.custom_minimum_size.x = Ui.fs(22) * 5.0
		row.add_child(nm)
		row.add_child(Ui.label("%s%s  %d" % ["■".repeat(n / 10), "□".repeat(10 - n / 10), n], 22, col))
		box.add_child(row)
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
		_t("Clashing elements in your root (%d): techniques cost +%d%% Qi." % [nclash, 5 * nclash], 20, Color(0.45, 0.12, 0.08))
	_t("You resist %s (−15%% damage); %s overcomes your %s (+15%% damage to you). Places of your elements speed seclusion: here ×%.2f." % [
		", ".join(Talents.root_set(c.root).map(func(e): return Talents.el_name(e))), Talents.el_name(life._overcomer(String(Talents.best(c.root)[0]))),
		Talents.el_name(String(Talents.best(c.root)[0])), life.place_mult()], 19, Color(0.22, 0.16, 0.12))
	var keys := {"physique": "V", "bone": "B", "eye": "N"}
	for pair in c.talent_slots():
		var kind: String = pair[0]
		var t: Dictionary = pair[1]
		_h(Talents.KIND_NAME[kind])
		if t.is_empty() or String(t.get("id", "")) == "":
			_t("None. Bloodline treasures, fated encounters or plunder may change that.", 20, Color(0.24, 0.18, 0.13))
			continue
		var d := Talents.data(kind, String(t.id))
		var st := int(t.get("stage", 0))
		var hr := _row()
		var ip := "res://art/icons/talents/%s.png" % String(t.id)
		if ResourceLoader.exists(ip):
			var ic := TextureRect.new()
			ic.texture = load(ip)
			ic.custom_minimum_size = Vector2(84, 84)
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
			_t("Awakened ability: %s (%s) — %s" % [sk.name, how, "unlocked, level %d" % (st + int(d.get("skill_bonus", 0))) if st >= 1 else "wakes at Foundation"], 20, Color(0.25, 0.2, 0.4) if st >= 1 else Color(0.28, 0.22, 0.17))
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
	_t("Vitality %d · Power ×%.2f · Realm tier %.2f" % [roundi(float(hs.hp)), float(hs.power), float(hs.tier)])
	var parts := []
	if c.foundation >= 0: parts.append("%s Foundation ×%.2f" % [Cultivation.FOUNDATION[c.foundation], Cultivation.FOUNDATION_POWER[c.foundation]])
	if GoldenCore.power(c) != 1.0: parts.append("%s ×%.2f" % [GoldenCore.title(c.core), GoldenCore.power(c)])
	if float(gt.power) > 0.0: parts.append("weapon +%d%% power" % roundi(float(gt.power) * 100))
	if float(gt.hp) > 0.0: parts.append("robe +%d%% Vitality" % roundi(float(gt.hp) * 100))
	if c.injury_days > 0.0: parts.append("injured −15% power")
	if c.declining(): parts.append("old age −10%")
	if not parts.is_empty():
		_t("From: " + ", ".join(parts), 19, Color(0.24, 0.18, 0.13))
	_t("Qi %d (+%.1f/s) · damage taken %s · crit %d%% (×%.1f) · movement %d" % [roundi(100.0 * float(hs.get("qi_max", 1.0))), 7.0 * (1.0 + float(hs.qi_regen)),
		Cultivation.damage_taken(float(hs.dr)), roundi(float(hs.crit) * 100), 1.0 + float(hs.get("crit_dmg", 0.8)), roundi(330.0 * (1.0 + float(gt.move)))])
	_t("Technique Qi cost ×%.2f · cooldowns ×%.2f · divine sense pool ×%.2f · soul attacks ×%.2f · flying swords %d%s" % [float(hs.get("qi_cost", 1.0)),
		float(hs.get("cd_mult", 1.0)), float(hs.get("ds_max", 1.0)), float(hs.get("soul", 1.0)), int(hs.get("swords", 3)),
		" · Vitality regeneration %.1f%%/s" % (float(hs.regen) * 100.0) if float(hs.get("regen", 0.0)) > 0.0 else ""], 20)
	var sk_names := []
	for t in hs.get("skills", []):
		if String(t[0]) != "":
			sk_names.append("%s (level %d)" % [Arts.tech(String(t[0])).name, int(t[1])])
	_t("Awakened abilities on V / B / N: " + (", ".join(sk_names) if sk_names.size() > 0 else "none yet (talents wake at Foundation)"), 20, Color(0.25, 0.2, 0.4))
	_t("Basic art: %s · %s — %d damage per hit, %.1f hits/s, range ≈ %d, %d projectile(s)." % [Arts.FORMS[c.form].name, el.name,
		roundi(float(spec.dmg)), 1.0 / float(spec.interval), roundi(float(spec.speed) * float(spec.life)), int(spec.count)])
	var fx := []
	for k in ["burn", "slow", "crit", "armor_break", "poison", "heal_on_hit", "stun_build", "chain", "chill", "lifesteal",
			"poison_stack", "ground_burn", "pull", "confuse", "blind", "vs_impure", "cleanse", "pierce_def", "time_slow", "chaos"]:
		if el.has(k): fx.append(String(FX_WORDS.get(k, k.replace("_", " "))))
	_t("Element %s on hit: %s." % [el.name, ", ".join(fx) if fx.size() > 0 else "none (pure Qi)"])
	_t("Dash stamina 3 (+0.9/s). Your shots hit harder against lower realms and weaker against higher ones.", 19, Color(0.24, 0.18, 0.13))

func _equipment() -> void:
	# M1b.2b paper doll (DESIGN/13 §5): slots around your figure, your bag on the right. Drag to equip or unequip,
	# right-click for the quick way; hover to compare.
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 4)
	row.add_child(left)
	var fig := PersonFigure.new()   # your own fighter (DESIGN/25)
	fig.custom_minimum_size = Vector2(340, 780)
	fig.show_hero(c)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 4)
	for sl in ["head", "pendant", "robe", "belt", "boots"]:
		left.add_child(_slot_box(sl))
	row.add_child(fig)
	row.add_child(right)
	for sl in ["weapon", "ring1", "ring2", "artifact1", "artifact2", "flying"]:
		right.add_child(_slot_box(sl))
	# the bag
	var bag_col := VBoxContainer.new()
	bag_col.add_theme_constant_override("separation", 8)
	row.add_child(bag_col)
	bag_col.add_child(Ui.label("Your Storage Ring", 28, Color(0.35, 0.12, 0.08)))
	var hint := Ui.label("Drag an item onto a slot to wear it, or a slot onto the storage ring to take it off. Right-click does the same. Hover to compare.", 16, Color(0.24, 0.18, 0.13))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(620, 0)
	bag_col.add_child(hint)
	var bag := BagArea.new()
	bag.panel = self
	bag.custom_minimum_size = Vector2(630, 420)
	bag_col.add_child(bag)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	bag.add_child(grid)
	var any := false
	for id in c.gear:
		var spare := int(c.gear[id]) - c.equipped.values().count(id)
		for k in spare:
			any = true
			var cell := GearCell.new()
			cell.panel = self
			cell.gear_id = String(id)
			cell.tooltip_text = _gear_tip(String(id))
			grid.add_child(cell)
	if not any:
		var e := Ui.label("Empty. Town markets sell equipment; cultivators and beast kings drop it.", 18, Color(0.24, 0.18, 0.13))
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		e.custom_minimum_size = Vector2(590, 0)
		grid.add_child(e)
	var gt := Gear.totals(c.equipped)
	var sums := []
	for k in Attributes.LIST:
		var ab := Gear.attr_bonus(c.equipped, k)
		if ab > 0.0:
			sums.append("%s +%d" % [Attributes.NAME[k], roundi(ab)])
	var tot := Ui.label("Worn: power +%d%%, Vitality +%d%%, damage taken %s, Qi +%d%%, crit +%d%%, move +%d%%%s%s" % [roundi(float(gt.power) * 100), roundi(float(gt.hp) * 100),
		Cultivation.damage_taken(float(gt.dr)), roundi(float(gt.qi) * 100), roundi(float(gt.crit) * 100), roundi(float(gt.move) * 100),
		(" · " + ", ".join(sums)) if not sums.is_empty() else "", (" · travel ×%.2f" % float(gt.travel)) if float(gt.travel) < 1.0 else ""], 18, Color(0.15, 0.25, 0.12))
	tot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tot.custom_minimum_size = Vector2(620, 0)
	bag_col.add_child(tot)

func _slot_box(sl: String) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var sb := SlotBox.new()
	sb.panel = self
	sb.slot = sl
	sb.gear_id = String(c.equipped.get(sl, ""))
	sb.locked = not life.slot_open(sl)
	sb.tooltip_text = (_gear_tip(sb.gear_id) if sb.gear_id != "" else "%s: empty" % Gear.SLOT_NAME[sl]) if not sb.locked else "Opens at Foundation with Divine Sense %d (you have %d)." % [roundi(Gear.ARTIFACT2_DS), roundi(c.attr("divine_sense"))]
	v.add_child(sb)
	var l := Ui.label(Gear.SLOT_NAME[sl], 14, Color(0.3, 0.14, 0.08))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(170, 0)
	v.add_child(l)
	return v

## Tooltip: the item, and what it changes against what you wear in that kind of slot.
func _gear_tip(id: String) -> String:
	if id == "":
		return ""
	var it: Dictionary = Gear.item(id)
	var t := "%s · %s-grade %s\n%s" % [Gear.item_name(id, c.form), String(it.grade).capitalize(), String(Gear.SLOT_NAME.get(it.slot, it.slot)).to_lower(), Gear.describe(id)]
	if Craft.story_of(life, id) != "":
		t += "\n" + Craft.story_of(life, id)
	var worn := Gear.slots_for(id).map(func(s): return String(c.equipped.get(s, ""))).filter(func(x): return x != "" and x != id)
	if not worn.is_empty() and not c.equipped.values().has(id):
		t += "\nReplaces %s: %s" % [Gear.item_name(String(worn[0]), c.form), Gear.describe(String(worn[0]))]
	return t

func gear_equip(id: String, sl := "") -> void:
	if life.equip(id, sl):
		life.autosave()
	_show("Equipment")

func gear_unequip(sl: String) -> void:
	life.unequip(sl)
	life.autosave()
	_show("Equipment")

## An equipment slot: shows what you wear; accepts drops of fitting gear; drag it out (or right-click) to take it off.
class SlotBox extends Control:
	var panel
	var slot := ""
	var gear_id := ""
	var locked := false
	var icon: Texture2D
	func _ready() -> void:
		custom_minimum_size = Vector2(106, 106)
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_STOP
		if gear_id != "":
			icon = Ui.item_icon(gear_id)
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.14, 0.09, 0.06, 0.92) if not locked else Color(0.3, 0.27, 0.24, 0.8))
		var gc: Color = Gear.GRADE_COL.get(String(Gear.item(gear_id).get("grade", "")), Color(0.8, 0.62, 0.3))
		draw_rect(r.grow(-2), gc if gear_id != "" else Color(0.8, 0.62, 0.3, 0.6), false, 3.0)
		if icon:
			draw_texture_rect(icon, r.grow(-10), false)
		elif locked:
			draw_string(UiTheme.brush_font(), Vector2(34, 70), "锁", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(0.85, 0.8, 0.7))
	func _get_drag_data(_at: Vector2):
		if gear_id == "":
			return null
		var pv := TextureRect.new()
		pv.texture = icon
		pv.custom_minimum_size = Vector2(72, 72)
		pv.size = Vector2(72, 72)
		pv.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		set_drag_preview(pv)
		return {"gear": gear_id, "from": slot}
	func _can_drop_data(_at: Vector2, data) -> bool:
		return not locked and data is Dictionary and data.has("gear") and Gear.slots_for(String(data.gear)).has(slot)
	func _drop_data(_at: Vector2, data) -> void:
		panel.gear_equip(String(data.gear), slot)
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT and gear_id != "":
			panel.gear_unequip(slot)

## An item in the bag: drag it onto a slot (or right-click to wear it in the first fitting slot).
class GearCell extends Control:
	var panel
	var gear_id := ""
	var icon: Texture2D
	func _ready() -> void:
		custom_minimum_size = Vector2(96, 96)
		mouse_filter = Control.MOUSE_FILTER_STOP
		icon = Ui.item_icon(gear_id)
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.96, 0.92, 0.82, 0.9))
		draw_rect(r.grow(-2), Gear.GRADE_COL.get(String(Gear.item(gear_id).grade), Color.GRAY), false, 3.0)
		if icon:
			draw_texture_rect(icon, r.grow(-8), false)
		else:
			draw_string(ThemeDB.fallback_font, Vector2(6, 50), Gear.item_name(gear_id).left(10), HORIZONTAL_ALIGNMENT_LEFT, -1, Ui.fs(13), Color.BLACK)
	func _get_drag_data(_at: Vector2):
		var pv := TextureRect.new()
		pv.texture = icon
		pv.custom_minimum_size = Vector2(72, 72)
		pv.size = Vector2(72, 72)
		pv.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		set_drag_preview(pv)
		return {"gear": gear_id, "from": ""}
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			panel.gear_equip(gear_id)

## The bag as a drop target: drop a worn item here to take it off.
class BagArea extends PanelContainer:
	var panel
	func _ready() -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.85, 0.78, 0.62, 0.35)
		sb.border_color = Color(0.6, 0.45, 0.25)
		sb.set_border_width_all(2)
		sb.set_content_margin_all(10)
		add_theme_stylebox_override("panel", sb)
		mouse_filter = Control.MOUSE_FILTER_STOP
	func _can_drop_data(_at: Vector2, data) -> bool:
		return data is Dictionary and String(data.get("from", "")) != ""
	func _drop_data(_at: Vector2, data) -> void:
		panel.gear_unequip(String(data.from))

var _slot := "t0"   # the slot whose arts are shown below

## Playtest 7, note 3: choose your arts outside of battle too. The sets are kept (Cultivator.sets).
func _arts() -> void:
	var r := _row()
	for i in 3:
		var b := _b("Set %d%s" % [i + 1, " (in use)" if i == c.set_now else ""], func():
			c.set_now = i
			life.autosave()
			_show("Techniques"), r)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.disabled = i == c.set_now
	_t("Tab changes the set in battle. Click a slot, then choose an art below.", 19, Color(0.24, 0.18, 0.13))
	var st: Dictionary = c.sets[c.set_now]
	var g := _cards(3)
	var kind := "skill"
	for s in Arts.SLOTS:
		var id := Arts.in_slot(st, s[0])
		if s[0] == _slot:
			kind = s[1]
		var shut := ArtBook.shut(c, s[0])
		_card(g, id, s[2] if s[1] == "skill" else "%s · %s" % [s[2], s[3]], "closed: " + shut if shut != "" else String(Arts.tech(id).get("name", "empty")), s[0] == _slot, func():
			_slot = s[0]
			_show("Techniques"))
	if _slot != "move":
		var on := bool((st.auto as Dictionary).get(_slot, false))
		_b("Use it by itself in battle: %s" % ("ON" if on else "OFF"), func():
			st.auto[_slot] = not on
			life.autosave()
			_show("Techniques"))
	_h({"skill": "Techniques you know", "divine": "Divine arts you know", "mystic": "Mystical abilities you know", "move": "Movement arts you know"}[kind])
	var g2 := _cards(2)
	var mine := ArtBook.known(c, kind)
	if mine.is_empty():
		_t("None yet.", 20, Color(0.24, 0.18, 0.13))
	for id in mine:
		var d := Arts.tech(id)
		var st_now := ArtBook.step_of(c, id)
		var cost := []
		if int(d.qi) > 0: cost.append("%d Qi" % int(d.qi))
		if int(d.ds) > 0: cost.append("%d divine sense" % int(d.ds))
		if float(d.cd) > 0.0: cost.append("every %d breaths" % ceili(float(d.cd)))
		if kind == "divine": cost.append("needs a full charge")
		var go := ArtBook.to_go(c, id)
		_card(g2, id, (String(d.name) + " " + String(d.get("zh", ""))).strip_edges(), "%s%s\n%s%s" % [Arts.DESC[id], "" if cost.is_empty() else "\n" + " · ".join(cost), ArtBook.STEPS[st_now][0], " · practice " + go if go != "" else ""], id == Arts.in_slot(st, _slot), func():
			Arts.put_slot(st, _slot, id)
			life.autosave()
			_show("Techniques"))
	var far: Array = Arts.LEARNED[kind].filter(func(id): return not c.arts.has(id))
	if not far.is_empty():
		_h("Arts you have not learned")
		for id in far:
			_t("%s. %s\n%s" % [Arts.TECH[id].name, Arts.DESC[id], ArtBook.where(id)], 18, Color(0.3, 0.23, 0.17))
	_h("Aptitude 资质")
	_t("You are a %s. An aptitude makes your strikes stronger and your arts easier to learn. It grows when you fight with that weapon, up to %d above your birth." % [ArtBook.CALLED.get(c.form, c.form), int(ArtBook.GROW)], 19, Color(0.24, 0.18, 0.13))
	_t(" · ".join(ArtBook.WEAPONS.map(func(w): return "%s %d" % [String(w).capitalize(), roundi(float(c.apt.get(w, 0.0)))])), 21)
	_h("Basic art (your normal attack)")
	var g3 := _cards(2)
	for i in c.manuals.size():
		var m: Dictionary = c.manuals[i]
		var aff := Affixes.describe(m.affixes, int(m.get("mastery", 5))) if not (m.get("affixes", []) as Array).is_empty() else ""
		_card(g3, "form:" + String(m.form), m.get("name", "Manual"), "%s · %s grade%s" % [Arts.FORMS[m.form].name, String(m.get("grade", "mortal")).capitalize(), "\n" + aff if aff != "" else ""], i == c.basic_art(), func():
			c.use_art(i)
			life.autosave()
			_show("Techniques"))

func _cards(n: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = n
	g.set_meta("w", (1390.0 - 12.0 * (n - 1)) / n)
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 10)
	box.add_child(g)
	return g

## One art as a card: picture, name, what it does. The chosen one is lit.
func _card(g: GridContainer, id: String, head: String, body: String, on: bool, cb: Callable) -> Button:
	var w: float = g.get_meta("w")
	var b := Button.new()
	b.toggle_mode = true
	b.button_pressed = on
	b.focus_mode = Control.FOCUS_NONE
	b.name = "art_" + id.replace(":", "_")
	b.pressed.connect(cb)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	row.position = Vector2(14, 12)
	b.add_child(row)
	var pic := TextureRect.new()
	var path := "res://art/icons/forms/%s.png" % id.substr(5) if id.begins_with("form:") else "res://art/icons/skills/%s.png" % id
	pic.texture = load(path) if ResourceLoader.exists(path) else null
	pic.custom_minimum_size = Vector2(72, 72)
	pic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pic)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	for x in [[head, 20, Color(1.0, 0.86, 0.55)], [body, 18, Color(0.96, 0.92, 0.84)]]:
		var l := Ui.label(x[0], x[1], x[2])
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(w - 112, 0)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(l)
	g.add_child(b)
	b.custom_minimum_size = Vector2(w, 100)
	row.minimum_size_changed.connect(func(): b.custom_minimum_size.y = maxf(100, row.get_combined_minimum_size().y + 24))
	return b

func _items() -> void:
	_h("Pills and items")
	var any := false
	for id in Cultivation.HUB_ITEMS:
		var n := int(c.items.get(id, 0))
		if n <= 0:
			continue
		any = true
		var it: Dictionary = Cultivation.HUB_ITEMS[id]
		var halo := Craft.fine(c, id)   # DESIGN/39
		if id in ["foundation_pill", "core_pill", "soul_pill"]:
			_t("%s ×%d%s — swallowed at the tribulation." % [it.name, n, "" if halo == 0 else " (%d with a halo)" % halo])
			continue
		if id == "escape_talisman":
			_t("%s ×%d — %s" % [it.name, n, it.desc])
			continue
		Ui.with_icon(_b("Use %s (×%d%s): %s" % [it.name, n, "" if halo == 0 else ", %d with a halo" % halo, it.desc], func():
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
	_h("Carried into battle (pouch, keys 1–5)")
	var quick := []
	for id in c.combat_items:
		if int(c.combat_items[id]) > 0:
			var nm := String(id)
			for it in Arts.ITEMS:
				if it.id == id:
					nm = it.name
			quick.append("%s ×%d" % [nm, int(c.combat_items[id])])
	_t(", ".join(quick) if not quick.is_empty() else "Nothing.")
	_h("Materials: beasts, herbs, ores")
	var mats := []
	for m in c.materials:
		mats.append("%s ×%d" % [m, int(c.materials[m])])
	_t(", ".join(mats) + " (sell at a market)" if not mats.is_empty() else "None.")

## DESIGN/35 §7: friends, rivals, enemies, and your name in every place.
func _bonds() -> void:
	var some := false
	var fam := []   # DESIGN/40: the family
	for id in Kin.parents(life, "me") + Kin.children(life, "me"):
		var q := Kin.person(life, id)
		var w := Kin.word(life, id, "me")
		if w == "":
			continue
		var nm := String(q.get("name", Kin.tree(life).get(id, {}).get("name", "")))
		fam.append("%s, your %s%s" % [nm, w, ", %d" % floori(float(q.age)) if not q.is_empty() and q.alive else ", dead"])
	for h in Legacy.heroes(life):
		if not Kin.me(life) == h.id and Kin.word(life, h.id, "me") == "":
			fam.append("%s, who carried the gem before you" % h.name)
	if not fam.is_empty():
		some = true
		_h("Family and forebears")
		_t(". ".join(fam) + ".")
	var due: Dictionary = life.world.get("due", {})
	if not due.is_empty():
		_t("A child will be born in about %d days." % maxi(1, ceili(float(due.day) - c.day)), 20, Color(0.45, 0.1, 0.18))
	var loves := Love.partners(life)
	if not loves.is_empty():
		some = true
		_h("Love")
		_t(". ".join(loves.map(func(p): return "%s, %s, at %s" % [p.name, "your Dao companion" if Love.bond(p) == "spouse" else "your lover", WorldMap.loc(p.loc).get("name", "")])) + ".")
	for k in [["sworn", "Sworn siblings"], ["friend", "Friends"], ["rival", "Rivals"], ["enemy", "Enemies"]]:
		var them := Bonds.tied(life, k[0])
		if them.is_empty():
			continue
		some = true
		_h(k[1])
		var row := HFlowContainer.new()
		row.add_theme_constant_override("h_separation", 14)
		row.custom_minimum_size = Vector2(1390, 0)
		box.add_child(row)
		for p in them:
			var v := VBoxContainer.new()
			v.custom_minimum_size = Vector2(250, 0)
			var pic := PersonPortrait.new()
			pic.cover = true
			pic.show_layers(Souls.layers(life, p), true)
			pic.feel(Mood.of_opinion(Bonds.opinion(life, p)), true)
			var fr := PersonPortrait.framed(pic, Vector2(130, 150))
			fr.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			v.add_child(fr)
			var l := Ui.label("%s\n%s\nlast seen: %s" % [p.name, Souls.shown(p), WorldMap.loc(p.home).get("name", "")], 17)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(250, 0)
			v.add_child(l)
			row.add_child(v)
	var hate := Souls.living(life).filter(func(p): return Bonds.grudge(p, "me", c.day) > 0)
	if not hate.is_empty():
		some = true
		_h("Grudges against you")
		for p in hate:
			_t("%s, %s: %s. %s" % [p.name, Souls.shown(p), Bonds.LEVEL[Bonds.grudge(p, "me", c.day)], p.grudge.me.why], 20)
	if not some:
		_t("You have no friends yet, and no enemies. Speak with the cultivators you meet: what you give and what you take is remembered.", 21)
	_h("Your name in the world")
	var any := false
	for loc in WorldMap.LOCATIONS:
		var f := Deeds.fame(life, loc)
		if (f.best as Dictionary).is_empty():
			continue
		any = true
		var way := Deeds.way(f.best, loc)
		_t("%s: %s. \"%s\"%s" % [WorldMap.loc(loc).name, f.word, BondsText.rumour(life, f.best, loc), "  (heard by way of %s)" % ", ".join(way.slice(0, -1)) if way.size() > 1 else ""], 20)
	if not any:
		_t("Nobody speaks of you yet.", 21)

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
