class_name CombatHud
extends Control
## Combat HUD: painted lacquer frames, brass portrait rings and inset gauges.
## Top-left you (portrait, name, realm, HP/shield, qi, stamina, statuses) · top-right target frame + minimap ·
## top-centre fight title + timer · bottom-centre skill bar (painted icons, cooldown sweeps, keys) ·
## bottom-left quick items + battle log · bottom-right Run (flee) · flee arrows at arena edges.

var world: CombatWorld
var log_lines: Array = []
var brush: Font
var tex := {}          # path -> Texture2D (or null)

const PANEL := Color(0.05, 0.10, 0.09, 0.91)
const LINE := Color(0.72, 0.57, 0.36, 0.82)
const GOLD := UiTheme.GOLD
const TEXT := Color(0.94, 0.92, 0.86)
const DIM := Color(0.62, 0.6, 0.55)
const HP_COL := Color("b43f3a")
const QI_COL := Color("318e85")
const PORTRAIT_RING := preload("res://art/ui/ring.png")
const NAME_PX := 12        # technique names under the skill boxes (before the Text size setting)
const NAME_W := 98.0       # their widest line: the boxes are SLOT_STEP apart, so neighbours never touch
const SLOT_STEP := 100.0
const NAME_MIN := 0.75     # a name that does not fit in two lines gets a smaller font, down to this share
var _lacquer: StyleBox

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	brush = load("res://fonts/MaShanZheng-Regular.ttf")
	_lacquer = UiTheme.lacquer("normal", Vector4.ZERO, Color(0.85, 0.87, 0.84))
	_you = _round_face(Vector2(76, 78), 50.0)
	_foe = _round_face(Vector2(1844, 70), 42.0)

## Battle log: kills, drops, statuses (world.message feeds it).
func push_log(text: String, col: Color) -> void:
	for ln in text.split("\n"):
		log_lines.append({"text": ln, "col": col, "t": 0.0})
	while log_lines.size() > 7:
		log_lines.pop_front()

func _hover() -> void:
	if world == null or world.player == null:
		return
	var mp: Vector2 = world.get_global_mouse_position()
	var best = null
	var bd := 80.0
	for a in world.hostile_actors(0):
		if a.alive():
			var d: float = a.hit_center().distance_to(mp)
			if d < bd:
				bd = d
				best = a
	world.hover_target = best

func _process(dt: float) -> void:
	_hover()
	for l in log_lines:
		l.t += dt
	log_lines = log_lines.filter(func(l): return l.t < 14.0)
	if world and world.player:
		_live_faces(world.player, world.hud_target())
	queue_redraw()

func _font() -> Font:
	return ThemeDB.fallback_font

func _tex(path: String) -> Texture2D:
	if not tex.has(path):
		tex[path] = load(path) if ResourceLoader.exists(path) else null
	return tex[path]

# ---------------------------------------------------------------- primitives
func _panel(r: Rect2, radius := 10.0, fill := PANEL, line := LINE) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = line
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(int(radius * 0.45))
	draw_style_box(sb, r)

func _frame(r: Rect2) -> void:
	_panel(r, 12.0, Color(0.026, 0.055, 0.051, 0.92))
	draw_style_box(_lacquer, r.grow(-2))
	# A dark inset keeps the grains and trim around the numbers and icons.
	draw_rect(r.grow(-8), Color(PANEL.darkened(0.36), 0.77))

func _text(pos: Vector2, t: String, size: int, col := TEXT, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0, font: Font = null) -> void:
	_text_px(pos, t, scaled(size), col, align, width, font)

## A HUD font size after the Text size setting (a damped share of it: the HUD's boxes are tight). M1b.3: Normal is
## 15% larger than the old default.
static func scaled(size: int) -> int:
	return int(round(size * (1.0 + (GameSettings.text_scale - 1.0) * 0.424)))

## For the labels that did not follow the setting before: their old size at the old default, scaled the same way.
static func grown(size: int) -> int:
	return int(round(size * (1.0 + (GameSettings.text_scale - 1.0) * 0.424) / 1.12))

func _text_px(pos: Vector2, t: String, size: int, col := TEXT, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0, font: Font = null) -> void:
	var f := font if font else _font()
	draw_string_outline(f, pos, t, align, width, size, 4, Color(0, 0, 0, 0.75))
	draw_string(f, pos, t, align, width, size, col)

func _bar(r: Rect2, frac: float, col: Color, right := false, shield_frac := 0.0, label := "") -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.035, 0.032, 0.96)
	sb.border_color = Color(UiTheme.BRASS, 0.64)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	draw_style_box(sb, r.grow(2))
	var fw := r.size.x * clampf(frac, 0, 1)
	if fw > 1.0:
		var fill := StyleBoxFlat.new()
		fill.bg_color = col
		fill.set_corner_radius_all(3)
		draw_style_box(fill, Rect2(r.position + Vector2(r.size.x - fw if right else 0.0, 0), Vector2(fw, r.size.y)))
		draw_rect(Rect2(r.position + Vector2(r.size.x - fw if right else 0.0, 1), Vector2(fw, r.size.y * 0.35)), Color(1, 1, 1, 0.16))
	if shield_frac > 0.0:
		var sw := r.size.x * clampf(shield_frac, 0, 1)
		draw_rect(Rect2(r.position + Vector2(r.size.x - sw if right else 0.0, 0), Vector2(sw, r.size.y * 0.3)), Color(0.95, 0.95, 1.0, 0.9))
	if label != "":
		_text(r.position + Vector2(0, r.size.y - 3), label, int(clampf(r.size.y - 4, 10, 15)), TEXT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)

# ---------------------------------------------------------------- living faces (DESIGN/33)
var _you: PersonPortrait
var _foe: PersonPortrait
var _foe_of := ""

## A portrait inside a circle, over what _draw paints.
func _round_face(c: Vector2, rad: float) -> PersonPortrait:
	var ring := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.72, 0.76, 0.7)
	sb.set_corner_radius_all(int(rad))
	sb.corner_detail = 20
	ring.add_theme_stylebox_override("panel", sb)
	ring.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	ring.position = c - Vector2(rad, rad)
	ring.size = Vector2(rad, rad) * 2.0
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.visible = false
	add_child(ring)
	var p := PersonPortrait.new()
	p.cover = true
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ring.add_child(p)
	return p

## M1b.3 E: a foe you know by face (Cast.foes: the named people and those of the event) shows it; the others have a seal.
func _foe_layers(fname: String) -> Array:
	if fname.contains("Puppet"):
		return []
	var faces: Dictionary = world.life_opts.get("faces", {})
	for nm in faces:
		if fname.contains(nm):
			return faces[nm]
	return []

func _hero_layers() -> Array:
	return ((world.life_opts.get("hero_stats", {}) as Dictionary).get("look", {}) as Dictionary).get("layers", [])

## What a fight does to a face.
static func fight_mood(a: Actor, other: Actor, base: String) -> String:
	if not a.alive():
		return "pain"
	if a.stun_t > 0.0 or a.freeze_t > 0.0:
		return "shock"
	if a.state == "hit":
		return "pain" if a.hurt_heavy else "bitter"
	if a.fear_t > 0.0:
		return "fear"
	if a.enraged:
		return "rage"
	if a.state == "ult" or a.state == "cast" and a.state_dur > 0.6:
		return "power"
	var hp := a.hp / maxf(a.max_hp, 1.0)
	var his := other.hp / maxf(other.max_hp, 1.0) if other != null else 1.0
	if hp < 0.25:
		return "hurt"
	if his < 0.25 and hp > 0.5:
		return "proud"
	return base

func _live_faces(p: Actor, t: Actor) -> void:
	var ring := _you.get_parent() as Control
	if not ring.visible:
		var ls := _hero_layers()
		if ls.is_empty():
			return
		_you.show_layers(ls, true)
		ring.visible = true
	_you.feel(fight_mood(p, t, "resolve"))
	var fring := _foe.get_parent() as Control
	fring.position.x = 1844.0 - 42.0 + _ex
	if t == null:
		fring.visible = false
		_foe_of = ""
		return
	if _foe_of != t.fname:
		_foe_of = t.fname
		var fl := _foe_layers(t.fname)
		fring.visible = not fl.is_empty()
		if fring.visible:
			_foe.show_layers(fl, true)
	if fring.visible:
		_foe.feel(fight_mood(t, p, "cold" if t.hp > t.max_hp * 0.6 else "angry"))

## Round portrait: a texture clipped to a circle, or a seal with a glyph.
func _portrait(c: Vector2, rad: float, t: Texture2D, glyph: String, ring := GOLD) -> void:
	draw_circle(c, rad + 4, Color(0.02, 0.02, 0.02, 0.9))
	if t:
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		var ts := t.get_size()
		# the face sits in the upper middle of a portrait image
		var side := minf(ts.x, ts.y)   # a square face (Looks.face) fills the circle
		var uc := Vector2(0.5, 0.5 if is_equal_approx(ts.x, ts.y) else 0.33)
		for i in 40:
			var a := TAU * i / 40.0
			var d := Vector2(cos(a), sin(a))
			pts.append(c + d * rad)
			uvs.append(uc + Vector2(d.x * side / ts.x, d.y * side / ts.y) * 0.5)
		draw_polygon(pts, PackedColorArray([Color.WHITE]), uvs, t)
	else:
		draw_circle(c, rad, Color(0.55, 0.12, 0.08))
		draw_string(brush, c + Vector2(-rad * 0.45, rad * 0.4), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, int(rad * 1.1), Color(0.98, 0.9, 0.8))
	var rim_radius := rad + 10.0
	draw_texture_rect(PORTRAIT_RING, Rect2(c - Vector2.ONE * rim_radius, Vector2.ONE * rim_radius * 2.0), false)
	draw_arc(c, rim_radius, 0, TAU, 48, ring, 1.5, true)

func _short_realm(r: String) -> String:
	return Cultivation.short_realm(r)

func _status_list(a: Actor) -> Array:
	var list: Array = []
	if a.buff_t > 0.0: list.append(["增", Color(0.95, 0.6, 0.2), ""])
	if a.domain_buff: list.append(["墨", Color(0.7, 0.7, 0.75), ""])
	if a.shield > 0.0: list.append(["盾", Color(0.6, 0.85, 1.0), ""])
	if a.burn_t > 0.0: list.append(["火", Color(1, 0.45, 0.15), ""])
	if a.chill > 0: list.append(["寒", Color(0.6, 0.9, 1.0), str(a.chill)])
	if a.slow_t > 0.0: list.append(["缓", Color(0.4, 0.6, 1.0), ""])
	if a.poison_t > 0.0: list.append(["毒", Color(0.4, 0.9, 0.3), ""])
	if a.armor_break_t > 0.0: list.append(["破", Color(0.9, 0.85, 0.6), ""])
	if a.stun_t > 0.0 or a.freeze_t > 0.0: list.append(["晕", Color(1, 1, 0.4), ""])
	if a.root_t > 0.0: list.append(["缚", Color(0.8, 0.6, 0.3), ""])
	if a.enraged: list.append(["怒", Color(1, 0.35, 0.3), ""])
	return list

func _statuses(pos: Vector2, a: Actor, right := false) -> void:
	var list := _status_list(a)
	for i in list.size():
		var c := pos + Vector2((-i if right else i) * 34.0, 0)
		draw_circle(c, 14, Color(0.05, 0.05, 0.05, 0.85))
		draw_arc(c, 14, 0, TAU, 24, list[i][1], 1.5, true)
		draw_string(brush, c + Vector2(-10, 8), list[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, grown(18), list[i][1])
		if list[i][2] != "":
			draw_string(_font(), c + Vector2(6, 16), list[i][2], HORIZONTAL_ALIGNMENT_LEFT, -1, grown(11), Color.WHITE)

# ---------------------------------------------------------------- frames
func _player_frame(p: Actor) -> void:
	_frame(Rect2(14, 14, 520, 128))
	_portrait(Vector2(76, 78), 50, null, "我")
	var rn := _short_realm(p.realm_name)
	var bw := _font().get_string_size(rn, HORIZONTAL_ALIGNMENT_LEFT, -1, scaled(14)).x + 16
	# a long name gets a smaller font, so the realm badge stays inside the frame
	var px := scaled(32)
	while px > scaled(16) and brush.get_string_size(p.fname, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > 370.0 - bw:
		px -= 1
	var nw := brush.get_string_size(p.fname, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	_text_px(Vector2(142, 52), p.fname, px, TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, brush)
	_panel(Rect2(142 + nw + 12, 30, bw, 24), 12, Color(0.5, 0.12, 0.08, 0.9), GOLD)
	_text(Vector2(142 + nw + 20, 48), rn, 14)
	var hpmax := p.max_hp if p.max_hp < 1e8 else 1.0
	_bar(Rect2(142, 64, 370, 20), p.hp / p.max_hp, HP_COL, false, p.shield / hpmax,
		("%d / %d" % [p.hp, p.max_hp]) + (("  +%d" % p.shield) if p.shield > 0 else "") if p.max_hp < 1e8 else "∞")
	_bar(Rect2(142, 92, 280, 12), p.qi / p.max_qi, QI_COL, false, 0.0, "%d Qi" % p.qi)
	for k in int(p.max_stamina):
		draw_circle(Vector2(442 + k * 20, 98), 6, Color(0.55, 0.95, 0.55) if p.stamina >= k + 1 else Color(0.2, 0.3, 0.2))
	_statuses(Vector2(154, 124), p)

func _target_frame(t: Actor) -> void:
	_frame(Rect2(1386, 14, 520, 112))
	var glyph := "王" if t.kind == "boss" else ("人" if t.kind == "human" else "兽")
	_portrait(Vector2(1844, 70), 42, null, glyph, Color(0.9, 0.3, 0.25) if t.kind == "boss" else GOLD)
	var nm: String = t.fname
	_text(Vector2(1400, 48), nm, 28, TEXT, HORIZONTAL_ALIGNMENT_RIGHT, 380, brush)
	var rl: String = ("Beast King · " if t.kind == "boss" else "") + _short_realm(t.realm_name.replace(" · Beast King", ""))
	_text(Vector2(1400, 70), rl, 14, DIM, HORIZONTAL_ALIGNMENT_RIGHT, 380)
	var tmax: float = t.max_hp if t.max_hp < 1e8 else 1.0
	_bar(Rect2(1410, 80, 370, 18), t.hp / t.max_hp, HP_COL, true, t.shield / tmax, ("%d / %d" % [t.hp, t.max_hp]) if t.max_hp < 1e8 else "")
	_statuses(Vector2(1770, 114), t, true)
	# M1b.2: divine-sense inspection of a cultivator (hover a foe)
	if t.has_meta("npc"):
		var lvl: int = world.inspect_level(t)
		var lines := _inspect_lines(t)
		_panel(Rect2(1386, 132, 520, 18 + 22 * lines.size()), 10)
		for i in lines.size():
			_text(Vector2(1400, 152 + 22 * i), String(lines[i]), 15, Color(0.85, 0.8, 1.0) if lvl == 2 else DIM, HORIZONTAL_ALIGNMENT_LEFT, 496)

func _inspect_lines(t: Actor) -> Array:
	var lvl: int = world.inspect_level(t)
	var npc: Dictionary = t.get_meta("npc")
	var lines := []
	if lvl == 2:
		var b := Talents.best(npc.root)
		var m := Talents.mutation(npc.root)
		lines.append("Spiritual root: %s · %s %d" % [Talents.tier_name(npc.root).replace(" (rare)", "").replace(" (very rare)", ""), Talents.el_name(m if m != "" else String(b[0])), int(npc.root.elements[m]) if m != "" else int(b[1])])
		for k in ["physique", "bone", "eye"]:
			if not (npc[k] as Dictionary).is_empty():
				lines.append("%s: %s" % [Talents.KIND_NAME[k], Talents.data(k, String(npc[k].id)).name])
	elif lvl == 1:
		lines.append("Your divine sense reads their realm, nothing deeper.")
	else:
		lines.append("??? Their divine sense is far stronger than yours.")
	return lines

## Minimap: the whole ground, solid props, beasts and foes, loot, you; the camera view as a box.
func _minimap(r: Rect2) -> void:
	r.position.x += _ex   # the right-edge group (the arena ring below resets the draw transform)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	_panel(r.grow(6), 10)
	var b: Rect2 = world.bounds
	if b.size.x <= 0.0:
		return
	var sc := minf(r.size.x / b.size.x, r.size.y / b.size.y)
	var off := r.position + (r.size - b.size * sc) / 2.0
	draw_rect(Rect2(off, b.size * sc), Color(0.85, 0.82, 0.72, 0.2))
	if world.arena_radius > 0.0:
		draw_set_transform(off + (world.arena_center - b.position) * sc, 0, Vector2(1, 1 / 1.45))
		draw_arc(Vector2.ZERO, world.arena_radius * sc, 0, TAU, 40, Color(0.9, 0.8, 0.6, 0.5), 1.5)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for pr in world.props:
		if pr.get("solid", true) and float(pr.r) > 0.0:
			draw_circle(off + (Vector2(pr.pos) - b.position) * sc, maxf(1.5, float(pr.r) * sc), Color(0.25, 0.3, 0.22, 0.7))
	for l in world.loot:
		draw_circle(off + (Vector2(l.pos) - b.position) * sc, 2.5, Color(1, 0.85, 0.3))
	for a in world.actors:
		if not a.alive():
			continue
		var p: Vector2 = off + (a.position - b.position) * sc
		if a.team == 0:
			if a == world.player:
				continue
			draw_circle(p, 3, Color(0.5, 0.9, 0.5))
		elif a.kind == "boss":
			draw_circle(p, 6, Color(1, 0.2, 0.15))
			draw_arc(p, 8, 0, TAU, 16, Color(1, 0.9, 0.5), 1.5)
		else:
			draw_circle(p, 3 if a.kind != "swarm" else 2, Color(0.95, 0.3, 0.25) if a.aggro else Color(0.8, 0.5, 0.45))
	var pp: Vector2 = off + (world.player.position - b.position) * sc
	draw_circle(pp, 5, Color.WHITE)
	draw_arc(pp, 6, 0, TAU, 16, Color(0.1, 0.1, 0.1), 1.5)
	if world.camera:
		var vs := get_viewport_rect().size / world.camera.zoom
		draw_rect(Rect2(off + (world.camera.get_screen_center_position() - vs / 2.0 - b.position) * sc, vs * sc), Color(1, 1, 1, 0.35), false, 1.0)

func _log_panel() -> void:
	if log_lines.is_empty():
		return
	var h := 30.0 * log_lines.size() + 16.0
	var top := (900.0 if world.party.size() <= 1 else 898.0) - h
	_panel(Rect2(14, top, 470, h), 10, Color(0.05, 0.05, 0.06, 0.55))
	var y := top + 30.0
	for l in log_lines:
		var a := clampf(14.0 - float(l.t), 0, 1)
		var col: Color = Color(l.col).lerp(Color.WHITE, 0.35)
		col.a = a
		draw_string_outline(_font(), Vector2(26, y), String(l.text), HORIZONTAL_ALIGNMENT_LEFT, 450, grown(16), 4, Color(0, 0, 0, 0.7 * a))
		draw_string(_font(), Vector2(26, y), String(l.text), HORIZONTAL_ALIGNMENT_LEFT, 450, grown(16), col)
		y += 30.0

# ---------------------------------------------------------------- draw
var _ex := 0.0

## M1b.2b (your note 2): on wide or tall screens the HUD keeps its layout but each group sticks to its edge.
func _at(dx: float, dy: float) -> void:
	draw_set_transform(Vector2(dx, dy), 0.0, Vector2.ONE)

func _draw() -> void:
	if world == null or world.player == null:
		return
	var vs := get_viewport_rect().size
	var ex := maxf(0.0, vs.x - 1920.0)
	var ey := maxf(0.0, vs.y - 1080.0)
	_ex = ex
	var p := world.player
	_player_frame(p)
	var t = world.hud_target()
	_at(ex, 0)
	if t:
		_target_frame(t)
	if world.mode in ["map", "encounter"]:
		var my := 146.0 if t else 30.0
		if t and t.has_meta("npc"):
			my += 18.0 + 22.0 * _inspect_lines(t).size() + 8.0   # below the inspection panel
		_minimap(Rect2(1704, my, 200, 134))
	_at(ex / 2.0, 0)
	# title + timer
	var title_w := maxf(_font().get_string_size(world.title, HORIZONTAL_ALIGNMENT_LEFT, -1, scaled(18)).x + 40, 180)
	_frame(Rect2(960 - title_w / 2, 12, title_w, 56))
	_text(Vector2(0, 36), world.title, 18, GOLD, HORIZONTAL_ALIGNMENT_CENTER, 1920)
	var secs := int(world.elapsed)
	_text(Vector2(0, 60), "%02d:%02d" % [secs / 60, secs % 60], 18, TEXT, HORIZONTAL_ALIGNMENT_CENTER, 1920)
	# skill bar
	_at(ex / 2.0, ey)
	var lo := p.loadout()
	var slots := [
		["LMB", "basic", Arts.FORMS[lo.get("basic", {}).get("form", "spell")].name + " · " + Arts.ELEMENTS[p.element].name],
		["RMB", "t0", ""], ["Q", "t1", ""], ["E", "t2", ""], ["R", "t3", ""], ["F", "divine", ""], ["G", "mystic", ""],
	]
	var x0 := 960.0 - 450.0
	_frame(Rect2(x0 - 16, 938, 7 * SLOT_STEP + 2 * 76 + 72, 134))
	for i in slots.size():
		_skill_box(Vector2(x0 + i * SLOT_STEP, 952), slots[i], p)
	_util_box(Vector2(x0 + 7 * SLOT_STEP + 26, 960), "Space", Arts.tech(lo.get("move", "")).get("short", "Move"), p.stamina, p.max_stamina, true)
	_util_box(Vector2(x0 + 7 * SLOT_STEP + 26 + 76, 960), "Shift", "Ward", p.qi, p.max_qi, false, p.warding())
	_talent_bar(p)
	_at(0, ey)
	_quick_items()
	_log_panel()
	_at(0, 0)
	_companions(p)
	_at(ex, ey)
	_flee(p)
	_at(0, ey / 2.0)
	# flee arrows (arenas)
	if world.arena_radius > 0.0 and world.mode != "stress":
		for s in [-1, 1]:
			var ax := 30.0 if s < 0 else 1890.0 + ex
			draw_colored_polygon(PackedVector2Array([Vector2(ax, 540), Vector2(ax - s * 22, 520), Vector2(ax - s * 22, 560)]), Color(0.9, 0.85, 0.7, 0.7))
			_text(Vector2(ax - (0 if s < 0 else 50) + s * -4, 590), "Flee", 15)
	_at(0, 0)
	if world.player_auto:
		_panel(Rect2(14, 150, 196, 32), 10, Color(0.45, 0.3, 0.05, 0.85), GOLD)
		_text(Vector2(14, 172), "AUTO-BATTLE", 16, Color(1, 0.92, 0.6), HORIZONTAL_ALIGNMENT_CENTER, 196)
	if not world.running:
		var msg: String = {"victory": "Victory", "defeat": "Defeated", "timeout": "Stalemate", "fled": "Escaped",
			"rescued": "Carried out by your companions", "captured": "Captured"}.get(world.result, world.result)
		_at(0, ey / 2.0)
		draw_rect(Rect2(0, 400, vs.x, 180), Color(0, 0, 0, 0.6))
		draw_line(Vector2(560 + ex / 2.0, 412), Vector2(1360 + ex / 2.0, 412), GOLD, 1.5)
		draw_line(Vector2(560 + ex / 2.0, 568), Vector2(1360 + ex / 2.0, 568), GOLD, 1.5)
		draw_string(brush, Vector2(0, 520), msg, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 84, Color(1, 0.9, 0.6))
	_at(0, 0)

func _quick_items() -> void:
	_frame(Rect2(14, 948, 5 * 66 + 12, 118))
	_text(Vector2(26, 970), "Pouch 1–5", 14, DIM)
	for i in 5:
		var r := Rect2(24 + i * 66, 980, 58, 58)
		_panel(r, 8, Color(0.02, 0.02, 0.02, 0.75), Color(0.5, 0.45, 0.35, 0.8))
		if i >= world.hero.items.size():
			continue
		var it: Dictionary = world.hero.items[i]
		var ic := _tex("res://art/items/%s.png" % String(it.id))
		if ic == null and String(it.id) == "pill_vitality":
			ic = _tex("res://art/items/vitality_pill.png")
		if ic == null and String(it.id).begins_with("tal_"):
			ic = _tex("res://art/items/talisman.png")
		var col := Color.WHITE if it.count > 0 else Color(0.4, 0.4, 0.4)
		if ic:
			draw_texture_rect(ic, r.grow(-5), false, col)
		else:
			draw_string(_font(), r.position + Vector2(0, 34), it.short, HORIZONTAL_ALIGNMENT_CENTER, 58, grown(12), col)
		_text(r.position + Vector2(4, 14), str(i + 1), 12, DIM)
		_text(r.position + Vector2(0, 55), "×%d" % it.count, 13, col, HORIZONTAL_ALIGNMENT_RIGHT, 54)

func _companions(p: Actor) -> void:
	if world.party.size() <= 1:
		return
	var cmd: String = world.party[1].command if world.party[1] != p else (world.party[0].command if world.party.size() > 0 else "focus")
	var items := [["F1 Focus", "focus"], ["F2 Guard Me", "guard"], ["F3 Fall Back", "fallback"], ["F4 Take Over", ""]]
	var cx := 14.0
	for it2 in items:
		var w := _font().get_string_size(it2[0], HORIZONTAL_ALIGNMENT_LEFT, -1, grown(13)).x + 16
		var on: bool = it2[1] == cmd
		_panel(Rect2(cx, 908, w, 30), 8, Color(0.5, 0.38, 0.15, 0.9) if on else PANEL)
		draw_string(_font(), Vector2(cx + 8, 929), it2[0], HORIZONTAL_ALIGNMENT_LEFT, -1, grown(13), TEXT if on else DIM)
		cx += w + 6

func _flee(p: Actor) -> void:
	var chance := world.flee_chance(p)
	var rc := Vector2(1850, 990)
	draw_circle(rc, 42, PANEL)
	draw_arc(rc, 42, 0, TAU, 48, LINE, 1.5, true)
	if world.fleeing:
		draw_arc(rc, 48, -PI / 2, -PI / 2 + TAU * world.flee_t / 1.5, 40, Color(1, 0.9, 0.5), 5.0)
	draw_string(brush, rc + Vector2(-20, 13), "逃", HORIZONTAL_ALIGNMENT_LEFT, -1, 38, GOLD if world.flee_cd <= 0.0 else Color(0.45, 0.45, 0.45))
	_text(rc + Vector2(-70, 66), "X  Flee %d%%" % roundi(chance * 100), 13, TEXT, HORIZONTAL_ALIGNMENT_CENTER, 140)

## Skill slot: painted icon (or glyph), cooldown sweep, key chip, name.
func _skill_box(pos: Vector2, s: Array, p: Actor) -> void:
	var f := _font()
	var r := Rect2(pos, Vector2(76, 76))
	var key: String = s[0]
	var slot: String = s[1]
	var name := ""
	var ready := true
	var cd := 0.0
	var cd_max := 1.0
	var locked := false
	var auto := false
	var icon: Texture2D = null
	if slot == "basic":
		name = s[2]
		icon = _tex("res://art/icons/forms/%s.png" % String(p.loadout().get("basic", {}).get("form", "sword")))
	else:
		var id := p.slot_tech(slot)
		var d := Arts.tech(id)
		name = d.get("name", "—")
		auto = p.auto_on(slot)
		icon = _tex("res://art/icons/skills/%s.png" % id) if id != "" else null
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
	_panel(r, 10, Color(0.02, 0.02, 0.02, 0.85), GOLD if ready and not locked else Color(0.35, 0.33, 0.3))
	var inner := r.grow(-4)
	if icon:
		draw_texture_rect(icon, inner, false, Color.WHITE if (ready and not locked) else Color(0.45, 0.45, 0.45))
	elif slot == "basic":
		draw_string(brush, pos + Vector2(18, 54), "法", HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Color(Arts.ELEMENTS[p.element].col))
	elif not locked and slot != "divine":
		draw_string(brush, pos + Vector2(18, 54), _glyph_for(p.slot_tech(slot)), HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Color(0.85, 0.92, 1.0) if ready else Color(0.5, 0.5, 0.5))
	if slot == "divine" and p.slot_tech("divine") != "":
		var k := p.divine_charge / 100.0
		if k < 1.0:
			_sweep(inner, 1.0 - k, Color(0, 0, 0, 0.6))
			_text(pos + Vector2(0, 46), "%d%%" % roundi(k * 100), 17, TEXT, HORIZONTAL_ALIGNMENT_CENTER, 76)
		elif icon == null:
			draw_string(brush, pos + Vector2(18, 54), "神", HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Color(1, 0.85, 0.4))
		else:
			draw_rect(inner, Color(1, 0.85, 0.4, 0.15 + 0.1 * sin(Time.get_ticks_msec() * 0.006)))
	elif locked:
		draw_rect(inner, Color(0, 0, 0, 0.55))
		_text(pos + Vector2(0, 38), "Locked", 13, DIM, HORIZONTAL_ALIGNMENT_CENTER, 76)
		_text(pos + Vector2(0, 54), "Foundation", 10, DIM, HORIZONTAL_ALIGNMENT_CENTER, 76)
	elif cd > 0.0:
		_sweep(inner, cd / cd_max, Color(0, 0, 0, 0.62))
		_text(pos + Vector2(0, 46), "%.1f" % cd, 19, TEXT, HORIZONTAL_ALIGNMENT_CENTER, 76)
	# key chip
	var kw := f.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, grown(12)).x + 10
	_panel(Rect2(pos + Vector2(-4, -8), Vector2(kw, 21)), 6, Color(0.1, 0.08, 0.05, 0.95), GOLD)
	draw_string(f, pos + Vector2(1, 8), key, HORIZONTAL_ALIGNMENT_LEFT, -1, grown(12), GOLD)
	if auto:
		_panel(Rect2(pos + Vector2(42, -8), Vector2(42, 21)), 6, Color(0.45, 0.3, 0.05, 0.95), GOLD)
		draw_string(f, pos + Vector2(46, 8), "AUTO", HORIZONTAL_ALIGNMENT_LEFT, -1, grown(11), Color(1, 0.9, 0.6))
	var fit := fit_name(f, name)
	for i in (fit.lines as Array).size():
		_text_px(pos + Vector2(38.0 - NAME_W / 2.0, 94 + i * 16), fit.lines[i], int(fit.px), TEXT if ready else DIM, HORIZONTAL_ALIGNMENT_CENTER, NAME_W)

## M1b.2: awakened physique / bone / eye skills (V / B / N), above the right end of the skill bar.
func _talent_bar(p: Actor) -> void:
	var have := p.talent_skills.filter(func(t): return String(t[0]) != "")
	if have.is_empty():
		return
	var keys := ["V", "B", "N", "Z", "C"]
	var x := 1312.0 - 5 * 70.0 - 6.0
	_panel(Rect2(x - 10, 846, 5 * 70 + 14, 86), 12)
	for i in 5:
		var pos := Vector2(x + i * 70, 858)
		var r := Rect2(pos, Vector2(60, 60))
		var id := String(p.talent_skills[i][0]) if i < p.talent_skills.size() else ""
		var d := Arts.tech(id)
		var passive := String(d.get("kind", "")) == "passive"
		var ready := id != "" and (passive or p.tech_ready(id))
		_panel(r, 9, Color(0.02, 0.02, 0.02, 0.85), GOLD if ready else Color(0.35, 0.33, 0.3))
		if id != "":
			var icon := _tex("res://art/icons/skills/%s.png" % id)
			if icon == null and id.begins_with("tk_ar_"):   # artifacts show their own item icon
				icon = _tex("res://art/items/%s.png" % id.replace("tk_ar_", "art_"))
			if icon:
				draw_texture_rect(icon, r.grow(-4), false, Color.WHITE if ready else Color(0.45, 0.45, 0.45))
			else:
				draw_string(brush, pos + Vector2(12, 44), String(d.get("glyph", "?")), HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color(1, 0.88, 0.55) if ready else Color(0.5, 0.5, 0.5))
			var cd: float = p.cds.get(id, 0.0)
			if cd > 0.0:
				_sweep(r.grow(-4), cd / maxf(0.01, float(d.get("cd", 1.0)) * p.cd_mult), Color(0, 0, 0, 0.62))
				_text(pos + Vector2(0, 38), "%.0f" % cd, 16, TEXT, HORIZONTAL_ALIGNMENT_CENTER, 60)
			if passive:
				_text(pos + Vector2(0, 74), "passive", 10, DIM, HORIZONTAL_ALIGNMENT_CENTER, 60)
		var kw := _font().get_string_size(keys[i], HORIZONTAL_ALIGNMENT_LEFT, -1, grown(12)).x + 10
		_panel(Rect2(pos + Vector2(-4, -8), Vector2(kw, 21)), 6, Color(0.1, 0.08, 0.05, 0.95), GOLD)
		draw_string(_font(), pos + Vector2(1, 8), keys[i], HORIZONTAL_ALIGNMENT_LEFT, -1, grown(12), GOLD)

## Radial cooldown: darkens the remaining fraction clockwise from the top.
func _sweep(r: Rect2, frac: float, col: Color) -> void:
	frac = clampf(frac, 0.0, 1.0)
	if frac <= 0.0:
		return
	var c := r.get_center()
	var rad := r.size.length() * 0.6
	var pts := PackedVector2Array([c])
	var n := maxi(2, int(40 * frac))
	for i in n + 1:
		var a := -PI / 2 + TAU * (1.0 - frac) + TAU * frac * float(i) / float(n)
		var q := c + Vector2(cos(a), sin(a)) * rad
		q.x = clampf(q.x, r.position.x, r.end.x)
		q.y = clampf(q.y, r.position.y, r.end.y)
		pts.append(q)
	draw_colored_polygon(pts, col)

func _util_box(pos: Vector2, key: String, name: String, v: float, vmax: float, pips: bool, active := false) -> void:
	var r := Rect2(pos, Vector2(62, 62))
	_panel(r, 10, Color(0.45, 0.35, 0.15, 0.9) if active else Color(0.02, 0.02, 0.02, 0.85), GOLD)
	var kw := _font().get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, grown(12)).x + 10
	_panel(Rect2(pos + Vector2(-4, -8), Vector2(kw, 21)), 6, Color(0.1, 0.08, 0.05, 0.95), GOLD)
	draw_string(_font(), pos + Vector2(1, 8), key, HORIZONTAL_ALIGNMENT_LEFT, -1, grown(12), GOLD)
	_text(pos + Vector2(-14, 82), name, 12, TEXT, HORIZONTAL_ALIGNMENT_CENTER, 90)
	if pips:
		for k in int(vmax):
			draw_circle(pos + Vector2(13 + k * 18, 34), 6, Color(0.55, 0.95, 0.55) if v >= k + 1 else Color(0.2, 0.3, 0.2))
	else:
		draw_string(brush, pos + Vector2(13, 46), "守", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, Color(0.95, 0.9, 0.75))

func _glyph_for(id: String) -> String:
	return {"fan": "扇", "sword_rain": "雨", "frost_ring": "霜", "spike": "神", "qi_barrier": "盾", "heal": "愈",
		"swords": "剑", "sword_wall": "幕", "summon_beast": "狼", "ink_domain": "墨", "thunder": "雷",
		"sword_storm": "剑", "spear_halo": "日"}.get(id, "术")

## A technique name under its box: {lines (at most two), px, fits}. The normal size when it fits; else the
## largest smaller size that does, down to NAME_MIN of normal.
static func fit_name(f: Font, name: String) -> Dictionary:
	var full := scaled(NAME_PX)
	var lines: Array = []
	for px in range(full, ceili(full * NAME_MIN) - 1, -1):
		lines = _wrap(f, name, px)
		if lines.size() <= 2 and lines.all(func(x): return f.get_string_size(x, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x <= NAME_W):
			return {"lines": lines, "px": px, "fits": true}
	return {"lines": lines.slice(0, 2), "px": ceili(full * NAME_MIN), "fits": false}

## Break a name between words so each line is at most NAME_W wide at this size.
static func _wrap(f: Font, s: String, px: int) -> Array:
	var out: Array = []
	var cur := ""
	for w in s.split(" "):
		var longer := (cur + " " + w).strip_edges()
		if cur != "" and f.get_string_size(longer, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x > NAME_W:
			out.append(cur)
			cur = w
		else:
			cur = longer
	if cur != "":
		out.append(cur)
	return out
