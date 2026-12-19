class_name CombatHud
extends Control
## Duel-layout HUD everywhere (combat v2.1):
## top-left you (name, realm, Vitality + Shield, Qi, status icons) · top-right target/boss ·
## top-centre fight title + timer · bottom-centre skill bar · bottom-left quick items + companion commands ·
## bottom-right Run (flee chance) + loot/kill feed · flee arrows at arena edges.

var world: CombatWorld
var log_lines: Array = []
var brush: Font

const INK := Color(0.12, 0.11, 0.1, 0.82)
const GOLD := Color(0.85, 0.7, 0.4)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	brush = load("res://fonts/MaShanZheng-Regular.ttf")

func push_log(text: String, col: Color) -> void:
	log_lines.append({"text": text, "col": col, "t": 0.0})
	if log_lines.size() > 5:
		log_lines.pop_front()

func _process(dt: float) -> void:
	for l in log_lines:
		l.t += dt
	log_lines = log_lines.filter(func(l): return l.t < 10.0)
	queue_redraw()

func _font() -> Font:
	return ThemeDB.fallback_font

const PAPER := Color(0.96, 0.94, 0.88, 0.92)

## Text drawn over the pale battleground: dark ink with a light paper outline so it always reads.
func _t(pos: Vector2, text: String, size: int, col: Color, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0, font: Font = null) -> void:
	var f := font if font else _font()
	draw_string_outline(f, pos, text, align, width, size, maxi(3, size / 5), PAPER)
	draw_string(f, pos, text, align, width, size, col)

func _bar(pos: Vector2, w: float, h: float, frac: float, col: Color, right := false, shield_frac := 0.0) -> void:
	# ornamented bar: dark ink frame with gold tips
	draw_rect(Rect2(pos - Vector2(3, 3), Vector2(w + 6, h + 6)), Color(0.05, 0.05, 0.05, 0.85))
	draw_rect(Rect2(pos, Vector2(w, h)), Color(0.18, 0.05, 0.05, 0.9))
	var fw := w * clampf(frac, 0, 1)
	draw_rect(Rect2(pos + Vector2(w - fw if right else 0.0, 0), Vector2(fw, h)), col)
	if shield_frac > 0.0:
		var sw := w * clampf(shield_frac, 0, 1)
		draw_rect(Rect2(pos + Vector2(w - sw if right else 0.0, 0), Vector2(sw, h * 0.35)), Color(0.95, 0.95, 1.0, 0.9))
	for x in [pos.x - 10, pos.x + w + 10]:
		draw_colored_polygon(PackedVector2Array([Vector2(x, pos.y + h / 2 - 8), Vector2(x + 6, pos.y + h / 2), Vector2(x, pos.y + h / 2 + 8), Vector2(x - 6, pos.y + h / 2)]), GOLD)

func _icons(pos: Vector2, a: Actor, right := false) -> void:
	var list: Array = []
	if a.buff_t > 0.0: list.append(["↑", Color(0.95, 0.6, 0.2), ""])
	if a.domain_buff: list.append(["墨", Color(0.3, 0.3, 0.35), ""])
	if a.shield > 0.0: list.append(["盾", Color(0.6, 0.85, 1.0), ""])
	if a.burn_t > 0.0: list.append(["火", Color(1, 0.45, 0.15), ""])
	if a.chill > 0: list.append(["冰", Color(0.6, 0.9, 1.0), str(a.chill)])
	if a.slow_t > 0.0: list.append(["缓", Color(0.4, 0.6, 1.0), ""])
	if a.poison_t > 0.0: list.append(["毒", Color(0.4, 0.9, 0.3), ""])
	if a.armor_break_t > 0.0: list.append(["破", Color(0.9, 0.85, 0.6), ""])
	if a.stun_t > 0.0 or a.freeze_t > 0.0: list.append(["晕", Color(1, 1, 0.4), ""])
	if a.root_t > 0.0: list.append(["缚", Color(0.8, 0.6, 0.3), ""])
	for i in list.size():
		var c := pos + Vector2((-i if right else i) * 34.0, 0)
		draw_circle(c, 14, Color(0.06, 0.06, 0.06, 0.85))
		draw_arc(c, 14, 0, TAU, 24, list[i][1], 2.0)
		draw_string(brush, c + Vector2(-10, 8), list[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, list[i][1])
		if list[i][2] != "":
			draw_string(_font(), c + Vector2(6, 16), list[i][2], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)

func _draw() -> void:
	if world == null or world.player == null:
		return
	var p := world.player
	var f := _font()
	# ---- top-left: you
	_t(Vector2(28, 52), p.fname, 40, Color(0.1, 0.09, 0.08), HORIZONTAL_ALIGNMENT_LEFT, -1, brush)
	_t(Vector2(28 + _w(p.fname, 40) + 16, 48), p.realm_name, 17, Color(0.25, 0.22, 0.18))
	var hpmax := p.max_hp if p.max_hp < 1e8 else 1.0
	_bar(Vector2(46, 66), 400, 18, p.hp / p.max_hp, Color(0.78, 0.1, 0.1), false, p.shield / hpmax)
	draw_string(f, Vector2(54, 81), ("%d / %d" % [p.hp, p.max_hp]) + (("   Shield %d" % p.shield) if p.shield > 0 else "") if p.max_hp < 1e8 else "∞", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
	_bar(Vector2(46, 92), 300, 10, p.qi / p.max_qi, Color(0.2, 0.7, 0.75))
	draw_string(f, Vector2(54, 102), "%d / %d" % [p.qi, p.max_qi], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)
	_icons(Vector2(46, 128), p)
	if world.player_auto:
		_t(Vector2(28, 168), "AUTO-BATTLE (T)", 18, Color(0.55, 0.35, 0.05))
	# ---- top-right: target / boss
	var t = world.hud_target()
	if t:
		var nm: String = t.fname
		_t(Vector2(1892 - _w(nm, 40), 52), nm, 40, Color(0.1, 0.09, 0.08), HORIZONTAL_ALIGNMENT_LEFT, -1, brush)
		var rl: String = ("Boss · " if t.kind == "boss" else "") + t.realm_name
		_t(Vector2(1892 - _w(nm, 40) - 16 - _w(rl, 17), 48), rl, 17, Color(0.25, 0.22, 0.18))
		var tmax: float = t.max_hp if t.max_hp < 1e8 else 1.0
		_bar(Vector2(1474, 66), 400, 18, t.hp / t.max_hp, Color(0.78, 0.1, 0.1), true, t.shield / tmax)
		if t.max_hp < 1e8:
			draw_string(f, Vector2(1474, 81), "%d / %d" % [t.hp, t.max_hp], HORIZONTAL_ALIGNMENT_RIGHT, 392, 14, Color.WHITE)
		_icons(Vector2(1874, 108), t, true)
	# ---- top-centre: title + timer
	_t(Vector2(0, 30), world.title, 20, Color(0.35, 0.22, 0.05), HORIZONTAL_ALIGNMENT_CENTER, 1920)
	var secs := int(world.elapsed)
	_t(Vector2(0, 56), "%02d:%02d" % [secs / 60, secs % 60], 22, Color(0.1, 0.09, 0.08), HORIZONTAL_ALIGNMENT_CENTER, 1920)
	# ---- bottom-centre: skill bar
	var lo := p.loadout()
	var slots := [
		["LMB", "basic", Arts.FORMS[lo.get("basic", {}).get("form", "spell")].name + " · " + Arts.ELEMENTS[p.element].name],
		["RMB", "t0", ""], ["Q", "t1", ""], ["E", "t2", ""], ["R", "divine", ""], ["F", "mystic", ""],
	]
	var x0 := 960.0 - 380.0
	for i in slots.size():
		_skill_box(Vector2(x0 + i * 92, 960), slots[i], p)
	_util_box(Vector2(x0 + 6 * 92 + 40, 960), "Space", Arts.tech(lo.get("move", "")).get("short", "Move"), p.stamina, p.max_stamina, true)
	_util_box(Vector2(x0 + 7 * 92 + 40, 960), "Shift", "Ward", p.qi, p.max_qi, false, p.warding())
	# ---- bottom-left: quick items + companion strip
	_t(Vector2(24, 950), "Quick 1 – 5", 16, Color(0.15, 0.13, 0.1))
	for i in 5:
		var r := Rect2(24 + i * 64, 960, 58, 52)
		draw_rect(r, INK)
		draw_rect(r, Color(0.5, 0.45, 0.35, 0.8), false, 1.5)
		if i < world.hero.items.size():
			var it: Dictionary = world.hero.items[i]
			var col := Color(0.95, 0.93, 0.88) if it.count > 0 else Color(0.5, 0.5, 0.5)
			draw_string(f, r.position + Vector2(4, 14), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.8, 0.8, 0.8))
			draw_string(f, r.position + Vector2(0, 32), it.short, HORIZONTAL_ALIGNMENT_CENTER, 58, 13, col)
			draw_string(f, r.position + Vector2(0, 48), "×%d" % it.count, HORIZONTAL_ALIGNMENT_CENTER, 58, 12, col)
	if world.party.size() > 1:
		var cmd: String = world.party[1].command if world.party[1] != p else (world.party[0].command if world.party.size() > 0 else "focus")
		var items := [["F1 Focus", "focus"], ["F2 Guard Me", "guard"], ["F3 Fall Back", "fallback"], ["G Take Over", ""]]
		var cx := 24.0
		for it2 in items:
			var w := _w(it2[0], 13) + 16
			var on: bool = it2[1] == cmd
			draw_rect(Rect2(cx, 1022, w, 24), Color(0.5, 0.42, 0.25, 0.9) if on else INK)
			draw_string(f, Vector2(cx + 8, 1039), it2[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 0.95, 0.8) if on else Color(0.85, 0.82, 0.75))
			cx += w + 6
	# ---- bottom-right: Run + feed
	var chance := world.flee_chance(p)
	var rc := Vector2(1850, 1010)
	draw_circle(rc, 40, INK)
	draw_arc(rc, 40, 0, TAU, 40, GOLD, 2.0)
	if world.fleeing:
		draw_arc(rc, 46, -PI / 2, -PI / 2 + TAU * world.flee_t / 1.5, 40, Color(1, 0.9, 0.5), 5.0)
	draw_string(brush, rc + Vector2(-20, 12), "逃", HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(0.95, 0.85, 0.55) if world.flee_cd <= 0.0 else Color(0.5, 0.5, 0.5))
	_t(rc + Vector2(-70, 64), "X Run %d%%" % roundi(chance * 100), 14, Color(0.1, 0.09, 0.08), HORIZONTAL_ALIGNMENT_CENTER, 140)
	var y := 940.0
	for li in range(log_lines.size() - 1, -1, -1):
		var l: Dictionary = log_lines[li]
		var a := clampf(10.0 - l.t, 0, 1)
		var lines: PackedStringArray = l.text.split("\n")
		var ink: Color = Color(l.col).darkened(0.62)
		for k in range(lines.size() - 1, -1, -1):
			draw_string_outline(f, Vector2(1340, y), lines[k], HORIZONTAL_ALIGNMENT_RIGHT, 440, 17, 5, Color(PAPER, PAPER.a * a))
			draw_string(f, Vector2(1340, y), lines[k], HORIZONTAL_ALIGNMENT_RIGHT, 440, 17, Color(ink, a))
			y -= 22.0
		y -= 6.0
	# ---- flee arrows (arenas)
	if world.arena_radius > 0.0 and world.mode != "stress":
		for s in [-1, 1]:
			var ax := 30.0 if s < 0 else 1890.0
			draw_colored_polygon(PackedVector2Array([Vector2(ax, 540), Vector2(ax - s * 22, 520), Vector2(ax - s * 22, 560)]), Color(0.15, 0.13, 0.1, 0.8))
			_t(Vector2(ax - (0 if s < 0 else 50) + s * -4, 590), "Flee", 15, Color(0.15, 0.13, 0.1))
	# ---- end banner
	if not world.running:
		var msg: String = {"victory": "Victory", "defeat": "Defeated", "timeout": "Stalemate", "fled": "Escaped",
			"rescued": "Carried out by your companions", "captured": "Captured"}.get(world.result, world.result)
		draw_rect(Rect2(0, 400, 1920, 180), Color(0, 0, 0, 0.6))
		draw_string(brush, Vector2(0, 520), msg, HORIZONTAL_ALIGNMENT_CENTER, 1920, 84, Color(1, 0.9, 0.6))

func _w(s: String, size: int) -> float:
	return brush.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x if size >= 30 else _font().get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x

func _skill_box(pos: Vector2, s: Array, p: Actor) -> void:
	var f := _font()
	var r := Rect2(pos, Vector2(80, 80))
	var key: String = s[0]
	var slot: String = s[1]
	var name := ""
	var ready := true
	var cd := 0.0
	var cd_max := 1.0
	var locked := false
	var auto := false
	if slot == "basic":
		name = s[2]
	else:
		var id := p.slot_tech(slot)
		var d := Arts.tech(id)
		name = d.get("name", "—")
		auto = p.auto_on(slot)
		if id == "":
			ready = false
		elif d.slot == "mystic" and not p.mystic_unlocked():
			locked = true
		elif d.slot == "divine":
			ready = p.divine_charge >= 100.0
		else:
			ready = p.tech_ready(id)
			cd = p.cds.get(id, 0.0)
			cd_max = maxf(0.01, d.get("cd", 1.0))
	draw_rect(r, INK)
	draw_rect(r, (GOLD if ready else Color(0.4, 0.38, 0.33)), false, 2.0)
	_t(pos + Vector2(4, -5), key, 14, Color(0.12, 0.1, 0.08))
	if slot == "divine" and p.slot_tech("divine") != "":
		var k := p.divine_charge / 100.0
		draw_rect(Rect2(pos + Vector2(0, 80 * (1.0 - k)), Vector2(80, 80 * k)), Color(0.85, 0.65, 0.2, 0.35))
		if k < 1.0:
			draw_string(f, pos + Vector2(0, 46), "%d%%" % roundi(k * 100), HORIZONTAL_ALIGNMENT_CENTER, 80, 18, Color(1, 0.9, 0.7))
		else:
			draw_string(brush, pos + Vector2(20, 58), "神", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(1, 0.85, 0.4))
	elif locked:
		draw_string(f, pos + Vector2(0, 40), "Locked", HORIZONTAL_ALIGNMENT_CENTER, 80, 14, Color(0.6, 0.6, 0.6))
		draw_string(f, pos + Vector2(0, 58), "(Foundation)", HORIZONTAL_ALIGNMENT_CENTER, 80, 11, Color(0.6, 0.6, 0.6))
	elif cd > 0.0:
		draw_rect(Rect2(pos + Vector2(0, 80 * (1.0 - cd / cd_max)), Vector2(80, 80 * cd / cd_max)), Color(0, 0, 0, 0.55))
		draw_string(f, pos + Vector2(0, 48), "%.1f" % cd, HORIZONTAL_ALIGNMENT_CENTER, 80, 20, Color.WHITE)
	elif slot == "basic":
		draw_string(brush, pos + Vector2(20, 58), "法", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(Arts.ELEMENTS[p.element].col))
	else:
		var id2 := p.slot_tech(slot)
		draw_string(brush, pos + Vector2(20, 58), _glyph_for(id2), HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(0.85, 0.92, 1.0) if ready else Color(0.5, 0.5, 0.5))
	var lines := _wrap(name, 12)
	for i in lines.size():
		_t(pos + Vector2(-10, 97 + i * 15), lines[i], 13, Color(0.12, 0.1, 0.08), HORIZONTAL_ALIGNMENT_CENTER, 100)
	if auto:
		draw_string(f, pos + Vector2(0, 76), "AUTO", HORIZONTAL_ALIGNMENT_CENTER, 80, 11, Color(1, 0.85, 0.4))

func _util_box(pos: Vector2, key: String, name: String, v: float, vmax: float, pips: bool, active := false) -> void:
	var f := _font()
	var r := Rect2(pos, Vector2(64, 64))
	draw_rect(r, Color(0.5, 0.42, 0.25, 0.9) if active else INK)
	draw_rect(r, GOLD, false, 1.5)
	_t(pos + Vector2(4, -5), key, 13, Color(0.12, 0.1, 0.08))
	_t(pos + Vector2(-12, 84), name, 13, Color(0.12, 0.1, 0.08), HORIZONTAL_ALIGNMENT_CENTER, 88)
	if pips:
		for k in int(vmax):
			draw_circle(pos + Vector2(14 + k * 18, 32), 6, Color(0.6, 1, 0.6) if v >= k + 1 else Color(0.25, 0.35, 0.25))
	else:
		draw_string(brush, pos + Vector2(14, 46), "守", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color(0.95, 0.9, 0.75))

func _glyph_for(id: String) -> String:
	return {"fan": "扇", "sword_rain": "雨", "frost_ring": "霜", "spike": "神", "qi_barrier": "盾", "heal": "愈",
		"swords": "剑", "sword_wall": "幕", "summon_beast": "狼", "ink_domain": "墨", "thunder": "雷",
		"sword_storm": "剑", "spear_halo": "日"}.get(id, "术")

func _wrap(s: String, max_chars: int) -> Array:
	var words := s.split(" ")
	var out: Array = []
	var cur := ""
	for w in words:
		if (cur + " " + w).strip_edges().length() > max_chars and cur != "":
			out.append(cur)
			cur = w
		else:
			cur = (cur + " " + w).strip_edges()
	if cur != "":
		out.append(cur)
	return out.slice(0, 2)
